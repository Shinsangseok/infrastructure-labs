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

### 진행 상태

- [x] 기존 스토리지 병목 분석
- [x] Native Overlay 및 Bind Mount 검증
- [x] Serving 이미지 빌드 성능 비교
- [ ] 실제 Jenkins Agent 적용
- [ ] 전체 CI Pipeline 재검증

본 문서는 개인 실습 환경의 측정 결과이며,
전체 CI Pipeline의 성능 개선이나 운영 적용 완료를 의미하지 않는다.
