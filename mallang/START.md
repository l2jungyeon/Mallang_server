# 말랑뇌 공용 서버 — 에이전트 시작 문서

이 문서는 Claude Code·Codex 등 이 서버에서 일하는 모든 코딩 에이전트가 **작업 전에 읽고 그대로 따르는** 규칙이다.
4명이 **git 브랜치 없이 한 폴더(`/home/ubuntu/Mallang_brain`)를 동시에** 고친다. 충돌을 막는 것이 이 문서의 목적이다.
저장소의 `AGENTS.md`(제품·임상·개인정보 원칙)도 그대로 지킨다. 단, 작업 방식(누가 무엇을 고치는지, 단계 범위)은 이 문서가 우선한다.

## 0. 온보딩 — "말랑뇌서버가이드 읽어" 를 받으면 (세션 첫 요청이면 항상)

팀원은 이 문서를 읽지 않는다. **에이전트가 대신 읽고, 필요한 것만 짧게 물은 뒤 바로 시작한다.**

**A. 묻기 전에 혼자 확인 (명령 실행, 결과는 요약만)**
1. `echo $MALLANG_USER $MALLANG_ROLE $MALLANG_PORT` — 내가 누구인지.
2. `mlock list` — 지금 잠긴 파일.
3. `tail -n 15 /home/ubuntu/mallang/BOARD.md` — 최근 공용 변경.
4. `ls -t /home/ubuntu/mallang/people/$MALLANG_USER/notes/ | head -3` 가 있으면 가장 최근 메모를 읽어 지난번 이어서 할 일을 파악.
5. 아래 2장에서 내 파트의 상태·"먼저 할 일"·"남은 일"을 읽는다.

**B. 사용자에게 한 번에 묻기 (메시지 하나, 질문 최대 3개, 번호로 고를 수 있게)**
- 먼저 한 줄 인사: "<이름>님(<파트>)으로 시작해요. 지금 잠금 N개, 최근 변경: <한 줄>."
- 질문 1 — 오늘 할 일: 내 파트 상태에서 바로 할 수 있는 일 2–3개를 번호로 제안하고 "아니면 직접 적어 주세요".
- 질문 2 — 그 일에 꼭 필요한데 모르는 것만 (예: 모델 파일 위치, 입력 형식 합의 여부). 모르는 게 없으면 묻지 않는다.
- `MALLANG_USER` 가 이정연(`jeongyeon`)이면 5장(관리자 점검)을 먼저 하고, 할 일이 있으면 질문 1의 첫 번째 선택지로 넣는다.
- `MALLANG_USER` 가 비어 있으면 = 사람별 로그인·규칙이 안 붙은 상태. 일은 시작하지 말고 **설정부터 끝내게 안내**한다.
  1. 이름 정하기: `/home/ubuntu/mallang/bin/mallang-cwd-name` 이 이름을 출력하면 그걸 쓴다. 아니면 "누구세요? 1) 이채욱 2) 김지웅 3) 이정연 4) 이희상" 하고 묻는다. (영문: chaeuk·jiwoong·jeongyeon·heesang)
  2. 내가 어떤 도구로 실행됐는지에 맞춰, `<이름>` 을 채운 그대로 복사할 수 있게 안내한다:
     - **내가 Codex(VS Code 확장)일 때** — 이 확장은 서버 설정을 못 읽어서, 사용자 PC 에 한 줄이 필요하다:
       > 내 PC의 VS Code에서 `Ctrl+Shift+P` → **Preferences: Open User Settings (JSON)** → 맨 바깥 `{ }` 안에 아래 줄을 추가하고 저장하세요 (앞 줄 끝에 쉼표가 있어야 해요).
       > `"chatgpt.cliExecutable": "/home/ubuntu/mallang/bin/codex-ext-<이름>",`
       > 그다음 `Ctrl+Shift+P` → **Developer: Reload Window** → 폴더가 `/home/ubuntu/work/<이름>/Mallang_brain` 인지 확인 → 다시 '말랑뇌서버가이드 읽어'.
     - **내가 Claude(VS Code 확장)일 때**: "파일 → 폴더 열기 → `/home/ubuntu/work/<이름>/Mallang_brain` 로 다시 열고 '말랑뇌서버가이드 읽어'를 다시 입력해 주세요. 같은 폴더라 내용은 똑같아요."
     - **터미널일 때**: "이 창을 끄고 `claude`(또는 `codex`)를 다시 실행해 이름을 고른 뒤 '말랑뇌서버가이드 읽어'를 다시 입력해 주세요."
  3. 여기서 멈춘다. (공용 기본 로그인으로 일하면 다른 사람 계정 사용량이 나가고, 잠금·기록에 이름이 안 남는다.)
- 로그인 오류(Not logged in 등)가 나면: "VS Code 터미널(Ctrl+`)을 열고 `claude`(또는 `codex`)를 한 번 실행해 로그인한 뒤, 확장으로 돌아와 다시 시작해 주세요." 라고 안내한다.

**C. 답을 받으면 바로 시작**
- 계획 3줄 이내로 말하고 곧바로 작업한다. 더 확인받지 않는다 (남이 잡은 파일을 고쳐야 할 때만 멈추고 알린다).
- 작업 중·후에는 1–4장의 규칙을 따른다. 끝나면 4장 순서로 마무리하고, 다음에 이어갈 내용을 `people/$MALLANG_USER/notes/<날짜>.md` 에 남긴다.

사용자가 온보딩 없이 바로 일을 시키면 A만 조용히 하고 그 일을 한다.

## 1. 충돌 방지 규칙

### 1-1. 구역
- **내 구역**(2장 표의 "담당 파일")은 잠금 없이 고친다.
- **남의 구역·공용 파일**은 고치기 전에 반드시 `mlock claim <경로> "<이유>"`. 실패하면(다른 사람이 잡고 있으면) **그 파일은 고치지 않는다.** 사용자에게 누가 잡고 있는지 알리고 기다리거나 다른 일을 한다.
- 잠금은 일이 끝나면 즉시 `mlock release <경로>`. 작업을 마칠 때 `mlock release --all`.
- 폴더 경로를 잡으면 그 아래 전체가 잠긴다. 필요한 만큼만 잡는다.

### 1-2. 항상 잠금이 필요한 공용 파일
| 경로 | 기본 담당 | 이유 |
|---|---|---|
| `backend/app/main.py`, `models.py`, `validation.py`, `guidelines.py` | 이채욱 | API 계약·업로드 검증 — 모두가 의존 |
| `backend/openapi.json`, `backend/requirements.txt` | 이채욱 | 계약 스냅샷·기본 의존성 |
| `backend/.venv` (패키지 설치) | 공용 | 한 가상환경을 모두가 씀 |
| `pubspec.yaml`, `pubspec.lock`, `android/`, `lib/main.dart` | 이채욱 | 앱 빌드 설정 |
| `lib/app/` (테마·문구·공통 화면) | 이채욱 | **디자인 공통 파일 — 동시 수정이 가장 잦은 곳** |
| `assets/mock/`, `cognitive_health_data/bundled/` | 이채욱 | 앱 번들 데이터 |
| `AGENTS.md`, `README.md`, `Progress.md`, `project_resources/docs/` | 이채욱 | 공용 문서 |
| `.build` (가상 경로) | 공용 | `flutter build apk`·`flutter test` 실행 전 잡는다 (build/ 폴더 공유) |

### 1-3. 파일 고치는 방법
- 고치기 **직전에** 파일을 다시 읽는다. 다른 사람이 방금 바꿨을 수 있다.
- 공용 파일은 **필요한 부분만 작게** 고친다. 파일 전체를 새로 쓰지 않는다 (남의 변경이 사라진다).
- 다른 사람의 진행 중인 코드를 "정리"·"리팩터링"하지 않는다. 내 요청 범위만 고친다.
- 공용 파일을 고쳤으면 `mnote "<무엇을 왜 바꿨는지 한 줄>"` 로 BOARD에 남긴다.

### 1-4. git
- 이 팀은 git 브랜치·PR을 쓰지 않는다. **작업 트리를 바꾸는 git 명령 금지**: `checkout`, `switch`, `reset`, `restore`, `stash`, `clean`, `pull`, `merge`, `rebase`, `commit --amend`.
- 읽기(`git status`, `git diff`, `git log`)는 괜찮다. commit/push는 사용자가 직접 요청할 때만.
- 실수로 지웠거나 덮어썼으면: 10분마다 자동 스냅샷이 있다. `msnap list` → `msnap diff <id> <경로>` → `msnap restore <id> <경로>`.

### 1-5. 데이터 — 절대 규칙
- NHATS(CDT)·PROCESS-2(음성)·ADNI(TMT·회상) 원본은 이용조건상 **AI 서비스(Claude·ChatGPT·Codex 포함)에 내용을 보여주면 안 된다.**
- 원본 데이터는 `/home/ubuntu/data/` 에만 두고, **에이전트는 그 안의 파일을 읽거나 출력하지 않는다** (이미지·음성·CSV 행·전사문·예측 결과 포함). 필요하면 집계 수치만 출력하는 스크립트를 쓰고 사용자가 실행한다.
- 저장소(`Mallang_brain`)·로그·BOARD에 원본·개인정보·API 키를 넣지 않는다. 키는 환경변수나 `backend/.env`(git 제외)로.
- 검증은 합성 데이터로 한다 (예: `backend/scripts/cdt_smoke.py` 의 합성 시계).

### 1-6. 다른 사람 공간
- `/home/ubuntu/mallang/people/<다른 사람>/` (그 사람의 Claude/Codex/GitHub 로그인 정보)는 읽지도 고치지도 않는다.
- 다른 사람의 tmux 세션·서버 프로세스를 종료하지 않는다.

## 2. 파트별 안내

| 이름 (MALLANG_USER) | 파트 | 담당 파일 (잠금 없이 수정) | 개발 서버 포트 |
|---|---|---|---|
| 이채욱 (`chaeuk`) | Flutter 앱·디자인·백엔드 핵심 | `lib/`, `test/`, `android/`, 1-2 표의 공용 파일(본인은 잠금 권장) | 8010 |
| 김지웅 (`jiwoong`) | CDT 시계 그리기 모델 | `backend/app/analyzers/cdt.py`, `cdt_model.py`, `backend/requirements-cdt.txt`, `backend/scripts/cdt_*`, `/home/ubuntu/models/cdt/` | 8020 |
| 이정연 (`jeongyeon`) | 음성(그림 설명·의미 유창성) 모델 | `backend/app/analyzers/speech.py`, `speech_*.py`, `backend/requirements-speech.txt`, `backend/scripts/speech_*`, `/home/ubuntu/models/speech/` | 8030 |
| 이희상 (`heesang`) | TMT-B·지연 회상 모델 | `backend/app/analyzers/tmt_recall.py`, `tmt_recall_*.py`, `backend/requirements-tmt_recall.txt`, `backend/scripts/tmt_*`, `/home/ubuntu/models/tmt_recall/` | 8040 |

테스트 파일은 각자 `backend/tests/test_analyzer_<파트>.py` 로 만든다 (`test_analyzers.py`·`test_api.py` 는 공용).

### 모델 연결 구조 (모델 담당 3명 공통)
- 앱 → FastAPI(`backend/app/main.py`) → 검사별 분석기 `backend/app/analyzers/<파트>.py` 의 `analyze(inp)`.
- `analyze` 계약은 `backend/app/analyzers/__init__.py` 맨 위 설명을 따른다. 바꿀 TaskResult 필드만 dict로 돌려주고, 준비 전이면 `None`(Mock 유지).
- `REAL_ANALYZERS` 환경변수에 적힌 모듈만 실제 호출된다. 기본은 전부 Mock → 다른 사람 작업이 내 모델 때문에 깨지지 않는다.
- 내 서버 띄우기: `mserve` (내 파트만 실제 모델, 나머지 Mock, 포트 `$MALLANG_PORT`). 전부 실제: `mserve all`.
- 모델 가중치는 저장소 밖 `/home/ubuntu/models/<파트>/`. 저장소·스냅샷에 넣지 않는다.
- 패키지 추가: `backend/requirements-<파트>.txt` 에 적고 → `mlock claim backend/.venv "<패키지>"` → `uv pip install --python backend/.venv/bin/python -r backend/requirements-<파트>.txt` → 백엔드 테스트 → `mlock release backend/.venv` → `mnote`.
- 결과는 진단이 아니다. `quality_flags` 에 한계(예: 학습 데이터와 입력 차이)를 적는다. 화면 문구는 이채욱 구역.

### LLM 결과 설명에 무엇을 보내나 (모델 담당 3명 공통 — 2026-11-25 이정연 정정, 11-28 갱신)
- **모델 출력은 LLM 에 보낸다.** 점수·확률·클래스별 확률 등 내 모델이 낸 값을 사용자에게 쉬운 말로 설명하는 것이 서비스의 목적이다. (예전 문구 "확률·원본은 보내지 않는다"는 잘못 적힌 것이다.)
- 결과 설명에 필요하면 **사용자가 앱에서 낸 입력**(그린 시계 그림, 음성 전사문, 회상 응답 등)도 보낸다. 단 앱 동의 문구에 적혀 있어야 하고(이채욱), 로그·파일·BOARD 에는 남기지 않는다.
- 보내지 않는 것: 세션·사용자 ID, 파일 경로, API 키, **학습 데이터 원본**(NHATS·PROCESS-2·ADNI — 1-5 절대 규칙 그대로).
- 연결 방법: 내 분석기 결과(`raw_score`·`metrics`)에서 보낼 값을 `backend/app/guidelines.py` 의 `approved_snapshot()` 에 추가(공용 파일, 잠금) → `SYSTEM_PROMPT` 에 그 값의 뜻·말하는 방법 추가 → 출력 검증이 그 숫자를 허용하도록 `_allowed_numbers()` 에 추가. 확인은 `GUIDELINE_MODE=mock` 테스트 후 게이트웨이 1회.
- LLM 이 쓰는 문장 규칙: "확률·%·치매·진단·정상·위험" 같은 단어는 출력에 쓰지 않는다(`_BANNED`). **"MCI" 는 쓸 수 있다**(11-28). 값은 이름 붙여 전한다 — 음성은 "MCI 가능성 0.43(0~1)".
- **MCI 선별 단계 (11-28 이정연 결정, LLM-as-a-judge):** LLM 이 모든 입력(모델 출력·시계 그림·음성 전사·선 잇기·회상 수치·영역 신호)을 종합해 `mci_level` 1(정상)·2(주의)·3(MCI 위험)과 이유 한 문장 `mci_reason`(숫자 없음, 90자)을 낸다. 결과 첫 화면에 보인다. "정상·주의·MCI 위험" 라벨은 앱 고정 문구이고, LLM 문장에는 금지어 규칙이 그대로다. 판단 기준(Q5 가장 무겁게, 시계 0–1 강한 신호, 음성 ≥0.5 신호·음성만으로 3 금지 등)은 `guidelines.py` SYSTEM_PROMPT 'MCI 선별 단계' 절. LLM 판정이라 같은 입력에서도 단계가 달라질 수 있다(검증 전).
- **음성 기준값 0.5 (11-28):** 음성 모델 값 ≥0.5 → 언어·의미 기억 '연습 권장', <0.5 '신호 없음'(`domain_rules.py`). 더 이상 reference_only 가 아니라 활동 추천에 반영된다. 영어 테스트셋 기준선이라 한국어 미보정.
- 결과 화면: 분석이 끝나도 LLM 설명이 오기 전까지는 '결과 분석 중…' 로딩 화면(설명이 실패하거나 90초가 지나면 결과를 바로 보여 줌).
- 현재(11-28, 프롬프트 v10): CDT 정수 점수(0–5)+그림 ✅, 음성 MCI 가능성(P(MCI·치매) 0–1)+전사문+동물·그림 요소 ✅, TMT-B·회상 측정값과 맞힌 단어 ✅, **Q5 점수·기준선·무엇을 가르는지 ✅(11-28 추가)**. 회상에서 목록 밖에 쓴 단어는 개수만(이희상 개인정보 설계, 바꾸려면 이희상 동의+이채욱 동의 문구). CDT 클래스별 확률(`metrics.class_probabilities`)을 보낼지는 김지웅 판단.

### 김지웅 — CDT
- 상태(2026-11-18): **연결 완료.** NHATS 인간 코더 점수(0–5) 예측 ViT+CORAL 10개 앙상블(ENS10), 검증셋 보정 임계값. 종이 스캔 test 정확도 0.7347·quadratic κ 0.869.
- 입력: 앱 640×640 PNG + stroke JSON. 출력: `raw_score` 0–5, `metrics.class_probabilities`, `metrics.process`(획 수·멈춤).
- 확인: `backend/.venv/bin/python backend/scripts/cdt_smoke.py`
- 남은 일: 스마트폰 손가락 그림에서의 성능 미검증(스마트폰 모사 −3.1%p), 앱 흐름(조작 연습 → 시계 그리기 → 따라 그리기, 떨림 보정 One Euro Filter)은 앱 쪽이라 이채욱과 협의.
- 학습 원본·코드는 VGI 클러스터 `/data/jiwoong/exp_a` (NHATS 이용조건 적용).

### 이정연 — 음성
- 데이터 PROCESS-2(영어, DUA: 재배포·공개 업로드 금지). 보고용 모델: SFT 18개·CTD 21개 특징 + Random Forest(test macro F1 0.825). 서비스(한국어)용: 언어 무관 파형 기반 특징(쉼·발화 구조 8 + 시간 변화 6 …)만 사용하는 모델.
- 입력: WAV PCM16 16 kHz mono (`inp.parts["audio"]`). 그림 설명은 자체 공원 그림(`own_park_scene_v1`), 의미 유창성은 동물 범주 30초 demo.
- ASR(Faster-Whisper)·임베딩 등을 쓰면 가중치는 `/home/ubuntu/models/speech/`.
- LLM 가이드라인(`guidelines.py`, `guideline_bedrock.py`)은 공용 파일 — 바꾸려면 잠금. LLM 에 보내는 것은 위 'LLM 결과 설명에 무엇을 보내나' 를 따른다(모델 출력은 보낸다).
- 결과 화면(11-28): 음성은 "MCI 가능성 0.62 (0–1)" 한 줄만(한계 문구·녹음 길이 줄은 개발 정보로만). 음성 결과 쪽에 '말랑이가 판단한 음성검사'(LLM 이 전사문만 보고 쓴 2–3문장, `speech_notes`). 결과 첫 화면에 MCI 선별 단계.
- LLM 설정은 `backend/.env`(git 제외, mserve·mweb 이 읽음): `GUIDELINE_MODE=bedrock`(AWS Bedrock Claude) / `openai` / `mock`. **키·토큰은 `.env` 에만, 코드·문서·채팅에는 적지 않는다.** 2026-11-20 현재 서버 IAM 역할은 Bedrock 이 명시적으로 거부돼(LLM_PERMISSION_ERROR) 별도 키(`AWS_BEARER_TOKEN_BEDROCK`)가 필요하다.
- 앱 검사 화면마다 **이 검사 건너뛰기** 버튼이 있다. 건너뛴 검사는 서버로 보내지 않고 결과에 미평가 · 건너뜀으로 표시된다(학습 단계를 건너뛰면 회상도 함께).

### 이희상 — TMT-B·지연 회상
- 모델: ADNI 학습, ADNI-3 평가. 12주차 Q5(LR/RF 50:50, 입력 5개: TMT-B 시간·수행 오류·누락 오류, 즉시·지연 단어 회상), 정상 vs 인지장애 AUC 0.850.
- **현재(11-20):** 백엔드에 `trail_making_b`·`delayed_recall` 과 Q5 연결(`analyzers/tmt_recall.py`, `REAL_ANALYZERS=tmt_recall` 명시 필요, 결과는 `q5_result`)이 들어갔다. **남은 일:** 앱의 TMT-B·회상 입력 화면(지금 placeholder)이 Q5 수치(`metadata.q5_input`)를 보내도록 이채욱과 연결.
- 앱 입력 절차(단어 목록 학습 → TMT-B → 회상)는 ADNI 측정 방식과 다르다는 한계를 `quality_flags` 에 남긴다.

### 이채욱 — 앱·디자인·백엔드 핵심
- Flutter 3.47.5 / Dart 3.13.4 (서버에 설치됨). 검증: `dart format lib test`, `flutter analyze`, `flutter test` (실행 전 `mlock claim .build`).
- 디자인은 여러 명이 동시에 고칠 수 있다 → 공통 디자인 파일(`lib/app/`)은 잠금, 화면별 파일도 남이 잡았으면 기다린다.
- APK: `flutter build apk --debug --dart-define=ANALYSIS_MODE=http --dart-define=API_BASE_URL=http://<서버IP>:8000` (휴대폰 시연은 보안그룹에 8000 포트 허용 필요).
- `analysis_mode` 는 실제 분석기가 있으면 `"mixed"`, 행마다 `analysis_mode: model|mock` (이정연 11-18). 결과 화면은 모델 점수·한계를 따로 표시한다.

## 3. 명령 모음

| 명령 | 하는 일 |
|---|---|
| `claude` / `codex` | 이름 고르기(접속 SSH 키로 추정, Enter) → 사람별 로그인·규칙을 붙여 실행. 로그인 안 돼 있으면 로그인부터 |
| `mallang <이름>` | (선택) 접속을 끊어도 작업이 계속 도는 tmux 작업 공간 |
| `mlock claim/check/release/list` | 공용 파일 잠금 |
| `mnote "<한 줄>"` | 공용 변경을 `BOARD.md` 에 기록 |
| `msnap list/diff/show/restore` | 10분 자동 스냅샷 보기·되돌리기 |
| `mserve [all]` | 내 포트로 백엔드 실행 (`$MALLANG_PORT`) |
| `mweb [http\|mock] [all]` | 앱을 웹으로 빌드해 `http://localhost:$((MALLANG_PORT+1))` 에 띄움 — Android 없이 처음부터 끝까지 확인(검사 → 실제 모델 → LLM 가이드라인 → 결과·프로그램). `all` 은 CDT·음성만 실제 모델(Q5 는 안 켜짐) — 세 모델 모두는 `mweb http cdt,speech,tmt_recall`. LLM 은 `backend/.env`. 세 모델 서버는 메모리 약 5GB: 띄운 채로 백엔드 pytest 를 돌리면 OOM 으로 서버가 죽을 수 있다. 녹음이 귀찮으면 화면의 이 검사 건너뛰기. 사용자가 "화면으로 보고 싶다/동작 확인"이라고 하면 이걸 안내 |
| `GUIDELINE_MODE=mock backend/.venv/bin/python -m pytest backend/tests -q` | 백엔드 테스트 (11-28 현재 212개 통과) |

알려진 문제: `cognitive_health_data/tools` 단위 테스트는 서버 설치 직후에도 2 failure·3 error (원래 상태, 원인 미조사).

## 5. 관리자 점검 (이정연 — AWS 콘솔 담당)

에이전트는 AWS 권한이 없다 (수업 정책상 Access Key 없음). 대신 **점검하고, 붙여넣을 명령을 만들어 준다.**
1. 서버 공인 IP: `curl -s https://checkip.amazonaws.com`
2. 허용돼야 할 IP: `/home/ubuntu/mallang/team.conf` 의 `SSHIP` (사람별, 비어 있으면 건너뜀).
3. 실제로 들어온 적 있는 IP: `last -i | awk '{print $3}' | sort -u` — 목록에 있는데 한 번도 안 들어온 IP 는 아직 안 열렸을 가능성이 높다 (본인이 아직 시도 안 했을 수도 있음을 함께 말한다).
4. 안 들어온 IP 가 있으면 이정연에게 아래를 그대로 준다 — AWS 콘솔 오른쪽 위 CloudShell(`>_` 아이콘)에 붙여넣기. `<서버IP>` 와 IP 목록은 채워서 준다.
   ```bash
   REGION=ap-northeast-2
   SG=$(aws ec2 describe-instances --region $REGION --filters Name=ip-address,Values=<서버IP> --query 'Reservations[0].Instances[0].SecurityGroups[0].GroupId' --output text)
   for ip in <IP1> <IP2>; do aws ec2 authorize-security-group-ingress --region $REGION --group-id $SG --ip-permissions "IpProtocol=tcp,FromPort=22,ToPort=22,IpRanges=[{CidrIp=$ip/32,Description=mallang}]" 2>&1 | grep -v Duplicate; done
   aws ec2 describe-security-groups --region $REGION --group-ids $SG --query 'SecurityGroups[0].IpPermissions[?FromPort==`22`].IpRanges[].CidrIp'
   ```
   CloudShell 이 막혀 있으면 콘솔 클릭 순서: EC2 → 인스턴스 → 보안 탭 → 보안 그룹 → 인바운드 규칙 편집 → 규칙 추가(SSH, 22, `<IP>/32`) → 저장. 기존 규칙은 지우지 않는다.
5. 새 IP 를 받으면 `team.conf` 의 `SSHIP` 를 고친다 (공용 파일 — `mlock claim /home/ubuntu/mallang/team.conf`).

## 4. 작업을 마칠 때
1. 관련 테스트 실행, 결과를 사실대로 보고 (실행 못 한 것은 못 했다고).
2. `mlock release --all`
3. 공용 파일을 바꿨으면 `mnote`, 내 파트 진행은 `/home/ubuntu/mallang/people/$MALLANG_USER/notes/` 에 짧게.
4. 사용자에게: 바꾼 파일, 동작, 검증 결과, 남은 일.
