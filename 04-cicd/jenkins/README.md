# Jenkins 실습 및 기술 분석

## 실습 목적

Jenkins와 Buildah를 활용한 컨테이너 이미지 빌드 환경을 구축하고,
스토리지 구성 및 빌드 성능을 검증한다.

## 01. Jenkins Buildah 스토리지 성능 개선

기존 CI/CD 아키텍처를 유지하면서 이미지 빌드 과정에서
발생하는 스토리지 I/O 병목을 분석하고 개선한 실습이다.

### 실습 결과

| 측정 항목 | 결과 |
| --- | ---: |
| 전체 빌드 실험 | 6회 성공 |
| 평균 빌드 시간 단축 | 33.53% |
| 동일 Python 패키지 기준 시간 단축 | 28.18% |
| 고부하 I/O Wait 샘플 비율 감소 | 73.62% |

![빌드 성능 비교](images/build-time-average.png)

### 상세 문서

| 문서 | 주요 내용 |
| --- | --- |
| [기술 가이드](jenkins-buildah-technical-guide.md) | 기술 원리, 도구별 역할 및 선정 이유 |
| [성능 검증 리포트](jenkins-buildah-storage-benchmark.md) | 문제 분석, 스토리지 구성 비교 및 성능 측정 결과 |
| [실험 재현 가이드](jenkins-buildah-benchmark-reproduce.md) | 환경 구축 명령어 및 검증 절차 |
| [실험 데이터](benchmark-results.csv) | 전체 성능 측정 원본 수치 |

위 수치는 개별 Serving 이미지 벤치마크에 한정되며 전체 CI Pipeline 성능 개선율이 아니다.

## 02. 실제 Jenkins Agent 적용 및 장애 분석 (2026-12-03)

| 문서 | 주요 내용 |
| --- | --- |
| [Native Agent 검증](jenkins-native-agent-validation.md) | 독립 Agent 구축, 5종 이미지 빌드 및 Push 검증 |
| [Pipeline 측정 데이터](pipeline-validation-results.csv) | FUSE #7, Native #1/#2/#3 기록 |
| [스토리지 I/O 분석](jenkins-storage-io-analysis.md) | I/O Wait 및 디스크 측정, 후속 실험 계획 |
| [Zot Blob 업로드 장애 분석](../zot/zot-blob-upload-timeout.md) | 60초 I/O Timeout 확인, 설정 변경 및 검증 |
| [Zot 내부 네트워크 검증](../zot/zot-internal-network.md) | 내부 API 연결 확인 및 후속 비교 계획 |

### 진행 상태

- [x] 기존 스토리지 병목 분석
- [x] Native Overlay 및 Bind Mount 검증
- [x] Serving 이미지 빌드 성능 비교
- [x] 실제 Jenkins Agent 적용 (별도 검증 노드)
- [x] Native Pipeline 5종 이미지 빌드 검증
- [x] Zot Push 장애의 직접 원인 확인 및 Timeout 설정 적용
- [x] 재시작 후 기존 이미지 보존 및 대용량 Push 재검증
- [x] Native #3 전체 이미지 Build/Push 및 OCI 검증
- [ ] Podman Pod 구성 및 Kubernetes 자동 배포
- [ ] 동일 조건 전체 Pipeline 성능 비교 (보류)
- [ ] 스토리지 분리 및 캐시 최적화

본 문서는 개인 실습 환경의 중간 측정 결과이며,
전체 CI Pipeline의 성능 개선이나 운영 적용 완료를 의미하지 않는다.
