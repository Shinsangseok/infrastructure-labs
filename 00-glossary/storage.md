# 스토리지 기술 용어

## DAS (Direct Attached Storage)

서버에 직접 연결하여 사용하는 저장장치이다.
대표적으로 서버 내부의 HDD, SSD 등이 있으며,
별도의 스토리지 네트워크 없이 사용할 수 있다.

## NAS (Network Attached Storage)

네트워크를 통해 여러 사용자나 서버가 파일을
공유하고 저장할 수 있는 저장장치이다.
주로 파일 단위로 데이터를 관리한다.

## SAN (Storage Area Network)

서버와 저장장치를 연결하기 위한 전용 네트워크이다.
블록 단위로 데이터를 제공하며, 주로 기업의
데이터센터에서 사용한다.

## NFS (Network File System)

네트워크를 통해 다른 서버의 파일이나 디렉터리를
자신의 로컬 디렉터리처럼 사용할 수 있는 프로토콜이다.
Linux 서버 간 파일 공유에 많이 사용된다.

## Object Storage (오브젝트 스토리지)

데이터를 객체(Object) 단위로 저장하고 관리하는 방식이다.
이미지, 동영상, 백업 파일 등 대용량 데이터 저장에 적합하다.
대표적으로 Amazon S3와 MinIO가 있다.

## Block Storage (블록 스토리지)

데이터를 일정한 크기의 블록 단위로 나누어 저장하는 방식이다.
빠른 읽기와 쓰기가 필요한 데이터베이스나 가상머신의 디스크에 주로 사용한다.

## Cold Storage (콜드 스토리지)

자주 사용하지 않는 데이터를 장기간 보관하기 위한 저장 방식이다.
저장 비용은 상대적으로 저렴하지만 데이터 조회 및 복구에 시간이 걸릴 수 있다.

## Volume (볼륨)

데이터를 저장하기 위해 할당된 논리적인 저장 공간이다.
컨테이너에서는 컨테이너가 삭제되거나 재생성되더라도 데이터를 유지하기 위해 사용한다.

## PV (PersistentVolume)

Kubernetes에서 제공되는 영구 저장 볼륨을 나타내는 리소스이다.

## PVC (PersistentVolumeClaim)

사용할 저장 공간과 접근 조건 등을 요청하는 Kubernetes 리소스이다.
PVC와 연결된 저장소가 유지되는 동안 Pod 재생성 이후에도 데이터를 사용할 수 있다.

## emptyDir

동일 Pod 내부의 컨테이너들이 공유할 수 있는 임시 볼륨이다.
Pod가 노드에서 제거되면 저장된 데이터도 삭제된다.

## Shared Workspace (공유 작업 공간)

CI 작업 사이에서 소스코드 또는 빌드 결과물을 전달하는 공간이다.
동일 Task Pod 내에서는 emptyDir를, 서로 다른 Task Pod 사이에서는 PVC 등의 공유 수단을 검토할 수 있다.
PVC가 필수인 것은 아니며 이미지 아카이브 저장, 재사용 및 삭제 정책을 별도로 구현해야 한다.

## OverlayFS

여러 파일시스템 디렉터리를 하나의 통합된 파일시스템처럼
사용할 수 있도록 하는 Linux 파일시스템 기술이다.

- LowerDir: 기존 읽기 전용 데이터 계층
- UpperDir: 신규 파일 및 변경 사항을 저장하는 쓰기 계층
- MergedDir: 사용자에게 표시되는 통합 파일시스템
- WorkDir: OverlayFS의 내부 작업 공간

컨테이너 이미지의 계층 구조와 저장 공간 효율화에 활용된다.

## CoW (Copy-on-Write)

기존 데이터를 공유하다가 변경이 필요한 시점에
별도의 쓰기 영역에 데이터를 복사하고 수정하는 방식이다.

원본 데이터의 중복 저장을 줄일 수 있다.
OverlayFS의 파일 복사 및 변경 처리에 활용된다.

## FUSE (Filesystem in Userspace)

사용자 공간에서 파일시스템 기능을 구현할 수 있도록
지원하는 Linux 기술이다.

커널과 사용자 공간 사이에서 파일시스템 요청을 전달한다.

## fuse-overlayfs

FUSE를 기반으로 Overlay 파일시스템을 구현하는 도구이다.

Rootless 컨테이너 환경이나 Native OverlayFS 사용에
제약이 있는 환경에서 활용할 수 있다.

## Native Overlay

Linux 커널이 제공하는 OverlayFS를 직접 사용하는 방식이다.

fuse-overlayfs와 달리 사용자 공간의 FUSE 구현을 거치지 않는다.
사용 가능 여부는 커널, 권한 및 기반 파일시스템에 따라 달라진다.

## VFS Driver (컨테이너 스토리지 드라이버)

이미지 계층을 관리할 때 파일 및 디렉터리를 복사하는 방식의
컨테이너 스토리지 드라이버이다.

호환성이 높지만 계층별 복사로 인해 디스크 사용량과
I/O 부하가 증가할 수 있다.

Linux 커널의 Virtual File System과는 구분한다.

## Bind Mount (바인드 마운트)

호스트의 특정 파일 또는 디렉터리를 컨테이너 내부의
지정된 경로에 연결하는 방식이다.

호스트의 기존 저장 공간을 직접 활용할 수 있지만
파일 권한, 보안 정책 및 호스트 경로 의존성을 고려해야 한다.

## GraphRoot

Podman, Buildah 등에서 컨테이너 이미지 계층과
컨테이너 관련 영구 저장 데이터를 관리하는 경로이다.

Rootful 및 Rootless 환경에 따라 기본 경로가 달라질 수 있다.

## RunRoot

컨테이너 스토리지의 실행 중 상태와 임시 데이터를
관리하기 위한 경로이다.

영구 데이터 저장을 위한 GraphRoot와 구분된다.

## Writable Layer (쓰기 계층)

컨테이너 이미지의 읽기 전용 계층 위에서
컨테이너 실행 중 발생하는 변경 사항을 저장하는 계층이다.

별도의 영구 저장소를 연결하지 않은 경우
컨테이너 삭제 시 해당 변경 사항도 제거될 수 있다.

## Nested OverlayFS (중첩 OverlayFS)

OverlayFS로 구성된 파일시스템 위에서 다시
OverlayFS 기반 저장소를 구성하는 형태이다.

커널 및 스토리지 드라이버의 제약에 따라
직접적인 중첩 구성이 지원되지 않을 수 있다.

## Content-Addressable Storage (콘텐츠 주소 기반 저장)

데이터의 이름이 아닌 콘텐츠의 해시값을 기준으로
데이터를 식별하고 접근하는 저장 방식이다.
OCI Registry의 Blob 식별 및 무결성 검증에 활용된다.

## Deduplication (중복 제거)

동일한 데이터를 여러 번 저장하지 않고 재사용하는 기술이다.
Registry에서는 동일한 Blob을 재사용하여
저장 공간과 데이터 전송량을 줄일 수 있다.

## Garbage Collection (GC)

더 이상 참조되지 않는 데이터를 찾아 정리하는 작업이다.
Registry에서는 사용되지 않는 Blob 등을 정리하는 데 활용한다.
이미지 태그 삭제와 실제 저장 공간 반환은 별개의 과정이다.

## 참고 문서

- [Tekton Workspaces](https://tekton.dev/docs/pipelines/workspaces/)
- [Kubernetes Ephemeral Volumes](https://kubernetes.io/docs/concepts/storage/ephemeral-volumes/)
