# Kubernetes 기술 용어

## Kubernetes (K8s)

여러 서버에서 컨테이너의 배포, 실행, 확장 및 복구를
자동으로 관리하는 오픈소스 플랫폼이다.

## kind (Kubernetes in Docker)

컨테이너를 Kubernetes 노드로 사용하여
테스트 및 개발용 클러스터를 구축하는 도구이다.
Docker뿐만 아니라 Podman도 사용할 수 있다.

## kubeadm

Kubernetes 클러스터를 초기화하고
새로운 노드를 클러스터에 추가하는 구축 도구이다.

## kubectl

Kubernetes 클러스터를 관리하기 위한 명령줄 도구이다.
애플리케이션 배포, 상태 확인, 로그 조회 등에 사용한다.

## CAPI (Cluster API)

Kubernetes 클러스터의 생성, 확장, 업그레이드 및
삭제를 선언적인 방식으로 관리하는 프로젝트이다.

## Control Plane (컨트롤 플레인)

Kubernetes 클러스터 전체를 제어하는 구성 요소이다.
컨테이너 배치, 노드 상태 및 클러스터 상태를 관리한다.

## Worker Node (워커 노드)

Kubernetes에서 실제 애플리케이션이 실행되는 노드이다.
Control Plane의 관리에 따라 Pod를 실행한다.

## Compute Node (컴퓨트 노드)

CPU, 메모리 등의 컴퓨팅 자원을 제공하고
가상머신이나 애플리케이션을 실행하는 서버이다.