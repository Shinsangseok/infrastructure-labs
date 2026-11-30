# 컨테이너 배포 준비

## 서비스 설정

최신 팀 프로젝트 `compose.yaml` (커밋 `6221348`)을 조회한 결과이다. 실제 배포 결과가 아니다. 강의 구성도에서 확인된 포트 공개 방식과 차이가 있어 호스트 포트 매핑을 임의로 변경하지 않는다.

| 서비스 | 컨테이너 이름 | 내부 포트 | Compose 기준 호스트 포트 |
| --- | --- | --- | --- |
| MySQL | cnc-wearpoint-mysql | 3306 | 127.0.0.1:3306 |
| MLflow | cnc-wearpoint-mlflow | 5000 | 127.0.0.1:5000 |
| Serving | cnc-wearpoint-serving | 8001 | 미지정 |
| Backend | cnc-wearpoint-backend | 8000 | 미지정 |
| Frontend | cnc-wearpoint-frontend | 443 | 127.0.0.1:8443 |

전용 네트워크는 `cnc-wearpoint`이다. Backend의 DB_HOST는 `mysql`, Nginx의 Backend Upstream은 `http://backend:8000`이다. Serving URL은 `http://cnc-wearpoint-serving:8001`이다.

## MLflow 및 Serving 설정

```bash
cat mlflow/Containerfile.mlflow
cat compose.yaml
cat backend/ml/serving/requirements.txt
cat backend/ml/serving/mlflow_model.py
head -n 80 backend/sql/mlflow/mlflow.sql
```

| 항목 | 설정값 |
| --- | --- |
| MLflow Base Image | ghcr.io/mlflow/mlflow:v3.18.0 |
| Backend Store | sqlite:////mlflow/mlflow.db |
| Artifacts Destination | /mlflow/artifacts |
| Serve Artifacts | 사용 |
| Allowed Hosts | mlflow:5000, cnc-wearpoint-mlflow:5000, localhost:5000, 127.0.0.1:5000 |
| MLFLOW_TRACKING_URI | http://mlflow:5000 |
| MODEL_NAME | cnc-wearpoint-multitask |
| MODEL_VERSION | 1 |
| INFERENCE_BATCH_SIZE | 32 |

Serving은 MLflow 3.18.0 의존성을 포함한다. `CncWearPointModel` 클래스가 checkpoint 및 이미지·센서 데이터를 처리하는 코드를 확인하였다. MLflow MySQL SQL 파일도 발견하였으나 최신 MLflow 서버 설정은 SQLite를 사용하므로 SQL을 적용하지 않았다.

```bash
ls -l backend/ml/serving
find . -type f -iname '*register*'
```

`backend/ml/serving/register_candidate.py`의 존재를 확인하였다. 등록 스크립트의 실행 옵션, 모델 Version 1 등록 및 추론은 아직 검증하지 않았다.

## 환경변수 및 HTTPS 준비

초기 README 및 최신 Compose에서 DB 접속, 저장소, 예측 API, 운영자 인증, 세션, 브라우저 Origin 설정을 확인하였다. 팀원이 전달한 보안값 생성 방법은 다음과 같다. 실제 생성 및 `.env` 작성은 아직 확인되지 않았다.

| 환경변수 | 생성 방법 |
| --- | --- |
| MYSQL_ROOT_PASSWORD | `openssl rand -hex 24` |
| DB_PASSWORD | `openssl rand -hex 24` |
| PREDICTION_API_TOKEN | `openssl rand -hex 32` |
| PREDICTION_OPERATOR_PASSWORD_HASH | `python3 backend/scripts/hash_prediction_password.py` (16자 이상 비밀번호 입력) |
| PREDICTION_SESSION_SECRET | `python3 -c 'import secrets; print(secrets.token_urlsafe(48))'` |

Nginx는 443 포트에서 HTTPS 및 React 정적 파일을 제공하도록 정의되어 있다. 인증서와 개인키의 실제 생성은 미진행이다. 실제 비밀번호, 토큰, 해시 및 개인키는 공개 기록에 포함하지 않는다.

## 실행 순서 (계획)

최신 Compose의 의존 관계를 개별 Podman 실행으로 옮기는 순서이다. 실제 실행은 아직 진행하지 않았다.

MySQL 및 MLflow → MLflow 모델 등록 확인 → Serving → Backend → Frontend

컨테이너별 실행 명령과 실제 상태는 검증 후 이 문서에 추가한다.

## Pod 내부 서비스 컨테이너 생성

podman container create 명령어를 사용하여
하나의 Pod에 서비스별 컨테이너를 독립적으로 생성하였다.

| 검증 항목 | 결과 |
| --- | --- |
| Frontend 생성 | PASS |
| Backend 생성 | PASS |
| Serving 생성 | PASS |
| MLflow 생성 | PASS |
| MySQL 생성 | PASS |
| 전체 컨테이너 수 | 6개 |
| Pod 상태 | Created |
| 서비스 실행 및 통신 | 미검증 |

실행 스크립트:
[05-create-containers.sh](../scripts/aim/05-create-containers.sh)

현재 단계에서는 데이터 적재 및 모델 등록을 진행하지 않았다.
서비스 실행에 필요한 환경변수, 인증서 및 저장소 연결은
별도의 단계에서 구성한다.