# CI/CD 및 배포 자동화 기술 용어

## CI (Continuous Integration, 지속적 통합)

소스코드 변경을 자주 통합하고 자동으로 테스트 및 검증하는 방식이다.
컨테이너 기반 CI에서는 이미지 빌드, 보안 검사, 저장소 등록까지 수행하도록 구성할 수 있다.

## CD (Continuous Delivery / Continuous Deployment)

검증된 결과물을 배포 가능한 상태로 유지하거나 실제 환경에 자동 배포하는 방식이다.
Continuous Delivery는 배포를 준비하며 승인 절차를 둘 수 있고, Continuous Deployment는 검증을 통과한 변경을 자동 배포한다.

## Gitea

Git 저장소를 자체 서버에서 운영할 수 있는 오픈소스 소스코드 관리 도구이다.
폐쇄망 내부에서 소스코드 저장소와 Kubernetes 배포 설정 저장소를 관리할 수 있다.

## Tekton

Kubernetes 위에서 CI/CD 작업을 정의하고 실행하는 오픈소스 프레임워크이다.
Task와 Pipeline을 Kubernetes 사용자 정의 리소스로 관리하며, 일반 Task의 Step은 작업 Pod 내부에서 컨테이너로 실행된다.

### Tekton 주요 구성 요소

| 용어 | 의미 |
| --- | --- |
| Step | 테스트나 빌드 명령 등 Task 내부의 개별 실행 단계 |
| Task | 여러 Step으로 구성된 재사용 가능한 작업 정의 |
| TaskRun | Task를 실제로 실행하는 리소스 |
| Pipeline | Task의 실행 순서와 의존 관계를 정의한 리소스 |
| PipelineRun | Pipeline을 실제로 실행하는 리소스 |
| EventListener | Webhook 등 외부 이벤트를 수신하는 구성 요소 |
| Trigger | 수신된 이벤트에 대한 처리 동작 정의 |
| TriggerBinding | 이벤트 데이터에서 필요한 값을 추출하는 리소스 |
| TriggerTemplate | PipelineRun 등의 생성 방법을 정의하는 리소스 |
| Workspace | 작업에 필요한 소스와 결과물을 공유하기 위한 저장 공간 선언 |

### Tekton 선정 이유 (개인 목표 설계 기준)

- Kubernetes Native: 기존 Kubernetes API, RBAC, 스케줄링 및 자원 제한 기능을 활용할 수 있다.
- 선언적 관리: Task와 Pipeline을 YAML 등의 Kubernetes 리소스로 정의하고 Git에서 버전 관리할 수 있다.
- 표준화 및 재사용성: 테스트, 빌드, 보안 검사 작업을 모듈화하여 여러 서비스에 반복 적용할 수 있다.
- 이식성: 온프레미스와 클라우드의 Kubernetes 환경에서 공통 파이프라인 정의를 재사용하는 데 유리하다.
- 확장성: 작업 단위의 자원 요청 및 제한과 클러스터 확장 기능을 활용할 수 있다.

기존 Jenkins 실습과 별개로 Kubernetes 중심의 재사용 가능한 인프라를 목표로 Tekton을 선정한 개인 설계안이다.
Jenkins도 Kubernetes 기반 실행 환경을 사용할 수 있으므로 Tekton의 성능이나 자원 효율이 항상 더 좋다고 단정할 수 없다.
클라우드 이전 시 Registry 주소, 인증, 스토리지, 네트워크, 권한 및 Tekton 버전 호환성 등을 별도로 검증해야 한다.
폐쇄망에서는 실행 이미지와 패키지, 보안 검사 데이터의 사전 반입이 필요하다.

## Kubescape

Kubernetes 설정과 컨테이너 이미지 등의 보안 위험을 검사하는 오픈소스 도구이다.
CI에 적용할 때는 이미지 전달 방법, 오프라인 취약점 데이터 공급 및 검사 실패 기준을 검증해야 한다.

## GitOps

Git에 기록된 목표 상태를 기준으로 실제 시스템 상태를 지속적으로 비교하고 동기화하는 운영 방식이다.
YAML 저장소 자체를 의미하는 것은 아니며, 선언적 설정과 자동화된 상태 조정이 핵심이다.

## YAML Repository (배포 설정 저장소)

Kubernetes Manifest 등 배포 설정을 관리하는 Git 저장소이다.
소스코드 저장소와 분리하면 변경 이력 및 권한 관리가 쉬워지고 CI 재실행의 반복을 방지하기 유리하다.

## Argo CD

Kubernetes 환경에서 GitOps 기반 배포를 관리하는 오픈소스 CD 도구이다.
Git에 정의된 목표 상태를 조회하고 Kubernetes API를 통해 실제 상태를 동기화한다.
이미지 자체를 Pull하는 주체는 Kubernetes 노드의 컨테이너 런타임이다.

## Sync / Auto Sync / OutOfSync

- Sync: Git의 목표 상태에 맞게 Kubernetes 리소스를 적용하는 작업이다.
- Auto Sync: 변경 사항을 감지했을 때 정책에 따라 자동 동기화하는 기능이다.
- OutOfSync: 실제 리소스 상태가 Git에 정의된 목표 상태와 다른 상태이다.

## Build Once, Deploy Anywhere

검증된 이미지를 환경마다 다시 빌드하지 않고 동일한 결과물을 여러 환경에 배포하는 설계 원칙이다.
환경별 설정은 별도로 관리하고, 가능하면 동일한 이미지 Digest를 사용한다.

## CI/CD 실패 처리 (개인 목표 설계 예시)

- 테스트·빌드·보안 검사 실패 시 후속 배포용 이미지 등록을 중단한다.
- Image Push 실패 시 보존된 빌드 결과물이 있다면 Push만 재시도하도록 구성한다.
- Image Push 성공 후에만 배포 YAML의 이미지 참조를 갱신한다.
- Argo CD는 별도로 Git을 조회하며, 신규 설정이 없으면 해당 신규 버전을 배포하지 않는다.
- Dev 자동 배포, Staging 검증·승인 정책은 상세 설계 시 확정한다.

공유 Workspace 구현 방식, 재시도 횟수 및 알림 정책은 검토 사항이며 실제 구축 완료를 의미하지 않는다.

## Jenkins

소프트웨어 빌드, 테스트 및 배포 작업을 자동화하는
오픈소스 자동화 서버이다.

Pipeline 및 다양한 플러그인을 통해 CI/CD 환경을 구성할 수 있다.

## Jenkins Controller

Jenkins 작업의 설정, 실행 요청, 스케줄링,
사용자 인터페이스 및 Agent 관리를 담당하는 구성 요소이다.

## Jenkins Agent

Controller의 작업 요청을 받아 실제 빌드,
테스트 및 배포 명령을 실행하는 구성 요소이다.

빌드 환경에 필요한 도구와 실행 환경을 별도로 구성할 수 있다.

## Executor

Jenkins 노드에서 작업을 실행할 수 있는 실행 슬롯이다.

Executor 수는 해당 노드에서 동시에 실행 가능한
작업 수에 영향을 준다.

## Jenkinsfile

Jenkins Pipeline의 실행 절차를 정의하는 파일이다.

소스코드 조회, 테스트, 이미지 빌드,
Registry 등록 및 배포 등의 작업을 정의할 수 있다.

## Build Cache (빌드 캐시)

이전 빌드에서 생성한 중간 결과물을 재사용하여
반복적인 작업을 줄이는 기술이다.

컨테이너 이미지 빌드에서는 기존 이미지 계층을
재사용하여 빌드 시간을 단축할 수 있다.

## Cold Build

기존 애플리케이션 빌드 캐시를 재사용하지 않고
빌드를 수행하는 방식이다.

성능 비교 시 베이스 이미지의 사전 준비 여부와
캐시 초기화 범위를 명확하게 정의해야 한다.

## Warm Build

이전 빌드에서 생성된 캐시 또는 중간 결과물을
재사용할 수 있는 상태에서 수행하는 빌드이다.

## Benchmark (벤치마크)

정해진 조건에서 시스템의 성능을 측정하고
다른 구성 또는 이전 결과와 비교하는 작업이다.

반복 횟수, 측정 환경, 외부 변수 및 측정 범위를
함께 기록해야 결과의 신뢰도를 높일 수 있다.

## Timeout

작업이 지정된 제한 시간을 초과하면
실패 처리하거나 종료하도록 하는 설정이다.

무한 대기 및 불필요한 리소스 점유를 방지하는 데 활용한다.
하위 프로세스까지 종료되는지는 실행 방식에 따라 확인해야 한다.

## 참고 문서

- [Tekton Overview](https://tekton.dev/docs/concepts/overview/)
- [Tekton Concept Model](https://tekton.dev/docs/concepts/concept-model/)
- [Tekton Triggers](https://tekton.dev/docs/triggers/)
- [Tekton Workspaces](https://tekton.dev/docs/pipelines/workspaces/)
- [Argo CD CI Automation](https://argo-cd.readthedocs.io/en/stable/user-guide/ci_automation/)
- [Argo CD Automated Sync](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/)
