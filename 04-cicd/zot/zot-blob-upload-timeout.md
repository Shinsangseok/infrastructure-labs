# Zot 대용량 Blob 업로드 장애 분석 및 설정 개선

> 2026-12-03 / STEP 66-5H~66-5T. 설정 변경 및 전체 이미지 Push 재검증 완료.

## 1. 장애 현상

Jenkins Native #2의 5개 OCI 이미지 빌드는 성공했다. Registry 전송에서 database와 mlflow는 성공했으나 serve의 Blob PATCH에서 실패해 app/frontend 전송은 실행되지 않았다. 전체 Job은 33m 23.102s로 실패했으며 45분 Pipeline 제한 시간에 도달한 것이 아니다.

```text
Buildah: writing blob: Patch "https://<REGISTRY>/v2/lab/serve/blobs/uploads/<UPLOAD_ID>": ... write: broken pipe
Exit code: 125
```

기존 FUSE #7은 5종 Push 성공. Native #2에서 성공한 2종은 태그 및 digest Manifest 조회 성공, 응답 본문 SHA256도 검증했다. 실패한 serve/app/frontend의 신규 태그는 404였다. Blob digest는 압축 전후 달라질 수 있어 빌드 로그의 digest로 조회한 404만으로 모든 Blob의 저장 실패를 단정하지 않았다. 기존 정상 serve Manifest 기준 실제 Blob 조회는 HTTP 200이었다. 기존 정상 serve의 최대 압축 레이어는 약 510 MiB(534,639,379 bytes)였으나 Native 실패 레이어 크기와 동일하다고 단정할 수 없다.

## 2. 서버 로그 대조

| 시각 (UTC, 2026-12-03) | 관찰 |
| --- | --- |
| 04:22:52~04:23:09 | serve 일부 Blob PATCH 202, PUT 201 |
| 04:27:03 | 신규 업로드 POST 202 및 일부 Blob PUT 201 |
| 04:28:03 | Zot PATCH 본문 읽기 I/O timeout, HTTP 500, latency 1m0s |
| 04:28:03 | Jenkins broken pipe, 동일 업로드 UUID 확인 |

핵심 로그(접속정보 및 UUID 제거):

```text
level=error message="unexpected error, removing .uploads/ files"
error="read tcp <ZOT>:5000-><PEER>:<PORT>: i/o timeout"
method=PATCH path=/v2/lab/serve/blobs/uploads/<UPLOAD_ID>
statusCode=500 latency=1m0s
```

서버가 요청 본문을 읽는 과정에서 60초 timeout을 반환한 것이 직접 장애 원인이다. 왜 60초 내에 본문을 읽지 못했는지(전송 속도, 압축, 스토리지, 중간 Proxy 등)의 기여도는 미확정이다. 이미지 전체 전송 시간이 약 5분이었다는 이유만으로 300초 Proxy timeout을 단정하지 않는다.

## 3. 환경 확인

| 항목 | 관찰 |
| --- | --- |
| Zot 버전 | v2.1.23, Distribution Spec 1.1.1 |
| 컨테이너 | `zot-registry`, 별도 중지된 백업 컨테이너 보존 |
| 서비스 | 포트 5000, 외부 HTTPS 경로에서 X-Forwarded 헤더 확인 |
| 저장소 | `zot_data` named volume → `/var/lib/registry` |
| 실행 파일 | `/usr/local/bin/zot-linux-amd64` |
| 설정 파일 | `/etc/zot/config.json` (별도 설정 Bind Mount 없음) |
| Read/Write Timeout | 기존 설정에 명시 없음 |
| 리소스 | 디스크 여유 27 GiB, 사용률 26%, inode 1%, 가용 RAM 3.3 GiB |
| 컨테이너 상태 | 당시 running, OOMKilled=false, RestartCount=0 |

리소스 수치는 장애 이후 조회이며 장애 순간의 I/O 지연을 배제하지는 않는다. 최소 이미지에 `cat`이 없어 `podman exec ... cat`이 실패했고, 실행 파일명도 `zot`가 아니었다. 실제 바이너리 경로와 `podman cp`로 해결했다.

## 4. 변경 및 안전 절차

기존 기본값 60초에 대응해 Read/Write Timeout 각각 600초를 실습 후보로 선정했다. 600초는 검증용 값이며 모든 운영 환경의 권장값은 아니다. 기존 외부 Registry 주소와 Zot 이미지 버전은 유지했다.

기존 JSON의 `http` 객체에 두 필드만 병합:

```json
{
  "readTimeout": "600s",
  "writeTimeout": "600s"
}
```

| 단계 | 결과 |
| --- | --- |
| 원본 config 추출, 권한 0600, SHA256 기록 | PASS |
| 후보 config 생성, 원본 및 후보 SHA256 검사 | PASS |
| 동일 이미지·network none·기존 Volume 미연결 상태에서 `verify` | PASS |
| JSON 비교: Timeout 외 변경 없음 | PASS |
| 컨테이너/Volume inspect 백업 | PASS |
| 개인 실습 서버 확인, 활성 연결 및 최근 요청 확인 | PASS |
| 동일 컨테이너 중지 → 후보 파일 복사 → cmp → start | PASS |
| 재시작 후 `/v2/` API | HTTP 200 (초기 연결 거절 후 재시도 성공) |

검증 중 기존 `mgmt` extension 설정이 무시된다는 경고가 있었으나 이번 변경 범위에 포함하지 않았다. 설정은 컨테이너 쓰기 레이어에 반영되어 재시작에는 유지되지만 재생성에는 유실될 수 있다. 추후 읽기 전용 Bind Mount 등으로 영속화한다.

### 검증 명령 예시

```bash
podman exec zot-registry /usr/local/bin/zot-linux-amd64 --version
podman inspect zot-registry --format 'Path={{.Path}} Args={{json .Args}}'
curl -fsS --max-time 5 http://127.0.0.1:5000/v2/
```

실제 백업에는 원본/후보 config 및 inspect JSON이 있다. 인증정보 노출 방지를 위해 원본 파일과 raw 로그는 공개 리포지토리에 포함하지 않는다. 이는 설정 백업이며 Volume 데이터 전체 백업은 아니다.

### 복구 계획

실패 시 작업 중인 Push가 없는지 확인하고 같은 컨테이너를 중지한 뒤 보관한 원본 config를 복사, 재시작 및 API 확인을 수행한다. 컨테이너/Volume 삭제나 이미지 재다운로드는 필요하지 않다. 이번에는 적용 결과가 정상으로 복구를 실행하지 않았다.

## 5. 재검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 기존 database/mlflow Manifest Digest | 변경 없음 |
| 내부 경로 Serving 단독 Push | PASS (5m 29.936s) |
| Serving Manifest 및 Config Digest | PASS |
| Serving Blob 존재 확인 | 9/9 PASS |
| 기존 도메인 Native #3 Pipeline | SUCCESS |
| 전체 OCI Manifest 및 Blob 검증 | 5/5, 46/46 PASS |
| 불필요한 테스트 이미지 | 3개 삭제 |

Timeout 변경 이후 기존 도메인에서도 전체 이미지 전송에
성공했다. 다만 캐시와 기존 Blob 재사용 조건이 달라
Timeout 변경만의 효과를 독립적으로 입증한 것은 아니다.

실제 이미지 Pull 및 서비스 실행은 후속 배포 단계에서 검증한다.
설정 파일 영속화와 운영용 TLS/인증 구성도 후속 과제로 유지한다.

현재 체크포인트: `ZOT_TIMEOUT_CONFIG_APPLY_PASS`,
`SERVING_PUSH_RETEST_PASS`,
`ZOT_POST_SERVING_PRESERVATION_PASS`,
`ZOT_NATIVE_BUILD_3_IMAGE_SET_PASS`.
