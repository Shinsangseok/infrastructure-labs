# Podman Troubleshooting

## 1. 패키지 설치 권한 오류

### 실행 명령어

```bash
dnf install -y podman-docker podman-compose podman-tui
dnf install bash-completion -y
```

### 오류 메시지

```text
Failed to store expired repos cache:
[Errno 13] Permission denied:
'/var/cache/dnf/expired_repos.json'

Error: This command has to be run with superuser
privileges (under the root user on most systems).
```

### 발생 원인

일반 사용자 계정에서 관리자 권한이 필요한
시스템 패키지 설치 명령어를 실행하였다.

### 해결 방법

sudo를 사용하여 관리자 권한으로 실행한다.

```bash
sudo dnf install -y podman-docker podman-compose podman-tui
```

### 해결 결과

- Podman 패키지 설치 성공
- Bash 자동완성 패키지는 재설치 필요

## 2. DNF 저장소 중복 설정 경고

### 오류 메시지

```text
Repository baseos is listed more than once in the configuration
Repository appstream is listed more than once in the configuration
Repository extras is listed more than once in the configuration
```

### 발생 원인

DNF 저장소 설정에 동일한 Repository ID가
중복 등록된 것으로 추정된다.

### 조치 사항

- 패키지 설치는 정상적으로 완료됨
- 교육용 실습 서버이므로 기존 설정을 임의로 변경하지 않음
- 저장소 중복 경고 해결 여부는 미확인