# 네트워크 및 저장소

## 전용 네트워크 구성

팀 프로젝트 README의 네트워크 이름과 서브넷 설정을 사용하였다. 초기 제안인 `172.31.50.0/24`는 적용하지 않았다.

| 네트워크 | CIDR |
| --- | --- |
| 호스트 | 10.0.0.0/8 |
| Podman 기본 | 10.88.0.0/16 |
| kind | 172.30.0.0/16 |
| cnc-wearpoint | 172.31.0.0/24 |

조회된 기존 IPv4 주소 대역과 신규 전용 네트워크의 주소 대역이 중복되지 않음을 확인하였다.

```bash
ip -4 route
podman network ls
podman network create --subnet 172.31.0.0/24 cnc-wearpoint
podman network ls
podman network inspect cnc-wearpoint
```

| 항목 | Rootful 확인 결과 |
| --- | --- |
| Network ID | 9898aaf38a6e |
| Driver / Interface | bridge / podman2 |
| Subnet / Gateway | 172.31.0.0/24 / 172.31.0.1 |
| DNS / IPv6 | true / false |
| Internal / IPAM | false / host-local |
| 연결된 컨테이너 | 0개 |

Rootful 전용 네트워크 생성 및 설정 확인을 완료하였다. 기존 kind 및 podman 네트워크는 유지하였다. Rootless 계정에서 먼저 생성한 네트워크와 중복 생성 오류는 [오류 해결](troubleshooting.md)에 기록하였다.

## 데이터 경로 준비

```bash
mkdir -p certs data/storage
mkdir -p data/mlflow
ls -ld certs data/storage data/mlflow
```

세 경로 모두 생성되었으며 소유자와 그룹은 root, 권한은 755였다.

| 팀 프로젝트 설정 | 컨테이너 경로 | 상태 |
| --- | --- | --- |
| mysql_data | /var/lib/mysql | Volume 생성 미진행 |
| ./backend/sql/cnc/schema.sql | /docker-entrypoint-initdb.d/01-schema.sql | 마운트 미검증 |
| ./data/storage | /app/storage | 디렉터리 생성 완료 |
| ./data/mlflow | /mlflow | 디렉터리 생성 완료 |
| ./certs/localhost.crt | /etc/nginx/certs/localhost.crt | 인증서 미생성 |
| ./certs/localhost.key | /etc/nginx/certs/localhost.key | 개인키 미생성 |

`mysql_data`는 팀 프로젝트 `compose.yaml`에 이미 정의된 Volume이다. 개별 Podman 명령으로 생성하는 작업은 아직 수행하지 않았다.

기존 `03-create-network.sh`는 최초 생성용이며 중복 실행 시 오류가 발생할 수 있다. 스크립트 자체의 실행 검증은 아직 진행하지 않았다.


## Podman Pod 구축

기존 팀 프로젝트의 README 및 Compose 설정을 기반으로
cnc-wearpoint 네트워크에 개인 실습용 Pod를 생성하였다.

```bash
podman pod create \
    --name cnc-wearpoint-pod \
    --network cnc-wearpoint \
    -p 127.0.0.1:8443:443 \
    -p 127.0.0.1:5000:5000 \
    -p 127.0.0.1:3306:3306
```

### 검증 결과

| 항목 | 결과 |
| --- | --- |
| Pod 생성 | PASS |
| Infra Container 생성 | PASS |
| Network 설정 | PASS |
| Port Mapping 설정 | PASS |
| Shared Namespace | ipc, net, uts |
| Pod 상태 | Created |
| 서비스 실행 및 통신 | 미검증 |

실행 스크립트: [04-create-pod.sh](../scripts/aim/04-create-pod.sh)

팀 프로젝트 원본 설정은 변경하지 않았으며,
5개 서비스를 동일 Pod에 배치하는 개인 실습 구성이다.