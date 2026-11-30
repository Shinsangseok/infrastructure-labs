# 서비스 검증

## 확인된 결과

| 검증 항목 | 결과 |
| --- | --- |
| 개인 Fork 및 추적 브랜치 | PASS |
| 서비스 이미지 5개 존재 | PASS |
| MLflow와 Serving 이미지 실행 프로그램 구분 | PASS |
| Rootful 전용 네트워크 설정 | PASS |
| 기존 kind 및 podman 네트워크 유지 | PASS |
| certs, data/storage, data/mlflow 생성 | PASS |
| DB 초기화 SQL 해시 일치 (초기 소스 기준) | PASS |
| Serving 최신 이미지 재빌드 | 결과 미확인 |
| MLflow 모델 등록 스크립트 | 발견, 실행 미검증 |

## 남은 검증

| 검증 항목 | 상태 |
| --- | --- |
| MySQL Volume 및 DB 초기화 | 미진행 |
| 환경변수 및 TLS 인증서 생성 | 미진행 |
| MySQL 접속 | 미검증 |
| MLflow /health | 미검증 |
| 모델 Version 1 등록 및 로딩 | 미검증 |
| Serving /health 및 추론 | 미검증 |
| Backend /health 및 DB·Serving 연동 | 미검증 |
| Frontend HTTPS 및 API Proxy | 미검증 |
| 컨테이너 재실행 시 데이터 유지 | 미검증 |

이미지 빌드 성공과 실제 서비스 동작은 구분하여 기록한다. 서비스 검증이 진행되면 명령어 및 결과를 해당 항목에 추가한다.
