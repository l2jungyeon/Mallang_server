# 말랑뇌 공용 서버 설정 백업 (2026-12-15)

앱·백엔드 코드는 `l2jungyeon/Mallang_brain`, 모델 가중치는 그 저장소의 Release `models-2026-12-15`.

| 경로 | 서버 위치 |
|---|---|
| `mallang/` | `/home/ubuntu/mallang/` — 팀 도구(`bin/`: mlock·mnote·msnap·mserve·mweb·claude/codex 실행기), START.md, BOARD.md |
| `mallang/team.conf.example` | `team.conf` (IP 가림) |
| `etc/caddy/Caddyfile` | HTTPS 리버스 프록시 |
| `etc/systemd/system/mallang-api.service` | 공개 API 서비스 (127.0.0.1:8100) |
| `etc/mallang/api.env.example` | `/etc/mallang/api.env` — 변수 이름만, 값은 직접 채움 |
| `setup/01_base_tools.sh` | 서버 기본 도구 설치 |

넣지 않은 것: `people/`(각자 로그인 정보), `locks/`, 스냅샷, `/home/ubuntu/data`(학습 원본 — 이용조건상 금지), `backend/.env`·`api.env` 값, `deploy/`(빌드 결과).
