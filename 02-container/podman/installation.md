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