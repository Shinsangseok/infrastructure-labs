# Docker에서 Podman으로 전환

## 1. 실습 목적

- Docker와 Podman 명령어 차이 이해
- Containerfile 이름 규칙 정립
- Buildah 기반 이미지 빌드 이해
- Compose 호환성 확인
- Kubernetes 환경으로의 전환 고려

## 2. 명령어 변경 규칙

| Docker | Podman |
| --- | --- |
| docker | podman |
| docker compose | podman-compose |
| docker build | podman build |
| docker pull | podman pull |
| docker run | podman run |
| docker ps | podman ps |
| docker images | podman images |
| docker logs | podman logs |
| docker inspect | podman inspect |

## 3. Containerfile 이름 규칙

Dockerfile을 Containerfile로 변경하여 관리한다.

```text
Containerfile.web
Containerfile.db
Containerfile.api
Containerfile.mlflow
```

| 파일명 | 역할 |
| --- | --- |
| Containerfile.web | 웹 서버 및 프론트엔드 |
| Containerfile.db | 데이터베이스 |
| Containerfile.api | API 및 미들웨어 |
| Containerfile.mlflow | MLflow |

Podman은 Dockerfile과 Containerfile을 모두 지원한다.
Containerfile 명칭은 프로젝트 관리 규칙으로 적용한다.

## 4. 이미지 빌드

### 기존 방식

```bash
docker build -f Dockerfile -t web:1.0 .
```

### 변경 방식

```bash
podman build -f Containerfile.web -t web:1.0 .
```

### Buildah 사용 예시

```bash
buildah bud -f Containerfile.web -t web:1.0 .
```

### 옵션 설명

| 옵션 | 역할 |
| --- | --- |
| build | 컨테이너 이미지 빌드 |
| bud | Build Using Dockerfile |
| -f | 빌드 정의 파일 지정 |
| -t | 이미지 이름 및 태그 지정 |
| . | 현재 디렉터리를 빌드 컨텍스트로 지정 |

## 5. Compose 호환성

### 기존 방식

```bash
docker compose -f compose.yaml up -d --build
```

### 변경 방식

```bash
podman-compose -f compose.yaml up -d --build
```

| 옵션 | 설명 |
| --- | --- |
| -f | Compose 파일 지정 |
| up | 서비스 생성 및 실행 |
| -d | 백그라운드 실행 |
| --build | 서비스 실행 전 이미지 빌드 |

Compose 파일은 Podman Compose에서 활용할 수 있지만,
모든 설정에 대한 완전한 호환성이 보장되는 것은 아니다.

## 6. Dockerfile 검색

```bash
find . -name Dockerfile -type f -print
```

현재 디렉터리 하위의 Dockerfile을 검색한다.

Containerfile까지 함께 검색하는 방법:

```bash
find . -type f \( -name 'Dockerfile*' -o -name 'Containerfile*' \) -print
```

## 7. Kubernetes 전환

Compose와 Kubernetes는 서로 다른 배포 구성 방식을 사용한다.

| Compose | Kubernetes |
| --- | --- |
| services | Pod / Deployment / StatefulSet 등 |
| ports | Service 등 |
| volumes | PV / PVC 등 |
| environment | env / ConfigMap / Secret |
| networks | Kubernetes 네트워크 구성 |

Compose 파일을 그대로 Kubernetes 매니페스트로
사용할 수 없으므로 별도의 변환 및 검증이 필요하다.

## 8. 진행 상태

| 항목 | 상태 |
| --- | --- |
| Podman 설치 | 완료 |
| Docker CLI 호환 확인 | 완료 |
| Docker 이미지 실행 | 완료 |
| Containerfile 이름 변경 | 미진행 |
| Containerfile 이미지 빌드 | 미진행 |
| Buildah 직접 사용 | 미진행 |
| Podman Compose 실행 | 미진행 |
| Kubernetes 전환 | 미진행 |

## 9. 참고 자료

- https://docs.podman.io/en/latest/markdown/podman-build.1.html
- https://docs.podman.io/en/latest/markdown/podman-compose.1.html