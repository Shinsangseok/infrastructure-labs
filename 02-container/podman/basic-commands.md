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

## 8. 컨테이너 이미지 검색

```bash
podman search nginx
```

### 명령어 설명

- podman: 컨테이너 관리 도구
- search: 레지스트리에서 이미지 검색
- nginx: 검색할 이미지 이름

### 주요 검색 결과

| Registry | Image |
| --- | --- |
| registry.redhat.io | rhel8/nginx-116 |
| registry.redhat.io | rhel9/nginx-120 |
| registry.redhat.io | ubi9/nginx-124 |
| registry.redhat.io | ubi9/nginx-126 |
| registry.redhat.io | rhel9/nginx-126 |
| docker.io | library/nginx |
| docker.io | nginx/nginx-ingress |
| docker.io | nginx/nginx-prometheus-exporter |
| docker.io | nginx/nginx-unprivileged |

### Registry 개념

Registry는 컨테이너 이미지를 저장하고 배포하는 시스템이다.

이번 실습에서는 다음 두 Registry에서 검색 결과가 반환되었다.

- registry.redhat.io: Red Hat Container Registry
- docker.io: Docker Hub

### 확인 결과

- 이미지 검색: PASS
- Registry 통신: PASS
- Nginx 공식 이미지 검색: PASS
- 이미지 다운로드: 미진행

search 명령어는 이미지를 검색하는 명령어이며,
실제 이미지를 로컬에 다운로드하지 않는다.

## 9. 컨테이너 이미지 다운로드

```bash
podman pull docker.io/library/nginx:alpine
```

### 명령어 설명

- pull: Registry에서 컨테이너 이미지 다운로드
- docker.io: Docker Hub Registry
- library: 공식 이미지 Namespace
- nginx: 이미지 이름
- alpine: Alpine Linux 기반 이미지 태그

### 실행 결과

```text
Copying config ad0c3809e9 done
Writing manifest to image destination
ad0c3809e9f90cc9fd46313d8580b6d41c776ffb54861dab70bc4737c839daa2
```

이미지 다운로드 및 로컬 저장 완료.

### Alpine 이미지 선택 이유

- 상대적으로 작은 이미지 크기
- 이미지 다운로드 시간 절약
- 컨테이너 실습 환경에 적합

## 10. 다운로드된 이미지 확인

```bash
podman images
```

실행 결과:

```text
REPOSITORY               TAG         IMAGE ID      CREATED     SIZE
docker.io/library/nginx  alpine      ad0c3809e9f9  6 days ago  70.5 MB
```

### 확인 결과

| 항목 | 결과 |
| --- | --- |
| Registry 통신 | PASS |
| 이미지 다운로드 | PASS |
| 이미지 로컬 저장 | PASS |
| 이미지 목록 조회 | PASS |
| 이미지 크기 | 70.5 MB |
| 컨테이너 실행 | 미진행 |

## 11. 컨테이너 생성 및 실행

```bash
podman run -d --name nginx-lab -p 8080:80 docker.io/library/nginx:alpine
```

### 명령어 옵션 설명

| 옵션 | 설명 |
| --- | --- |
| run | 컨테이너 생성 및 실행 |
| -d | 백그라운드 실행(Detached Mode) |
| --name nginx-lab | 컨테이너 이름 지정 |
| -p 8080:80 | 호스트와 컨테이너 포트 매핑 |
| docker.io/library/nginx:alpine | 사용할 컨테이너 이미지 |

### 실행 결과

```text
c2a68ea96d2eae5cb457910c79fa1fe38dffcfc6a92db9f7a9e4519d436c5fb3
```

컨테이너 생성 및 실행 완료.
반환된 문자열은 컨테이너 ID이다.

## 12. 실행 중인 컨테이너 조회

```bash
podman ps
```

### 실행 결과

| 항목 | 결과 |
| --- | --- |
| CONTAINER ID | c2a68ea96d2e |
| IMAGE | docker.io/library/nginx:alpine |
| STATUS | Up |
| PORTS | 0.0.0.0:8080->80/tcp |
| NAMES | nginx-lab |

컨테이너가 정상적으로 실행 중인 것을 확인하였다.

## 13. 전체 컨테이너 조회

```bash
podman ps -a
```

### 명령어 설명

- ps: 실행 중인 컨테이너 조회
- -a: 중지된 컨테이너를 포함한 전체 컨테이너 조회

### 실행 결과

- 전체 컨테이너: 1개
- 실행 중인 컨테이너: 1개
- 중지된 컨테이너: 0개

## 14. Nginx 웹 서버 접속 검증

```bash
curl http://localhost:8080
```

### 실행 결과

```html
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
</head>
<body>
<h1>Welcome to nginx!</h1>
</body>
</html>
```

※ 실제 응답 중 주요 HTML 태그만 발췌하였다.

Nginx 기본 웹 페이지가 정상적으로 반환되었다.

## 15. 컨테이너 포트 매핑

```text
Host (localhost:8080)
        |
        v
Host Port 8080
        |
        v
Container Port 80
        |
        v
Nginx Web Server
```

호스트의 8080 포트로 접속하면 컨테이너 내부의
80 포트에서 실행 중인 Nginx 웹 서버로 연결된다.

0.0.0.0은 호스트의 모든 IPv4 인터페이스에
포트가 바인딩되어 있음을 의미한다.

외부 네트워크에서의 접속 가능 여부는 검증하지 않았다.
방화벽 설정은 강의 지침에 따라 변경하지 않았다.

## 16. 컨테이너 실행 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 이미지 다운로드 | PASS |
| 컨테이너 생성 | PASS |
| 컨테이너 실행 | PASS |
| 실행 중인 컨테이너 조회 | PASS |
| 전체 컨테이너 조회 | PASS |
| 포트 매핑 | PASS |
| 로컬 웹 서버 접속 | PASS |
| 외부 네트워크 접속 | 미검증 |

Podman을 이용한 Nginx 컨테이너 기반 웹 서비스
구축 및 로컬 접속 검증을 완료하였다.

## 17. 컨테이너 로그 조회

```bash
podman logs nginx-lab
```

### 주요 실행 결과

```text
/docker-entrypoint.sh: Configuration complete; ready for start up
[notice] using the "epoll" event method
[notice] nginx/1.31.10
[notice] start worker processes
[notice] start worker process 25
[notice] start worker process 26
[notice] start worker process 27
[notice] start worker process 28
```

HTTP 요청 처리 결과:

```text
"GET / HTTP/1.1" 200 896
```

### 확인 결과

- Nginx 초기 설정 완료
- Nginx 버전: 1.31.10
- 이벤트 처리 방식: epoll
- Worker Process: 4개
- HTTP GET 요청 처리 성공
- HTTP Status Code: 200

### 명령어 사용 목적

컨테이너 내부 애플리케이션의 실행 상태,
요청 처리 내역 및 오류 발생 여부를 확인한다.

운영 환경에서 서비스 장애 분석에 활용할 수 있다.

## 18. 컨테이너 상세 정보 조회

```bash
podman inspect nginx-lab
```

컨테이너의 상태, 이미지, 네트워크, 스토리지,
보안 정책 및 리소스 설정을 JSON 형식으로 조회한다.

### 18.1. 컨테이너 상태

| 항목 | 결과 |
| --- | --- |
| Name | nginx-lab |
| Status | running |
| Running | true |
| Paused | false |
| Restarting | false |
| OOMKilled | false |
| Dead | false |
| ExitCode | 0 |
| RestartCount | 0 |

컨테이너가 정상적으로 실행 중임을 확인하였다.

### 18.2. 이미지 및 런타임 정보

| 항목 | 결과 |
| --- | --- |
| ImageName | docker.io/library/nginx:alpine |
| Image ID | ad0c3809e9f9 |
| OCI Version | 1.2.1 |
| OCI Runtime | crun |
| Storage Driver | overlay |
| Entrypoint | /docker-entrypoint.sh |

이미지 Digest:

```text
sha256:7fc0fb4af7bf006aeb31aea88069976060f8f0a0a86b667126742cc17f4e31ae
```

Podman이 OCI 표준 런타임인 crun을 사용하여
컨테이너를 실행하는 것을 확인하였다.

Image ID는 로컬 이미지 식별자이며,
Image Digest는 이미지 매니페스트의 콘텐츠 식별자이다.

### 18.3. 네트워크 정보

| 항목 | 결과 |
| --- | --- |
| NetworkMode | pasta |
| HostIp | 0.0.0.0 |
| HostPort | 8080 |
| ContainerPort | 80/tcp |

포트 매핑:

```text
0.0.0.0:8080 -> 80/tcp
```

기본 bridge 네트워크가 존재하지만,
실제 컨테이너는 pasta 네트워크 모드로 실행되었다.

pasta는 Rootless 컨테이너의 네트워크 연결을
지원하는 방식이다.

### 18.4. 스토리지 정보

| 항목 | 결과 |
| --- | --- |
| GraphDriver | overlay |
| Mounts | 없음 |
| ReadonlyRootfs | false |

Overlay 파일시스템을 통해 이미지 계층과
컨테이너의 쓰기 가능 계층을 관리한다.

| Overlay 구성 | 설명 |
| --- | --- |
| LowerDir | 읽기 전용 이미지 계층 |
| UpperDir | 컨테이너의 변경사항 저장 계층 |
| MergedDir | 이미지와 변경사항이 통합된 계층 |
| WorkDir | Overlay 파일시스템 내부 작업 공간 |

현재 별도의 영속적 Volume은 마운트하지 않았다.

### 18.5. 보안 설정

| 항목 | 결과 |
| --- | --- |
| Rootless 실행 | 확인 |
| Privileged | false |
| SELinux Process Type | container_t |
| SELinux Mount Type | container_file_t |
| CapAdd | 없음 |
| CapDrop | 없음 |
| PidMode | private |
| CgroupMode | private |

일반 사용자 계정에서 컨테이너를 실행하였다.

SELinux 컨테이너 보안 레이블이 적용되어 있으며,
Privileged 모드는 사용하지 않았다.

### 18.6. 리소스 관리

| 항목 | 결과 |
| --- | --- |
| CgroupManager | systemd |
| CPU Quota | 0 |
| Memory | 0 |
| PidsLimit | 2048 |
| RLIMIT_NOFILE | 524288 |
| RestartPolicy | no |
| Log Driver | k8s-file |

컨테이너에 별도의 CPU 및 메모리 제한을
설정하지 않은 상태이다.

운영 환경에서는 서비스 특성에 맞게
CPU, Memory 및 Restart Policy를 설정할 필요가 있다.

## 19. 컨테이너 상세 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 컨테이너 로그 조회 | PASS |
| 컨테이너 상세 정보 조회 | PASS |
| Nginx Worker Process 확인 | PASS |
| HTTP 200 응답 확인 | PASS |
| OCI Runtime 확인 | PASS |
| Rootless 실행 확인 | PASS |
| SELinux 보안 레이블 확인 | PASS |
| Overlay Storage 확인 | PASS |
| pasta Network 확인 | PASS |
| Port Mapping 설정 확인 | PASS |
| 실시간 리소스 사용량 조회 | 미진행 |

Podman 컨테이너의 실행 상태뿐만 아니라
런타임, 네트워크, 스토리지, 보안 및
리소스 관리 설정을 확인하였다.