# Zot OCI Registry 실습

Jenkins/Buildah에서 생성한 OCI 이미지를 저장하고 전송하는 Registry의 장애 원인 분석 및 개선 기록이다.

| 문서 | 내용 |
| --- | --- |
| [Blob 업로드 Timeout 장애 분석](zot-blob-upload-timeout.md) | 클라이언트/서버 로그 대조, 설정 검증·적용 및 복구 계획 |
| [내부 네트워크 연결 검증](zot-internal-network.md) | 직접 연결 검증과 전송 경로 최적화 계획 |

- [x] 장애 직접 원인 확인
- [x] Timeout 후보 설정 검증 및 적용, API 정상 응답
- [x] 설정 적용 후 기존 Manifest/Digest 재검증
- [x] 대용량 Blob Push 및 전체 Pipeline 재검증
- [x] 내부 경로 Serving 단독 Push 검증
- [ ] 내부 통신 경로 전환 및 성능 비교

관련: [Jenkins Native Agent 검증](../jenkins/jenkins-native-agent-validation.md)
