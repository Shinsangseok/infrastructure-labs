# Jenkins → Zot 내부 네트워크 연결 검증

## 배경

외부 HTTPS 주소는 실습 플랫폼의 중간 전달 경로를 사용한다. Registry 로그의 `X-Forwarded-Proto=https`, `X-Forwarded-Port=443` 등으로 전달 헤더가 확인됐다. 내부 연결을 이용하면 중간 전달 경로를 줄일 수 있으나 성능 및 장애 개선 효과는 별도 측정이 필요하다.

```mermaid
flowchart LR
    J[Jenkins Native Agent] -->|기존 HTTPS 443| P[실습 플랫폼 Proxy]
    P --> Z[Zot Registry 5000]
    J -. 내부 HTTP 5000 API 검증 .-> Z
```

## 실습 결과 (2026-12-03)

| 항목 | 결과 |
| --- | --- |
| Jenkins 호스트에서 Registry 내부 IP 라우팅 | 내부 NIC 직접 경로 확인 |
| Jenkins 호스트 → 내부 Registry `/v2/` | HTTP 200 |
| Native Agent → 내부 Registry `/v2/` | HTTP 200 |
| 내부 경로 대용량 Push | Serving 단독 Push PASS (5m 29.936s) |
| Jenkins Registry 주소 전환 | 미적용 |

실습에서 `curl --noproxy '*'`를 사용해 클라이언트 HTTP 프록시 환경변수의 영향을 배제했다. 공개 문서에는 실제 IP 및 외부 접속 주소를 기재하지 않는다.

```bash
# REGISTRY_INTERNAL_IP는 허가받은 실습 서버의 내부 주소로 지정
ip route get "$REGISTRY_INTERNAL_IP"
curl --noproxy '*' -fsS --max-time 5 \
    "http://${REGISTRY_INTERNAL_IP}:5000/v2/"
podman exec buildah-agent-native \
    curl --noproxy '*' -fsS --max-time 5 \
    "http://${REGISTRY_INTERNAL_IP}:5000/v2/"
```

## 후속 검증

내부 경로 Serving 단독 Push와 기존 HTTPS 경로 Native #3 전체 Pipeline 검증에 성공했다. 동일 조건의 전송 성능 비교는 후속 최적화 단계로 보류한다. 이미 존재하는 Blob의 deduplication 결과를 전송 성능 개선으로 계산하지 않는다. 실제 운영/폐쇄망에서는 내부 DNS, TLS, 인증, 네트워크 접근 제어를 적용해야 한다. HTTP 200 검증은 운영용 평문 전송을 권장하는 의미가 아니다.

현재 체크포인트: `ZOT_INTERNAL_API_PASS`, `ZOT_INTERNAL_PUSH_PASS`.
