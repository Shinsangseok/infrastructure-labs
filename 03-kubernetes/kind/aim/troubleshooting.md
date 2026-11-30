# 오류 및 해결 기록

## Rootless 환경에서 네트워크 생성

일반 사용자 계정에서 먼저 `cnc-wearpoint` 네트워크를 생성하였다. Rootless 네트워크 ID는 `7e29060b53c3`이었다. 기존 AIM 이미지는 Rootful 환경에 존재했기 때문에 root 계정에서 이미지와 네트워크 목록을 확인하고 전용 네트워크를 다시 생성하였다. Rootless 네트워크는 삭제하지 않았다.

## 네트워크 중복 생성

```text
Error: network name cnc-wearpoint already used: network already exists
```

동일 이름의 네트워크를 두 번 생성하면서 발생하였다. `podman network ls`, `podman network inspect cnc-wearpoint`로 기존 설정을 확인하였다.

## MLflow 이미지 이름 혼용

기존 `aim/mlflow` 이미지가 Uvicorn 기반 Serving 이미지였다. `podman tag`로 `aim/serve` 태그를 추가하고, 팀 소스 업데이트 이후 MLflow 전용 이미지를 빌드하여 두 실행 프로그램을 구분하였다. [이미지 빌드](02-image-build.md) 참조.

## Git 명령어 오류

| 입력 오류 | 결과 | 올바른 명령 |
| --- | --- | --- |
| `gir reflog -5` | command not found | `git reflog -5` |
| `git log --onelien -1 origin/main` | unrecognized argument | `git log --oneline -1 origin/main` |
| `git branch --set-upstream=origin/main main` | option takes no value | `git branch --set-upstream-to=origin/main main` |

reflog 수정 명령의 실행 결과는 확인되지 않았다. 브랜치 커밋과 추적 대상은 다른 조회 결과로 정상 확인하였다.

## GitHub 인증 오류

```text
remote: Invalid username or token.
Password authentication is not supported for Git operations.
fatal: Authentication failed
```

Fine-grained PAT의 Repository access 및 Contents (Read and write) 권한을 확인하고 인증 재시도 후 `infra/personal` 브랜치 Push에 성공하였다. 최초 인증 실패의 정확한 원인까지는 확인하지 못하였다.

## PowerShell 한글 주석 출력 깨짐

기본 `Get-Content` 실행 시 네트워크 스크립트의 한글 주석이 깨져 보였다.

```powershell
Get-Content 03-kubernetes/kind/scripts/aim/03-create-network.sh -Encoding UTF8
git ls-files --eol -- 03-kubernetes/kind/scripts/aim/
```

UTF-8 지정 시 한글 주석이 정상 출력되었다. 기존 01, 02 스크립트는 Git 인덱스 및 Working Tree 모두 LF였다. 신규 03 스크립트는 당시 미등록 상태이므로 Git 등록 후 LF 여부를 확인해야 한다.

## 초기 설정 파일 검색 결과 없음

초기 `find` 명령 결과가 비어 있었으나 `tree`에서 확인한 `compose.yaml`, `nginx.conf` 등을 직접 조회하였다. 검색 결과가 비어 있었던 정확한 원인은 확인하지 못하였다.
