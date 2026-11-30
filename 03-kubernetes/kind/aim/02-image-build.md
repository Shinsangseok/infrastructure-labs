# 서비스 이미지 빌드

## 최신 소스의 빌드 구성

| 서비스 | Containerfile | 이미지 (v0.5) |
| --- | --- | --- |
| Frontend | frontend/Containerfile.frontend | localhost/aim/frontend |
| Backend | backend/Containerfile.app | localhost/aim/backend |
| MySQL | database/Containerfile.db | localhost/aim/database |
| Serving | backend/ml/serving/Containerfile.serving | localhost/aim/serve |
| MLflow | mlflow/Containerfile.mlflow | localhost/aim/mlflow |

## MLflow와 Serving 분리

최초에는 Serving Containerfile을 `localhost/aim/mlflow:v0.5` 이름으로 빌드하였다. 실행 명령어를 조회한 결과 실제로는 8001 포트의 Uvicorn 기반 추론 서비스였다.

```bash
podman image inspect localhost/aim/mlflow:v0.5 --format '{{.Config.Cmd}}'
podman tag localhost/aim/mlflow:v0.5 localhost/aim/serve:v0.5
```

태그 추가 직후 두 이름의 이미지 ID는 `a33783aacb05`로 동일하였다. 이 시점에는 MLflow 전용 Containerfile이 검색되지 않았다.

팀 소스 업데이트 후 `mlflow/Containerfile.mlflow`가 추가되어 별도 이미지를 빌드하였다.

```bash
podman build -f ./mlflow/Containerfile.mlflow \
  -t localhost/aim/mlflow:v0.5 ./mlflow
podman images --filter reference='localhost/aim/*:v0.5'
podman image inspect localhost/aim/mlflow:v0.5 --format '{{.Config.Cmd}}'
podman image inspect localhost/aim/serve:v0.5 --format '{{.Config.Cmd}}'
```

MLflow 빌드는 성공하였으며 두 이미지의 실행 프로그램은 각각 `mlflow server` (5000), `uvicorn service:app` (8001)로 확인하였다.

## 이미지 목록 (확인 시점)

| 서비스 | Image ID | 표시 크기 |
| --- | --- | --- |
| Frontend | a6b4dca78a1e | 21.2 MB |
| Backend | cba0468b32a6 | 586 MB |
| MySQL | 91f86ed77e4b | 822 MB |
| Serving | a33783aacb05 | 1.42 GB |
| MLflow | 6a5e5f516d14 | 984 MB |

Frontend는 Node와 Nginx를 사용한 Multi-stage Build로 구축하였다. 이미지 확보는 완료하였으나 실행 검증은 아직 진행하지 않았다.

## 최신 소스 반영 확인

```bash
git show --stat 6221348
git show --name-status 6221348
```

이 커밋에서 Frontend, Backend, Database Containerfile은 내용 변경 없이 이름이 변경되었다. Serving의 `requirements.txt`와 `service.py`는 실제 내용이 변경되었다. Backend 이미지의 전체 빌드 컨텍스트 영향도 별도로 확인할 필요가 있다.

Serving 최신 소스 반영용 명령어는 다음과 같다. 빌드 성공 로그 및 새 이미지 ID는 아직 확인되지 않았다.

```bash
podman build -f ./backend/ml/serving/Containerfile.serving \
  -t localhost/aim/serve:v0.5 ./backend/ml/serving
```

기존 `01-build-images.sh`는 이전 Containerfile 경로를 사용하므로 최신 구성으로 수정 및 검증해야 한다.
