# Jenkins Native Overlay Agent 적용 및 Pipeline 검증

> 실습 기록: 2026-12-02~03 / STEP 58~66. CI 기능 검증 완료이며 운영 전환 및 최종 성능 개선율은 확정하지 않았다.

## 1. 배경 및 목표

기존 [스토리지 벤치마크](jenkins-buildah-storage-benchmark.md)에서 FUSE Overlay, Bind Mount, Native Overlay의 조합을 비교했다. 동일 Python 패키지 조건의 A2→C2 시간 단축은 28.18%, 두 회차 평균 A→C 시간 단축은 33.53%였다. 두 수치는 개별 Serving 빌드 실험에 한정되며, 전체 Pipeline 성능 개선율이 아니다. Native Overlay와 Bind Mount의 결합 효과를 각각의 독립 효과로 해석하지 않는다.

이번 단계에서는 기존 Jenkins Agent와 팀 소스 구조를 유지하면서 별도 Native Agent를 구성하고 실제 5종 OCI 이미지 빌드·전송 가능성을 검증한다.

## 2. 환경 및 구성

| 항목 | 구성 |
| --- | --- |
| 호스트 | EL9, KVM VM, 2 vCPU, RAM 3.8 GiB, swap 없음 |
| 저장 장치 | 40 GiB 가상 디스크 1개, EXT4, OS와 빌드 저장소 공유 |
| Podman / Buildah | 5.8.5 / 1.39.3 (Agent 내부) |
| Agent 이미지 | 동일한 로컬 Agent 이미지 v0.2.1 |
| 기존 Agent | `buildah-agent-02`, FUSE Overlay, 기존 구성 유지 |
| 신규 Agent | `buildah-agent-native`, label `buildah-native`, executor 1 |
| Native GraphRoot | `/srv/buildah-storage-jenkins-native` → Agent 내부 `/home/jenkins/.local/share/containers/storage` |
| Native 설정 | `[storage]`, `driver="overlay"`, `mount_program` 미지정 |
| 실행 조건 | 컨테이너 privileged, 내부 사용자 jenkins (UID/GID 1000), rootless Buildah |
| Jenkins 연결 | WebSocket inbound, 별도 secret 사용 |

```mermaid
flowchart LR
    G[Git source] --> J[Jenkins Controller]
    J --> F[기존 FUSE Agent]
    J --> N[Native 검증 Agent]
    F --> FS[기존 GraphRoot]
    N --> NS[별도 Bind Mount GraphRoot]
    F --> Z[Zot Registry]
    N --> Z
```

rootless Buildah라는 사실이 privileged 컨테이너의 보안 위험을 제거하지는 않는다. 개인 실습 환경에서 동작을 검증했으며, 운영에서는 권한 최소화와 격리 정책을 재설계해야 한다. SELinux는 기존 Permissive 상태를 변경하지 않았다.

## 3. 단계별 검증

| 단계 | 검증 내용 | 결과 |
| --- | --- | --- |
| 58~60 | OS, 여유 공간, UID 매핑 확인 및 별도 GraphRoot/config 준비 | PASS |
| 61~62 | 격리된 precheck Agent로 Native Overlay 확인 | PASS |
| 63 | Scratch 기반 OCI smoke build (`--pull=never`) | PASS |
| 64 | 전용 Jenkins Agent 연결, 기존 Agent 보존 | PASS |
| 65 | 독립 Pipeline 준비, 기존 Registry 접근 확인, 이전 실험 저장소 선별 정리 | PASS |
| 66 | 실제 5종 이미지 빌드 | PASS |
| 66 | Native #2 Registry 전송 | PARTIAL (2/5) |
| 66-5S | Serving 단독 Build 및 Push | PASS |
| 66-5T | Native #3 전체 Build 및 Push | PASS (5/5) |

Native 판정 근거: `buildah info`에서 rootless=true, graphDriverName=overlay, GraphOptions=null, Native Overlay Diff=true; 별도 `buildah unshare` mount 결과 FSTYPE=overlay 및 파일 읽기 확인. 기존 FUSE Agent에서는 `overlay.mount_program=/usr/bin/fuse-overlayfs`, Native Overlay Diff=false 확인. 단순히 드라이버명이 overlay라는 사실만으로 Native 여부를 판단하지 않는다.

### 핵심 설정 예시

```toml
[storage]
driver = "overlay"
```

실습에서는 별도 호스트 디렉터리와 설정 파일을 준비해 Agent에 각각 쓰기 가능/읽기 전용 Bind Mount로 연결했다. 기존 Agent를 덮어쓰거나 다른 Agent와 GraphRoot를 공유하지 않았다. precheck와 실제 Agent도 동시에 동일 저장소를 사용하지 않도록 했다.

## 4. 실제 CI 검증

기존 Job은 `ZeroDefect`, Native 검증 Job은 `ZeroDefect-Native`로 분리했다. Native Job에는 label을 `buildah-native`로 고정한 별도 Pipeline script를 사용했다. 기존 Jenkinsfile과 팀 main을 변경하지 않았다. Pipeline 제한 시간 45분, 5종 이미지를 순차 빌드, `--format oci --layers` 사용. 배포는 모두 OFF.

| Job | Push | 캐시 상태 | 전체 소요 | 이미지 빌드 | Push | 결과 |
| --- | --- | --- | ---: | --- | --- | --- |
| 기존 FUSE #7 | ON | 기존 캐시 | 18m 22.351s | 5/5 | 5/5 | SUCCESS |
| Native #1 | OFF | 프로젝트/베이스 최초 빌드 | 26m 14.614s | 5/5 | 미실행 | SUCCESS |
| Native #2 | ON | 베이스 캐시 일부 활용 | 33m 23.102s | 5/5 | 2/5 | FAILURE |
| Native #3 | ON | 캐시 재사용률 미확정 | 미기록 | 5/5 | 5/5 | SUCCESS |

5종: database, mlflow, serve, app, frontend. 모든 실행의 애플리케이션 소스 커밋은 동일한 것으로 확인했다(내부 소스 식별값은 공개 문서에서 제외). 다만 FUSE와 Native의 MySQL 베이스 이미지 ID가 달랐고, 캐시 및 Push 조건도 달랐다. 따라서 위 전체 시간으로 FUSE/Native 개선율을 계산하지 않는다. Native #2의 frontend는 5개 캐시 적중, serve/app의 pip 설치는 다시 실행됐다. 최종 태그 이미지 정리 과정에서 일부 중간 캐시도 제거되는 것을 확인했다.

Native #2의 이미지 빌드 구간은 로그상 19m 37s (12:55:32~13:15:09 KST), Push 구간은 약 12m 45s (13:15:18~13:28:03), 이후 정리 단계가 실행됐다. 전체 Job 시간과 개별 구간은 별개로 기록한다.

## 5. 장애 분리 및 남은 검증

- Buildah 빌드 기능: 5/5 성공. Kubernetes 배포 미검증.
- Registry Push: Native #2에서 2/5 성공 후 실패했으나 Timeout 변경 이후 Native #3에서 5/5 성공. 상세 [Zot 장애 분석](../zot/zot-blob-upload-timeout.md).
- [스토리지 I/O 분석](jenkins-storage-io-analysis.md): Native #2 평균 wa 40.30%, 추가 측정 필요.
- [측정 데이터](pipeline-validation-results.csv): 기존 벤치마크 CSV와 분리 보관.
- 최종 성능 비교: 동일 소스, 베이스 digest, 의존성 버전, 캐시 정책, 정리 정책, Push/Deploy OFF 조건으로 FUSE/Native를 순차 반복 측정할 예정.

### 최종 기능 검증 결과

| 항목 | 결과 |
| --- | --- |
| Serving 단독 Build | 12m 57.396s |
| Serving 단독 Push | 5m 29.936s |
| Native #3 Pipeline | SUCCESS |
| OCI Manifest 검증 | 5/5 PASS |
| Config 및 Layer Blob 존재 확인 | 46/46 PASS |
| 기존 database/mlflow Digest | 변경 없음 |
| Jenkins 디스크 | 사용률 45%, 여유 21 GiB |

기존 도메인으로 전체 Pipeline 재검증에 성공했다.
Serving 단독 검증 이미지와 Native #3 Serving Manifest Digest도 일치했다.

다음 단계는 Native #3 이미지 기반 Podman Pod 구성,
Kubernetes YAML 생성 및 Git 기반 자동 배포이다.

캐시 최적화, FUSE/Native 최종 선정 및 추가 50 GiB
디스크 연결은 배포 흐름 완성 이후 진행한다.
기존 FUSE Agent와 저장소는 보존한다.

현재 체크포인트: `NATIVE_FULL_PIPELINE_RETEST_PASS`,
`ZOT_NATIVE_BUILD_3_IMAGE_SET_PASS`,
`PODMAN_POD_CONFIGURATION_PENDING`.
