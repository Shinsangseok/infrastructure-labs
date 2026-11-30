# AIM 서비스 컨테이너 분리 구축

## 목적

CNC WearPoint의 서비스를 Podman으로 개별 실행하고 서비스 간 통신을 검증한다. Compose는 실행하지 않고 팀 프로젝트의 `compose.yaml`을 실행 설정의 참고 자료로 사용한다.

팀 프로젝트의 소스를 기반으로 진행하며 개인 인프라 변경은 Fork의 `infra/personal` 브랜치에서 관리한다.

## 목표 구성

```mermaid
flowchart LR
  F[Frontend :443] --> B[Backend :8000]
  B --> D[MySQL :3306]
  B --> S[Serving :8001]
  S --> M[MLflow :5000]
```

위 구성은 커밋 `6221348`의 서비스 설정을 기준으로 한 목표이며, 실제 서비스 통신은 아직 검증하지 않았다.

## 진행 현황

| 단계 | 상태 |
| --- | --- |
| Podman 및 프로젝트 소스 준비 | 완료 |
| 개인 Fork 및 작업 브랜치 구성 | 완료 |
| 서비스 이미지 5개 확보 | 완료 |
| Serving 최신 소스 재빌드 | 결과 미확인 |
| Rootful 전용 네트워크 생성 | 완료 |
| certs, data/storage, data/mlflow 생성 | 완료 |
| mysql_data Volume 생성 | 미진행 |
| 환경변수 및 TLS 인증서 생성 | 미진행 |
| MLflow 모델 등록 | 스크립트 발견, 실행 미검증 |
| 개별 컨테이너 실행 및 통신 | 미검증 |
| Kubernetes 전환 | 보류 |

## 실습 문서

| 문서 | 내용 |
| --- | --- |
| [실습 환경](01-environment.md) | 서버 및 소스 확인 |
| [이미지 빌드](02-image-build.md) | 5개 이미지 구성 및 Serving 분리 |
| [네트워크 및 저장소](03-network-storage.md) | Rootful 네트워크, 디렉터리, Volume |
| [컨테이너 배포](04-container-deployment.md) | 최신 서비스 설정 및 실행 준비 |
| [서비스 검증](05-service-verification.md) | 검증 현황 및 남은 작업 |
| [Git 관리](06-git-management.md) | Fork, Upstream, 작업 브랜치 |
| [오류 해결](troubleshooting.md) | 주요 오류 및 해결 결과 |

기존 상세 기록은 `history/initial-lab-record.md`에 보존한다. 기존 스크립트는 [scripts/aim](../scripts/aim/)에서 관리한다. 최신 Containerfile 이름 및 MLflow 디렉터리 반영 여부와 스크립트 자체의 실행 검증은 별도로 확인해야 한다.
