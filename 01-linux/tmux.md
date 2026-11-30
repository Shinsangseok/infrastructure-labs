# tmux 터미널 세션 관리 실습

## 1. 실습 목적

- 리눅스 터미널 세션 관리
- SSH 연결 종료 시 작업 세션 유지
- 터미널 화면 분할
- 서버 및 컨테이너 모니터링 환경 구성

## 2. tmux 설치 버전 확인

```bash
tmux -V
```

실행 결과:

```text
tmux 3.2a
```

tmux가 정상적으로 설치되어 있음을 확인하였다.

## 3. tmux 실행

```bash
tmux
```

실행 결과:

```text
sessions should be nested with care, unset $TMUX to force
```

### 발생 원인

이미 tmux 세션 내부에 있는 상태에서
새로운 tmux 세션을 실행하려고 하였다.

### 해결 방법

기존 tmux 세션을 그대로 사용한다.
강제 중첩 실행은 수행하지 않는다.

## 4. 실습 결과

| 검증 항목 | 결과 |
| --- | --- |
| tmux 설치 확인 | PASS |
| tmux 버전 확인 | PASS |
| 기존 tmux 세션 감지 | PASS |
| 신규 세션 생성 | 미진행 |
| 화면 분할 | 미진행 |
| 세션 분리 및 재접속 | 미진행 |

## 5. tmux 환경변수 확인

```bash
echo $TMUX
```

실행 결과:

```text
/tmp/tmux-<UID>/default,<PID>,0
```

보안을 위해 사용자 ID 및 프로세스 ID는 마스킹하였다.

TMUX 환경변수가 설정되어 있으므로
현재 tmux 세션 내부에서 작업하고 있음을 확인하였다.

## 6. tmux 세션 목록 조회

```bash
tmux ls
```

실행 결과:

```text
0: 1 windows (created Mon Nov 30 01:31:06 2026) (attached)
```

| 항목 | 결과 |
| --- | --- |
| 세션 이름 | 0 |
| Window 개수 | 1 |
| 접속 상태 | attached |

## 7. 현재 세션 이름 확인

```bash
tmux display-message -p '#S'
```

실행 결과:

```text
0
```

### 명령어 설명

- display-message: tmux 메시지 및 상태 정보 조회
- -p: 정보를 표준 출력으로 표시
- #S: 현재 세션 이름

## 8. tmux 세션 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| tmux 설치 확인 | PASS |
| 버전 확인 | PASS |
| 환경변수 확인 | PASS |
| 세션 목록 조회 | PASS |
| 현재 세션 이름 확인 | PASS |
| 기존 세션 접속 확인 | PASS |
| 화면 분할 | 미진행 |
| 세션 분리 및 재접속 | 미진행 |