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

## 참고 문서

- [Tekton Workspaces](https://tekton.dev/docs/pipelines/workspaces/)
- [Kubernetes Ephemeral Volumes](https://kubernetes.io/docs/concepts/storage/ephemeral-volumes/)
