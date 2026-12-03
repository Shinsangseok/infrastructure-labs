# 네트워크 및 웹 기술 용어

## URI (Uniform Resource Identifier)

자원을 식별하기 위한 문자열이다.
자원의 위치를 나타내는 URL과 이름을 기반으로 식별하는 URN 등을 포함한다.

## URL (Uniform Resource Locator)

자원의 위치와 접근 방법을 나타내는 URI의 한 종류이다.
예를 들어 `https://example.com/api/health`는 HTTPS로 접근할 수 있는 자원의 주소이다.

## URN (Uniform Resource Name)

자원을 이름으로 식별하는 URI이다. 예를 들어 `urn:isbn:0451450523`이 있다.
접근 가능한 네트워크 위치를 직접 제공할 필요는 없다.

## URI와 URL의 차이

| 구분 | URI | URL |
| --- | --- | --- |
| 의미 | 자원 식별자 | 자원 위치 및 접근 방법을 나타내는 식별자 |
| 예시 | `urn:isbn:0451450523` | `https://example.com/api/health` |

모든 URL은 URI에 해당하지만 모든 URI가 URL인 것은 아니다.

## Webhook (웹훅)

특정 이벤트가 발생하면 등록된 대상 주소로 HTTP 요청을 보내 알리는 방식이다.
예를 들어 Gitea에서 Git Push가 발생하면 Tekton EventListener에 이벤트를 전달할 수 있다.

## Polling (폴링)

대상 시스템에 주기적으로 요청하여 변경 사항을 확인하는 방식이다.
Argo CD는 Git 저장소의 변경 여부를 주기적으로 확인할 수 있다.
Webhook을 설정하면 변경 이벤트를 받아 조회를 앞당길 수도 있다.

## Endpoint (엔드포인트)

서비스나 API에 접근하기 위한 통신 지점이다.
예를 들어 `GET https://example.com/api/health`는 상태 확인 API의 접근 지점을 나타낸다.

## Read Timeout / Write Timeout

네트워크 요청의 데이터를 읽거나 응답 데이터를 쓰는
과정에 적용되는 시간 제한이다.
정확한 제한 범위는 서버 구현 및 설정에 따라 달라진다.

## Broken Pipe

상대방이 연결을 종료한 상태에서 데이터를 계속 쓰려고
할 때 발생할 수 있는 오류이다.
서버 Timeout이나 연결 종료 등이 원인일 수 있다.

## 참고 문서

- [RFC 3986 — URI Generic Syntax](https://www.rfc-editor.org/rfc/rfc3986.html#section-1.1.3)
- [Tekton Triggers](https://tekton.dev/docs/triggers/)
- [Argo CD FAQ](https://argo-cd.readthedocs.io/en/stable/faq/)
