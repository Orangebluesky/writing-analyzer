# AGENTS.md — AI 코딩 에이전트 작업 규칙

> 이 문서는 AI 코딩 에이전트(Antigravity, Cursor, Copilot 등)가 이 프로젝트를 작업할 때  
> **반드시 따라야 할 규칙**을 정리한 것입니다.

---

## 1. 프로젝트 개요

| 항목 | 내용 |
|------|------|
| **프로젝트명** | 나만의 글쓰기 분석기 (Writing Analyzer) |
| **목적** | 사용자가 입력한 글을 AI가 분석하여 요점 정리, 논리 평가, 전달력 점수를 제공하는 웹 서비스 |
| **기술 스택** | HTML · CSS · JavaScript (프론트엔드), Node.js (백엔드), OpenAI API (AI), Supabase (DB), Vercel (배포) |

---

## 2. 폴더 구조 규칙

```
writing-analyzer/
├── public/                 # 정적 파일 (HTML, CSS, 클라이언트 JS, 이미지)
│   ├── index.html          # 메인 페이지
│   ├── css/
│   │   └── style.css       # 전체 스타일
│   ├── js/
│   │   └── app.js          # 프론트엔드 로직
│   └── assets/             # 이미지, 아이콘 등
├── server/                 # 백엔드 코드
│   ├── index.js            # Express 서버 진입점
│   ├── routes/             # API 라우트
│   │   └── analyze.js      # 글 분석 API 엔드포인트
│   ├── services/           # 비즈니스 로직
│   │   ├── openai.js       # OpenAI API 호출 로직
│   │   └── supabase.js     # Supabase 클라이언트 설정
│   └── middleware/         # 미들웨어 (인증, 에러 핸들링 등)
│       └── errorHandler.js
├── docs/                   # 프로젝트 문서 (세부 구현 지침)
├── .env                    # 환경 변수 (Git에 올리지 않음)
├── .env.example            # 환경 변수 템플릿 (Git에 올림)
├── .gitignore
├── package.json
├── vercel.json             # Vercel 배포 설정
├── AGENTS.md               # 이 파일 (에이전트 작업 규칙)
├── PRD.md                  # 제품 요구사항 문서
└── README.md               # 프로젝트 소개
```

> **규칙**: 위 폴더 구조를 임의로 변경하지 마세요.  
> 새 파일이 필요하면 해당 폴더 안에 추가하되, 폴더 자체를 새로 만들지 마세요.

---

## 3. 코딩 규칙

### 3.1 언어 및 스타일

| 규칙 | 설명 |
|------|------|
| **한국어 주석** | 모든 코드 주석과 설명은 한국어로 작성합니다. |
| **변수/함수명** | 영문 camelCase를 사용합니다. 예: `analyzeText`, `logicScore` |
| **파일명** | 영문 소문자와 하이픈(-)을 사용합니다. 예: `analyze-text.js` |
| **들여쓰기** | 스페이스 2칸을 사용합니다. |
| **세미콜론** | JavaScript에서 세미콜론을 항상 사용합니다. |

### 3.2 코드 작성 원칙

1. **코드 생략 금지**: `// ... 기존 코드 ...` 같은 생략 표현을 절대 사용하지 마세요. 수정된 파일의 전체 코드를 항상 제공합니다.
2. **단계별 진행**: 한 번에 하나의 기능만 구현하고, 동작 확인 후 다음 기능으로 넘어갑니다.
3. **사전 동의**: 기존에 잘 작동하는 코드를 대폭 수정하거나 파일을 삭제하기 전에는 반드시 사용자에게 확인합니다.
4. **상세 설명**: 각 코드 블록이 어떤 역할을 하는지 한국어 주석으로 상세히 설명합니다.

### 3.3 보안 규칙 (최우선)

| 규칙 | 설명 |
|------|------|
| **API 키 노출 금지** | OpenAI API 키, Supabase 키 등은 반드시 `.env` 파일에 저장하고, 프론트엔드 코드에 직접 작성하지 않습니다. |
| **서버 경유** | AI API 호출은 반드시 백엔드(Node.js)를 통해 수행합니다. 프론트엔드에서 직접 OpenAI API를 호출하지 않습니다. |
| **입력 검증** | 사용자 입력은 서버에서 반드시 유효성 검사를 수행합니다. (빈 값, 최대 길이 등) |
| **에러 메시지** | 사용자에게 보여주는 에러 메시지에 내부 시스템 정보를 포함하지 않습니다. |

---

## 4. Git 규칙

### 4.1 커밋 메시지 형식

```
<타입>: <한국어 설명>

예시:
feat: 글 분석 API 엔드포인트 추가
fix: 텍스트 입력 시 빈 값 검증 오류 수정
style: 분석 결과 카드 레이아웃 개선
docs: PRD 문서 업데이트
```

| 타입 | 의미 |
|------|------|
| `feat` | 새로운 기능 추가 |
| `fix` | 버그 수정 |
| `style` | UI/CSS 변경 |
| `docs` | 문서 수정 |
| `refactor` | 코드 리팩토링 |
| `chore` | 설정 파일, 의존성 변경 |

### 4.2 브랜치 전략

```
main           ← 배포용 (안정 버전)
└── develop    ← 개발 통합
    ├── feat/analyze-api     ← 기능 개발
    ├── feat/ui-design       ← UI 개발
    └── fix/input-validation ← 버그 수정
```

---

## 5. API 통신 규칙

### 5.1 엔드포인트 설계

| 메서드 | 경로 | 설명 |
|--------|------|------|
| `POST` | `/api/analyze` | 텍스트 분석 요청 |
| `GET` | `/api/history` | 분석 이력 조회 |
| `GET` | `/api/history/:id` | 특정 분석 결과 조회 |
| `DELETE` | `/api/history/:id` | 특정 분석 결과 삭제 |

### 5.2 요청/응답 형식

**요청 (Request)**:
```json
{
  "text": "사용자가 입력한 글 내용",
  "title": "글 제목 (선택)"
}
```

**응답 (Response) — 성공**:
```json
{
  "success": true,
  "data": {
    "summary": "요점 정리 내용",
    "logicScore": 85,
    "deliveryScore": 78,
    "logicEvaluation": "논리 평가 상세 내용",
    "unnecessaryParts": [
      {
        "text": "불필요한 부분 텍스트",
        "reason": "해당 부분이 불필요한 이유"
      }
    ]
  }
}
```

**응답 (Response) — 실패**:
```json
{
  "success": false,
  "error": {
    "code": "INVALID_INPUT",
    "message": "분석할 텍스트를 입력해주세요."
  }
}
```

---

## 6. 환경 변수 관리

### `.env.example` 템플릿

```env
# === OpenAI API 설정 ===
OPENAI_API_KEY=여기에_OpenAI_API_키를_입력하세요

# === Supabase 설정 ===
SUPABASE_URL=여기에_Supabase_프로젝트_URL을_입력하세요
SUPABASE_ANON_KEY=여기에_Supabase_anon_키를_입력하세요

# === 서버 설정 ===
PORT=3000
NODE_ENV=development
```

> **주의**: `.env` 파일은 절대 Git에 올리지 않습니다. `.env.example`만 올립니다.

---

## 7. 의존성 관리

### 사용하는 npm 패키지 (변경 시 사전 동의 필요)

| 패키지명 | 용도 |
|----------|------|
| `express` | 웹 서버 프레임워크 |
| `cors` | CORS(교차 출처) 허용 |
| `dotenv` | 환경 변수 로드 |
| `openai` | OpenAI API 공식 클라이언트 |
| `@supabase/supabase-js` | Supabase 클라이언트 |
| `helmet` | HTTP 보안 헤더 설정 |
| `express-rate-limit` | API 호출 횟수 제한 |

> **규칙**: 새로운 패키지를 추가하기 전에 반드시 사용자에게 "이 패키지를 추가해도 될까요?"라고 확인합니다.

---

## 8. 테스트 규칙

1. 각 API 엔드포인트는 최소한 **정상 케이스 1개 + 에러 케이스 1개**를 테스트합니다.
2. 프론트엔드 기능은 **브라우저에서 직접 확인**합니다.
3. OpenAI API 호출 테스트 시 **비용이 발생**하므로 짧은 테스트 문장을 사용합니다.

---

## 9. 금지 사항

| 금지 항목 | 이유 |
|-----------|------|
| ❌ 프론트엔드에서 직접 OpenAI API 호출 | API 키가 브라우저에 노출됩니다 |
| ❌ `.env` 파일을 Git에 커밋 | 비밀 키가 공개 저장소에 올라갑니다 |
| ❌ `console.log`로 API 키 출력 | 로그를 통해 키가 유출될 수 있습니다 |
| ❌ 프레임워크(React, Vue 등) 사용 | 이 프로젝트는 순수 HTML/CSS/JS만 사용합니다 |
| ❌ TypeScript 사용 | 이 프로젝트는 JavaScript만 사용합니다 |
| ❌ 사전 동의 없이 파일 삭제/대규모 수정 | 기존 코드가 깨질 위험이 있습니다 |

---

## 10. 참고 문서

| 문서 | 경로 | 설명 |
|------|------|------|
| 제품 요구사항 | `PRD.md` | 전체 기능 요구사항 |
| 프로젝트 설정 | `docs/01_project-setup.md` | 프로젝트 초기 설정 가이드 |
| UI 구현 지침 | `docs/02_ui-implementation.md` | 화면 디자인 및 레이아웃 |
| 기능 구현 지침 | `docs/03_feature-implementation.md` | 핵심 기능 구현 방법 |
| API 연동 지침 | `docs/04_api-integration.md` | OpenAI·Supabase 연동 |
| 배포 지침 | `docs/05_deployment.md` | Vercel 배포 방법 |
| 테스트·검증 지침 | `docs/06_testing-verification.md` | 테스트 및 완료 기준 |
