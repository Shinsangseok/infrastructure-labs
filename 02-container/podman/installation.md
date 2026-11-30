# Podman 설치 실습

## 1. 실습 환경

- 실습 일자: 2026-11-30
- 운영체제: Enterprise Linux 9 계열
- 패키지 관리자: DNF
- 컨테이너 엔진: Podman
- SELinux: Enforcing

## 2. 현재 디렉터리 확인

```bash
ls
```

실행 결과: 출력 없음

## 3. 패키지 검색

```bash
dnf search docker podman
```

검색 결과:

- podman-docker: Docker CLI 호환 패키지
- podman-compose: Compose 기반 컨테이너 관리 도구

## 4. Podman 관련 패키지 설치 시도

```bash
dnf install -y podman-docker podman-compose podman-tui
```

실행 결과: 관리자 권한 부족으로 설치 실패

## 5. SELinux 상태 확인

```bash
getenforce
```

실행 결과:

```text
Enforcing
```

SELinux 보안 정책이 활성화된 상태임을 확인하였다.

## 6. Bash 자동완성 패키지 설치 시도

```bash
dnf install bash-completion -y
```

실행 결과: 관리자 권한 부족으로 설치 실패

## 7. 관리자 권한으로 Podman 재설치

```bash
sudo dnf install -y podman-docker podman-compose podman-tui
```

실행 결과:

```text
Complete!
```

Podman 관련 패키지 설치 완료.

## 8. 설치된 주요 패키지

| 패키지 | 버전 | 역할 |
| --- | --- | --- |
| podman | 5.8.5 | 컨테이너 엔진 |
| podman-docker | 5.8.5 | Docker CLI 호환 |
| podman-compose | 1.5.0 | 다중 컨테이너 관리 |
| podman-tui | 1.11.1 | 터미널 기반 관리 인터페이스 |
| crun | 1.29.1 | OCI 컨테이너 런타임 |
| netavark | 1.17.2 | 컨테이너 네트워크 관리 |
| aardvark-dns | 1.17.1 | 컨테이너 DNS |
| conmon | 2.2.1 | 컨테이너 프로세스 모니터링 |
| fuse-overlayfs | 1.17 | 컨테이너 파일시스템 지원 |
| container-selinux | 2.250.0 | 컨테이너 SELinux 정책 |

## 9. 특이사항

- 강의 지침에 따라 방화벽 설정 생략
- SELinux Enforcing 상태 유지
- Docker 데몬 시작 명령어 생략
- Bash 자동완성 패키지 설치 재시도 필요
- Podman 실행 검증 필요

## 10. 환경 설정 적용

```bash
source /etc/profile
```

현재 셸에 시스템 환경 설정을 다시 적용하였다.

## 11. Bash 자동완성 확인

```bash
complete -rp | grep podman
```

실행 결과: 출력 없음

Podman 자동완성 등록 여부에 대한 추가 확인이 필요하다.

## 12. Podman 설치 버전 확인

```bash
podman --version
```

실행 결과:

```text
podman version 5.8.5
```

## 13. Podman Compose 버전 확인

```bash
podman-compose --version
```

실행 결과:

```text
podman-compose version 1.5.0
podman version 5.8.5
```

## 14. Docker CLI 호환 확인

```bash
docker --version
```

실행 결과:

```text
Emulate Docker CLI using podman.
Create /etc/containers/nodocker to quiet msg.
podman version 5.8.5
```

podman-docker 패키지를 통해 Docker CLI 명령어가
Podman으로 연결되는 것을 확인하였다.

Docker Engine을 별도로 설치하지 않고
Docker 호환 명령어를 사용할 수 있다.

## 15. 설치 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| Podman 설치 | PASS |
| Podman Compose 설치 | PASS |
| Docker CLI 호환 | PASS |
| SELinux 활성화 (설치 전 확인) | PASS |
| Bash 자동완성 | 확인 필요 |
| 컨테이너 실행 | 미검증 |
| 방화벽 설정 | 실습 지침에 따라 생략 |

## 16. Bash 자동완성 패키지 설치 여부 확인

```bash
rpm -q bash-completion
```

실행 결과:

```text
bash-completion-2.11-5.el9.noarch
```

### 명령어 설명

- rpm: RPM 패키지 관리 도구
- -q: 설치된 패키지 정보 조회(Query)
- bash-completion: Bash 명령어 자동완성 패키지

### 확인 결과

- 패키지 설치 여부: PASS
- 설치 버전: 2.11-5.el9
- 자동완성 기능 동작: 확인 필요
- 패키지 추가 설치 불필요

## 17. Bash 자동완성 설정 적용

```bash
podman
```

실행 결과: 제공된 로그에 별도 출력 없음.

```bash
source /usr/share/bash-completion/bash_completion
```

Bash 자동완성 설정을 현재 셸에 적용하였다.

- 설정 적용: 오류 없음
- 자동완성 기능 동작: 추가 확인 필요