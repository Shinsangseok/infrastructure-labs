# kind Kubernetes 클러스터 구축 실습

## 1. 실습 목적

- Podman 기반 Kubernetes 클러스터 구축
- Rootful 및 Rootless 실행 환경 이해
- Control Plane 및 Worker Node 구성
- kubectl 기반 Kubernetes 리소스 관리
- 컨테이너 이미지 빌드 및 애플리케이션 배포

## 2. 구축 목표

| 구성 요소 | 수량 |
| --- | --- |
| Control Plane | 1 |
| Worker Node | 2 |
| 전체 Node | 3 |

## 3. 실습 서버 리소스 확인

### 메모리 확인

```bash
free -h
```

| 항목 | 결과 |
| --- | --- |
| 전체 메모리 | 7.8 GiB |
| 사용 중인 메모리 | 467 MiB |
| Free Memory | 7.0 GiB |
| Available Memory | 7.3 GiB |
| Swap | 0 B |

### CPU 확인

```bash
nproc
```

실행 결과:

```text
4
```

### 디스크 확인

```bash
df -h
```

주요 실행 결과:

```text
Filesystem  Size  Used  Avail  Use%  Mounted on
/dev/vda1    19G  1.0G    17G    6%  /
```

## 4. 기존 실습 환경 확인

일반 사용자 계정에서 실행:

```bash
podmanps
```

실행 결과:

```text
-bash: podmanps: command not found
```

원인: 명령어 사이 공백 누락.

올바른 명령어:

```bash
podman ps
```

실행 결과:

- Container Name: nginx-lab
- Status: Up
- Port: 8080 -> 80/tcp

기존 Rootless Nginx 컨테이너가 정상적으로
실행 중임을 확인하였다.

## 5. tmux 작업 공간 전환

```bash
tmux select-pane -t 1
```

tmux 화면을 전환하여 일반 사용자 환경과
root 관리자 환경을 분리하여 사용하였다.

## 6. 구축 준비 상태

| 검증 항목 | 결과 |
| --- | --- |
| CPU 확인 | PASS |
| 메모리 확인 | PASS |
| 디스크 확인 | PASS |
| 기존 Nginx 컨테이너 확인 | PASS |
| root 프롬프트 확인 | PASS |
| CPU 아키텍처 확인 | 대기 |
| kind 설치 | 미진행 |
| kubectl 설치 | 미진행 |
| Kubernetes 클러스터 구축 | 미진행 |

## 7. 관리자 권한 확인

```bash
whoami
```

실행 결과:

```text
root
```

Rootful Podman 환경에서 kind 클러스터를
구축하기 위해 관리자 권한을 확인하였다.

## 8. 현재 작업 디렉터리 확인

```bash
pwd
```

실행 결과:

```text
/root
```

## 9. CPU 아키텍처 확인

```bash
uname -m
```

실행 결과:

```text
x86_64
```

AMD64 기반 kind 바이너리를 사용하기로 결정하였다.

## 10. 설치 전 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 관리자 권한 | PASS |
| 작업 디렉터리 확인 | PASS |
| CPU 아키텍처 확인 | PASS |
| CPU 리소스 확인 | PASS |
| 메모리 리소스 확인 | PASS |
| 디스크 용량 확인 | PASS |
| 기존 Rootless 컨테이너 유지 | PASS |
| kind 설치 | 진행 예정 |

## 11. kind Provider 설정

```bash
export KIND_EXPERIMENTAL_PROVIDER=podman
```

kind 클러스터의 컨테이너 실행 Provider로
Podman을 지정하였다.

## 12. Provider 환경변수 확인

```bash
echo $KIND_EXPERIMENTAL_PROVIDER
```

실행 결과:

```text
podman
```

### 확인 결과

- Podman Provider 환경변수 설정: PASS
- 환경변수 조회: PASS
- 실제 Podman 기반 클러스터 생성: 미진행

export 명령어로 설정한 환경변수는
현재 셸 및 해당 셸의 하위 프로세스에 적용된다.

## 13. kind 설치 버전 확인

```bash
kind version
```

실행 결과:

```text
kind v0.33.0 go1.26.7 linux/amd64
```

kind 바이너리가 정상적으로 설치되었음을 확인하였다.

## 14. kind 설치 경로 확인

```bash
which kind
```

실행 결과:

```text
/usr/local/bin/kind
```

## 15. 기존 Podman 네트워크 조회

```bash
podman network ls
```

실행 결과:

```text
NETWORK ID    NAME        DRIVER
2f259bab93aa  podman      bridge
```

기존 기본 bridge 네트워크를 확인하였다.

## 16. 기존 kind 클러스터 조회

```bash
kind get clusters
```

실행 결과:

```text
using podman due to KIND_EXPERIMENTAL_PROVIDER
enabling experimental podman provider
No kind clusters found.
```

- Podman Provider 적용 확인
- 기존 kind 클러스터 없음
- 기존 클러스터 삭제 불필요

## 17. 호스트 네트워크 라우팅 확인

```bash
ip route
```

### 주요 확인 결과

| 항목 | 결과 |
| --- | --- |
| Host Network | 10.0.0.0/8 |
| Network Interface | ens3 |
| Routing Protocol | DHCP |
| Routing Metric | 100 |

공개 리포지토리이므로 호스트 IP 및
상세 게이트웨이 정보는 기록에서 제외하였다.

## 18. kind 네트워크 설계

| 항목 | 설정 예정값 |
| --- | --- |
| Network Name | kind |
| Network Driver | bridge |
| IPv4 CIDR | 172.30.0.0/16 |
| IPv6 CIDR | fc00:f853:ccd:e793::/64 |
| IPv6 Enabled | true |

기존 네트워크와의 주소 대역 충돌을
확인한 후 네트워크를 생성할 예정이다.

## 19. kind 설치 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| kind 설치 | PASS |
| kind 버전 확인 | PASS |
| 바이너리 경로 확인 | PASS |
| Podman Provider 적용 | PASS |
| 기존 클러스터 조회 | PASS |
| 기존 네트워크 조회 | PASS |
| 호스트 라우팅 조회 | PASS |
| kind 전용 네트워크 생성 | 미진행 |
| kubectl 설치 | 미진행 |
| Kubernetes 클러스터 생성 | 미진행 |

## 20. 네트워크 조회 명령어 입력 오류

```bash
podman network inspect podman ip -6 route
```

실행 결과:

```text
Error: unknown shorthand flag: '6' in -6
See 'podman network inspect --help'
```

### 발생 원인

두 개의 명령어를 하나의 명령어로 입력하였다.
Podman이 -6 옵션을 자체 명령어 옵션으로
인식하여 오류가 발생하였다.

### 올바른 명령어

```bash
podman network inspect podman
ip -6 route
```

각 명령어를 개별적으로 실행해야 한다.
수정된 명령어의 실행 결과는 24번과 25번에서 확인한다.

## 21. kind 전용 네트워크 생성

```bash
podman network create -d bridge --ipv6 \
  --subnet 172.30.0.0/16 \
  --subnet fc00:f853:ccd:e793::/64 \
  kind
```

### 명령어 옵션 설명

| 옵션 | 설명 |
| --- | --- |
| network create | 컨테이너 네트워크 생성 |
| -d bridge | Bridge 네트워크 드라이버 사용 |
| --ipv6 | IPv6 네트워크 활성화 |
| --subnet | 네트워크 주소 대역 지정 |
| kind | 생성할 네트워크 이름 |

### 실행 결과

```text
kind
```

kind 전용 네트워크 생성에 성공하였다.

## 22. kind 네트워크 구성

| 항목 | 설정값 |
| --- | --- |
| Network Name | kind |
| Network Driver | bridge |
| IPv4 CIDR | 172.30.0.0/16 |
| IPv6 CIDR | fc00:f853:ccd:e793::/64 |
| IPv6 Enabled | true |

IPv4와 IPv6를 함께 사용하는 Dual Stack 기반
컨테이너 네트워크를 생성하였다.

해당 네트워크는 kind 노드 컨테이너 간 통신을
목적으로 구성하였다.

Kubernetes 내부 Pod 및 Service 네트워크는
별도로 구성된다.

## 23. 네트워크 생성 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 네트워크 조회 최초 시도 | FAIL |
| 명령어 오류 원인 확인 | PASS |
| kind 네트워크 생성 | PASS |
| IPv4 서브넷 상세 검증 | 미검증 |
| IPv6 서브넷 상세 검증 | 미검증 |
| Gateway 확인 | 미검증 |
| 네트워크 대역 충돌 확인 | 미검증 |
| Kubernetes 클러스터 연결 | 미진행 |

네트워크 생성 직후의 검증 상태이며,
이후 상세 검증 결과는 24~31번 항목에 기록한다.

## 24. Podman 기본 네트워크 상세 조회

```bash
podman network inspect podman
```

### 실행 결과

| 항목 | 결과 |
| --- | --- |
| Network Name | podman |
| Driver | bridge |
| Network Interface | podman0 |
| IPv4 Subnet | 10.88.0.0/16 |
| Gateway | 10.88.0.1 |
| IPv6 Enabled | false |
| DNS Enabled | false |
| Internal | false |
| IPAM Driver | host-local |
| Connected Containers | 0 |

Podman 기본 네트워크의 상세 설정을 확인하였다.
이전 네트워크 조회 명령어 입력 오류를 해결하였다.

## 25. IPv6 라우팅 테이블 확인

```bash
ip -6 route
```

실행 결과:

```text
::1 dev lo proto kernel metric 256 pref medium
fe80::/64 dev ens3 proto kernel metric 256 pref medium
```

IPv6 Loopback 및 Link-local 라우팅 정보를
확인하였다.

## 26. kind Provider 환경변수 재확인

```bash
echo $KIND_EXPERIMENTAL_PROVIDER
```

이번 출력 로그에서는 환경변수 조회 결과가
누락되어 있다.

이전 실습에서 podman으로 설정된 것은 확인하였다.

## 27. kind 네트워크 상세 조회

kind 네트워크 inspect 결과를 확인하였다.

| 항목 | 결과 |
| --- | --- |
| IPv4 Subnet | 172.30.0.0/16 |
| IPv4 Gateway | 172.30.0.1 |
| IPv6 Subnet | fc00:f853:ccd:e793::/64 |
| IPv6 Gateway | fc00:f853:ccd:e793::1 |
| IPv6 Enabled | true |
| DNS Enabled | true |
| Internal | false |
| IPAM Driver | host-local |
| Connected Containers | 0 |

IPv4 및 IPv6 서브넷과 Gateway가 정상적으로
구성된 것을 확인하였다.

## 28. 호스트 라우팅 재확인

```bash
ip route
```

호스트 네트워크 대역: 10.0.0.0/8

공개 리포지토리이므로 실제 호스트 IP 및
상세 Gateway 정보는 제외하였다.

## 29. 네트워크 주소 대역 검토

| 구분 | CIDR |
| --- | --- |
| Host Network | 10.0.0.0/8 |
| Podman Default Network | 10.88.0.0/16 |
| kind Node Network | 172.30.0.0/16 |
| kind IPv6 Network | fc00:f853:ccd:e793::/64 |

### 확인 사항

- Podman 기본 네트워크는 호스트 IPv4 대역에 포함된다.
- 실제 네트워크 통신 장애는 확인되지 않았다.
- kind 전용 IPv4 네트워크는 확인된 호스트 대역과 중복되지 않는다.
- 기존 Podman 기본 네트워크는 변경하지 않았다.
- Kubernetes Pod 및 Service CIDR은 별도 검토가 필요하다.

## 30. 네트워크 목록 재조회

```bash
podman network ls
```

명령어 실행 이후의 출력 결과는 아직 확인하지 않았다.

## 31. 네트워크 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| Podman 기본 네트워크 조회 | PASS |
| 명령어 입력 오류 해결 | PASS |
| IPv6 라우팅 조회 | PASS |
| kind 네트워크 생성 | PASS |
| IPv4 서브넷 확인 | PASS |
| IPv6 서브넷 확인 | PASS |
| Gateway 설정 확인 | PASS |
| DNS 활성화 확인 | PASS |
| 주소 대역 중복 검토 | 부분 완료 |
| 노드 간 네트워크 통신 | 미검증 |
| kubectl 설치 | 미진행 |
| Kubernetes 클러스터 생성 | 미진행 |