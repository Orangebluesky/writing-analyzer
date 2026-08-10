# 01. 프로젝트 생성 및 설정 지침

> 이 문서는 프로젝트를 처음 만들 때 필요한 모든 설정 과정을 단계별로 설명합니다.  
> 비전공자도 따라할 수 있도록 각 단계를 상세히 기술합니다.

---

## 1. 사전 준비물

프로젝트를 시작하기 전에 아래 도구들이 설치되어 있어야 합니다.

| 도구 | 설명 | 설치 확인 명령어 |
|------|------|------------------|
| **Node.js** (v18 이상) | JavaScript를 컴퓨터에서 실행할 수 있게 해주는 프로그램 | `node -v` |
| **npm** | Node.js 패키지(라이브러리) 관리 도구 — Node.js 설치 시 자동 설치됨 | `npm -v` |
| **Git** | 코드 버전 관리 도구 | `git --version` |
| **VS Code** (권장) | 코드 편집기 | — |

> 💡 **Node.js 설치 방법**: [nodejs.org](https://nodejs.org) 에서 LTS 버전을 다운로드하여 설치합니다.

---

## 2. 프로젝트 폴더 생성

### 2.1 폴더 구조 만들기

```bash
# 1단계: 프로젝트 루트 폴더 생성
mkdir writing-analyzer
cd writing-analyzer

# 2단계: 하위 폴더들 생성
mkdir -p public/css
mkdir -p public/js
mkdir -p public/assets
mkdir -p server/routes
mkdir -p server/services
mkdir -p server/middleware
mkdir -p docs
mkdir -p supabase/migrations
```

> 📂 **폴더 역할 설명**:
> - `public/` → 사용자가 브라우저에서 보는 파일들 (HTML, CSS, JS)
> - `server/` → 서버에서 실행되는 코드 (API, DB 연결 등)
> - `docs/` → 지금 읽고 있는 이 문서들이 있는 곳
> - `supabase/migrations/` → 데이터베이스 테이블 생성 SQL 파일

---

## 3. package.json 초기화

```bash
npm init -y
```

이 명령어를 실행하면 `package.json` 파일이 자동으로 생성됩니다.  
생성된 파일을 아래와 같이 수정합니다:

```json
{
  "name": "writing-analyzer",
  "version": "1.0.0",
  "description": "AI 기반 글쓰기 분석 서비스",
  "main": "server/index.js",
  "scripts": {
    "start": "node server/index.js",
    "dev": "node --watch server/index.js"
  },
  "keywords": ["writing", "analyzer", "ai", "openai"],
  "author": "",
  "license": "ISC"
}
```

> 📝 **scripts 설명**:
> - `npm start` → 서버를 실행하는 명령어 (배포 환경에서 사용)
> - `npm run dev` → 개발 중 서버를 실행하고, 코드 변경 시 자동으로 재시작 (Node.js 18+ 내장 기능)

---

## 4. npm 패키지 설치

### 4.1 필수 패키지 설치

```bash
npm install express cors dotenv openai @supabase/supabase-js helmet express-rate-limit
```

| 패키지명 | 쉬운 설명 |
|----------|-----------|
| `express` | 웹 서버를 쉽게 만들어주는 도구 — Node.js에서 가장 인기 있는 웹 프레임워크 |
| `cors` | 다른 주소(도메인)에서 우리 서버에 요청할 수 있게 허용해주는 도구 |
| `dotenv` | `.env` 파일에 적어둔 비밀 값(API 키 등)을 코드에서 읽을 수 있게 해주는 도구 |
| `openai` | OpenAI의 AI(ChatGPT 등)를 코드에서 사용할 수 있게 해주는 공식 도구 |
| `@supabase/supabase-js` | Supabase 데이터베이스에 연결하고 데이터를 읽고 쓸 수 있게 해주는 도구 |
| `helmet` | 서버의 보안을 강화해주는 도구 — 해킹을 방지하는 HTTP 헤더를 자동 설정 |
| `express-rate-limit` | 짧은 시간에 너무 많은 요청이 오면 차단해주는 도구 — API 남용 방지 |

---

## 5. 환경 변수 설정

### 5.1 `.env.example` 파일 생성 (Git에 올리는 템플릿)

```env
# ============================================
# 이 파일은 환경 변수의 "양식"입니다.
# 실제 값은 .env 파일에 작성하세요.
# ============================================

# --- OpenAI API 설정 ---
# OpenAI 사이트(platform.openai.com)에서 API 키를 발급받아 입력
OPENAI_API_KEY=sk-여기에_실제_키를_입력하세요

# --- Supabase 설정 ---
# Supabase 대시보드 > Settings > API 에서 확인
SUPABASE_URL=https://여기에_프로젝트_URL을_입력하세요.supabase.co
SUPABASE_ANON_KEY=여기에_anon_키를_입력하세요

# --- 서버 설정 ---
PORT=3000
NODE_ENV=development
```

### 5.2 `.env` 파일 생성 (Git에 올리지 않는 실제 값)

```bash
# .env.example을 복사하여 .env 파일을 만듭니다
cp .env.example .env
```

그리고 `.env` 파일을 열어서 실제 API 키 값을 입력합니다.

> ⚠️ **주의**: `.env` 파일은 절대 Git에 올리지 마세요! `.gitignore`에 이미 포함되어 있습니다.

---

## 6. API 키 발급 방법

### 6.1 OpenAI API 키

1. [platform.openai.com](https://platform.openai.com) 에 로그인
2. 좌측 메뉴에서 **API keys** 클릭
3. **"Create new secret key"** 버튼 클릭
4. 키 이름을 "writing-analyzer"로 입력하고 생성
5. 생성된 키(`sk-`로 시작)를 복사하여 `.env` 파일의 `OPENAI_API_KEY`에 붙여넣기

> 💰 **비용 안내**: OpenAI API는 사용량에 따라 과금됩니다.  
> GPT-4o-mini 기준, 한 번 분석 시 약 $0.01~$0.03 정도 소요됩니다.

### 6.2 Supabase 프로젝트 생성

1. [supabase.com](https://supabase.com) 에 로그인
2. **"New Project"** 버튼 클릭
3. 프로젝트 이름: `writing-analyzer`
4. 데이터베이스 비밀번호 설정 (안전한 곳에 기록해두세요)
5. Region(지역): `Northeast Asia (Tokyo)` 선택 (한국에서 가장 빠름)
6. 생성 후 **Settings > API** 에서:
   - `Project URL` → `.env`의 `SUPABASE_URL`에 복사
   - `anon public` 키 → `.env`의 `SUPABASE_ANON_KEY`에 복사

---

## 7. Git 초기화

```bash
# 1단계: Git 저장소 초기화
git init

# 2단계: 모든 파일 스테이징 (추적 시작)
git add .

# 3단계: 첫 번째 커밋
git commit -m "chore: 프로젝트 초기 설정 완료"
```

### 7.1 GitHub에 올리기

```bash
# 1단계: GitHub에서 새 저장소(Repository)를 만든 후, 아래 명령어 실행
# (GitHub 저장소 URL은 본인의 것으로 교체)

git remote add origin https://github.com/본인아이디/writing-analyzer.git

# 2단계: main 브랜치로 설정
git branch -M main

# 3단계: GitHub에 업로드
git push -u origin main
```

> 💡 **Git을 처음 사용한다면**:
> - `git init` = "이 폴더를 Git으로 관리하겠다"는 선언
> - `git add .` = "모든 파일을 기록 대상에 추가"
> - `git commit -m "메시지"` = "현재 상태를 저장점(스냅샷)으로 기록"
> - `git push` = "내 컴퓨터의 기록을 GitHub에 업로드"

---

## 8. vercel.json 설정

프로젝트 루트에 `vercel.json` 파일을 생성합니다:

```json
{
  "version": 2,
  "builds": [
    {
      "src": "server/index.js",
      "use": "@vercel/node"
    },
    {
      "src": "public/**",
      "use": "@vercel/static"
    }
  ],
  "routes": [
    {
      "src": "/api/(.*)",
      "dest": "server/index.js"
    },
    {
      "src": "/(.*)",
      "dest": "public/$1"
    }
  ]
}
```

> 📝 **이 파일의 역할**: Vercel에 배포할 때 "어떤 파일이 서버 코드이고, 어떤 파일이 화면(정적 파일)인지"를 알려줍니다.

---

## 9. 프로젝트 설정 완료 체크리스트

| 체크 | 항목 |
|------|------|
| ☐ | Node.js v18 이상 설치됨 (`node -v`로 확인) |
| ☐ | `npm init -y`로 package.json 생성됨 |
| ☐ | 필수 npm 패키지 7개 설치됨 |
| ☐ | `.env.example` 파일 생성됨 |
| ☐ | `.env` 파일 생성 및 API 키 입력 완료 |
| ☐ | `.gitignore`에 `.env`와 `node_modules/` 포함 확인 |
| ☐ | `git init` + 첫 커밋 완료 |
| ☐ | 폴더 구조가 AGENTS.md와 일치함 |
