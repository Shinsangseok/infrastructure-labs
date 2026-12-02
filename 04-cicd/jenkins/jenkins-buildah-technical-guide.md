# Jenkins · Buildah 스토리지 기술 가이드

기존 container.md, storage.md, cicd.md, linux.md의 보충 자료이다. 기존 용어집은 변경하지 않는다. [성능 리포트](jenkins-buildah-storage-benchmark.md)와 함께 읽는다.

## 1. 사용 도구 및 설치 목적

| 도구 | 의미와 사용 이유 | 실습 상태 |
|---|---|---|
| Jenkins | CI Pipeline 관리 및 자동화 | 기존 Controller 유지 |
| Jenkins inbound-agent | Controller에 연결하는 Java 기반 실행 Agent 이미지 | jdk21 기반 사용 |
| Podman | 외부 Agent 컨테이너 실행·관리 | rootful, privileged 실행 |
| Buildah | OCI 등 컨테이너 이미지 생성·관리 | 내부 jenkins 사용자로 빌드 |
| crun | OCI 저수준 런타임. 빌드 중 RUN 컨테이너 실행에 사용되는 런타임 설정 | BUILDAH_RUNTIME=/usr/bin/crun |
| netavark | 컨테이너 네트워크 구성 도구 | 기존 패키지 유지, 실제 필수 여부 미검증 |
| aardvark-dns | Netavark 네트워크의 컨테이너 DNS 기능 | 기존 패키지 유지, 실제 필수 여부 미검증 |
| fuse-overlayfs | 사용자 공간 Overlay 구현, 중첩 Overlay 제약 우회 | 기존 FUSE Agent에서 사용; Native 실험에서 차단 |
| Git | 소스 버전 관리, 체크아웃 | Agent 이미지에 명시 설치 |
| Gitea | 자체 Git 서버 | 기존 소스 저장소 유지 |
| Zot | OCI Registry | 기존 이미지 등록 대상 유지 |
| APT / pip | Debian계 패키지 및 Python 패키지 설치 도구 | Serving 빌드에서 외부 의존성 설치 |
| vmstat | Linux 메모리·CPU·I/O 통계 확인 | 2초 간격 성능 관측 |
| findmnt | 경로에 적용된 마운트 및 파일시스템 조회 | 실제 Native Overlay 확인 |

## 2. 스토리지와 파일시스템

| 용어 | 의미 | 이번 실습에서의 의미 |
|---|---|---|
| ext4 (Fourth Extended Filesystem) | Linux에서 널리 쓰이는 디스크 파일시스템 | 호스트의 실제 기반 파일시스템 |
| extfs | containers/storage에서 ext 계열 기반 파일시스템을 표시하는 이름 | Bind Mount 후 extfs 출력; df -T로 ext4 확인 |
| Storage Driver | 이미지 레이어 및 컨테이너 쓰기 계층을 관리하는 방식 | VFS에서 Overlay 계열로 변경 |
| VFS (Virtual File System) | 일반적으로 Linux 파일시스템 추상화 명칭이며, containers/storage의 vfs 드라이버는 레이어를 복사하는 저장 구현 | 대용량 빌드에서 Timeout 관측 |
| OverlayFS | 여러 디렉터리 계층을 통합하는 Linux 커널 파일시스템 | 공유 이미지 레이어와 쓰기 계층 관리 |
| Native Overlay | 커널 OverlayFS를 직접 이용하는 방식 | GraphRoot를 ext4로 연결해 검증 성공 |
| FUSE (Filesystem in Userspace) | 사용자 공간 파일시스템 구현을 위한 인터페이스 | fuse-overlayfs가 활용 |
| fuse-overlayfs | FUSE 기반 Overlay 파일시스템 구현체 | 중첩 저장소에서 정상 빌드 가능 |
| Nested Overlay | Overlay 기반 경로 위에서 또 다른 Overlay를 사용하는 구성 | 기존 Agent 내부 GraphRoot가 overlayfs였음 |
| Copy-on-Write (CoW) | 원본을 공유하다가 변경 시 별도 복사하여 변경을 기록 | 변경 파일 중심의 레이어 관리; 최초 수정 시 copy-up 발생 가능 |
| LowerDir | Overlay의 읽기 전용 하위 계층 | 베이스 이미지 및 기존 레이어 |
| UpperDir | 변경 사항을 저장하는 쓰기 가능 상위 계층 | 기존 Podman Agent의 실제 빌드 데이터 위치 |
| WorkDir | 커널 OverlayFS 내부 작업용 디렉터리 | Overlay 마운트 구성 요소 |
| Merged View | LowerDir와 UpperDir를 합쳐 보여 주는 통합 뷰 | 컨테이너가 보는 파일시스템 |
| Writable Layer | 컨테이너의 변경 데이터를 보관하는 쓰기 계층 | 기존 Buildah GraphRoot가 이 안에 존재 |
| Backing Filesystem | 스토리지 데이터 디렉터리가 실제로 놓인 기반 파일시스템 | overlayfs → ext4로 변경 |
| Mount Program | 저장 드라이버가 Overlay 마운트에 사용하는 외부 프로그램 | fuse-overlayfs 경로 지정 |
| GraphRoot | 이미지 레이어, 빌드 컨테이너 및 관련 메타데이터의 영구 저장 경로 | /home/jenkins/.local/share/containers/storage |
| RunRoot | 런타임 상태 등 임시 스토리지 데이터 경로 | /var/tmp/storage-run-1000/containers 관측 |
| Bind Mount | 특정 호스트 경로를 컨테이너 경로에 연결하는 방식 | GraphRoot에 한정해 외부 Overlay 우회 |
| Named/Anonymous Volume | 컨테이너 도구가 관리하는 저장 볼륨 | 기존 Agent 작업 경로의 볼륨과 GraphRoot Bind Mount는 별개 |
| Native Overlay Diff | 레이어 차이 계산 관련 기능 상태 | true만으로 실제 마운트 종류를 판정하지 않음 |
| Layer Cache | 이전 빌드의 재사용 가능한 레이어 | --layers로 활용, 단독 효과 미측정 |
| Cold Build | 본 실험에서는 베이스 이미지만 준비하고 Serving 레이어 캐시 없이 빌드 | A/B/C 각 2회 |
| Warm Build | 기존 빌드 캐시를 활용할 수 있는 후속 빌드 | 미측정 |

![OverlayFS 원리](images/overlay-copy-on-write.png)

![Native와 FUSE](images/native-vs-fuse.png)

## 3. Linux 권한과 실행 구조

| 용어 | 의미 |
|---|---|
| UID / GID | 사용자 및 그룹의 숫자 식별자. 호스트 rocky와 컨테이너 jenkins가 같은 1000으로 표시될 수 있다. |
| Rootless | 일반 사용자 및 사용자 네임스페이스를 이용한 실행 방식. 내부 Buildah의 사용자 권한을 의미한다. |
| Rootful | root로 실행하는 외부 Podman 환경. Rootless 저장소와 구분된다. |
| Privileged | 컨테이너의 격리 제한을 크게 완화하는 옵션. 내부 rootless만으로 호스트 보안이 보장되지는 않는다. |
| User Namespace | 컨테이너 내부와 외부 UID/GID 매핑을 분리하는 커널 기능. |
| chown | 파일/디렉터리 소유자 및 그룹 변경. 실험용 빈 GraphRoot를 1000:1000으로 설정하였다. |
| chmod 700 | 소유자에게만 읽기·쓰기·실행 권한 부여. 기존 이미지 레이어에 재귀 적용하지 않는다. |
| SELinux | Linux 강제 접근 제어. 실험 서버는 Permissive이며 Enforcing은 별도 검증한다. |
| :z / :Z | Podman 볼륨의 SELinux 공유 / 전용 레이블 지정 옵션. |
| Bridge Network | 컨테이너 네트워크를 가상 브리지로 연결하는 방식. |
| host.containers.internal | 컨테이너에서 호스트에 접근하기 위해 사용하는 이름. 호스트/포트 접근 가능 여부는 환경에 따라 확인한다. |
| Restart Policy | 컨테이너 종료 또는 서비스/호스트 재시작 상황의 재시작 정책. 기존 Agent는 no, 강사 예시는 unless-stopped였다. |

## 4. Jenkins 및 CI/CD

| 용어 | 의미 |
|---|---|
| Controller | Jenkins Job, 스케줄링, 설정, 실행 조정 관리 주체 |
| Agent | Controller에 연결되어 실제 빌드 등을 수행하는 실행 환경 |
| Executor | Jenkins에서 작업을 실행할 수 있는 슬롯. 실제 설정 및 동시 실행 수는 확인이 필요하다. |
| Label | 작업을 특정 유형의 노드에 배정하기 위한 이름 |
| WebSocket | Controller와 Agent 사이의 양방향 연결 방식. 본 Agent는 WebSocket 연결을 사용한다. |
| Jenkinsfile | Pipeline의 단계와 조건을 코드로 정의하는 파일 |
| Workspace | 체크아웃된 소스 및 작업 결과를 담는 공간. Buildah GraphRoot와 목적이 다르다. |
| Podman Secret | 민감한 값을 컨테이너에 제공하는 기능. 기존 실제 Agent에서 사용 방식은 추가 확인이 필요하다. |
| disableConcurrentBuilds() | 동일 Jenkins Job의 동시 빌드 제한. 서로 다른 Job 전체의 동시 실행 제한과는 다르다. |
| timestamps() | Pipeline 로그에 시간 정보를 기록하는 기능 |
| timeout | 일정 시간 내 작업이 끝나지 않을 때 중단하는 제한. 기존 45분 유지. |
| OCI (Open Container Initiative) | 컨테이너 이미지, 런타임 및 배포 관련 표준. 저장 드라이버 변경과 이미지 형식은 별개이다. |
| Image ID / Digest / Tag | 로컬 이미지 ID, 콘텐츠 참조 해시, 변경 가능한 버전 이름. 동일 베이스 검증에 Digest와 ID를 사용했다. |
| Rollback | 검증 실패 시 기존 정상 구성으로 복귀하는 절차 |

## 5. 성능 분석과 Shell 명령

| 용어/명령 | 의미 |
|---|---|
| I/O (Input/Output) | 저장소 등에 대한 데이터 읽기 및 쓰기 작업 |
| I/O Wait (wa) | CPU가 유휴 상태에서 I/O 완료를 기다린 시간의 비율. 디스크 이용률이나 처리량과 동일하지 않다. |
| Resource Contention | 여러 작업이 CPU, 메모리, 디스크 등을 동시에 사용하면서 발생하는 경합 |
| vmstat r / b | 실행 가능 프로세스 / I/O 등으로 블록된 프로세스 수 |
| vmstat us / sy / id / wa / st | 사용자 CPU / 커널 CPU / 유휴 / I/O 대기 / 가상화 CPU steal 비율 |
| vmstat bi / bo | 블록 장치에서 읽거나 쓰는 데이터량(단위는 도구 설정 확인) |
| vmstat si / so | Swap 입력 및 출력량 |
| df -hT / du -sh | 파일시스템 용량·유형 조회 / 디렉터리 사용량 추정. du는 권한 제한 및 공유 레이어 영향에 유의한다. |
| real / user / sys | 경과 시간 / 사용자 CPU 시간 / 커널 CPU 시간. podman exec를 감싼 time은 내부 전체 CPU 시간을 의미하지 않는다. |
| tee | 화면과 파일에 출력을 동시에 기록 |
| & / $! | 백그라운드 실행 / 마지막 백그라운드 프로세스 PID |
| trap / kill / wait | 종료 시 정리 동작 등록 / 지정 PID에 시그널 전송 / 해당 프로세스 종료 대기 |
| set -o pipefail | 파이프라인 중 실패한 명령이 있을 때 실패 상태를 반환하도록 설정 |
| awk | 열 기반 텍스트 통계 처리; 본 실험에서 wa 평균·최대·50% 이상 비율 산출 |
| git archive | 특정 커밋 파일을 현재 체크아웃 변경 없이 아카이브로 추출 |
| --pull=never | 빌드 시 새 베이스 이미지를 Pull하지 않도록 제한 |
| --format oci | 빌드 결과 이미지 형식을 OCI로 지정 |
| --layers | Buildah 빌드 중간 레이어 캐시 활용 |
| % vs %p | 상대적인 변화율과 퍼센트포인트의 차이. 11.75%→3.10%는 8.65%p 또는 약 73.62% 상대 감소. |

## 6. 참고 자료

- [Podman Troubleshooting](https://github.com/podman-container-tools/podman/blob/main/troubleshooting.md)
- [Linux OverlayFS](https://docs.kernel.org/filesystems/overlayfs.html)
- [containers/storage 설정](https://github.com/podman-container-tools/container-libs/blob/main/storage/docs/containers-storage.conf.5.md)
- [Buildah](https://github.com/containers/buildah)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
