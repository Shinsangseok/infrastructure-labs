# 컨테이너 표준 및 인터페이스

## OCI (Open Container Initiative)

컨테이너 이미지와 실행 방식 등에 대한 공통 표준을 정의하는 단체이다.
서로 다른 컨테이너 도구에서도 표준을 따르는 이미지를 사용할 수 있도록 한다.

## CRI (Container Runtime Interface)

Kubernetes가 컨테이너 실행 도구와 통신하기 위한 표준 인터페이스이다.
대표적으로 containerd와 CRI-O가 있다.

## CNI (Container Network Interface)

컨테이너의 네트워크 연결을 구성하기 위한 표준 인터페이스이다.
컨테이너에 IP를 할당하고 네트워크 통신 환경을 구성하는 데 사용한다.

## CSI (Container Storage Interface)

Kubernetes와 같은 컨테이너 관리 시스템에서 외부 저장소를 연결하기 위한 표준 인터페이스이다.
컨테이너가 삭제되거나 재생성되어도 데이터를 유지할 수 있는 저장소를 연결하는 데 사용한다.

## CNCF (Cloud Native Computing Foundation)

클라우드 네이티브 기술과 오픈소스 프로젝트의 발전을 지원하는 재단이다.
Kubernetes, Prometheus, Harbor 등이 대표적인 프로젝트이다.