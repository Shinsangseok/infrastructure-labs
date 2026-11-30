# 실습 환경

| 항목 | 구성 |
| --- | --- |
| 실습 일자 | 2026-11-30 |
| 프로젝트 | vanilla-3tier-arch |
| Container Engine | Podman 5.8.5 |
| 실행 권한 | Rootful |
| CPU / Memory | 4 vCPU / 7.8 GiB |
| Image Tag | v0.5 |
| Compose | 미사용 |
| Private Registry | 미도입 |
| 소스 기준 커밋 | 6221348 |

## 초기 환경 확인

```bash
tree -L 2 .
tree -L 3 .
podman ps -a
podman system df
df -h /
ss -lntp
command -v openssl
```

초기 조회 시 Rootful 컨테이너와 Volume은 없었고 이미지 저장 공간은 4.885GB였다. 디스크는 전체 19G 중 12G가 사용 가능하였다. 이후 이미지 빌드에 따른 최신 사용량은 재확인하지 않았다.

22와 8080 포트는 사용 중이었으며 443, 8443, 3306, 8000, 8001은 조회 시점에 사용되지 않았다. 5000 포트는 당시 기록에서 확인되지 않았다. OpenSSL은 `/bin/openssl`에 존재하였다.

## 소스 및 초기 데이터 확인

```bash
git log --oneline -3
git status --short
find . -type f -name 'Containerfile*'
sha256sum database/init/01-schema.sql backend/sql/cnc/schema.sql
ls -lh ai/model/model.pth
```

초기 SQL 두 파일의 SHA-256 값이 동일하였으며, 모델 파일은 44M로 확인되었다. 이미지 내부 SQL 및 실제 DB 초기화, 모델 로딩은 아직 검증하지 않았다.

최신 커밋 `6221348`에서 Containerfile 이름 변경, Serving 코드 및 의존성 변경, MLflow 전용 Containerfile 추가를 확인하였다. 소스 버전과 실제 이미지 빌드 시점이 모두 일치한다고 단정하지 않는다.
