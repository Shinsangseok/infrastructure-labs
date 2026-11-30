# React Blog 애플리케이션 이미지 빌드 실습

## 1. 실습 목적

- Git 기반 애플리케이션 소스코드 다운로드
- 프로젝트 디렉터리 구조 분석
- Containerfile 기반 컨테이너 이미지 빌드
- Multi-stage Build 구조 이해
- Podman 기반 애플리케이션 배포 준비
- 향후 Kubernetes 환경으로의 전환

## 2. 실습 환경 및 구축 목표

### 실습 환경

| 항목 | 구성 |
| --- | --- |
| 실습 일자 | 2026-11-30 |
| 운영체제 | Enterprise Linux 9 계열 |
| CPU | 4 vCPU |
| Memory | 7.8 GiB |
| Disk | 19 GB |
| Container Engine | Podman 5.8.5 |
| 실행 방식 | Rootful |
| kind | v0.33.0 |
| 프로젝트 | lab-react-blog |

### 1차 구축 목표

| 항목 | 목표 |
| --- | --- |
| 소스코드 Clone | 성공 |
| API 이미지 빌드 | 성공 |
| DB 이미지 빌드 | 성공 |
| WEB 이미지 빌드 | 성공 |
| 이미지 목록 확인 | 성공 |

강의 지침에 따라 Kubernetes 클러스터 구축에 앞서
애플리케이션 이미지 빌드 성공 여부를 우선 검증한다.

## 3. 프로젝트 소스코드 다운로드

```bash
git clone <교육용 Git Repository URL>
```

프로젝트 디렉터리:

```text
/root/lab-react-blog
```

Clone 명령어의 전체 실행 로그는 확보하지 않았으나,
프로젝트 디렉터리와 소스코드 존재를 확인하였다.

교육용 Git Repository 주소와 원본 소스코드는
공개 리포지토리에 업로드하지 않는다.

## 4. tree 패키지 설치

```bash
dnf install tree -y
```

실행 결과:

```text
Complete!
```

프로젝트 디렉터리 구조를 확인하기 위해
tree 패키지를 설치하였다.

## 5. 프로젝트 디렉터리 이동 오류

```bash
cd react-blog
```

실행 결과:

```text
-bash: cd: react-blog: No such file or directory
```

### 발생 원인

실제 프로젝트 디렉터리 이름은 lab-react-blog이지만
react-blog로 입력하여 오류가 발생하였다.

### 해결 방법

```bash
cd lab-react-blog/
```

프로젝트 디렉터리 이동에 성공하였다.

## 6. 프로젝트 디렉터리 구조 확인

```bash
tree -L 2 .
```

### 명령어 옵션 설명

| 옵션 | 설명 |
| --- | --- |
| tree | 디렉터리 및 파일 구조 조회 |
| -L 2 | 최대 2단계 깊이까지 출력 |
| . | 현재 디렉터리를 기준으로 조회 |

### 주요 프로젝트 구조

```text
lab-react-blog/
├── Containerfile.api
├── Containerfile.db
├── Containerfile.web
├── Containerfile.Jenkins
├── Containerfile.post-service
├── Containerfile.scaling-lab
├── Jenkinsfile
├── README.md
├── base/
│   └── deploy.yaml
├── blog/
│   ├── docker/
│   ├── pom.xml
│   ├── react-ui/
│   ├── samples/
│   └── src/
├── gradle/
├── build.gradle
├── gradlew
├── istio/
├── jenkins/
├── jenkins-plugins/
├── k8s/
│   ├── argocd/
│   ├── tekton/
│   ├── observability/
│   ├── profiles/
│   ├── autoscaling.yaml
│   ├── ingress.yaml
│   └── namespace.yaml
├── nginx.conf
├── podman/
│   ├── COMMANDS.md
│   ├── README.md
│   ├── blog-deployment.yaml
│   ├── blog-pod.yaml
│   ├── blog_service.yaml
│   ├── build-and-run.ps1
│   └── build-and-run.sh
├── pom.xml
├── post-service/
├── scaling-lab/
├── scripts/
└── shared/
```

전체 조회 결과:

```text
24 directories, 152 files
```

전체 파일 중 주요 실습 대상 및 인프라 구성 파일을
중심으로 정리하였다.

### 주요 구성 요소

| 구성 요소 | 역할 |
| --- | --- |
| blog/react-ui | React 프론트엔드 |
| blog/src | 백엔드 애플리케이션 소스 |
| pom.xml | Maven 프로젝트 설정 |
| build.gradle | Gradle 프로젝트 설정 |
| nginx.conf | Nginx 설정 |
| podman | Podman 기반 배포 구성 |
| k8s | Kubernetes 배포 구성 |
| jenkins | Jenkins CI/CD 구성 |
| k8s/argocd | GitOps 배포 구성 |
| k8s/tekton | Kubernetes 기반 CI/CD 구성 |
| istio | Service Mesh 관련 구성 |
| k8s/observability | 관측성 관련 구성 |
| post-service | 추가 서비스 구성 |
| scaling-lab | 스케일링 실습 구성 |

디렉터리 및 파일의 존재를 확인하였으며,
각 구성 요소의 실제 동작은 아직 검증하지 않았다.

## 7. 컨테이너 이미지 빌드 대상 확인

| 빌드 정의 파일 | 이미지 이름 |
| --- | --- |
| Containerfile.api | localhost/blog/api:v1 |
| Containerfile.db | localhost/blog/db:v1 |
| Containerfile.web | localhost/blog/web:v1 |

추가 Containerfile:

| 파일명 | 용도 |
| --- | --- |
| Containerfile.Jenkins | Jenkins |
| Containerfile.post-service | 추가 서비스 |
| Containerfile.scaling-lab | 스케일링 실습 |

강의의 1차 목표에 따라 API, DB, WEB 이미지
3개를 우선 빌드한다.

서버 리소스 사용량을 고려하여
이미지는 순차적으로 빌드한다.

## 8. 이미지 빌드 준비 검증

| 검증 항목 | 결과 |
| --- | --- |
| 프로젝트 소스코드 존재 | PASS |
| tree 설치 | PASS |
| 디렉터리 이동 오류 해결 | PASS |
| 프로젝트 구조 조회 | PASS |
| Containerfile.api 확인 | PASS |
| Containerfile.db 확인 | PASS |
| Containerfile.web 확인 | PASS |

이미지 빌드에 필요한 기본 파일이 존재함을
확인하였다.

## 9. API 컨테이너 이미지 빌드

```bash
podman build -f Containerfile.api -t localhost/blog/api:v1 .
```

### 명령어 옵션 설명

| 옵션 | 설명 |
| --- | --- |
| podman build | 컨테이너 이미지 빌드 |
| -f | 이미지 빌드 정의 파일 지정 |
| Containerfile.api | API 빌드 정의 파일 |
| -t | 이미지 이름 및 태그 지정 |
| localhost/blog/api:v1 | 생성할 이미지 이름 및 태그 |
| . | 현재 디렉터리를 빌드 컨텍스트로 지정 |

### 주요 실행 결과

```text
[4/4] STEP 7/7: COPY --from=build /artifact/app.war /usr/local/tomcat/webapps/ROOT.war
[4/4] COMMIT localhost/blog/api:v1
--> c339c4366211
Successfully tagged localhost/blog/api:v1
c339c4366211a0bfacc1bfbd4a568bfd7e713ac2cb18620938103b27f3846db6
```

### 빌드 결과

| 항목 | 결과 |
| --- | --- |
| Containerfile | Containerfile.api |
| Repository | localhost/blog/api |
| Tag | v1 |
| Image ID | c339c4366211 |
| Build Stages | 4 |
| Application Package | WAR |
| Application Server | Tomcat |
| Build Status | PASS |

### Multi-stage Build

Multi-stage Build는 여러 빌드 단계를 사용하여
애플리케이션의 빌드 환경과 실행 환경을 분리하는 방식이다.

```dockerfile
COPY --from=build /artifact/app.war /usr/local/tomcat/webapps/ROOT.war
```

빌드 단계에서 생성된 app.war 파일을
최종 Tomcat 실행 이미지로 복사하였다.

### Multi-stage Build 장점

- 빌드 환경과 실행 환경 분리
- 불필요한 빌드 도구 제외 가능
- 최종 컨테이너 이미지 크기 절감 가능
- 불필요한 패키지 및 공격 표면 감소 가능
- 이미지 유지보수 효율 향상

### API 이미지 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| API 이미지 빌드 | PASS |
| 이미지 태그 지정 | PASS |
| Image ID 생성 | PASS |
| Multi-stage Build | PASS |
| WAR 파일 복사 | PASS |
| API 컨테이너 실행 | 미검증 |
| API 통신 | 미검증 |
| DB 연동 | 미검증 |

API 컨테이너 이미지 빌드에 성공하였다.
실제 서비스 실행 및 애플리케이션 통신은
아직 검증하지 않았다.