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

## 20. 컨테이너 포트 매핑 조회

```bash
podman port nginx-lab
```

### 실행 결과

```text
80/tcp -> 0.0.0.0:8080
```

### 결과 분석

- 컨테이너 포트: 80/tcp
- 호스트 포트: 8080
- 바인딩 주소: 0.0.0.0

호스트의 모든 IPv4 인터페이스에 8080 포트가
바인딩되어 있으며, 컨테이너의 80 포트로 연결된다.

외부 네트워크에서의 접근 가능 여부는 별도로 검증하지 않았다.

## 21. 컨테이너 리소스 사용량 조회

```bash
podman stats --no-stream nginx-lab
```

### 명령어 옵션 설명

| 옵션 | 설명 |
| --- | --- |
| stats | 컨테이너 리소스 사용량 조회 |
| --no-stream | 지속적으로 갱신하지 않고 현재 상태를 한 번 출력 |
| nginx-lab | 조회할 컨테이너 이름 |

### 실행 결과

| 항목 | 결과 |
| --- | --- |
| Container ID | c2a68ea96d2e |
| Name | nginx-lab |
| CPU Usage | 0.05% |
| Memory Usage | 4.854 MB |
| Memory Limit | 8.322 GB |
| Memory Usage Percent | 0.06% |
| Network I/O | 378 B / 962 B |
| Block I/O | 0 B / 0 B |
| PIDS | 5 |
| CPU Time | 161.681 ms |
| Average CPU Usage | 0.05% |

### 리소스 항목 설명

| 항목 | 설명 |
| --- | --- |
| CPU % | CPU 사용률 |
| MEM USAGE | 현재 메모리 사용량 |
| MEM LIMIT | 표시된 메모리 사용 한도 |
| MEM % | 메모리 한도 대비 사용률 |
| NET IO | 네트워크 수신 및 송신량 |
| BLOCK IO | 블록 장치 읽기 및 쓰기량 |
| PIDS | 프로세스 및 스레드 수 |
| CPU TIME | 누적 CPU 사용 시간 |
| AVG CPU % | 평균 CPU 사용률 |

### 확인 결과

- CPU 사용률: 0.05%
- 메모리 사용량: 4.854 MB
- 메모리 사용률: 0.06%
- 별도 CPU 및 메모리 제한 미설정
- 리소스 사용량 조회 정상

실습 시점에는 CPU 및 메모리 사용량이 낮았다.
별도의 부하 테스트는 수행하지 않았다.

## 22. 컨테이너 모니터링 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 컨테이너 로그 조회 | PASS |
| 컨테이너 상세 정보 조회 | PASS |
| 포트 매핑 조회 | PASS |
| CPU 사용량 조회 | PASS |
| 메모리 사용량 조회 | PASS |
| 네트워크 I/O 조회 | PASS |
| Block I/O 조회 | PASS |
| PIDS 조회 | PASS |

Podman의 기본 명령어를 활용하여
컨테이너 상태 및 리소스 사용량을 확인하였다.

## 23. 컨테이너 내부 접속

```bash
podman exec -it nginx-lab /bin/sh
```

### 명령어 옵션 설명

| 옵션 | 설명 |
| --- | --- |
| exec | 실행 중인 컨테이너 내부에서 명령어 실행 |
| -i | 표준 입력 유지 |
| -t | 가상 터미널 할당 |
| nginx-lab | 대상 컨테이너 이름 |
| /bin/sh | 셸 실행 |

Alpine Linux 기반 이미지이므로 /bin/sh를 사용하였다.

## 24. 컨테이너 내부 사용자 확인

```bash
whoami
```

실행 결과:

```text
root
```

컨테이너 내부에서는 root 사용자로 표시된다.

Rootless Podman은 User Namespace를 사용하므로
컨테이너 내부의 root 권한과 호스트의 root 권한은 다르다.

## 25. 현재 작업 디렉터리 확인

```bash
pwd
```

실행 결과:

```text
/
```

컨테이너 내부의 루트 디렉터리에서
작업하고 있음을 확인하였다.

## 26. 컨테이너 내부 파일시스템 조회

```bash
ls
```

실행 결과:

```text
bin                   home                  proc                  sys
dev                   lib                   root                  tmp
docker-entrypoint.d   media                 run                   usr
docker-entrypoint.sh  mnt                   sbin                  var
etc                   opt                   srv
```

### 주요 디렉터리 설명

| 디렉터리 | 역할 |
| --- | --- |
| /bin | 기본 실행 명령어 |
| /etc | 시스템 및 애플리케이션 설정 |
| /usr | 프로그램 및 라이브러리 |
| /var | 로그 및 가변 데이터 |
| /proc | 프로세스 및 커널 정보 |
| /sys | 커널 및 장치 정보 |
| /tmp | 임시 파일 |
| /root | root 사용자 홈 디렉터리 |

## 27. 컨테이너 운영체제 확인

```bash
cat /etc/os-release
```

실행 결과:

```text
NAME="Alpine Linux"
ID=alpine
VERSION_ID=3.24.4
PRETTY_NAME="Alpine Linux v3.24"
HOME_URL="https://alpinelinux.org/"
BUG_REPORT_URL="https://gitlab.alpinelinux.org/alpine/aports/-/issues"
```

호스트 운영체제는 EL9 계열이지만,
컨테이너의 사용자 공간은 Alpine Linux로 구성되어 있다.

컨테이너는 호스트와 Linux 커널을 공유한다.

## 28. Nginx 버전 확인

```bash
nginx -v
```

실행 결과:

```text
nginx version: nginx/1.31.10
```

Nginx 버전을 정상적으로 확인하였다.

## 29. Nginx 설정 파일 조회

```bash
cat /etc/nginx/nginx.conf
```

### 실행 결과

```nginx
user nginx;
worker_processes auto;

error_log /var/log/nginx/error.log notice;
pid /run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;

    sendfile on;
    #tcp_nopush on;

    keepalive_timeout 65;

    #gzip on;

    include /etc/nginx/conf.d/*.conf;
}
```

### 주요 설정 설명

| 설정 | 설명 |
| --- | --- |
| user nginx | Worker Process 실행 사용자 |
| worker_processes auto | Worker Process 수 자동 설정 |
| worker_connections 1024 | Worker당 최대 동시 연결 수 |
| error_log | 오류 로그 경로 |
| access_log | HTTP 요청 로그 경로 |
| sendfile on | 효율적인 파일 전송 활성화 |
| keepalive_timeout 65 | HTTP 지속 연결 유지 시간 |
| include | 외부 설정 파일 포함 |

Nginx의 기본 설정 파일을 조회하였으며,
설정 변경은 수행하지 않았다.

## 30. Nginx 웹 콘텐츠 조회

```bash
ls /usr/share/nginx/html
```

실행 결과:

```text
50x.html    index.html
```

| 파일 | 설명 |
| --- | --- |
| index.html | Nginx 기본 웹 페이지 |
| 50x.html | 서버 오류 발생 시 사용하는 페이지 |

## 31. 컨테이너 내부 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 컨테이너 내부 접속 | PASS |
| 사용자 확인 | PASS |
| 작업 디렉터리 확인 | PASS |
| 파일시스템 조회 | PASS |
| 운영체제 확인 | PASS |
| Nginx 버전 확인 | PASS |
| Nginx 설정 조회 | PASS |
| 웹 콘텐츠 확인 | PASS |

컨테이너 내부 환경 및 Nginx 설정 구조를 확인하였다.
설정 파일 및 웹 콘텐츠는 변경하지 않았다.

## 32. 컨테이너 내부 셸 종료

```bash
exit
```

컨테이너 내부 셸에서 호스트 환경으로 복귀하였다.

```bash
podman ps
```

실행 결과:

| 항목 | 결과 |
| --- | --- |
| Container ID | c2a68ea96d2e |
| Name | nginx-lab |
| Status | Up 8 minutes |
| Ports | 0.0.0.0:8080->80/tcp |

exec 명령어로 실행한 셸을 종료하더라도
Nginx 컨테이너는 계속 실행되는 것을 확인하였다.

## 33. 컨테이너 중지

```bash
podman stop nginx-lab
```

실행 결과:

```text
nginx-lab
```

실행 중인 컨테이너를 중지하였다.

## 34. 컨테이너 중지 상태 확인

```bash
podman ps
```

실행 결과: 실행 중인 컨테이너 없음.

```bash
podman ps -a
```

실행 결과:

| 항목 | 결과 |
| --- | --- |
| Container ID | c2a68ea96d2e |
| Name | nginx-lab |
| Status | Exited (0) |

Exited (0)은 컨테이너 프로세스가 정상적으로
종료되었음을 의미한다.

stop은 컨테이너를 삭제하지 않고 실행만 중지한다.

## 35. 중지된 컨테이너 시작

```bash
podman start nginx-lab
```

실행 결과:

```text
nginx-lab
```

```bash
podman ps
```

실행 결과:

| 항목 | 결과 |
| --- | --- |
| Container ID | c2a68ea96d2e |
| Name | nginx-lab |
| Status | Up 3 seconds |
| Ports | 0.0.0.0:8080->80/tcp |

기존 컨테이너 ID와 포트 매핑을 유지하면서
컨테이너가 다시 실행되는 것을 확인하였다.

## 36. 서비스 정상 동작 확인

```bash
curl -I http://localhost:8080
```

-I 옵션은 HTTP HEAD 요청을 통해
응답 헤더를 조회한다.

### 실행 결과

```text
HTTP/1.1 200 OK
Server: nginx/1.31.10
Date: Mon, 30 Nov 2026 01:26:25 GMT
Content-Type: text/html
Content-Length: 896
Last-Modified: Thu, 19 Nov 2026 19:39:06 GMT
Connection: keep-alive
ETag: "6aff505a-380"
Accept-Ranges: bytes
```

### 주요 HTTP 응답 헤더

| 항목 | 설명 |
| --- | --- |
| HTTP/1.1 200 OK | HTTP 요청 성공 |
| Server | 웹 서버 정보 |
| Content-Type | 콘텐츠 유형 |
| Content-Length | 응답 콘텐츠 크기 |
| Last-Modified | 콘텐츠 최종 수정 시각 |
| Connection | 연결 유지 방식 |
| ETag | 콘텐츠 버전 식별자 |
| Accept-Ranges | 범위 요청 지원 여부 |

컨테이너 시작 이후 Nginx 서비스가
정상적으로 동작하는 것을 확인하였다.

## 37. 컨테이너 재시작

```bash
podman restart nginx-lab
```

실행 결과:

```text
nginx-lab
```

```bash
podman ps
```

실행 결과:

| 항목 | 결과 |
| --- | --- |
| Container ID | c2a68ea96d2e |
| Name | nginx-lab |
| Status | Up 5 seconds |
| Ports | 0.0.0.0:8080->80/tcp |

컨테이너를 재시작한 후에도 기존 Container ID가
유지되는 것을 확인하였다.

## 38. 컨테이너 생명주기 명령어 비교

| 명령어 | 설명 | 기존 컨테이너 ID |
| --- | --- | --- |
| podman run | 새로운 컨테이너 생성 및 실행 | 신규 생성 |
| podman exec | 실행 중인 컨테이너에서 명령어 실행 | 유지 |
| podman stop | 컨테이너 중지 | 유지 |
| podman start | 중지된 컨테이너 시작 | 유지 |
| podman restart | 컨테이너 재시작 | 유지 |
| podman rm | 컨테이너 삭제 | 제거 |

## 39. 컨테이너 생명주기 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 컨테이너 내부 셸 종료 | PASS |
| 셸 종료 후 서비스 유지 | PASS |
| 컨테이너 중지 | PASS |
| 정상 종료 코드 확인 | PASS |
| 컨테이너 시작 | PASS |
| 시작 후 HTTP 200 응답 | PASS |
| 컨테이너 재시작 | PASS |
| Container ID 유지 | PASS |
| 재시작 후 HTTP 응답 | 미검증 |
| 컨테이너 삭제 | 미진행 |

컨테이너 생명주기 관리 명령어를 실습하였다.
기존 컨테이너와 이미지는 삭제하지 않았다.

## 40. 컨테이너 실시간 로그 모니터링

```bash
podman logs -f nginx-lab
```

### 명령어 옵션 설명

- logs: 컨테이너 로그 조회
- -f: 새로운 로그가 발생할 때 지속적으로 출력
- nginx-lab: 모니터링 대상 컨테이너

## 41. Graceful Shutdown 확인

### 주요 로그

```text
signal 3 (SIGQUIT) received, shutting down
gracefully shutting down
worker process 25 exited with code 0
worker process 26 exited with code 0
worker process 27 exited with code 0
worker process 28 exited with code 0
```

Nginx가 종료 신호를 수신한 후
Worker Process를 정상적으로 종료하였다.

Graceful Shutdown은 기존 요청 처리를 마무리할 수 있도록
서비스를 정상적으로 종료하는 방식이다.

## 42. 컨테이너 생명주기 로그 분석

| 시각 (UTC) | 이벤트 | 결과 |
| --- | --- | --- |
| 01:17:37 | Nginx 최초 실행 | 성공 |
| 01:17:58 | HTTP GET 요청 | 200 |
| 01:26:02 | Nginx 중지 | 정상 종료 |
| 01:26:11 | Nginx 시작 | 성공 |
| 01:26:25 | HTTP HEAD 요청 | 200 |
| 01:26:34 | Nginx 재시작 | 정상 종료 및 실행 |

## 43. 실시간 로그 조회 검증

| 검증 항목 | 결과 |
| --- | --- |
| 로그 Follow 모드 실행 | PASS |
| Nginx 시작 로그 확인 | PASS |
| Graceful Shutdown 확인 | PASS |
| Worker Process 정상 종료 | PASS |
| HTTP GET 200 확인 | PASS |
| HTTP HEAD 200 확인 | PASS |
| 컨테이너 재시작 로그 확인 | PASS |
| 신규 요청 실시간 로그 출력 | 미검증 |