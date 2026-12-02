# Jenkins · Buildah 스토리지 실험 재현 가이드

[성능 검증 리포트](jenkins-buildah-storage-benchmark.md) | [기술 가이드](jenkins-buildah-technical-guide.md)

## 1. 주의사항

- Jenkins 호스트 root 터미널의 Bash에서 실행한다. 실험용 컨테이너만 생성하며 실제 Agent, Jenkinsfile, 기존 GraphRoot는 변경하지 않는다.
- 동일한 Agent 이미지 및 소스 커밋을 준비한다. 실험 당시 소스는 `83a8977`로 시작하는 커밋이었다. 팀별 소스 커밋과 이미지 이름을 확인한다.
- 현재 호스트 UID/GID 1000과 컨테이너 jenkins UID/GID 1000이 대응되는 환경이었다. 다른 사용자 매핑에서는 그대로 적용하지 않는다.
- 기존 이름이나 디렉터리를 재사용하지 않는다. 다른 Jenkins Job과 동시에 빌드하지 않는다. 먼저 `df -h /`, `free -h`, `podman ps` 및 Jenkins UI의 Executor 상태를 확인한다.
- 본 절차는 privileged 중첩 빌드 실험용이다. 신뢰할 수 없는 소스/이미지에 적용하지 않는다. SELinux Enforcing 또는 다른 커널에서는 재검증한다.
- 아래는 실험 당시 명령을 재사용 가능한 형태로 정리한 것이며, 통합 스크립트 자체를 새로운 서버에서 실행 검증한 것은 아니다.

## 2. 공통 소스 준비 (한 번만 실행)

실제 저장소 루트에서 `BENCH_COMMIT`을 본인이 검증할 전체 커밋 SHA로 설정한다.

```bash
BENCH_COMMIT='REPLACE_WITH_FULL_COMMIT_SHA'
git cat-file -e "$BENCH_COMMIT^{commit}"
# 위 검증 성공 후에만 실행
BENCH_DIR=$(mktemp -d /srv/buildah-bench.XXXXXX)
chmod 755 "$BENCH_DIR"
(set -o pipefail; git archive "${BENCH_COMMIT}:backend/ml/serving" | tar -x -C "$BENCH_DIR")
ls -lh "$BENCH_DIR"
du -sh "$BENCH_DIR"
```

`git archive`는 현재 브랜치를 변경하지 않는다. 생성한 공통 소스는 읽기 전용으로 연결하며, 모든 실험에 같은 디렉터리를 사용한다.

## 3. 구성 A/B/C 생성

각 실험마다 MODE를 `a`, `b`, `c`, `a2`, `b2`, `c2` 중 하나로 바꿔 순차 실행한다. 이미 존재하는 실험 이름은 사용하지 않는다. Agent 이미지는 기존 FUSE 설정을 갖는 동일 이미지여야 한다.

```bash
MODE=a
AGENT_IMAGE=localhost/jenkins-buildah-agent:v0.2.1
NAME="buildah-bench-$MODE"
(
    set -eu
    test -f "$BENCH_DIR/Containerfile.serving"
    if podman container exists "$NAME"; then
        echo "기존 실험 컨테이너 존재: $NAME"; exit 1
    fi
    MOUNTS=(-v "$BENCH_DIR:/benchmark:ro,z")
    case "$MODE" in
        b|b2|c|c2)
            STORE="/srv/buildah-storage-bench-$MODE"
            mkdir -m 700 "$STORE"
            chown 1000:1000 "$STORE"
            df -T "$STORE"
            MOUNTS+=(-v "$STORE:/home/jenkins/.local/share/containers/storage:Z")
            ;;
        a|a2) ;;
        *) echo '지원하지 않는 MODE'; exit 1 ;;
    esac
    case "$MODE" in
        c|c2)
            podman run -d --name "$NAME" --pull=never --privileged \
                --network=bridge --user 0 "${MOUNTS[@]}" \
                --entrypoint /bin/sh "$AGENT_IMAGE" -c '
                    set -eu
                    mv /usr/bin/fuse-overlayfs /usr/bin/fuse-overlayfs.disabled
                    printf "%s\n" "[storage]" "driver = \"overlay\"" \
                      > /home/jenkins/.config/containers/storage.conf
                    exec sleep infinity'
            ;;
        *)
            podman run -d --name "$NAME" --pull=never --privileged \
                --network=bridge --user jenkins "${MOUNTS[@]}" \
                --entrypoint /bin/sh "$AGENT_IMAGE" -c 'exec sleep infinity'
            ;;
    esac
)
```

공통 소스의 `:z`는 공유 SELinux 레이블, 저장소의 `:Z`는 전용 레이블을 위한 옵션이다. `-v`는 podman run 옵션이며 독립 명령이 아니다. C의 FUSE 실행 파일 이름 변경은 독립 컨테이너 쓰기 계층에만 적용한다. 실제 Jenkins Agent 이미지 수정 방법은 별도로 확정한다.

## 4. 동일한 베이스 이미지 준비

```bash
podman exec --user jenkins --env HOME=/home/jenkins --env BENCH_MODE="$MODE" "$NAME" sh -c '
    set -eu
    id
    case "$BENCH_MODE" in
        c|c2)
            if command -v fuse-overlayfs >/dev/null 2>&1; then
                echo "FAIL: FUSE available"; exit 1
            fi ;;
    esac
    buildah pull docker://docker.io/library/python@sha256:7032841967d07aa3353905945dc186901c89b6b319c61425f4439f677a4a8a34
    buildah tag 9d7e0f964ba1348eed5805424131844dd261277ec623f70cf9adbebcf3e08cac docker.io/library/python:3.11-slim
    buildah images
    buildah info --format "{{.store}}"
'
```

확인 조건: ImageStore 1, ContainerStore 0, 이미지 ID 9d7e0f964ba1. A는 overlayfs + FUSE, B는 extfs + FUSE, C는 extfs + GraphOptions `[]` + Native Overlay Diff true. C의 실제 마운트 검증은 다음 절차를 별도 저장소에 수행한다. 베이스 이미지 Pull은 빌드 시간에서 제외한다.

## 5. Native 실제 마운트 확인 (별도의 smoke test에서 수행)

성능 측정용 C/C2 저장소를 오염시키지 않도록 별도의 Native 테스트 컨테이너 및 빈 GraphRoot를 사용한다. 아래는 해당 컨테이너에서 jenkins 사용자로 실행하는 핵심 검증 명령이다. Native 설정과 FUSE 차단이 선행되어야 한다.

```bash
mkdir -p "$HOME/native-smoke-context"
cd "$HOME/native-smoke-context"
printf '%s\n' 'FROM scratch' 'COPY probe.txt /probe.txt' > Containerfile
printf '%s\n' NATIVE_OVERLAY_TEST_OK > probe.txt
buildah build --format oci --layers -t localhost/native-overlay-smoke:1 .
buildah unshare sh -c '
    set -eu
    CTR=$(buildah from localhost/native-overlay-smoke:1)
    MNT=$(buildah mount "$CTR")
    test "$(findmnt -n -T "$MNT" -o FSTYPE)" = overlay
    test "$(cat "$MNT/probe.txt")" = NATIVE_OVERLAY_TEST_OK
    buildah umount "$CTR"
    buildah rm "$CTR"
    echo "NATIVE OVERLAY SMOKE TEST PASS"
'
```

## 6. 자동 모니터링과 빌드 (2차 측정 방식)

```bash
(
    set -o pipefail
    # 시작 시점에 vmstat을 백그라운드에서 실행한다.
    vmstat 2 > "/srv/buildah-bench-$MODE-vmstat.log" &
    VMSTAT_PID=$!
    trap 'kill "$VMSTAT_PID" 2>/dev/null; wait "$VMSTAT_PID" 2>/dev/null || true' EXIT
    echo "===== BENCHMARK $MODE START ====="
    date
    {
        time timeout --signal=TERM --kill-after=30s 45m \
            podman exec --user jenkins --env HOME=/home/jenkins "$NAME" \
            buildah build --format oci --layers --pull=never \
            --file /benchmark/Containerfile.serving \
            --tag "localhost/benchmark-serving:$MODE" /benchmark
    } 2>&1 | tee "/srv/buildah-bench-$MODE-build.log"
    BUILD_RC=$?
    kill "$VMSTAT_PID" 2>/dev/null
    wait "$VMSTAT_PID" 2>/dev/null || true
    trap - EXIT
    echo "BUILD_EXIT_CODE=$BUILD_RC"
    date
    awk '
    NF == 17 && $1 ~ /^[0-9]+$/ {
        if (++rows == 1) next
        sum += $16; count++
        if ($16 > max) max = $16
        if ($16 >= 50) high++
    }
    END {
        if (count > 0) {
            printf "Samples: %d\n", count
            printf "Average I/O Wait: %.2f%%\n", sum/count
            printf "Maximum I/O Wait: %d%%\n", max
            printf "I/O Wait >= 50%%: %.2f%% of samples\n", high/count*100
        } else exit 1
    }' "/srv/buildah-bench-$MODE-vmstat.log"
    exit "$BUILD_RC"
)
```

vmstat의 첫 행은 부팅 이후 평균이므로 제외한다. 이 awk는 실험 당시 17개 필드의 16번째 wa에 해당한다. 버전이 다르면 헤더를 확인한다. time의 real은 경과 시간이며 user/sys는 호스트 측 podman exec의 CPU 시간이지 내부 전체 빌드 CPU 시간이 아니다. timeout은 외부 exec 명령에 적용되므로 실패 후 내부 프로세스 종료를 확인한다. 결과 로그가 있으면 덮어쓰기 전에 새 MODE/경로를 사용한다.

## 7. 패키지 설치 목록 비교

```bash
(
    set -e
    set -o pipefail
    for mode in a a2 b b2 c c2; do
        grep '^Successfully installed ' "/srv/buildah-bench-$mode-build.log" |
            tail -n 1 | cut -d' ' -f3- | tr ' ' '\n' |
            sed '/^$/d' | LC_ALL=C sort > "/srv/buildah-bench-$mode-packages.txt"
        test -s "/srv/buildah-bench-$mode-packages.txt"
        wc -l "/srv/buildah-bench-$mode-packages.txt"
    done
    for mode in a b b2 c c2; do
        if diff -u /srv/buildah-bench-a2-packages.txt "/srv/buildah-bench-$mode-packages.txt"; then
            echo "A2 vs $mode: PASS"
        else
            echo "A2 vs $mode: DIFFERENT"
        fi
    done
)
```

로그의 pip 설치 목록 검증이며 패키지 파일 해시, APT 설치 버전이나 다운로드 시간이 동일함을 보장하지 않는다.

## 8. 실제 Agent 적용 전 확인사항

실험용 컨테이너와 실제 Jenkins Agent는 구분한다. 실제 적용은 별도의 신규 이미지와 Agent를 생성하며 기존 Agent의 연결 정보, 작업 경로, Secret 방식, Jenkins Job 정의와 Executor를 확인한다. 새 Agent에 전용 GraphRoot를 연결하고 `buildah info`, 실제 마운트 및 전체 Pipeline을 검증한다. Secret 값은 로그/명령 기록/공개 문서에 노출하지 않는다. 기존 Agent를 삭제하지 않으며, 실패 시 기존 FUSE Agent로 돌아간다. 전체 Pipeline 45분 제한 유지, Zot Push 결과와 Digest 검증은 후속 작업이다.
