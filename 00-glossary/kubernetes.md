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

## Namespace (네임스페이스)

하나의 Kubernetes 클러스터 내부에서 리소스를 논리적으로 구분하는 공간이다.
예를 들어 ci, dev, staging 등의 환경을 분리할 수 있다.
Namespace만으로 네트워크 격리나 자원 경합 방지가 보장되지는 않는다.

## Manifest (매니페스트)

Kubernetes 리소스의 목표 설정을 정의한 문서이다.
일반적으로 YAML 형식으로 작성하며 Deployment, Service 등을 정의한다.

## Desired State (목표 상태)

실행되어야 할 Pod 수, 이미지 버전 등 관리자가 원하는 리소스 상태이다.
Kubernetes와 Argo CD는 각자의 역할에 따라 실제 상태와 목표 상태를 조정한다.

## CRD (Custom Resource Definition)

Kubernetes API에 새로운 리소스 종류를 추가하기 위한 정의이다.
Tekton의 Task와 Pipeline 등은 사용자 정의 리소스로 관리할 수 있다.
