# 04. API 연동 지침

> 이 문서는 OpenAI API와 Supabase를 프로젝트에 연결하는 방법을 설명합니다.  
> 각 서비스의 역할, 설정 방법, 코드 구현을 단계별로 안내합니다.

---

## 1. 전체 연동 구조

```
┌─────────────┐      ┌──────────────────┐      ┌──────────────┐
│  프론트엔드   │      │     백엔드         │      │  외부 서비스   │
│  (브라우저)   │─────▶│  (Node.js 서버)    │─────▶│              │
│              │      │                  │      │  OpenAI API  │
│  public/     │◀─────│  server/         │◀─────│  Supabase    │
│  index.html  │      │  index.js        │      │              │
│  app.js      │      │  routes/         │      └──────────────┘
│              │      │  services/       │
└─────────────┘      └──────────────────┘

[중요] 프론트엔드 → 외부 서비스 직접 연결 ❌ (보안 위반)
       프론트엔드 → 백엔드 → 외부 서비스 ✅ (올바른 방법)
```

> ⚠️ **왜 백엔드를 경유해야 할까요?**
> - 프론트엔드 코드는 브라우저에서 누구나 볼 수 있습니다.
> - 여기에 API 키를 넣으면 누구나 내 키를 가져다 쓸 수 있습니다.
> - 백엔드는 서버에서만 실행되므로 API 키가 외부에 노출되지 않습니다.

---

## 2. OpenAI API 연동

### 2.1 OpenAI 서비스 파일 (`server/services/openai.js`)

```javascript
// ============================================
// 🤖 OpenAI API 연동 모듈
// ============================================
// 역할: OpenAI API를 호출하여 텍스트를 분석하는 함수를 제공합니다.
//       이 파일은 server/routes/analyze.js 에서 호출됩니다.

// .env 파일에서 환경 변수를 불러옵니다
require('dotenv').config();

// OpenAI 공식 라이브러리를 가져옵니다
const OpenAI = require('openai');

// OpenAI 클라이언트 생성 (API 키로 인증)
const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY  // .env 파일의 OPENAI_API_KEY 값
});


// ============================================
// 📝 분석 프롬프트 (AI에게 보내는 지시문)
// ============================================

const SYSTEM_PROMPT = `당신은 전문 글쓰기 분석가입니다.
사용자가 입력한 글을 분석하여 반드시 아래 JSON 형식으로만 응답해주세요.
JSON 외의 텍스트는 절대 포함하지 마세요.

{
  "summary": "글의 핵심 요점을 3~5문장으로 정리",
  "logicScore": 0에서 100 사이의 정수,
  "logicEvaluation": {
    "strengths": ["강점 1", "강점 2", ...],
    "weaknesses": ["약점 1", "약점 2", ...],
    "improvements": ["개선점 1", "개선점 2", ...]
  },
  "unnecessaryParts": [
    {
      "text": "원문에서 불필요한 부분의 정확한 텍스트 (원문과 글자 하나 틀리지 않게)",
      "reason": "이 부분이 논리 전개상 불필요한 이유"
    }
  ],
  "deliveryScore": 0에서 100 사이의 정수,
  "deliveryFeedback": "전달력에 대한 종합 코멘트 (2~3문장)"
}

=== 논리성 점수 기준 (logicScore) ===
- 원인과 결과 관계가 명확한가 (30점)
- 글 전체의 흐름/플롯이 자연스러운가 (30점)
- 주장에 근거가 있는가 (20점)
- 문단 간 연결이 매끄러운가 (20점)

=== 불필요한 부분 기준 (unnecessaryParts) ===
- 주제와 무관한 내용
- 같은 내용의 불필요한 반복
- 논리 전개를 방해하는 문장
- 불필요한 부분이 없으면 빈 배열 []

=== 전달력 점수 기준 (deliveryScore) ===
- 주제가 명확히 드러나는가 (30점)
- 독자가 이해하기 쉬운 표현인가 (30점)
- 적절한 예시/근거를 제시했는가 (20점)
- 결론이 명확한가 (20점)

모든 분석 결과는 한국어로 작성해주세요.`;


// ============================================
// 🚀 텍스트 분석 함수 (외부에서 호출하는 메인 함수)
// ============================================

async function analyzeWithOpenAI(text) {
  try {
    // OpenAI API에 분석 요청 보내기
    const response = await openai.chat.completions.create({
      model: 'gpt-4o-mini',         // 사용할 AI 모델 (비용 대비 성능이 좋음)
      messages: [
        {
          role: 'system',            // AI에게 역할을 부여하는 메시지
          content: SYSTEM_PROMPT
        },
        {
          role: 'user',              // 사용자의 실제 텍스트
          content: text
        }
      ],
      max_tokens: 2000,              // 응답 최대 길이 (토큰 수 = 대략 글자 수)
      temperature: 0.3,              // 0에 가까울수록 일관된 응답 (창의성 낮춤)
      response_format: { type: 'json_object' }  // JSON 형식으로 응답 강제
    });

    // AI의 응답 텍스트 꺼내기
    const content = response.choices[0].message.content;

    // JSON 문자열을 JavaScript 객체로 변환
    const result = JSON.parse(content);

    // 점수 범위 검증 (0~100 사이로 제한)
    result.logicScore = Math.max(0, Math.min(100, result.logicScore));
    result.deliveryScore = Math.max(0, Math.min(100, result.deliveryScore));

    return result;

  } catch (error) {
    console.error('OpenAI API 호출 오류:', error.message);

    // API 키 관련 오류인 경우
    if (error.status === 401) {
      throw new Error('OpenAI API 키가 유효하지 않습니다. .env 파일을 확인하세요.');
    }

    // 요청 한도 초과 오류
    if (error.status === 429) {
      throw new Error('API 요청 한도를 초과했습니다. 잠시 후 다시 시도해주세요.');
    }

    // 기타 오류
    throw new Error('AI 분석 중 오류가 발생했습니다.');
  }
}

// 이 함수를 다른 파일에서 사용할 수 있도록 내보내기
module.exports = { analyzeWithOpenAI };
```

### 2.2 OpenAI API 호출 비용 관리

| 항목 | 설명 |
|------|------|
| **모델 선택** | `gpt-4o-mini` 권장 (성능 대비 비용 효율적) |
| **max_tokens** | 2000으로 제한 (응답이 너무 길어지는 것을 방지) |
| **temperature** | 0.3 (일관된 분석 결과를 위해 낮은 값 사용) |
| **호출당 예상 비용** | 약 $0.01 ~ $0.03 (입력 글 길이에 따라 다름) |
| **Rate Limiting** | Express에서 분당 10회로 제한 (express-rate-limit 사용) |

### 2.3 프롬프트 설계 원칙

| 원칙 | 설명 |
|------|------|
| **구조화된 출력** | JSON 형식을 명시하여 파싱 오류를 방지 |
| **평가 기준 제시** | 점수 산출 기준을 프롬프트에 포함하여 일관성 확보 |
| **언어 지정** | "한국어로 작성"을 명시하여 영어 응답 방지 |
| **정확한 텍스트 매칭** | 불필요한 부분은 "원문과 정확히 일치하게" 명시 |

---

## 3. Supabase 연동

### 3.1 Supabase 서비스 파일 (`server/services/supabase.js`)

```javascript
// ============================================
// 🗄️ Supabase 데이터베이스 연동 모듈
// ============================================
// 역할: Supabase에 분석 결과를 저장하고 조회하는 함수를 제공합니다.

require('dotenv').config();

// Supabase 클라이언트 라이브러리 가져오기
const { createClient } = require('@supabase/supabase-js');

// Supabase 클라이언트 생성 (URL과 키로 연결)
const supabase = createClient(
  process.env.SUPABASE_URL,       // .env 파일의 프로젝트 URL
  process.env.SUPABASE_ANON_KEY   // .env 파일의 공개 키
);


// ============================================
// 💾 분석 결과 저장 함수
// ============================================

async function saveAnalysis(analysisData) {
  try {
    const { data, error } = await supabase
      .from('analyses')           // 'analyses' 테이블에
      .insert([{                  // 새로운 행(row)을 추가
        title: analysisData.title,
        original_text: analysisData.original_text,
        summary: analysisData.summary,
        logic_score: analysisData.logic_score,
        delivery_score: analysisData.delivery_score,
        logic_evaluation: analysisData.logic_evaluation,
        unnecessary_parts: analysisData.unnecessary_parts
      }])
      .select();                  // 저장된 데이터를 반환받음

    if (error) {
      console.error('Supabase 저장 오류:', error.message);
      throw error;
    }

    return data[0]; // 저장된 데이터 반환

  } catch (error) {
    console.error('분석 결과 저장 실패:', error.message);
    // 저장 실패해도 분석 결과는 사용자에게 보여줌 (저장은 부가 기능)
    return null;
  }
}


// ============================================
// 📚 분석 이력 조회 함수 (최신순 20개)
// ============================================

async function getAnalysisHistory(limit = 20) {
  try {
    const { data, error } = await supabase
      .from('analyses')
      .select('id, title, logic_score, delivery_score, created_at')
      .order('created_at', { ascending: false })  // 최신순 정렬
      .limit(limit);                              // 최대 20개

    if (error) {
      console.error('Supabase 조회 오류:', error.message);
      throw error;
    }

    return data;

  } catch (error) {
    console.error('이력 조회 실패:', error.message);
    return [];
  }
}


// ============================================
// 🔍 특정 분석 결과 상세 조회
// ============================================

async function getAnalysisById(id) {
  try {
    const { data, error } = await supabase
      .from('analyses')
      .select('*')
      .eq('id', id)        // id가 일치하는 행 조회
      .single();           // 단일 결과만 반환

    if (error) throw error;
    return data;

  } catch (error) {
    console.error('상세 조회 실패:', error.message);
    return null;
  }
}


// ============================================
// 🗑️ 분석 결과 삭제
// ============================================

async function deleteAnalysis(id) {
  try {
    const { error } = await supabase
      .from('analyses')
      .delete()
      .eq('id', id);

    if (error) throw error;
    return true;

  } catch (error) {
    console.error('삭제 실패:', error.message);
    return false;
  }
}


// 함수들을 다른 파일에서 사용할 수 있도록 내보내기
module.exports = {
  saveAnalysis,
  getAnalysisHistory,
  getAnalysisById,
  deleteAnalysis
};
```

### 3.2 Supabase 데이터베이스 테이블 생성 SQL

파일 경로: `supabase/migrations/001_create_analyses_table.sql`

```sql
-- ============================================
-- 📋 분석 결과 저장 테이블 생성
-- ============================================
-- 이 SQL을 Supabase 대시보드 > SQL Editor에서 실행하세요.

CREATE TABLE IF NOT EXISTS analyses (
  -- 고유 식별자: 각 분석 결과를 구분하는 ID
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,

  -- 글 제목 (선택 사항이므로 NULL 허용)
  title TEXT,

  -- 원본 텍스트 (사용자가 입력한 글)
  original_text TEXT NOT NULL,

  -- 요점 정리 결과
  summary TEXT NOT NULL,

  -- 논리성 점수 (0~100)
  logic_score INTEGER NOT NULL CHECK (logic_score >= 0 AND logic_score <= 100),

  -- 전달력 점수 (0~100)
  delivery_score INTEGER NOT NULL CHECK (delivery_score >= 0 AND delivery_score <= 100),

  -- 논리 평가 상세 (JSON 형식: 강점, 약점, 개선점)
  logic_evaluation JSONB NOT NULL DEFAULT '{}',

  -- 불필요한 부분 목록 (JSON 배열: [{text, reason}, ...])
  unnecessary_parts JSONB NOT NULL DEFAULT '[]',

  -- 생성 시각 (자동으로 현재 시각이 기록됨)
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 날짜순 조회 성능을 위한 인덱스
CREATE INDEX IF NOT EXISTS idx_analyses_created_at
  ON analyses(created_at DESC);

-- RLS (Row Level Security) 정책 설정
-- 현재는 인증 없이 모든 요청 허용 (v1.0)
-- v2.0에서 사용자 인증 추가 시 정책 강화 필요
ALTER TABLE analyses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow all operations for now"
  ON analyses
  FOR ALL
  USING (true)
  WITH CHECK (true);
```

> ⚠️ **실행 방법**:
> 1. Supabase 대시보드에 로그인
> 2. 좌측 메뉴에서 **SQL Editor** 클릭
> 3. 위 SQL을 복사하여 붙여넣기
> 4. **Run** 버튼 클릭

---

## 4. 백엔드 서버 메인 파일 (`server/index.js`)

```javascript
// ============================================
// 🚀 Express 웹 서버 메인 파일
// ============================================
// 역할: 서버를 시작하고, API 라우트를 연결하고,
//       정적 파일(HTML, CSS, JS)을 제공합니다.

// .env 파일 로드 (가장 먼저 실행해야 함)
require('dotenv').config();

// 필요한 라이브러리 가져오기
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const path = require('path');

// Express 앱 생성
const app = express();

// === 미들웨어 설정 (요청 처리 전에 거치는 단계들) ===

// 보안 헤더 자동 설정
app.use(helmet({
  contentSecurityPolicy: false  // 정적 파일 사용을 위해 비활성화
}));

// 다른 도메인에서의 요청 허용 (개발 중 필요)
app.use(cors());

// JSON 형식의 요청 본문을 파싱 (req.body 사용 가능)
app.use(express.json({ limit: '10kb' }));  // 10KB 제한 (대용량 요청 차단)

// API 호출 횟수 제한 (분당 10회)
const limiter = rateLimit({
  windowMs: 60 * 1000,   // 1분 (60초 × 1000밀리초)
  max: 10,               // 최대 10회
  message: {
    success: false,
    error: {
      code: 'RATE_LIMIT',
      message: '요청이 너무 많습니다. 1분 후 다시 시도해주세요.'
    }
  }
});
app.use('/api/', limiter);  // /api/ 경로에만 적용

// 정적 파일 제공 (public 폴더의 HTML, CSS, JS 파일)
app.use(express.static(path.join(__dirname, '..', 'public')));

// === API 라우트 연결 ===
const analyzeRouter = require('./routes/analyze');
app.use('/api', analyzeRouter);

// === 에러 핸들링 미들웨어 ===
const errorHandler = require('./middleware/errorHandler');
app.use(errorHandler);

// === 서버 시작 ===
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`✅ 서버가 시작되었습니다: http://localhost:${PORT}`);
  console.log(`📝 환경: ${process.env.NODE_ENV || 'development'}`);
});

// Vercel 서버리스 함수 지원을 위한 내보내기
module.exports = app;
```

---

## 5. 에러 핸들링 미들웨어 (`server/middleware/errorHandler.js`)

```javascript
// ============================================
// ⚠️ 전역 에러 핸들링 미들웨어
// ============================================
// 역할: 서버에서 발생한 모든 에러를 잡아서
//       사용자에게 안전한 에러 메시지를 보냅니다.
//       (내부 시스템 정보는 절대 노출하지 않음)

function errorHandler(err, req, res, next) {
  // 서버 콘솔에는 상세 에러 출력 (개발자만 봄)
  console.error('서버 에러:', err.message);

  // 사용자에게는 안전한 메시지만 전달
  res.status(err.status || 500).json({
    success: false,
    error: {
      code: 'SERVER_ERROR',
      message: '서버에서 오류가 발생했습니다. 잠시 후 다시 시도해주세요.'
    }
  });
}

module.exports = errorHandler;
```

---

## 6. 이력 조회 API 라우트

`server/routes/analyze.js` 파일에 추가할 이력 관련 엔드포인트:

```javascript
// ============================================
// 📚 분석 이력 조회 API
// ============================================

const { getAnalysisHistory, getAnalysisById, deleteAnalysis } = require('../services/supabase');

// 이력 목록 조회
router.get('/history', async (req, res) => {
  try {
    const history = await getAnalysisHistory();
    res.json({ success: true, data: history });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: { code: 'SERVER_ERROR', message: '이력 조회 중 오류가 발생했습니다.' }
    });
  }
});

// 특정 분석 결과 상세 조회
router.get('/history/:id', async (req, res) => {
  try {
    const analysis = await getAnalysisById(req.params.id);
    if (!analysis) {
      return res.status(404).json({
        success: false,
        error: { code: 'NOT_FOUND', message: '해당 분석 결과를 찾을 수 없습니다.' }
      });
    }
    res.json({ success: true, data: analysis });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: { code: 'SERVER_ERROR', message: '조회 중 오류가 발생했습니다.' }
    });
  }
});

// 분석 결과 삭제
router.delete('/history/:id', async (req, res) => {
  try {
    const deleted = await deleteAnalysis(req.params.id);
    if (!deleted) {
      return res.status(404).json({
        success: false,
        error: { code: 'NOT_FOUND', message: '해당 분석 결과를 찾을 수 없습니다.' }
      });
    }
    res.json({ success: true, message: '삭제되었습니다.' });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: { code: 'SERVER_ERROR', message: '삭제 중 오류가 발생했습니다.' }
    });
  }
});
```

---

## 7. API 연동 체크리스트

| 체크 | 항목 | 검증 방법 |
|------|------|-----------|
| ☐ | OpenAI API 키가 `.env`에 설정됨 | `echo $OPENAI_API_KEY` (값 확인) |
| ☐ | Supabase URL/키가 `.env`에 설정됨 | Supabase 대시보드에서 확인 |
| ☐ | `POST /api/analyze` 정상 동작 | 테스트 글 전송 후 JSON 응답 확인 |
| ☐ | OpenAI 응답이 JSON 형식으로 파싱됨 | `console.log(result)`로 구조 확인 |
| ☐ | Supabase에 분석 결과가 저장됨 | Supabase 대시보드 > Table Editor 확인 |
| ☐ | `GET /api/history` 이력 목록 반환 | 브라우저에서 직접 URL 접속 |
| ☐ | Rate Limiting 동작 | 1분 내 11회 요청 시 에러 응답 확인 |
| ☐ | API 키가 프론트엔드에 노출되지 않음 | 브라우저 개발자 도구 > Network 탭 확인 |
