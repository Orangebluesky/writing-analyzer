# 05. 배포 지침 (Vercel)

> 이 문서는 완성된 글쓰기 분석기를 Vercel에 배포하여  
> 누구나 인터넷에서 접속할 수 있게 만드는 방법을 설명합니다.

---

## 1. 배포 구조 이해

```
[개발 환경 — 내 컴퓨터]              [배포 환경 — Vercel 클라우드]
                                    
  node server/index.js              Vercel이 자동으로 서버 실행
  → localhost:3000 접속              → https://내프로젝트.vercel.app 접속
                                    
  public/ → 정적 파일               public/ → Vercel CDN에서 제공
  server/ → Express 서버             server/ → Vercel Serverless Function
```

> 💡 **Vercel이란?**: 웹 사이트를 인터넷에 올려주는 서비스입니다.  
> GitHub에 코드를 올리면 자동으로 배포해줍니다. 무료 플랜으로 시작할 수 있습니다.

---

## 2. 사전 준비

| 순서 | 항목 | 설명 |
|------|------|------|
| 1 | Vercel 계정 | [vercel.com](https://vercel.com) 에서 GitHub 계정으로 가입 |
| 2 | GitHub 저장소 | 프로젝트 코드가 GitHub에 올라가 있어야 함 |
| 3 | Vercel CLI (선택) | 터미널에서 배포할 경우 필요: `npm i -g vercel` |

---

## 3. vercel.json 설정 파일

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
      "src": "/(.*\\.(html|css|js|png|jpg|svg|ico))",
      "dest": "public/$1"
    },
    {
      "src": "/(.*)",
      "dest": "public/index.html"
    }
  ]
}
```

> 📝 **각 항목 설명**:
> - `builds` → Vercel에게 "이 파일들을 이렇게 처리해줘"라고 알려줌
>   - `server/index.js` → Node.js 서버리스 함수로 실행
>   - `public/**` → 정적 파일(HTML, CSS, JS)로 제공
> - `routes` → URL 주소별로 어디로 보낼지 결정
>   - `/api/...` → 서버 코드로 전달
>   - 나머지 → 정적 파일에서 찾기

---

## 4. 방법 A: 웹 대시보드로 배포 (초보자 추천)

### 4.1 단계별 가이드

```
[1단계] Vercel 로그인
   → vercel.com 접속 → "Log In" → GitHub 계정으로 로그인

[2단계] 프로젝트 가져오기
   → "Add New..." → "Project" 클릭
   → "Import Git Repository" 에서 writing-analyzer 저장소 선택
   → "Import" 클릭

[3단계] 환경 변수 설정 ⚠️ 중요!
   → "Environment Variables" 섹션 펼치기
   → 아래 3개의 변수를 하나씩 추가:
   
   Name: OPENAI_API_KEY
   Value: sk-실제키값 (복사 붙여넣기)
   
   Name: SUPABASE_URL
   Value: https://xxxxx.supabase.co (실제 URL)
   
   Name: SUPABASE_ANON_KEY
   Value: 실제anon키값
   
   Name: NODE_ENV
   Value: production

[4단계] 배포
   → "Deploy" 버튼 클릭
   → 1~2분 기다리면 배포 완료!
   → 생성된 URL (예: https://writing-analyzer-xxx.vercel.app) 로 접속
```

### 4.2 환경 변수 설정 화면

```
┌──────────────────────────────────────────────────┐
│  Environment Variables                           │
│                                                  │
│  Name              Value                         │
│  ┌──────────────┐  ┌──────────────────────────┐  │
│  │OPENAI_API_KEY│  │sk-proj-xxxxxxxxxxxxxxx   │  │
│  └──────────────┘  └──────────────────────────┘  │
│                                        [Add]     │
│                                                  │
│  Name              Value                         │
│  ┌──────────────┐  ┌──────────────────────────┐  │
│  │SUPABASE_URL  │  │https://xxx.supabase.co   │  │
│  └──────────────┘  └──────────────────────────┘  │
│                                        [Add]     │
│                                                  │
│  Name              Value                         │
│  ┌───────────────────┐  ┌────────────────────┐   │
│  │SUPABASE_ANON_KEY  │  │eyJhbGciOiJIUzI...  │   │
│  └───────────────────┘  └────────────────────┘   │
│                                        [Add]     │
└──────────────────────────────────────────────────┘
```

> ⚠️ **주의**: 환경 변수를 설정하지 않으면 배포된 사이트에서 API 호출이 실패합니다!

---

## 5. 방법 B: 터미널(CLI)로 배포

```bash
# 1단계: Vercel CLI 설치 (최초 1회)
npm install -g vercel

# 2단계: Vercel에 로그인
vercel login

# 3단계: 프로젝트 연결 및 배포
vercel

# 질문에 답하기:
# ? Set up and deploy? → Y
# ? Which scope? → 본인 계정 선택
# ? Link to existing project? → N (처음이면)
# ? What's your project's name? → writing-analyzer
# ? In which directory is your code located? → ./

# 4단계: 프로덕션 배포
vercel --prod

# 5단계: 환경 변수 설정
vercel env add OPENAI_API_KEY
# (프롬프트에 키 값 입력)
vercel env add SUPABASE_URL
vercel env add SUPABASE_ANON_KEY
vercel env add NODE_ENV
# (값: production)

# 6단계: 환경 변수 적용을 위해 재배포
vercel --prod
```

---

## 6. 배포 후 확인 사항

### 6.1 기능 테스트 체크리스트

| 순서 | 테스트 항목 | 확인 방법 |
|------|------------|-----------|
| 1 | 메인 페이지 로딩 | 배포 URL 접속 → 화면 정상 표시 확인 |
| 2 | CSS/JS 로딩 | 스타일, 글자 수 카운터 동작 확인 |
| 3 | 분석 기능 | 테스트 글 입력 → "분석하기" → 결과 표시 확인 |
| 4 | 이력 저장 | Supabase 대시보드에서 데이터 확인 |
| 5 | 이력 조회 | "이력 보기" 클릭 → 목록 표시 확인 |
| 6 | 모바일 화면 | 휴대폰 브라우저에서 접속 확인 |
| 7 | HTTPS | 주소창에 자물쇠 아이콘 표시 확인 |

### 6.2 흔한 배포 오류와 해결 방법

| 증상 | 원인 | 해결 방법 |
|------|------|-----------|
| 페이지가 안 뜸 | `vercel.json` 오류 | JSON 문법 확인 (쉼표, 따옴표) |
| 404 Not Found | 라우팅 설정 오류 | `vercel.json`의 `routes` 확인 |
| API 500 에러 | 환경 변수 미설정 | Vercel 대시보드에서 환경 변수 확인 |
| CORS 에러 | `cors` 미들웨어 누락 | `server/index.js`에 `app.use(cors())` 확인 |
| CSS 안 먹힘 | 파일 경로 오류 | HTML의 `<link>` 경로가 `/css/style.css`인지 확인 |

---

## 7. 자동 배포 설정 (GitHub 연동)

Vercel을 GitHub에 연결하면, 코드를 푸시할 때마다 **자동으로 배포**됩니다.

```
[개발자]                [GitHub]              [Vercel]
   │                      │                     │
   │ git push main ──────▶│                     │
   │                      │ 웹훅 알림 ─────────▶│
   │                      │                     │ 자동 빌드 & 배포
   │                      │                     │
   │◀────────── 배포 완료 URL ──────────────────│
```

> 💡 이 설정은 방법 A(웹 대시보드)로 배포하면 자동으로 활성화됩니다.

---

## 8. 커스텀 도메인 (선택)

배포된 URL을 본인만의 도메인으로 변경할 수 있습니다.

```
기본 URL: https://writing-analyzer-abc123.vercel.app
    ↓ (커스텀 도메인 설정 후)
변경 URL: https://writing.mydomain.com
```

**설정 방법**:
1. Vercel 대시보드 → 프로젝트 → Settings → Domains
2. 본인 도메인 입력
3. 도메인 등록업체에서 DNS 설정 (Vercel이 안내해줌)

---

## 9. Vercel 무료 플랜 제한 사항

| 항목 | 무료 제한 | 주의 사항 |
|------|-----------|-----------|
| **서버리스 함수 실행 시간** | 최대 10초 | OpenAI API 응답이 느릴 경우 타임아웃 가능 |
| **월 대역폭** | 100GB | 일반적인 사용에는 충분 |
| **빌드 시간** | 월 6000분 | 초과 가능성 거의 없음 |
| **동시 빌드** | 1개 | 여러 명이 동시 푸시 시 순차 처리 |

> ⚠️ **서버리스 함수 10초 제한 대응**:
> - OpenAI API 호출 시 `timeout` 설정: 8초
> - 타임아웃 시 사용자에게 "분석 시간이 초과되었습니다. 짧은 글로 다시 시도해주세요" 메시지

---

## 10. 배포 체크리스트

| 체크 | 항목 |
|------|------|
| ☐ | `vercel.json` 파일이 프로젝트 루트에 있음 |
| ☐ | Vercel 대시보드에서 환경 변수 4개 설정 완료 |
| ☐ | 배포된 URL에서 메인 페이지가 정상 로딩됨 |
| ☐ | 분석 기능이 배포 환경에서도 동작함 |
| ☐ | Supabase에 데이터가 정상 저장됨 |
| ☐ | HTTPS (자물쇠 아이콘) 확인 |
| ☐ | 모바일 브라우저에서 접속 확인 |
