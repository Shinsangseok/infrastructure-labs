# Git 리포지토리 관리

팀 프로젝트와 개인 인프라 작업을 분리하기 위해 Fork를 생성하였다.

| Remote | Repository |
| --- | --- |
| upstream | Goodee-AIM/vanilla-3tier-arch |
| origin | Shinsangseok/cnc-wearpoint-infrastructure |

## Remote 및 브랜치 구성

```bash
git remote -v
git status
git branch -avv
git remote rename origin upstream
git remote add origin https://github.com/Shinsangseok/cnc-wearpoint-infrastructure.git
git fetch origin
git branch --set-upstream-to=origin/main main
git switch -c infra/personal
git push -u origin infra/personal
```

GitHub HTTPS 인증 오류가 발생하였으나 Fine-grained PAT 권한 확인 및 재시도 후 Push에 성공하였다. 실제 토큰 값은 기록하지 않는다.

```bash
git remote -v
git branch -vv
git status
```

| Branch | Commit | Tracking Branch |
| --- | --- | --- |
| main | 6221348 | origin/main |
| infra/personal | 6221348 | origin/infra/personal |

확인 시점에 두 브랜치는 동일한 커밋을 가리켰으며 Working Tree는 Clean이었다. 팀 main도 해당 커밋으로 확인되었다.

## 관리 방향

개인 main은 팀 소스 동기화 전용이며 개인 인프라는 `infra/personal`에서 작업한다. 팀 main의 새 변경 사항을 개인 작업 브랜치에 병합할 때 충돌이 발생할 수 있다. 이번 작업에서는 팀 리포지토리에 Push하지 않았다.
