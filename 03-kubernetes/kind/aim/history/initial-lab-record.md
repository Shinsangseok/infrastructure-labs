# AIM 서비스 컨테이너 분리 구축 실습

## 1. 실습 목적

- Podman 기반 서비스별 컨테이너 분리 구축
- Docker Compose 및 Podman Compose 미사용
- Containerfile 기반 컨테이너 이미지 빌드
- 서비스별 컨테이너 독립 실행
- 컨테이너 네트워크 기반 서비스 연동
- Volume 기반 데이터 영속성 확보
- 향후 Kubernetes 환경으로 전환

## 2. 실습 환경

| 항목 | 구성 |
| --- | --- |
| 실습 일자 | 2026-11-30 |
| 프로젝트 | vanilla-3tier-arch |
| Container Engine | Podman 5.8.5 |
| 실행 권한 | Rootful |
| CPU | 4 vCPU |
| Memory | 7.8 GiB |
| Image Tag | v0.5 |
| Compose | 미사용 |
| Private Registry | 미도입 |

## 3. 단계별 구축 목표

### 1차 목표

- 프로젝트 소스코드 확보
- MLflow 이미지 빌드
- Backend 이미지 빌드
- Database 이미지 빌드
- Frontend 이미지 빌드
- 전체 이미지 목록 검증

### 2차 목표

- 서비스 전용 Bridge Network 생성
- Database 영구 저장용 Volume 생성
- 서비스별 컨테이너 독립 실행
- 컨테이너 간 네트워크 통신 검증
- 외부 서비스 접속 검증

## 4. 서비스별 이미지 빌드 구성

| 서비스 | Containerfile | 이미지 |
| --- | --- | --- |
| MLflow | backend/ml/serving/Containerfile | localhost/aim/mlflow:v0.5 |
| Backend | backend/Containerfile | localhost/aim/backend:v0.5 |
| Database | database/Containerfile | localhost/aim/database:v0.5 |
| Frontend | frontend/Containerfile | localhost/aim/frontend:v0.5 |

서비스별로 독립된 이미지 빌드 정의 파일을 사용한다.

## 5. Frontend 이미지 빌드 결과

### 주요 빌드 로그

```text
[2/2] STEP 1/5: FROM nginx:stable-alpine3.24-slim
[2/2] STEP 2/5: COPY nginx.conf /etc/nginx/conf.d/default.conf
[2/2] STEP 3/5: COPY --from=build /app/dist /usr/share/nginx/html
[2/2] STEP 4/5: EXPOSE 443
[2/2] STEP 5/5: CMD ["nginx", "-g", "daemon off;"]
[2/2] COMMIT localhost/aim/frontend:v0.5
--> a6b4dca78a1e
Successfully tagged localhost/aim/frontend:v0.5
```

### 빌드 결과

| 항목 | 결과 |
| --- | --- |
| Repository | localhost/aim/frontend |
| Tag | v0.5 |
| Image ID | a6b4dca78a1e |
| Base Image | nginx:stable-alpine3.24-slim |
| Build Stages | 2 |
| EXPOSE | 443 |
| Build Status | PASS |

Multi-stage Build를 사용하여 프론트엔드 빌드 결과물을
Nginx 실행 이미지에 복사하였다.

EXPOSE 443은 이미지의 포트 선언이며,
실제 HTTPS 접속 및 호스트 포트 연결은 아직 검증하지 않았다.

## 6. 전체 AIM 이미지 목록 검증

```bash
podman images --filter reference='localhost/aim/*:v0.5'
```

### 실행 결과

```text
REPOSITORY              TAG    IMAGE ID       SIZE
localhost/aim/frontend  v0.5   a6b4dca78a1e   21.2 MB
localhost/aim/database  v0.5   91f86ed77e4b   822 MB
localhost/aim/backend   v0.5   cba0468b32a6   586 MB
localhost/aim/mlflow    v0.5   a33783aacb05   1.42 GB
```

### 검증 결과

| 서비스 | Image ID | 크기 | 결과 |
| --- | --- | --- | --- |
| Frontend | a6b4dca78a1e | 21.2 MB | PASS |
| Database | 91f86ed77e4b | 822 MB | PASS |
| Backend | cba0468b32a6 | 586 MB | PASS |
| MLflow | a33783aacb05 | 1.42 GB | PASS |

총 4개의 서비스 이미지가 로컬 Podman 이미지
저장소에 존재하는 것을 확인하였다.

이미지 표시 크기의 합계는 약 2.85 GB이며,
실제 저장 공간 사용량은 공유 레이어에 따라 달라질 수 있다.

Frontend 이외의 개별 빌드 상세 로그는
본 기록에 포함하지 않았다.

## 7. 1차 구축 목표 검증

| 검증 항목 | 결과 |
| --- | --- |
| 프로젝트 소스코드 확보 | PASS |
| MLflow 이미지 확인 | PASS |
| Backend 이미지 확인 | PASS |
| Database 이미지 확인 | PASS |
| Frontend 이미지 확인 | PASS |
| 이미지 태그 일치 여부 | PASS |
| 전체 이미지 목록 검증 | PASS |

최종 결과: PASS

## 8. 2차 구축 목표 진행 상태

| 작업 | 상태 |
| --- | --- |
| 서비스 전용 네트워크 생성 | 미진행 |
| Database Volume 생성 | 미진행 |
| Database 컨테이너 실행 | 미진행 |
| MLflow 컨테이너 실행 | 미진행 |
| Backend 컨테이너 실행 | 미진행 |
| Frontend 컨테이너 실행 | 미진행 |
| 서비스 간 통신 검증 | 미진행 |
| 데이터 영속성 검증 | 미진행 |
| HTTPS 접속 검증 | 미진행 |
| Kubernetes 전환 | 보류 |

## 9. 프로젝트 디렉터리 구조 확인

```bash
tree -L 2 .
```

실행 결과:

```text
20 directories, 18 files
```

프로젝트의 기본 디렉터리 구조를 확인하였다.

## 10. 기존 Podman 네트워크 확인

```bash
podman network ls
```

실행 결과:

```text
NETWORK ID    NAME        DRIVER
0f040203bfdd  kind        bridge
2f259bab93aa  podman      bridge
```

기존 kind 및 Podman 기본 Bridge 네트워크를 확인하였다.

AIM 서비스 전용 네트워크는 아직 생성하지 않았다.

## 11. 기존 Volume 확인

```bash
podman volume ls
```

실행 결과:

```text
DRIVER      VOLUME NAME
```

Rootful Podman 환경에 생성된 Volume이 존재하지
않음을 확인하였다.

## 12. 기존 컨테이너 확인

```bash
podman ps -a
```

실행 결과:

```text
CONTAINER ID  IMAGE  COMMAND  CREATED  STATUS  PORTS  NAMES
```

Rootful Podman 환경에 생성된 컨테이너가
존재하지 않음을 확인하였다.

Rootless 환경의 컨테이너는 별도로 관리된다.

## 13. Podman 저장 공간 확인

```bash
podman system df
```

실행 결과:

```text
TYPE           TOTAL  ACTIVE  SIZE     RECLAIMABLE
Images         58     0       4.885GB  4.885GB (100%)
Containers     0      0       0B       0B (0%)
Local Volumes  0      0       0B       0B (0%)
```

전체 이미지 저장 공간은 4.885GB이다.

현재 이미지를 사용하는 Rootful 컨테이너가 없어
RECLAIMABLE이 100%로 표시된다.

빌드한 이미지를 보존하기 위해
이미지 정리 명령어는 실행하지 않는다.

## 14. 서버 디스크 사용량 확인

```bash
df -h /
```

| 항목 | 결과 |
| --- | --- |
| Filesystem | /dev/vda1 |
| Total | 19G |
| Used | 6.2G |
| Available | 12G |
| Usage | 35% |

서비스 구축을 위한 디스크 여유 공간을 확인하였다.

## 15. Containerfile 실행 설정 확인

```bash
grep -nE '^(FROM|EXPOSE|VOLUME|CMD|ENTRYPOINT)' \
  backend/ml/serving/Containerfile \
  backend/Containerfile \
  database/Containerfile \
  frontend/Containerfile
```

### 서비스별 기반 이미지

| 서비스 | Base Image |
| --- | --- |
| ML Serving | python:3.11-slim |
| Backend | python:3.12.10-slim |
| Database | mysql:8.4 |
| Frontend Build | node:26.13.0-alpine3.24 |
| Frontend Runtime | nginx:stable-alpine3.24-slim |

### 서비스별 포트

| 서비스 | Port |
| --- | --- |
| Frontend | 443 |
| Backend | 8000 |
| ML Serving | 8001 |
| Database | 3306 (MySQL 기본값) |

### ML Serving 실행 명령어

```dockerfile
CMD ["uvicorn", "service:app", "--host", "0.0.0.0", "--port", "8001"]
```

### Backend 실행 명령어

```dockerfile
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Frontend 실행 명령어

```dockerfile
CMD ["nginx", "-g", "daemon off;"]
```

mlflow라는 이미지 이름을 사용하고 있으나,
실제 실행 대상은 Uvicorn 기반 ML Serving 서비스이다.

## 16. AIM 서비스 네트워크 초기 설계

| 항목 | 초기 설계 |
| --- | --- |
| Network | aim-network |
| Driver | bridge |
| Database Volume | aim-db-data |
| Compose | 미사용 |

Frontend를 서비스 진입점으로 구성하고
나머지 서비스는 컨테이너 네트워크를 통해 통신하도록 설계한다.

네트워크 및 컨테이너 이름은 기존 프로젝트의
설정 파일을 검토한 후 확정한다.

## 17. 컨테이너 구축 준비 검증

| 검증 항목 | 결과 |
| --- | --- |
| AIM 이미지 4개 확보 | PASS |
| 기존 네트워크 확인 | PASS |
| 기존 Volume 확인 | PASS |
| 기존 컨테이너 확인 | PASS |
| Podman 저장 공간 확인 | PASS |
| 서버 디스크 사용량 확인 | PASS |
| Containerfile 포트 확인 | PASS |
| 서비스 실행 명령어 확인 | PASS |
| 서비스별 환경변수 확인 | 미진행 |
| 전용 네트워크 생성 | 미진행 |
| 서비스 컨테이너 실행 | 미진행 |

## 18. 프로젝트 상세 구조 확인

```bash
tree -L 3 .
```

실행 결과:

```text
40 directories, 100 files
```

### 주요 프로젝트 구조

```text
vanilla-3tier-arch/
├── README.md
├── compose.yaml
├── ai/
│   ├── data_preprocessing/
│   └── model/
│       └── model.pth
├── backend/
│   ├── Containerfile
│   ├── app/
│   ├── ml/
│   │   ├── lifecycle/
│   │   └── serving/
│   ├── migrations/
│   ├── sql/
│   └── tests/
├── database/
│   ├── Containerfile
│   └── init/
│       └── 01-schema.sql
└── frontend/
    ├── Containerfile
    ├── nginx.conf
    ├── src/
    └── tests/
```

주요 애플리케이션 및 인프라 구성 파일을 확인하였다.

## 19. 환경 설정 파일 검색

```bash
find . -type f \( \
  -iname '*compose*' \
  -iname '*nginx*.conf' \
  -name '.env*' \
  -iname '*config*.py' \
  -iname '*settings*.py' \
\)
```

검색 결과가 출력되지 않았다.

tree 명령어에서 compose.yaml 및 nginx.conf의
존재를 확인하였으므로 직접 파일을 조회하였다.

검색 결과가 출력되지 않은 정확한 원인은 확인하지 못하였다.

## 20. Database Containerfile 확인

```bash
cat database/Containerfile
```

실행 결과:

```dockerfile
FROM mysql:8.4

ENV MYSQL_CHARSET=utf8mb4
ENV MYSQL_COLLATION=utf8mb4_unicode_ci

COPY init/01-schema.sql /docker-entrypoint-initdb.d/01-schema.sql
```

MySQL 8.4 기반 이미지를 사용하며,
초기화 SQL 파일을 이미지 내부에 복사한다.

MySQL 데이터 디렉터리가 초기화되지 않은 경우
최초 실행 시 초기화 SQL이 실행된다.

문자 집합 및 정렬 규칙의 실제 적용 여부는
컨테이너 실행 이후 확인한다.

## 21. 호스트 TCP 포트 사용 현황 확인

```bash
ss -lntp
```

| Port | Process | Status |
| --- | --- | --- |
| 22 | sshd | LISTEN |
| 8080 | pasta | LISTEN |
| 443 | 없음 | 미사용 |
| 8443 | 없음 | 미사용 |
| 3306 | 없음 | 미사용 |
| 8000 | 없음 | 미사용 |
| 8001 | 없음 | 미사용 |

기존 8080 포트를 사용하는 프로세스를 유지하며
신규 서비스의 포트 충돌을 방지한다.

포트 사용 상태는 조회 시점을 기준으로 기록하였다.

## 22. 기존 Compose 설정 분석

```bash
cat compose.yaml
```

Compose를 사용하지 않고 개별 컨테이너를 실행하기 위해
기존 서비스 실행 설정을 참고하였다.

### 서비스 구성

| 서비스 | 컨테이너 이름 | Port |
| --- | --- | --- |
| Database | cnc-wearpoint-mysql | 3306 |
| ML Serving | cnc-wearpoint-serving | 8001 |
| Backend | cnc-wearpoint-backend | 8000 |
| Frontend | cnc-wearpoint-frontend | 443 |

### 네트워크 및 저장소 설정

| 항목 | 설정값 |
| --- | --- |
| Network | cnc-wearpoint |
| Database Volume | mysql_data |
| Database Mount | /var/lib/mysql |
| Model Path | /models/model.pth |
| Backend Storage | /app/storage |
| DB Host Port | 127.0.0.1:3306 |
| Frontend Host Port | 127.0.0.1:8443 |
| Frontend Container Port | 443 |
| Restart Policy | unless-stopped |

### 서비스 실행 순서

1. Database 실행
2. ML Serving 실행
3. Database 및 ML Serving 상태 확인
4. Backend 실행
5. Backend 상태 확인
6. Frontend 실행
7. 전체 서비스 연동 확인

Compose의 depends_on 설정을 대신하여
각 서비스의 상태를 직접 확인한 후
다음 컨테이너를 실행할 예정이다.

Compose 실행 명령어는 사용하지 않았다.

## 23. Nginx 설정 분석

```bash
cat frontend/nginx.conf
```

### 주요 설정

| 항목 | 설정값 |
| --- | --- |
| Listen Port | 443 |
| Protocol | HTTPS |
| Server Name | localhost |
| Backend Upstream | http://backend:8000 |
| Certificate | /etc/nginx/certs/localhost.crt |
| Certificate Key | /etc/nginx/certs/localhost.key |
| Document Root | /usr/share/nginx/html |
| Client Max Body Size | 30m |
| Proxy Read Timeout | 210s |
| Rate Limit | 5r/m |

Nginx는 React 정적 파일을 제공하며,
API 요청을 Backend 서비스로 전달한다.

Backend 컨테이너는 네트워크 내부에서
backend라는 별칭으로 접근할 수 있도록 구성해야 한다.

HTTPS 서비스를 실행하기 위해
인증서 및 개인키 파일이 필요하다.

## 24. 컨테이너 실행 전 검토

| 항목 | 결과 |
| --- | --- |
| Compose 설정 분석 | PASS |
| Nginx 설정 분석 | PASS |
| 서비스 실행 순서 확인 | PASS |
| 컨테이너 포트 확인 | PASS |
| Volume Mount 경로 확인 | PASS |
| Bind Mount 경로 확인 | PASS |
| 환경변수 파일 확인 | 미검증 |
| 인증서 파일 확인 | 미검증 |
| 초기화 SQL 비교 | 미검증 |

기존 프로젝트와의 호환성을 유지하기 위해
초기 네트워크 설계를 변경한다.

| 항목 | 변경된 설계 |
| --- | --- |
| Network | cnc-wearpoint |
| Database Volume | mysql_data |
| Database Alias | mysql |
| Backend Alias | backend |
| Network Driver | bridge |

## 25. 컨테이너 실행 환경 파일 확인

```bash
ls -ld .env certs data/storage
```

실행 결과:

```text
ls: cannot access '.env': No such file or directory
ls: cannot access 'certs': No such file or directory
ls: cannot access 'data/storage': No such file or directory
```

### 누락된 항목

| 항목 | 용도 | 확인 당시 상태 |
| --- | --- | --- |
| .env | 서비스 환경변수 | 미생성 |
| certs | HTTPS 인증서 저장 | 미생성 |
| data/storage | Backend 데이터 저장 | 미생성 |

### 해결 방향

- 환경변수 설정 파일 생성
- HTTPS 인증서 및 개인키 생성
- Backend 데이터 저장 디렉터리 생성

환경변수의 비밀번호와 인증서 개인키는
공개 리포지토리에 업로드하지 않는다.

## 26. README 환경변수 설정 확인

```bash
grep -nEi 'env|password|openssl|certs|storage' README.md
```

### 확인된 환경변수

| 환경변수 | 역할 |
| --- | --- |
| MYSQL_ROOT_PASSWORD | MySQL 관리자 비밀번호 |
| DB_PASSWORD | 데이터베이스 사용자 비밀번호 |
| STORAGE_BACKEND | 저장소 유형 |
| LOCAL_STORAGE_ROOT | 로컬 저장소 경로 |
| PREDICTION_OPERATOR_PASSWORD_HASH | 예측 기능 운영자 인증용 해시 |

### 확인된 디렉터리 생성 명령어

```bash
mkdir -p data/storage
mkdir -p certs
```

README에 환경변수 설정, 저장소 디렉터리 생성,
OpenSSL 인증서 생성 방법이 작성되어 있음을 확인하였다.

전체 환경변수 목록 및 인증서 생성 명령어는
README의 해당 구간을 추가로 확인할 예정이다.

디렉터리 생성 완료 여부는 아직 재확인하지 않았다.

## 27. DB 초기화 SQL 무결성 비교

```bash
sha256sum database/init/01-schema.sql backend/sql/cnc/schema.sql
```

실행 결과:

```text
678799c9edc254677819b454d393119ffd82fffdbf3e0215a2b07e9fa3b5da45  database/init/01-schema.sql

678799c9edc254677819b454d393119ffd82fffdbf3e0215a2b07e9fa3b5da45  backend/sql/cnc/schema.sql
```

### 검증 결과

| 항목 | 결과 |
| --- | --- |
| Database 이미지용 SQL 존재 | PASS |
| Backend SQL 존재 | PASS |
| SHA-256 해시 일치 | PASS |
| 파일 내용 일치 | PASS |

두 초기화 SQL 파일의 해시값이 동일함을 확인하였다.

따라서 현재 소스 기준으로는 Database 이미지 내부에
포함하도록 정의된 SQL을 사용하는 방향으로 구성할 수 있다.

이미지 내부 파일 및 실제 DB 초기화는 실행 시 검증한다.

## 28. AI 모델 파일 확인

```bash
ls -lh ai/model/model.pth
```

### 실행 결과

| 항목 | 결과 |
| --- | --- |
| File | model.pth |
| Size | 44M |
| Permission | rw-r--r-- |
| File Exists | PASS |

ML Serving 실행에 필요한 AI 모델 파일이
존재하는 것을 확인하였다.

컨테이너 실행 시 Bind Mount 방식으로 연결할 예정이다.

실제 모델 로딩 및 추론은 아직 검증하지 않았다.

## 29. 네트워크 라우팅 확인

```bash
ip -4 route
```

### 네트워크 주소 대역

| 구분 | CIDR |
| --- | --- |
| Host Network | 10.0.0.0/8 |
| Podman Default Network | 10.88.0.0/16 |
| kind Network | 172.30.0.0/16 |
| AIM Network (예정) | 172.31.50.0/24 |

AIM 서비스 전용 네트워크의 예정 주소 대역과
현재 확인된 기존 IPv4 주소 대역이 중복되지 않음을 확인하였다.

실제 호스트 IP 및 Gateway 정보는
공개 리포지토리 기록에서 제외하였다.

AIM 전용 네트워크는 아직 생성하지 않았다.

## 30. 프로젝트 README 상세 설정 확인

```bash
sed -n '1,100p' README.md
```

### 환경변수 구성

| 분류 | 환경변수 |
| --- | --- |
| Database | MYSQL_ROOT_PASSWORD, DB_NAME, DB_USER, DB_PASSWORD |
| Database Connection | DB_HOST, DB_PORT, DB_SSL_ENABLED |
| Storage | STORAGE_BACKEND, LOCAL_STORAGE_ROOT |
| AI Serving | SERVING_URL, PREDICTION_MODEL_NAME |
| Prediction API | PREDICTION_API_ENABLED, PREDICTION_API_TOKEN |
| Operator | PREDICTION_OPERATOR_USERNAME, PREDICTION_OPERATOR_PASSWORD_HASH |
| Session | PREDICTION_SESSION_SECRET |
| Automatic Prediction | AUTO_PREDICTION_ENABLED, AUTO_PREDICTION_ORIGIN |
| Browser Security | PREDICTION_BROWSER_ORIGIN, CORS_ORIGINS |
| Monitoring | MONITORING_ALERT_WORKER_ENABLED |

프로젝트에서 요구하는 환경변수 및 실행 설정을 확인하였다.

기존 Compose 설정을 참고하되 실제 컨테이너 실행은
개별 Podman 명령어를 사용한다.

실제 비밀번호, 토큰 및 Secret은 공개 리포지토리에
기록하지 않는다.

## 31. 실행 환경 디렉터리 생성 확인

```bash
mkdir -p certs data/storage
ls -ld certs data/storage
```

### 확인 결과

| Directory | 용도 | Status |
| --- | --- | --- |
| certs | HTTPS 인증서 저장 | PASS |
| data/storage | Backend 데이터 저장 | PASS |

서비스 실행에 필요한 디렉터리가 존재함을 확인하였다.

## 32. OpenSSL 설치 상태 확인

```bash
command -v openssl
```

실행 결과:

```text
/bin/openssl
```

OpenSSL이 설치되어 있음을 확인하였다.

로컬 HTTPS 통신을 위한 자체 서명 인증서 및
개인키를 생성할 예정이다.

## 33. AIM 서비스 전용 네트워크 설계 확정

프로젝트 README에 정의된 네트워크 설정을 사용한다.

| 항목 | 설정값 |
| --- | --- |
| Network Name | cnc-wearpoint |
| Network Driver | bridge |
| 초기 제안 CIDR | 172.31.50.0/24 |
| 최종 설계 CIDR | 172.31.0.0/24 |
| Database Volume | mysql_data |
| Compose | 미사용 |

### 기존 네트워크 비교

| Network | CIDR |
| --- | --- |
| Host | 10.0.0.0/8 |
| Podman | 10.88.0.0/16 |
| kind | 172.30.0.0/16 |
| cnc-wearpoint | 172.31.0.0/24 |

신규 네트워크와 확인된 기존 네트워크 사이에
주소 대역 중복이 없음을 확인하였다.

기존 Podman 및 kind 네트워크는 변경하지 않는다.

전용 네트워크 및 Volume의 실제 생성은
다음 단계에서 진행한다.

## 34. Rootless 환경에서 AIM 전용 네트워크 최초 생성

```bash
podman network create \
  --subnet 172.31.0.0/24 \
  cnc-wearpoint
```

실행 결과:

```text
cnc-wearpoint
```

일반 사용자(lab) 계정에서 AIM 전용 네트워크를 생성하였다.

## 35. 네트워크 중복 생성 오류

동일한 네트워크 생성 명령어를 다시 실행하였다.

```bash
podman network create \
  --subnet 172.31.0.0/24 \
  cnc-wearpoint
```

실행 결과:

```text
Error: network name cnc-wearpoint already used: network already exists
```

### 발생 원인

동일한 이름의 네트워크가 이미 생성되어 있어
중복 생성 오류가 발생하였다.

## 36. Rootless 네트워크 상세 확인

```bash
podman network ls
```

실행 결과:

```text
NETWORK ID    NAME           DRIVER
7e29060b53c3  cnc-wearpoint  bridge
2f259bab93aa  podman         bridge
```

```bash
podman network inspect cnc-wearpoint
```

| 항목 | 결과 |
| --- | --- |
| Network Name | cnc-wearpoint |
| Network ID | 7e29060b53c3 |
| Driver | bridge |
| Network Interface | podman1 |
| Subnet | 172.31.0.0/24 |
| Gateway | 172.31.0.1 |
| IPv6 Enabled | false |
| DNS Enabled | true |
| Internal | false |
| IPAM Driver | host-local |
| Connected Containers | 0 |
| 실행 환경 | Rootless |

네트워크 생성에는 성공하였으나 기존 AIM 이미지가
빌드된 root 계정이 아닌 lab 계정에서 생성하였다.

Podman의 Rootless 환경과 Rootful 환경은
이미지, 컨테이너, 네트워크 및 Volume을 별도로 관리한다.

기존 AIM 이미지가 존재하는 Rootful 환경에서
네트워크를 다시 생성하기로 하였다.

## 37. Rootful 환경 전환 및 이미지 확인

root 계정으로 전환한 후 기존 AIM 프로젝트
디렉터리에서 이미지 목록을 확인하였다.

```bash
podman images --filter reference='localhost/aim/*:v0.5'
```

### 실행 결과

| Repository | Tag | Image ID | Size |
| --- | --- | --- | --- |
| localhost/aim/frontend | v0.5 | a6b4dca78a1e | 21.2 MB |
| localhost/aim/database | v0.5 | 91f86ed77e4b | 822 MB |
| localhost/aim/backend | v0.5 | cba0468b32a6 | 586 MB |
| localhost/aim/mlflow | v0.5 | a33783aacb05 | 1.42 GB |

기존에 빌드한 이미지 4개가 정상적으로
유지되고 있음을 확인하였다.

이미지 재빌드는 진행하지 않았다.

## 38. Rootful 네트워크 목록 확인

```bash
podman network ls
```

실행 결과:

```text
NETWORK ID    NAME        DRIVER
0f040203bfdd  kind        bridge
2f259bab93aa  podman      bridge
```

Rootful 환경에는 기존 kind 및 podman
네트워크만 존재하였다.

lab 계정에서 생성한 cnc-wearpoint 네트워크는
root 계정의 네트워크 목록에 표시되지 않았다.

## 39. Rootful AIM 전용 네트워크 생성

프로젝트 README에 정의된 설정을 사용하여
Rootful 환경에서 네트워크를 생성하였다.

```bash
podman network create \
  --subnet 172.31.0.0/24 \
  cnc-wearpoint
```

실행 결과:

```text
cnc-wearpoint
```

## 40. Rootful 네트워크 생성 결과 확인

```bash
podman network ls
```

실행 결과:

```text
NETWORK ID    NAME           DRIVER
9898aaf38a6e  cnc-wearpoint  bridge
0f040203bfdd  kind           bridge
2f259bab93aa  podman         bridge
```

기존 kind 및 podman 네트워크를 유지하면서
AIM 전용 네트워크를 추가하였다.

## 41. Rootful AIM 네트워크 상세 설정 확인

```bash
podman network inspect cnc-wearpoint
```

### 실행 결과

| 항목 | 결과 |
| --- | --- |
| Network Name | cnc-wearpoint |
| Network ID | 9898aaf38a6e |
| Driver | bridge |
| Network Interface | podman2 |
| Subnet | 172.31.0.0/24 |
| Gateway | 172.31.0.1 |
| IPv6 Enabled | false |
| DNS Enabled | true |
| Internal | false |
| IPAM Driver | host-local |
| Connected Containers | 0 |
| 실행 환경 | Rootful |

프로젝트 README에 정의된 네트워크 이름과
서브넷 설정이 일치함을 확인하였다.

## 42. AIM 전용 네트워크 구축 검증

| 검증 항목 | 결과 |
| --- | --- |
| Rootful 환경 확인 | PASS |
| 기존 AIM 이미지 유지 | PASS |
| 전용 네트워크 생성 | PASS |
| Network Driver 확인 | PASS |
| Subnet 확인 | PASS |
| Gateway 확인 | PASS |
| DNS 활성화 확인 | PASS |
| 기존 kind 네트워크 유지 | PASS |
| 기존 podman 네트워크 유지 | PASS |
| 컨테이너 연결 | 미진행 |
| 서비스 간 통신 | 미검증 |
| Database Volume 생성 | 미진행 |

AIM 서비스 전용 네트워크 생성 및 설정 확인을 완료하였다.

기존 Rootless 네트워크는 삭제하지 않았으며,
기존 Podman 및 kind 네트워크도 변경하지 않았다.

다음 단계에서는 프로젝트 compose.yaml에 정의된
mysql_data Volume을 생성한다.
