# CNC WearPoint Podman → Kubernetes 배포 검증

> 실습 기록: 2026-12-03~04 / STEP 67~71. Jenkins Native #3 이미지 기반 수동 배포 및 웹 접근 검증 완료. CD 자동화는 미완료.

## 1. 배경 및 목표

폐쇄망 온프레미스 환경을 가정하여 내부 Registry의 OCI 이미지를 Podman에서 실행한 뒤 Kubernetes로 전환한다. 기존 서비스와 소스는 유지하고 별도 검증 환경에서 진행했다.

```mermaid
flowchart LR
    J[Jenkins / Buildah] --> Z[Zot Registry]
    Z --> P[DEV / Podman]
    P --> Y[Kubernetes YAML]
    Y --> K[KIND 배포]
    Z --> K
    K -.-> G[Gitea YAML 등록]
    G -.-> C[Jenkins CD]
```

Jenkins는 빌드 작업을 관리하고, Buildah는 OCI 이미지를 생성하며, Zot은 이미지를 저장·공급한다. Kubernetes YAML은 이미지의 실행 방법을 정의한다. Gitea Push 트리거 및 CD 연계는 아직 전체 흐름으로 검증하지 않았다.

선행 기록: [Jenkins Native Agent 검증](../../../04-cicd/jenkins/jenkins-native-agent-validation.md), [Zot 전송 장애 해결](../../../04-cicd/zot/zot-blob-upload-timeout.md).

## 2. 이미지 및 저장소 준비 (STEP 67~68)

| 항목 | 구성 |
| --- | --- |
| DEV | EL9, 4 vCPU, RAM 7.8 GiB, swap 없음 |
| Podman | 5.8.5 |
| KIND | Kubernetes v1.37.0, Control Plane 1개 / Worker 1개 |
| Registry | Zot v2.1.23, 내부 HTTP 5000 |
| 이미지 | Native #3: `database`, `mlflow`, `serve`, `app`, `frontend` |

OS 디스크 부족으로 50 GiB XFS 디스크를 `/container-disk`에 마운트하고, 그 하위 `containers`를 `/var/lib/containers`에 Bind Mount했다. 기존 경로를 유지하면서 실제 저장 위치만 변경했으며 `/etc/fstab`에 영구 설정을 반영했다. rsync 체크섬 비교 PASS, OS 디스크 사용률 95% → 17%, SELinux Enforcing 및 기존 rootful 실행 컨테이너 8개 유지. 이전 데이터 백업은 같은 디스크에 있으므로 독립적인 장애 복구 백업은 아니다.

DEV에서 Zot 이미지 5종을 Pull하고 Manifest Digest 및 Config ID 비교를 통과했다. Tag는 이미지 참조 이름이고 Digest는 콘텐츠의 해시 식별값이다. Podman 실행에는 `--pull=never`를 적용하여 확보한 이미지를 재사용했다.

### 이미지 확인 명령

```bash
podman pull "$REGISTRY/lab/frontend:$IMAGE_TAG"
podman image inspect "$REGISTRY/lab/frontend:$IMAGE_TAG"
```

`REGISTRY`는 내부 Registry 주소, `IMAGE_TAG`는 Native #3에서 생성한 동일 빌드 태그이다. `pull`은 이미지를 로컬 저장소에 내려받을 뿐 컨테이너를 실행하지 않는다. `image inspect`는 이미지의 ID와 메타데이터를 조회한다. 실제 실습에서는 5종 모두 비교했다. 이후 명령의 `$REGISTRY`, `$IMAGE_TAG`는 해당 환경에 맞게 설정되어 있다고 가정한다.

## 3. Podman 통합 구성 (STEP 69)

이미지는 실행 파일 및 설정을 포함한 산출물이며, 컨테이너는 이를 실행한 인스턴스이다. Pod는 컨테이너를 묶는 실행 단위이다. 이번 검증에서는 `cnc-verify-b3` Pod에 서비스 5개를 배치해 네트워크 네임스페이스를 공유하도록 했다. Infra(pause) 컨테이너를 포함하면 총 6개이다.

```mermaid
flowchart TD
    H[DEV loopback :18443] --> F
    subgraph P[단일 Pod - localhost 통신]
        F[Frontend / Nginx :443] --> B[Backend :8000]
        B --> D[MySQL :3306]
        B -. 추론 요청 .-> S[Serving :8001]
        S --> M[MLflow :5000]
    end
    D --- V1[(MySQL Volume)]
    M --- V2[(MLflow Volume)]
    B --- V3[(Storage Volume)]
```

MySQL → MLflow → Serving → Backend → Frontend 순으로 실행했다. MySQL은 신규 스키마만 초기화하고, MLflow의 SQLite 및 모델 Artifact와 Backend의 파일 저장소는 기존 Volume에서 별도로 복제했다. Nginx 설정 및 TLS 파일도 복사본을 사용했다.

| 검증 항목 | 결과 |
| --- | --- |
| 서비스 기동 | 5/5 PASS |
| HTTPS 및 Backend Health | HTTP 200 |
| Backend → MySQL | `/api/sets` HTTP 200, `{"items":[]}` (신규 DB) |
| Serving → MLflow | 모델 Version 1 로딩 PASS |
| Serving 직접 추론 | HTTP 200, 68.535 µm, 8.774초 |
| 사용자 파일 업로드 | HTTP 500, 원인 미확인 |

Backend를 경유한 추론은 미검증이며 자동 추론은 범위에서 제외했다. 직접 추론은 모델 실행 검증이지 정확도 평가가 아니다.

### Podman 명령과 실행 원리

다음은 당시 구성의 핵심 명령을 축약한 예시이다. 전체 서비스의 재실행 스크립트가 아니며 기존 검증 Pod가 존재하면 생성 명령을 다시 실행하지 않는다.

```bash
# Pod 생성: 호스트의 18443 포트를 Pod 내부 443에 연결
podman pod create --name cnc-verify-b3 -p 127.0.0.1:18443:443

# Frontend 실행: 기존에 확보한 이미지와 검증용 설정 복사본 사용
VERIFY_DIR=/container-disk/cnc-verify-b3
podman run -d --name cnc-verify-frontend \
    --pod cnc-verify-b3 --pull=never \
    -v "$VERIFY_DIR/nginx.pod.conf:/etc/nginx/conf.d/default.conf:ro,Z" \
    -v "$VERIFY_DIR/localhost.crt:/etc/nginx/certs/localhost.crt:ro,Z" \
    -v "$VERIFY_DIR/localhost.key:/etc/nginx/certs/localhost.key:ro,Z" \
    "$REGISTRY/lab/frontend:$IMAGE_TAG"
```

| 옵션 | 의미 |
| --- | --- |
| `pod create` / `run` | Pod를 먼저 생성하고 컨테이너를 실행 |
| `--pod` | 지정한 Pod의 공유 네트워크에 참여 |
| `-p 127.0.0.1:18443:443` | DEV의 loopback 포트를 Pod 포트에 연결; 외부 직접 접근 차단 |
| `-d` / `--name` | 백그라운드 실행 / 컨테이너 이름 지정 |
| `--pull=never` | 로컬 이미지 사용, Registry에서 다시 받지 않음 |
| `-v 호스트:컨테이너:ro,Z` | 파일 연결, 읽기 전용, SELinux 전용 레이블 적용 |

같은 Pod의 컨테이너들은 하나의 IP와 포트 공간을 공유한다. 따라서 Nginx는 `127.0.0.1:8000`으로 Backend에 접근할 수 있지만, 두 컨테이너가 동일 포트를 동시에 사용할 수는 없다. 파일시스템은 기본적으로 별개이므로 공유하거나 보존할 데이터는 Volume을 연결한다. `:Z`는 원본이 아닌 검증용 복사본에 적용했다.

```bash
podman pod ls
podman ps -a --filter pod=cnc-verify-b3
podman logs --tail 30 cnc-verify-frontend
podman exec cnc-verify-frontend nginx -t
curl -kfsS https://127.0.0.1:18443/health
```

`pod ls`는 Pod 목록, `ps -a`는 정지된 컨테이너를 포함한 목록을 조회한다. `logs`는 컨테이너 출력, `exec`는 실행 중인 컨테이너 내부에서 명령을 실행한다. `nginx -t`는 설정 문법을 검사하고 `curl -k`는 실습용 인증서의 신뢰성 검사를 생략한다.

## 4. Kubernetes YAML 전환 (STEP 70)

```bash
# 당시 Podman Pod 설정 추출 (민감 정보 포함 가능)
(umask 077; podman generate kube cnc-verify-b3 > pod.raw.yaml)
```

생성된 Pod 명세를 기반으로 이미지와 localhost 연결은 유지하고, 호스트 파일 경로와 평문 환경변수를 Kubernetes 리소스 참조로 변경했다.

| Podman 설정 | Kubernetes 리소스 | 전환 목적 |
| --- | --- | --- |
| Pod | Pod | 5개 서비스의 공유 네트워크 유지 |
| 일반 환경변수, Nginx 설정, 초기화 SQL | ConfigMap | 실행 설정 분리 |
| DB 비밀번호, TLS 인증서·개인키 | Secret 2개 | 민감 정보 분리 |
| Named Volume | PVC 3개 | 데이터 저장소 연결 |
| 호스트 포트 매핑 | ClusterIP Service | 클러스터 내부 접근 지점 정의 |

`workload.worker.yaml`과 `secrets.yaml`을 생성했다. 원본 YAML, 중간 JSON 및 실제 Secret은 Git 등록 대상에서 제외한다. Secret의 Base64 인코딩은 암호화가 아니다.

### YAML 명세와 변환 명령

YAML은 실행 프로그램이 아니라 원하는 리소스 상태를 기술하는 설정 형식이다. `podman generate kube`는 현재 실행 구성을 Kubernetes 형식으로 추출할 뿐 Kubernetes에 배포하지 않는다. 당시 원본의 구조를 확인하기 위해 다음 명령을 사용했다.

```bash
# RAW는 권한 600인 원본 YAML 경로
kubectl create --dry-run=client --validate=false -f "$RAW" -o json \
    | python3 -c 'import json,sys; print([c["name"] for c in json.load(sys.stdin)["spec"]["containers"]])'
```

`-f`는 입력 파일, `-o json`은 출력 형식이다. `--dry-run=client`는 리소스를 실제 생성하지 않고, `--validate=false`는 스키마 검증을 생략한다. 실습에서는 출력을 Python으로 전달하여 환경변수 이름·볼륨·이미지만 확인했다. 위 예시는 컨테이너 이름만 추출하도록 축약했으며, 원본 JSON 전체를 터미널에 출력하지 않는다. 이 명령의 성공은 실제 배포 성공을 뜻하지 않는다.

다음은 실제 변환된 설정의 일부이다(전체 배포 파일 아님).

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cnc-verify-b3
  namespace: cnc-verify-b3
  labels:
    app: cnc-verify-b3
spec:
  nodeSelector:
    kubernetes.io/hostname: kind-worker
  containers:
    - name: cnc-verify-backend
      image: <registry>/lab/app:<build-tag>
      imagePullPolicy: IfNotPresent
      env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: cnc-db-secret
              key: DB_PASSWORD
      volumeMounts:
        - name: storage
          mountPath: /app/storage
  volumes:
    - name: storage
      persistentVolumeClaim:
        claimName: cnc-storage
```

- `apiVersion` / `kind`: Kubernetes API 버전과 리소스 종류.
- `metadata`: 리소스 이름, Namespace(논리적 관리 범위), Label(리소스 식별용 속성).
- `spec`: 실행할 이미지, 환경변수, 볼륨 등 원하는 상태.
- `valueFrom`: 설정값을 직접 기록하지 않고 다른 리소스의 키를 참조한다. 일반 환경변수는 `configMapKeyRef`를 사용했다.
- `volumes`는 Pod 수준에서 저장소를 정의하고, `volumeMounts`는 컨테이너 내부의 연결 경로를 지정한다.

호스트의 `/container-disk/...` 경로가 KIND 노드 안에 자동으로 존재하지 않기 때문에 Nginx와 SQL 파일은 ConfigMap, TLS 파일은 Secret으로 전달했다. 파일 단위 연결에는 `subPath`를 사용했다. 실제 배포에서는 이미지 5종과 PVC 3개를 포함한 전체 명세를 생성했다.

## 5. KIND 배포 (STEP 71)

KIND는 컨테이너를 Kubernetes 노드로 사용하는 개발·테스트용 도구이다. 기존 Control Plane과 Worker를 재사용했으며, Kubernetes가 Pod를 배치하고 Worker 내부 containerd가 애플리케이션 컨테이너를 실행한다. 호스트 Podman과 containerd는 이미지 저장소가 분리되어 있으므로 같은 OCI 이미지라도 KIND에서 별도로 Pull해야 한다.

```mermaid
flowchart TD
    Z[Zot Registry] --> W
    subgraph H[DEV 서버 / Podman]
        subgraph K[KIND Cluster]
            C[Control Plane] --> W[Worker / containerd]
            W --> P[Pod - 서비스 5개]
            S[ClusterIP Service] --> P
            P --- V[(PVC 3개)]
        end
    end
```

### KIND, Kubernetes, kubectl의 역할

| 구성 요소 | 역할 |
| --- | --- |
| Podman | DEV에서 일반 컨테이너와 KIND 노드 컨테이너를 실행 |
| KIND | Podman 등을 이용해 Kubernetes 클러스터를 구성하는 도구 |
| Kubernetes | 클러스터 내 Pod의 배치 및 상태를 관리 |
| Control Plane | API 요청 처리, 상태 저장(etcd), 스케줄링 및 컨트롤러 실행 |
| Worker | 실제 애플리케이션 Pod가 배치되는 노드 |
| kubelet | 노드에서 Pod 명세에 따라 컨테이너 실행을 관리 |
| containerd | Worker 내부에서 이미지 Pull 및 컨테이너 실행 관리 |
| kubectl | Kubernetes API Server에 명령을 전달하는 CLI |
| crictl | 노드의 CRI 런타임에 직접 접근하는 점검 도구 |

KIND 설치와 클러스터 생성은 앞서 완료된 상태였다. 아래는 KIND의 기본 관리 명령이며, 생성 예시는 이번 배포에서 재실행한 명령이 아니다.

```bash
# 기본 클러스터 생성 예시 (기존 클러스터에는 실행하지 않음)
# KIND_EXPERIMENTAL_PROVIDER=podman kind create cluster

# 기존 클러스터 확인에 사용하는 명령
KIND_EXPERIMENTAL_PROVIDER=podman kind get clusters
KIND_EXPERIMENTAL_PROVIDER=podman kind get nodes --name kind
kubectl config current-context
kubectl get nodes -o wide
```

`kind get nodes`는 KIND가 만든 노드 컨테이너의 이름을, `kubectl get nodes`는 Kubernetes에 등록된 노드 상태를 조회한다. `current-context`는 현재 kubectl 명령이 어느 클러스터 설정을 대상으로 하는지 확인한다. `Ready`인 노드는 Pod를 수용할 준비가 되었다는 의미이지 애플리케이션이 이미 배포되었다는 뜻이 아니다.

배포 시 kubectl이 YAML을 API Server에 전달하면 스케줄러가 노드를 결정하고 해당 노드의 kubelet이 containerd에 실행을 요청한다. 이번에는 `nodeSelector`로 Worker를 지정했다. 일반적으로 Deployment나 StatefulSet 등의 컨트롤러를 사용하지만 이번 검증에서는 변환된 단일 Pod를 직접 생성했다.

### 이미지 공급

두 노드에서 Registry DNS 및 HTTP 응답을 확인했다. containerd의 기본 HTTPS 접근과 Zot의 HTTP 설정이 불일치해 Worker의 `/etc/containerd/certs.d/<registry>:5000/hosts.toml`에 다음 설정을 추가했다(주소 예시).

```toml
server = "http://registry.example.com:5000"
[host."http://registry.example.com:5000"]
  capabilities = ["pull", "resolve"]
```

`podman exec kind-worker crictl pull <image>`로 Native #3 이미지 5종을 확보했다. 별도 재빌드나 클러스터 재생성은 하지 않았다. `nodeSelector`로 Pod를 `kind-worker`에 배치했으며 HTTP Registry 허용과 노드 고정은 실습용 설정이다.

#### Registry 확인 및 Pull 명령

```bash
podman exec kind-worker getent hosts registry.example.com
podman exec kind-worker curl -sS http://registry.example.com:5000/v2/
podman exec kind-worker crictl pull "$REGISTRY/lab/frontend:$IMAGE_TAG"
podman exec kind-worker crictl inspecti "$REGISTRY/lab/frontend:$IMAGE_TAG"
podman exec kind-worker crictl images
```

`podman exec kind-worker`는 호스트가 아니라 Worker 노드 컨테이너 내부에서 명령을 수행한다. `getent hosts`는 DNS 이름 해석, `/v2/`는 Registry API 접근, `crictl pull`은 노드 런타임의 이미지 확보, `inspecti`와 `images`는 로컬 이미지 확인에 사용했다. HTTP 200만으로 containerd Pull 성공을 판단할 수 없었던 이유는 런타임의 HTTPS 기본 동작 때문이다.

Pod의 `imagePullPolicy: IfNotPresent`는 노드에 이미지가 없을 때만 Pull한다. 임시 데이터 복제 Pod는 `Never`로 설정해 미리 가져온 Backend 이미지만 사용했다.

### 저장소 및 애플리케이션 배포

StorageClass `standard`는 `rancher.io/local-path`, `WaitForFirstConsumer`를 사용한다. PVC를 사용하는 Pod의 배치 시점에 저장소가 준비된다.

| PVC | 요청 용량 | 초기 데이터 |
| --- | --- | --- |
| `cnc-mysql` | 1 GiB | 빈 저장소, SQL 초기화 설정 |
| `cnc-mlflow` | 1 GiB | MLflow 데이터 45 MiB |
| `cnc-storage` | 1 GiB | 파일 데이터 17 MiB |

1. Namespace 및 PVC 3개 생성, 임시 Pod `cnc-data-init`으로 PVC 연결 및 Bound 확인.
2. 검증용 Podman Pod 정지(삭제하지 않음), `tar`와 `kubectl exec -i`로 MLflow 및 Storage 복제. 가용 메모리 2.2 → 5.4 GiB.
3. 임시 Pod 삭제 후 Secret, ConfigMap, 애플리케이션 Pod, Service 생성.

local-path는 노드 로컬 저장소이므로 요청 용량에 대한 실제 제한이나 노드 장애 시 데이터 복구를 보장하지 않는다. CSI 드라이버 적용은 미검증이며 ReclaimPolicy는 `Delete`이다.

```bash
kubectl get pod,svc,pvc -n cnc-verify-b3 -o wide
```

| 리소스 | 배포 결과 |
| --- | --- |
| Namespace / Pod | `cnc-verify-b3` / 초기 5/5 Ready, Running, Restart 0 |
| Node | `kind-worker` |
| PVC | 3/3 Bound |
| ConfigMap / Secret | 1개 / 2개 |
| Service | `cnc-web`, ClusterIP, 443/TCP |

별도의 readiness probe를 구성하지 않았으므로 초기 5/5 Ready만으로 DB·모델·API 준비 상태를 판단하지 않는다.

### PVC 생성 및 데이터 공급 명령

| 리소스 | 역할 |
| --- | --- |
| StorageClass | 저장소를 어떤 방식으로 만들지 정의 |
| PV | 실제 저장 공간을 나타내는 클러스터 리소스 |
| PVC | 애플리케이션이 필요한 저장 공간을 요청 |

```bash
kubectl get storageclass
kubectl create namespace cnc-verify-b3
kubectl get pvc -n cnc-verify-b3
kubectl wait -n cnc-verify-b3 --for=condition=Ready pod/cnc-data-init --timeout=90s
```

`-n`은 대상 Namespace이다. 실제 PVC와 임시 Pod는 생성한 JSON 명세를 `kubectl create -f -`로 전달하여 생성했다. `-f -`는 표준 입력에서 명세를 읽는다는 의미이다. PVC의 `Pending`은 아직 연결될 저장소를 기다리는 상태이며 `Bound`는 PV와 연결된 상태이다. 이번 StorageClass는 첫 사용 Pod가 배치될 때 PV를 준비하므로 임시 Pod를 먼저 실행했다.

실제 데이터 복제에 사용한 핵심 명령은 다음과 같다. 기존 Podman 검증 Pod를 정지한 뒤 실행했으며, 새 PVC가 비어 있는 상태를 확인했다.

```bash
podman pod stop --time 60 cnc-verify-b3
for name in mlflow storage; do
    SRC=$(podman volume inspect "cnc-verify-$name" --format '{{.Mountpoint}}')
    tar -C "$SRC" -cpf - . | \
        kubectl exec -i -n cnc-verify-b3 cnc-data-init -- \
        tar -C "/seed/$name" -xpf -
done
```

`pod stop`은 컨테이너를 정지하지만 삭제하지 않는다. MLflow SQLite 파일을 사용 중인 상태로 복사하는 것을 피하고 메모리를 확보하기 위해 정지했다. `tar -c`는 파일을 묶고 `-x`는 푼다. `-f -`는 표준 입출력 스트림, `-C`는 대상 경로, `kubectl exec -i`는 표준 입력을 Pod 안에 전달한다. 따라서 Podman Volume에서 Kubernetes PVC로 데이터가 복제된다. 모델 파일과 SQLite 메타데이터는 이미지 Pull과 별도로 공급해야 한다.

### 실제 배포 및 상태 확인 명령

```bash
# 임시 데이터 공급 Pod 제거 (PVC는 유지)
kubectl delete pod cnc-data-init -n cnc-verify-b3 --wait=true --timeout=90s

# 실제 Secret 명세 생성 (DIR은 보호된 배포 파일 디렉터리)
kubectl create -f "$DIR/secrets.json"
```

이후 `workload.worker.json`에서 이미 생성한 Namespace와 PVC를 제외하고 ConfigMap, Pod, Service만 추출해 `kubectl create -f -`로 생성했다. 기존 리소스를 중복 생성하지 않기 위해서였다. `create`는 최초 생성에 사용하며, 향후 반복 배포에 사용할 `apply` 및 갱신 정책은 CD 단계에서 별도로 설계한다. 단독 Pod는 변경 가능한 필드가 제한적이므로 `apply`만으로 모든 변경이 가능하지 않다.

```bash
kubectl wait -n cnc-verify-b3 --for=condition=Ready pod/cnc-verify-b3 --timeout=240s
kubectl get pod,svc -n cnc-verify-b3 -o wide
```

| 출력 | 해석 |
| --- | --- |
| `READY 5/5` | 애플리케이션 컨테이너 5개가 Ready로 보고됨 |
| `Running` | Pod가 노드에 배치되고 컨테이너가 실행 중인 단계 |
| `RESTARTS 0` | 조회 시점에 보고된 컨테이너 재시작 횟수 0 |
| `NODE kind-worker` | 실제 배치된 Kubernetes 노드 |
| `ClusterIP / 443/TCP` | 클러스터 내부 Service 주소 및 포트 |

`kubectl wait`는 지정한 조건이 충족될 때까지 기다리며 `-o wide`는 IP와 노드 등 추가 정보를 표시한다. 장애 시 사용할 기본 조회 명령은 다음과 같다(복습용이며 이번 배포에서 별도로 실행하지 않음).

```bash
kubectl describe pod cnc-verify-b3 -n cnc-verify-b3
kubectl logs -n cnc-verify-b3 cnc-verify-b3 -c cnc-verify-backend --tail=30
kubectl exec -n cnc-verify-b3 cnc-verify-b3 -c cnc-verify-frontend -- nginx -t
```

`describe`는 리소스 상세 상태와 이벤트, `logs -c`는 지정한 컨테이너 로그, `exec -c`는 특정 컨테이너 내부 명령을 실행한다. 다중 컨테이너 Pod에서는 `-c`로 대상 컨테이너를 명시하는 것이 좋다.

## 6. 웹 접근 및 장애 해결

외부 웹 포트를 공개하지 않고 DEV의 Kubernetes Port Forward와 Windows의 SSH Local Forward를 연결했다.

```mermaid
flowchart LR
    B[Windows Browser :18443] --> T[SSH Tunnel]
    T --> H[DEV loopback :18443]
    H --> K[kubectl port-forward]
    K --> P[선택된 Pod :443]
```

```bash
# DEV 서버
kubectl port-forward -n cnc-verify-b3 svc/cnc-web 18443:443 --address 127.0.0.1
```

```powershell
# Windows PowerShell (실습 SSH 접속 정보로 대체)
ssh -N -o ExitOnForwardFailure=yes -L 127.0.0.1:18443:127.0.0.1:18443 -p <SSH_PORT> lab@<DEV_SSH_HOST>
```

두 연결을 유지한 상태에서 `https://127.0.0.1:18443`로 CNC WearPoint 화면 표시를 확인했다. `port-forward svc/...`는 Service가 선택한 Pod에 연결하므로 일반 ClusterIP 데이터 경로 검증과는 다르다. 보안그룹 변경은 하지 않았다.

| 장애 | 조치 및 결과 |
| --- | --- |
| Registry HTTPS 접근 실패 | Worker의 HTTP `hosts.toml` 추가, Pull 성공 |
| 일부 이미지 미확보 | 누락된 Serving·Backend만 Pull, 5종 확보 (초기 중단 원인 미확인) |
| `unknown field "volumes"` | 임시 Pod의 `spec.volumes` 위치 수정, 생성 성공 |
| `ERR_CONNECTION_REFUSED` / 포트 충돌 | DEV에서 잘못 실행한 SSH 터널을 Windows에서 실행, 웹 접근 성공 |
| 업로드 HTTP 500 | 원인 미확인, 후속 검증으로 보류 |

### 포트 연결의 의미

| 설정 | 의미 |
| --- | --- |
| Service `selector: app=cnc-verify-b3` | 동일 Label의 Pod를 선택 |
| Service `port: 443`, `targetPort: 443` | Service 포트와 Pod의 Nginx 포트 연결 |
| `kubectl port-forward ... 18443:443` | DEV 서버의 18443에서 선택된 Pod의 443으로 임시 연결 |
| SSH `-L 127.0.0.1:18443:127.0.0.1:18443` | Windows의 18443을 SSH 서버 측 DEV loopback 18443과 연결 |
| SSH `-N` / `ExitOnForwardFailure=yes` | 원격 명령 없이 터널 유지 / 포워딩 설정 실패 시 종료 |

`127.0.0.1`은 명령이 실행되는 환경 자신을 가리킨다. Windows와 DEV, KIND 노드와 애플리케이션 Pod는 서로 다른 네트워크 공간이다. SSH 터널 명령을 DEV에서 실행하면 Windows 포트가 열리지 않으며 기존 DEV 포트와 충돌할 수 있다. Port Forward와 SSH 터널은 각각 별도 터미널에서 유지해야 한다. 연결을 종료해도 Kubernetes Pod 자체는 삭제되지 않는다.

## 7. 결과 및 후속 작업

| 항목 | 상태 |
| --- | --- |
| Native #3 OCI 이미지 및 DEV Pull 검증 | PASS |
| Podman 통합 기동·DB 조회·Serving 직접 추론 | PASS |
| Kubernetes YAML 전환 및 KIND 수동 배포·웹 접근 | PASS |
| KIND 내부 API·모델 추론·데이터 영속성 | 미검증 |
| 사용자 파일 업로드 | Podman HTTP 500, KIND 미검증 |
| 자동 추론 | 범위 제외 |
| Gitea YAML 등록 / Jenkins CD | 미완료 |

동일한 OCI 이미지를 Kubernetes에서 기동하고 웹 화면까지 접근했다. 실제 완전 폐쇄망, 전체 기능, 고가용성 및 운영 안정성을 입증한 것은 아니다. 단일 Pod는 전환 검증용이며 서비스별 분리와 운영 Kubernetes 선정은 팀 설계 확정 이후 진행한다.

다음 단계: 민감 정보를 제외한 배포 YAML 및 초기 데이터 공급 절차 Git 등록 → Jenkins CD 자동화.

## 참고 문서

- [Podman run](https://docs.podman.io/en/latest/markdown/podman-run.1.html), [Podman kube generate](https://docs.podman.io/en/latest/markdown/podman-kube-generate.1.html)
- [KIND Quick Start](https://kind.sigs.k8s.io/docs/user/quick-start/), [KIND Local Registry](https://kind.sigs.k8s.io/docs/user/local-registry/)
- [Kubernetes Pod](https://kubernetes.io/docs/concepts/workloads/pods/), [StorageClass](https://kubernetes.io/docs/concepts/storage/storage-classes/), [Service](https://kubernetes.io/docs/concepts/services-networking/service/)
- [kubectl 명령어](https://kubernetes.io/docs/reference/generated/kubectl/kubectl-commands/), [Port Forward](https://kubernetes.io/docs/tasks/access-application-cluster/port-forward-access-application-cluster/)
