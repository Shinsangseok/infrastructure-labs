# Jenkins · Buildah 스토리지 성능 개선 실험 리포트

> 2026-12-02~03 (KST) | 개인 인프라 실습 | 성능 검증 완료, 실제 Agent 적용은 예정

## 1. 요약

기존 Gitea → Jenkins Controller → Podman 기반 Jenkins Agent → Buildah → Zot Registry 흐름을 유지하면서 Serving 이미지 빌드의 저장소 병목을 개선하는 것이 목표였다. Kubernetes 배포와 팀의 최종 설계 변경은 본 실험의 범위가 아니다.

**결론: Native Overlay + GraphRoot Bind Mount를 실제 적용 후보로 선정하였다.** 동일한 Python 설치 목록과 자동 측정 조건의 2차 실험에서 기존 FUSE 대비 28.18% (177.821초) 단축되었다. 6회 실험의 구성별 평균 비교에서는 33.53% 단축되었다. 이는 관측된 Serving 빌드 성능이며, 전체 Pipeline이나 순수 스토리지의 보장된 개선율은 아니다.

![구성별 평균 빌드 시간](images/build-time-average.png)

## 2. 기존 구조와 개선 원리

### 2.1 VFS → Overlay

VFS는 레이어를 만들 때 전체 디렉터리를 복사하는 방식으로, 대형 이미지의 빌드에서는 용량과 I/O 비용이 커질 수 있다. 실습 중 VFS Serving 빌드에서 Timeout이 발생하였다(정확한 비교 시간 미확보). OverlayFS는 읽기 전용 LowerDir와 쓰기 가능한 UpperDir를 합쳐 Merged View를 제공한다. 파일을 처음 수정할 때 필요에 따라 UpperDir로 복사하는 Copy-on-Write(copy-up)로 원본 레이어를 유지한다. 새 파일은 UpperDir에 기록된다. 모든 연산이 복사 없이 처리되는 것은 아니다.

![OverlayFS와 CoW 원리](images/overlay-copy-on-write.png)

### 2.2 Native Overlay vs FUSE Overlay

둘 다 Overlay 방식이다. Native Overlay는 Linux 커널의 OverlayFS를 직접 사용한다. fuse-overlayfs는 FUSE(Filesystem in Userspace)를 활용하여 사용자 공간에서 Overlay 기능을 제공하는 mount program이다. 사용자 공간과 커널 사이의 처리 비용이 추가될 수 있지만 지원 제약을 우회하는 데 유용하다. 기존 Buildah의 storage.conf는 `driver = "overlay"`, `mount_program = "/usr/bin/fuse-overlayfs"`였다.

![Native와 FUSE의 개념적 처리 경로](images/native-vs-fuse.png)

### 2.3 Nested Overlay와 실제 저장 위치

호스트는 ext4였지만 Agent 컨테이너의 루트 파일시스템은 Podman OverlayFS였다. 기존 Buildah의 GraphRoot도 그 내부에 있었으므로 Buildah가 보는 기반 파일시스템은 overlayfs였다. 호스트 ext4 디스크에 최종 저장되더라도 외부 OverlayFS 쓰기 계층을 거친다는 의미이다.

- Agent 내부: `/home/jenkins/.local/share/containers/storage`
- 호스트 측: `/var/lib/containers/storage/overlay/<레이어-ID>/diff/home/jenkins/.local/share/containers/storage`
- `podman inspect`의 UpperDir과 실제 하위 경로에서 확인한 사용량: 약 4.1 GiB.
- `overlay/` 실제 레이어 약 4.1 GiB, `overlay-layers/` 5.5 MiB, `overlay-images/` 548 KiB, `overlay-containers/` 260 KiB (일반 사용자 du 조회는 일부 접근 제한 및 반올림 포함).

```bash
UPPER_DIR=$(podman inspect buildah-agent-02 --format '{{.GraphDriver.Data.UpperDir}}')
du -sh "$UPPER_DIR/home/jenkins/.local/share/containers/storage"
podman exec buildah-agent-02 buildah info --format '{{.store}}'
```

위 경로는 조회용이다. Podman 내부 저장소 파일을 직접 수정하거나 레이어 권한에 재귀 chown/chmod를 하지 않는다. 이미지 내부 root/mysql 등 계정 소유 파일에 대한 du Permission denied는 관찰되었으나 빌드 자체는 성공하였다.

### 2.4 Bind Mount와 저장 경로 변경

![A/B/C 스토리지 구조 비교](images/storage-architecture.png)

Bind Mount는 호스트의 특정 디렉터리를 컨테이너 내부 경로에 연결한다. GraphRoot 내부 경로는 그대로 두고, 기반 파일시스템을 Podman 쓰기 계층에서 호스트 ext4로 바꾸었다. GraphRoot에 한정하여 외부 Overlay를 우회하며, Agent 전체의 루트 파일시스템을 ext4로 변경하는 것은 아니다. B 환경은 FUSE를 유지, C 환경은 FUSE도 제거하였다. 같은 호스트의 같은 디스크를 쓰므로 별도 물리 디스크를 추가한 것은 아니다.

| 구분 | A: 기존 | B | C: 개선 후보 |
|---|---|---|---|
| GraphRoot 내부 경로 | 동일 | 동일 | 동일 |
| 호스트 저장 위치 | Podman UpperDir | 전용 ext4 디렉터리 | 전용 ext4 디렉터리 |
| Buildah backing filesystem | overlayfs | extfs | extfs |
| mount_program | fuse-overlayfs | fuse-overlayfs | 없음 |
| Native Overlay Diff | false | false | true |
| Agent 삭제 후 데이터 | 쓰기 계층 삭제 시 손실 가능 | 호스트 디렉터리 보존 가능 | 호스트 디렉터리 보존 가능 |

Bind Mount는 호스트 경로 의존성과 UID/GID, SELinux, 디스크 관리 부담을 추가한다. Agent별 전용 저장소를 사용하고 호스트 Podman 저장소 전체를 공유하지 않는다. FUSE 기존 저장소를 Native 저장소로 그대로 재사용하지 않는다.

## 3. 검증 과정 및 실패 원인

| 방식 | 결과 |
|---|---|
| VFS | Serving Timeout (시간 정량 비교 제외) |
| FUSE Overlay | 전체 CI 성공 사례 및 Serving 2회 성공 |
| Native Overlay 단독 | 초기화 실패 |
| FUSE + Bind | Serving 2회 성공 |
| Native + Bind | 초기화, 실제 마운트, 소규모 OCI 이미지, Serving 2회 성공 |

Native 단독 실험은 독립 컨테이너에서 FUSE 실행 파일을 비활성화하고 별도의 빈 GraphRoot/RunRoot를 사용하였다. 최초 스크립트는 Shell 오류(`T: parameter not set`)로 Buildah에 도달하지 못했다. `df -T`로 바꾼 재실험에서 다음 오류를 확보하였다.

```text
'overlay' is not supported over overlayfs, a mount_program is required:
backing file system is unsupported for this graph driver
```

이는 현재 실험 환경에서 Native 단독 구성이 지원되지 않는다는 근거이다. 모든 커널/버전에서 Native 중첩 Overlay가 불가능하다는 일반화는 하지 않는다.

Bind Mount를 적용한 독립 실험에서 `df -T`는 ext4, `buildah info`는 `GraphOptions:[]`, `Backing Filesystem:extfs`, `Native Overlay Diff:true`를 출력하였다. 이어 `FROM scratch` + `COPY probe.txt /probe.txt` 빌드, `buildah unshare` 내부의 `buildah from`, `buildah mount`, `findmnt -n -T "$MNT" -o FSTYPE`, `cat "$MNT/probe.txt"`로 실제 마운트를 확인했다.

```text
Mount filesystem: overlay
NATIVE_OVERLAY_TEST_OK
===== NATIVE OVERLAY SMOKE TEST PASS =====
```

`Native Overlay Diff:true`만으로 마운트 방식을 판정하지 않고 실제 파일시스템 유형과 파일 내용까지 검증하였다.

## 4. 실험 조건

| 항목 | 설정 |
|---|---|
| Host | EL9, 커널 5.14.0-611.11.1.el9_7.x86_64, ext4 |
| 자원 | 2 vCPU, 3.8 GiB RAM, 38G 디스크, Swap 없음 |
| SELinux | Permissive (Enforcing 미검증) |
| Podman / Buildah | 외부 rootful privileged Podman, 내부 Rootless Buildah 1.39.3 |
| Agent | 동일 로컬 v0.2.1 이미지, 사용자 jenkins UID/GID 1000, crun |
| 소스 | 고정 커밋의 Serving 디렉터리, 약 56 KiB |
| 베이스 이미지 | python:3.11-slim, sha256:7032841967d07aa3353905945dc186901c89b6b319c61425f4439f677a4a8a34 |
| 베이스 이미지 ID | 9d7e0f964ba1348eed5805424131844dd261277ec623f70cf9adbebcf3e08cac |
| 빌드 옵션 | --format oci --layers --pull=never |
| 시간 제한 | Serving 단일 빌드 45분, 전체 Jenkins 제한과 별개 |
| Cold Build 정의 | 신규 저장소에 베이스 이미지만 준비; Serving 레이어 캐시 없음 |

Serving은 apt의 libgomp1 및 pip의 CPU PyTorch 2.15.0+cpu, torchvision 0.29.2+cpu, MLflow 3.18.0 등 대용량 의존성을 설치한다. 다운로드, 압축 해제, 파일 쓰기 및 레이어 commit이 빌드 시간에 영향을 준다.

## 5. 성능 결과

![총 6회 Serving 빌드 시간](images/build-time-runs.png)

| 구성 | 1차(초) | 2차(초) | 평균(초) | A 대비 평균 단축 |
|---|---:|---:|---:|---:|
| A. FUSE | 771.715 | 631.004 | 701.360 | 기준 |
| B. FUSE + Bind | 677.784 | 607.252 | 642.518 | 8.39% |
| C. Native + Bind | 479.262 | 453.183 | 466.223 | 33.53% |

전부 종료 코드 0. 평균 B→C 27.44% 단축. 비교 조건이 더 잘 맞는 2차의 A2→B2 3.76%, B2→C2 25.37%, A2→C2 28.18% 단축. Native + Bind가 1차와 2차 모두 가장 빨랐다. Bind Mount 단독의 효과는 제한적으로 관측되었다.

### I/O Wait (wa)

vmstat의 wa는 CPU가 유휴 상태에서 I/O 완료를 기다린 시간의 비율이다. 디스크 사용률 또는 디스크 처리량 자체를 의미하지 않으며 호스트 전체 지표이다.

![2차 자동 측정 I/O Wait](images/io-wait-round2.png)

| 환경 | 샘플 수 | 평균 wa | 최대 wa | wa ≥ 50% 샘플 비율 |
|---|---:|---:|---:|---:|
| A1 | 미저장 | 미확인 | 전체 미확인 (일부 출력 69%) | 미확인 |
| B1 | 406 | 18.54% | 92% | 15.52% |
| C1 | 284 | 12.96% | 87% | 3.17% |
| A2 | 315 | 18.27% | 98% | 11.75% |
| B2 | 303 | 18.27% | 80% | 14.19% |
| C2 | 226 | 16.51% | 76% | 3.10% |

A2→C2 평균 wa는 1.76%p 감소, 고부하 샘플 비율은 8.65%p 감소(상대 약 73.62% 감소)하였다. B2의 평균 wa는 A2와 동일하고 고부하 비율은 오히려 증가했으므로 Bind Mount 단독으로 I/O 지표가 모두 개선됐다고 주장하지 않는다.

원시 vmstat 시계열은 서버에 있으며 공개 파일에는 요약값만 포함한다. [측정 데이터 CSV](benchmark-results.csv)에서 수치를 확인할 수 있다.

## 6. 변경 이력 (실제 코드와 향후 변경 구분)

| 커밋 | 변경 내용 | 의미 |
|---|---|---|
| f23634a | Jenkinsfile 및 Buildah Agent 초기 구성 | VFS 기반 |
| f1f5592 | fuse-overlayfs 설치, short-name registry 설정, 사용자 storage.conf, overlay ENV | 저장 방식 개선 |
| 32ca067 | chown 대상 .config/containers → .config | 상위 설정 디렉터리 소유권 수정 |
| 9716a2c | timestamps(), --layers, timeout 45→120 | 관측성, 캐시, 임시 제한 변경 |
| 95aa5d5 | Zot 기본 주소 및 허용 주소 변경 | 환경 설정, 성능과 직접 무관 |
| a0280da | timeout 120→45 | 원래 제한 복원 및 개인 브랜치 Push |

현재까지 실제 변경된 추적 파일은 `Containerfile.jenkins-buildah-agent`, `Jenkinsfile` 두 개이다(개인 CI 추가 이후 기준). 현재 Agent는 FUSE 방식으로 정상 유지 중이다. Native 설정은 독립 테스트에만 적용하였다.

**기존 Agent Containerfile 핵심 구성**

```dockerfile
FROM docker.io/jenkins/inbound-agent:jdk21
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        buildah crun netavark aardvark-dns fuse-overlayfs git \
    && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /etc/containers/registries.conf.d \
    && printf '%s\n' 'unqualified-search-registries = ["docker.io"]' \
        > /etc/containers/registries.conf.d/90-lab-search.conf
RUN mkdir -p /home/jenkins/.config/containers \
    && printf '%s\n' '[storage]' 'driver = "overlay"' '' \
        '[storage.options.overlay]' \
        'mount_program = "/usr/bin/fuse-overlayfs"' \
        > /home/jenkins/.config/containers/storage.conf \
    && chown -R jenkins:jenkins /home/jenkins/.config
ENV STORAGE_DRIVER=overlay \
    BUILDAH_RUNTIME=/usr/bin/crun
USER jenkins
```

위는 기존 파일을 줄바꿈만 간략화한 기록이다. 강사님 원본에 있던 buildah, crun, netavark, aardvark-dns와 사용자 실행 방식을 유지하였다. Git은 개인 초기 CI Agent 구성에 명시되었다. netavark 및 aardvark-dns의 실제 필수 여부는 별도 검증하지 않았다.

**Native 적용 후보 (아직 운영 파일 수정 전)**

```diff
-    mount_program = "/usr/bin/fuse-overlayfs"
+    # mount_program 미지정: kernel OverlayFS 검증
```

실제 TOML에서는 `[storage.options.overlay]`와 mount_program 행을 제거하고 `[storage]`, `driver = "overlay"`를 유지한다. 자동 FUSE 선택을 방지할 방법도 확정해야 한다(실험에서는 실행 파일 이름 변경). Agent 실행 명령의 GraphRoot 전용 Bind Mount가 반드시 함께 필요하다. Jenkinsfile의 기존 OCI 빌드 및 45분 제한은 유지한다.

## 7. 재현 및 검증 명령

[실험 재현 가이드](jenkins-buildah-benchmark-reproduce.md)에 공통 소스 준비, A/B/C 환경 생성, 동일 베이스 준비, 자동 측정 및 로그 비교 명령을 정리했다. 개인별 주소·경로·UID/GID를 확인한 뒤 적용한다.

## 8. 비교 조건의 한계 및 트러블슈팅

- pip 로그에 설치된 95개 항목을 비교하였다. A1만 google-auth 2.63.1, 나머지 5회는 2.63.2였다. 다른 94개 항목은 동일하였다. 2차는 전체 Python 설치 목록 동일.
- A1 vmstat은 lab 계정의 /srv 쓰기 권한 문제로 로그가 누락되었다. B1/C1은 수동 모니터링으로 유휴 구간이 포함됐을 수 있다. A2/B2/C2는 하나의 스크립트로 시작/종료를 자동화하였다.
- 베이스 이미지 다운로드는 측정에서 제외했지만 APT/PyPI/PyTorch 다운로드 시간, APT 버전, OS 페이지 캐시, 실험 순서, 기타 서버 부하는 완전히 통제하지 않았다. 2회 반복만으로 통계적 유의성이나 인과를 확정하지 않는다.
- 외부 네트워크가 허용된 실습 환경이었다. 완전 폐쇄망 재현에는 베이스 이미지, 패키지 저장소 및 wheel 반입이 필요하다.
- Rootless Buildah라도 외부 Podman Agent가 privileged이므로 호스트 보안이 자동 보장되지 않는다. Enforcing SELinux, 별도 호스트 및 다른 커널 환경은 재검증한다.
- Warm Build, --layers 단독 효과, 전체 CI 성능, 신규 Agent의 Zot Push 및 Kubernetes 배포는 미검증이다.

## 9. 다음 작업 및 롤백

현재 체크포인트: `BENCHMARK_VALIDATED_NATIVE_BIND_SELECTED`.

- [x] 3가지 저장 방식 총 6회 Serving 빌드 및 I/O 분석
- [x] 패키지 설치 로그 비교 및 제한사항 기록
- [ ] 실제 Agent Containerfile 검토 및 최소 변경
- [ ] 별도 Native Agent 생성, 전용 GraphRoot 및 권한 검증
- [ ] Jenkins Executor/Job 정의 및 Jenkinsfile revision 확인
- [ ] 기존 Agent와 동시에 빌드하지 않도록 제어하고 전체 Pipeline 45분 이내 검증
- [ ] Zot 5개 이미지 Push 및 Digest 확인, Pull/실행은 별도 검증
- [ ] 팀원용 구축 명령, 한글 주석 확정 및 개인 작업 브랜치 반영

기존 성공 Agent와 캐시를 보존한다. 신규 Agent가 실패하면 기존 FUSE Agent로 복귀한다. 운영용 GraphRoot는 기존 FUSE 및 테스트 저장소와 분리한다. 팀 main은 변경하지 않는다.

## 10. 참고 자료

- [Podman Troubleshooting — 중첩 Podman I/O 집약 빌드](https://github.com/podman-container-tools/podman/blob/main/troubleshooting.md#42-podman-in-podman-builds-that-are-file-io-intensive-are-very-slow) (문서에서 `podman-in-podman builds that are file I/O intensive` 검색). Podman 사례를 Buildah 환경에서 독립적으로 검증하였다.
- [containers/storage 설정 문서](https://github.com/podman-container-tools/container-libs/blob/main/storage/docs/containers-storage.conf.5.md) (mount_program, graphroot, runroot).
- [Linux OverlayFS](https://docs.kernel.org/filesystems/overlayfs.html)
- [실습 관련 기술 가이드](jenkins-buildah-technical-guide.md)

공개용 문서로 개인 접속 주소, 인증정보, 팀 소스 원문과 원본 실습 보드 캡처를 제외하였다. 기술 그림은 실험 내용을 토대로 재구성하였다.
