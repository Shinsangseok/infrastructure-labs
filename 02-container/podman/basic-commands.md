@'
# Podman 기본 명령어 실습

## 1. Pod 목록 조회

```bash
podman pod ls
```

실행 결과: 생성된 Pod 없음.

## 2. 컨테이너 목록 조회

```bash
podman container ls
```

실행 결과: 실행 중인 컨테이너 없음.

중지된 컨테이너까지 확인하려면 -a 옵션을 사용한다.

## 3. 볼륨 목록 조회

```bash
podman volume ls
```

실행 결과: 생성된 볼륨 없음.

Volume은 컨테이너 데이터를 영속적으로 저장하는 공간이다.

## 4. 네트워크 목록 조회

```bash
podman network ls
```

실행 결과:

```text
NETWORK ID    NAME        DRIVER
2f259bab93aa  podman      bridge
```

기본 bridge 네트워크가 존재하는 것을 확인하였다.

## 5. Docker CLI 호환 확인

```bash
docker ps
```

실행 결과:

```text
Emulate Docker CLI using podman. Create /etc/containers/nodocker to quiet msg.
CONTAINER ID  IMAGE  COMMAND  CREATED  STATUS  PORTS  NAMES
```

Podman을 통한 Docker CLI 호환 동작을 확인하였다.

## 6. 실습 결과

| 검증 항목 | 결과 |
| --- | --- |
| Pod 목록 조회 | PASS |
| Container 목록 조회 | PASS |
| Volume 목록 조회 | PASS |
| Network 목록 조회 | PASS |
| Docker CLI 호환 | PASS |

모든 기본 조회 명령어가 정상적으로 실행되었다.
실제 컨테이너 생성 및 실행은 아직 검증하지 않았다.
'@ | Set-Content -Path "02-container/podman/basic-commands.md" -Encoding UTF8

## 7. 컨테이너 이미지 목록 조회

```bash
podman images
```

실행 결과:

```text
REPOSITORY  TAG         IMAGE ID    CREATED     SIZE
```

현재 로컬에 저장된 컨테이너 이미지가 없다.

### 출력 항목 설명

| 항목 | 설명 |
| --- | --- |
| REPOSITORY | 이미지 저장소 이름 |
| TAG | 이미지 버전 또는 식별 태그 |
| IMAGE ID | 이미지 고유 식별자 |
| CREATED | 이미지 생성 시점 |
| SIZE | 이미지 크기 |

### 확인 결과

- 이미지 목록 조회: PASS
- 로컬 이미지: 0개
- 이미지 다운로드: 미진행