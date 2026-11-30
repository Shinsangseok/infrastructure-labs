# Podman 설치 실습

- 실습일: 2026-11-30
- 환경: EL9 계열 Linux, 일반 사용자
- 상태: Podman 설치 완료, 자동완성 설치 및 실행 검증 대기

## 실행 기록 (시간순)

| 순서 | 명령어 | 결과 |
| --- | --- | --- |
| 1 | `ls` | 출력 없음 |
| 2 | `dnf search docker podman` | podman-docker, podman-compose 검색 성공; 저장소 중복 및 캐시 권한 경고 |
| 3 | `dnf install -y podman-docker podman-compose podman-tui` | 관리자 권한 부족으로 실패 |
| 4 | `getenforce` | Enforcing |
| 5 | `dnf install bash-completion -y` | 관리자 권한 부족으로 실패 |
| 6 | `sudo dnf install -y podman-docker podman-compose podman-tui` | Complete! (안내한 sudo 명령에 이어 제출된 설치 결과 기준) |

## 설치 결과

| 패키지 | 버전 |
| --- | --- |
| podman | 5.8.5-3.el9_9 |
| podman-docker | 5.8.5-3.el9_9 |
| podman-compose | 1.5.0-2.el9 |
| podman-tui | 1.11.1-1.el9 |
| netavark | 1.17.2-3.el9 |
| crun | 1.29.1-1.el9 |

SELinux 정책 패키지 selinux-policy 및 selinux-policy-targeted가 38.1.86-1.el9로 업데이트되었다.

## 다음 단계 (미실행)

```bash
sudo dnf install bash-completion -y
source /etc/profile
complete -rp | grep podman
podman --version
podman pod ls
podman container ls
podman volume ls
podman network ls
docker ps
```

방화벽 설정은 강의 지침에 따라 제외한다. Docker 데몬 시작 명령은 실행하지 않았다.

[오류 및 해결 과정](troubleshooting.md)
