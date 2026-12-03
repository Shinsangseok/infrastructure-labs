# 컨테이너 기술 용어

## Podman

컨테이너 이미지를 생성하고 컨테이너를 실행 및 관리하는 오픈소스 도구이다. Docker와 유사한 명령어를 사용하며, 중앙 관리 데몬 없이 동작할 수 있다.

## Docker

애플리케이션을 컨테이너 단위로 패키징하고 실행하는 도구이다. 개발 환경과 운영 환경의 차이를 줄이고 배포를 쉽게 할 수 있다.

## Pod

하나 이상의 컨테이너를 하나의 그룹으로 묶어 관리하는 단위이다.
같은 Pod에 속한 컨테이너는 네트워크를 공유할 수 있다.

## Docker Compose

여러 컨테이너의 실행 설정을 YAML 파일에 작성하고
한 번에 실행하거나 관리할 수 있도록 하는 도구이다.

## Container (컨테이너)

애플리케이션과 실행에 필요한 환경을 묶어 독립적으로 실행하는 단위이다.
가상머신과 달리 호스트 운영체제의 커널을 공유한다.

## Runtime (런타임)

프로그램을 실제로 실행할 수 있도록 하는 소프트웨어 또는 실행 환경이다.
컨테이너 런타임의 대표적인 예로 runc와 crun이 있다.

## Rootless

관리자 권한 없이 일반 사용자 계정으로 컨테이너를 실행하고 관리하는 방식이다.

## Rootful

root 관리자 권한으로 컨테이너를 실행하고 관리하는 방식이다.
Rootless 환경과 이미지 및 컨테이너 저장소를 별도로 관리한다.

## Docker와 Podman의 차이점 
Docker는 중앙 관리 Daemon을 사용하지만 Podman은
Daemonless 방식으로 동작한다.

두 도구 모두 Rootless 실행과 OCI 표준 이미지를 지원한다.

Docker는 Compose 파일을 Kubernetes Manifest로 변환하기 위해
Kompose 또는 Compose Bridge를 사용할 수 있다.

Podman은 `podman kube generate`와 `podman kube play`를 통해
Kubernetes YAML 생성 및 실행 기능을 자체적으로 지원한다.

따라서 Podman은 개별 컨테이너 구축 이후 Kubernetes Manifest로
전환하기에 유리하다.
단, 생성된 Manifest는 실제 Kubernetes 환경에 맞게 수정 및 검증해야 한다.

## Buildah

OCI 형식 등의 컨테이너 이미지를 생성하고 관리하는 오픈소스 빌드 도구이다.
Tekton 작업에서 이미지 빌드 도구로 활용할 수 있다.

## Registry (레지스트리)

컨테이너 이미지 등을 저장하고 배포하는 서비스이다.
이미지를 빌드하는 도구와 실행하는 도구 사이에서 결과물을 전달하는 역할을 한다.

## Zot

OCI 표준 이미지 및 아티팩트를 저장하고 배포할 수 있는 오픈소스 레지스트리이다.
제한된 자원의 폐쇄망 초기 구성에서 경량 레지스트리 후보로 선정하였다.
실제 자원 사용량 및 운영 기능은 검증해야 한다.

## Image Push / Image Pull

Image Push는 빌드한 이미지를 레지스트리에 등록하는 작업이다.
Image Pull은 레지스트리에서 실행할 이미지를 가져오는 작업이다.
Kubernetes에서는 노드의 컨테이너 런타임이 필요한 이미지를 확보한다.

## Image Tag / Image Digest

Tag는 `v0.6`처럼 이미지 버전을 구분하기 위한 변경 가능한 이름이다.
Digest는 `sha256:...`처럼 이미지 콘텐츠를 식별하는 해시값이다.
동일한 이미지의 재현 가능한 배포를 위해 Digest를 사용할 수 있다.

## crun

OCI Runtime Specification을 구현하는 컨테이너 런타임이다.

C 언어로 구현되었으며 컨테이너 프로세스 생성,
격리 및 실행을 담당한다.

## Netavark

Podman 등에서 사용하는 컨테이너 네트워크 관리 도구이다.

네트워크 인터페이스, IP 주소, 라우팅,
방화벽 및 NAT 설정 등을 관리한다.

## Aardvark DNS

컨테이너 네트워크 내부에서 DNS 이름 해석을
제공하는 도구이다.

Netavark와 연계하여 컨테이너 이름 기반 통신을 지원한다.

## Nested Container (중첩 컨테이너)

컨테이너 내부에서 다시 컨테이너를 실행하거나
컨테이너 이미지를 빌드하는 구성이다.

CI/CD 빌드 환경 등에 활용할 수 있지만
스토리지, 네트워크 및 권한 설정을 고려해야 한다.

## Privileged Container (특권 컨테이너)

일반적인 컨테이너보다 확대된 권한을 부여받아 실행되는
컨테이너이다.

호스트 장치와 커널 기능에 대한 접근 범위가 확대되므로
보안 격리가 약해질 수 있다.

## Containerfile

컨테이너 이미지의 생성 절차를 정의하는 파일이다.

베이스 이미지, 패키지 설치, 파일 복사,
환경변수 및 실행 명령 등을 선언한다.

Buildah와 Podman 등에서 이미지 빌드에 활용한다.

## Image Layer (이미지 계층)

컨테이너 이미지의 파일시스템 변경 사항을 저장하는 단위이다.

여러 이미지가 동일한 계층을 공유할 수 있으며
빌드 캐시와 저장 공간 효율화에 활용된다.

## OCI Image Manifest

컨테이너 이미지의 구성 정보를 기록하는 JSON 문서이다.
Image Config와 각 Layer의 Digest, 크기 및 형식 정보를 포함한다.
Kubernetes 배포 설정을 의미하는 Manifest와는 구분한다.

## Blob (Binary Large Object)

Registry에서 관리하는 바이너리 데이터 단위이다.
컨테이너 이미지의 Config와 Layer를 Blob 형태로 저장한다.

## Image Config

컨테이너 이미지의 환경변수, 실행 명령, 작업 디렉터리,
운영체제 및 CPU 아키텍처 등의 정보를 기록한 JSON 데이터이다.

## 참고 문서

- [Kubernetes Images](https://kubernetes.io/docs/concepts/containers/images/)
