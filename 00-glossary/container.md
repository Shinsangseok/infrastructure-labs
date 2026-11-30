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