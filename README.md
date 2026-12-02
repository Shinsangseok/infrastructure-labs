# Infrastructure Labs

Linux, Container, Kubernetes, CI/CD 기반의 인프라 기술을
학습하고 직접 구축 및 검증한 내용을 기록하는 저장소이다.

## 학습 및 실습 목차

| 구분 | 주요 내용 |
| --- | --- |
| [00. Technical Glossary](./00-glossary/README.md) | 분야별 인프라 기술 용어 및 개념 정리 |
| [01. Linux](./01-linux/) | Linux 시스템 및 운영 관리 |
| [02. Container](./02-container/) | Podman, 컨테이너 이미지 및 실행 환경 |
| [03. Kubernetes](./03-kubernetes/) | 컨테이너 오케스트레이션 및 클러스터 구축 |
| [04. CI/CD](./04-cicd/) | 빌드 및 배포 자동화, 성능 개선 |

## 주요 기술 검증 리포트

### Jenkins · Buildah 스토리지 성능 개선

기존 CI/CD 아키텍처를 유지하면서 컨테이너 이미지 빌드 과정의
스토리지 I/O 병목을 분석하고 개선 방안을 검증하였다.

| 검증 항목 | 결과 |
| --- | ---: |
| Serving 이미지 빌드 실험 | 6회 성공 |
| 평균 빌드 시간 | 11분 41초 → 7분 46초 |
| 전체 실험 평균 빌드 시간 단축 | 33.53% |
| 동일 Python 패키지 기준 시간 단축 | 28.18% |
| 높은 I/O Wait 샘플 비율 감소 | 73.62% |

![빌드 성능 비교](./04-cicd/jenkins/images/build-time-average.png)

- [Jenkins 실습 개요](./04-cicd/jenkins/README.md)
- [기술 가이드](./04-cicd/jenkins/jenkins-buildah-technical-guide.md)
- [성능 검증 리포트](./04-cicd/jenkins/jenkins-buildah-storage-benchmark.md)
- [실험 재현 가이드](./04-cicd/jenkins/jenkins-buildah-benchmark-reproduce.md)

현재 독립적인 Serving 이미지 성능 검증을 완료하였으며,
실제 Jenkins Agent 적용 및 전체 Pipeline 검증은 진행 예정이다.

## 기록 원칙

- 기술의 개념과 동작 원리를 이해한다.
- 도구의 선정 이유와 적용 목적을 기록한다.
- 실제 구축 과정과 명령어를 기록한다.
- 문제 발생 원인과 해결 방법을 분석한다.
- 성능 개선 효과는 측정 데이터로 검증한다.
- 실험 결과와 향후 검증 사항을 구분한다.
- 인증정보 및 내부 시스템 접속 정보는 공개하지 않는다.
