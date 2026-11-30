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

## 9. tmux 좌우 화면 분할

```bash
tmux split-window -h
```

### 명령어 설명

- split-window: 현재 Window를 여러 Pane으로 분할
- -h: 좌우 방향으로 화면 분할

실행 결과: 좌우 화면 분할 성공.

## 10. tmux 상하 화면 분할

```bash
tmux split-window -v
```

### 명령어 설명

- -v: 상하 방향으로 화면 분할

오른쪽 Pane을 상하로 분할하여
총 3개의 Pane을 구성하였다.

## 11. Pane 목록 조회

```bash
tmux list-panes
```

### 실행 결과

```text
0: [48x36] [history 17/2000, 4876 bytes] %0
1: [47x18] [history 0/2000, 1046 bytes] %1
2: [47x17] [history 0/2000, 779 bytes] %2 (active)
```

| Pane | 크기 | 위치 | 상태 |
| --- | --- | --- | --- |
| 0 | 48x36 | 왼쪽 | 정상 |
| 1 | 47x18 | 오른쪽 상단 | 정상 |
| 2 | 47x17 | 오른쪽 하단 | Active |

## 12. tmux 구성 요소

| 구성 요소 | 설명 |
| --- | --- |
| Session | 터미널 작업 세션 관리 단위 |
| Window | Session 내부의 터미널 창 |
| Pane | Window 내부의 분할된 터미널 |

현재 구성:

```text
Session 0
└── Window 0
    ├── Pane 0
    ├── Pane 1
    └── Pane 2
```

## 13. 화면 분할 검증 결과

| 검증 항목 | 결과 |
| --- | --- |
| 좌우 화면 분할 | PASS |
| 상하 화면 분할 | PASS |
| Pane 목록 조회 | PASS |
| Pane 3개 구성 | PASS |
| 활성 Pane 확인 | PASS |
| 동시 모니터링 | 미진행 |
| 세션 분리 및 재접속 | 미진행 |

tmux를 사용하여 하나의 SSH 접속 환경에서
여러 터미널 작업 공간을 구성하였다.

## 14. tmux 패키지 설치 결과 확인

```text
Installed:
  tmux-3.2a-6.el9.x86_64

Complete!
```

tmux 패키지 설치가 정상적으로 완료되었다.

## 15. tmux 실행 옵션 확인

```bash
tmux -v
```

이후 확인된 메시지:

```text
[detached (from session 0)]
```

tmux 세션 0에서 분리된 상태를 확인하였다.
세션 분리의 구체적인 입력 과정은 확인되지 않았다.

### 옵션 차이

| 옵션 | 설명 |
| --- | --- |
| -V | 설치된 tmux 버전 확인 |
| -v | 디버깅 로그 활성화 |

대문자와 소문자 옵션은 서로 다른 기능을 수행한다.

## 16. tmux 세션 분리 확인

- 세션 분리 메시지 확인: PASS
- 세션 유지 여부: 추가 확인 필요
- 기존 세션 재접속: 미검증
- 여러 Pane에서 동시 모니터링: 미검증