# 03. 기능 구현 지침

> 이 문서는 글쓰기 분석기의 핵심 기능 4가지를 어떻게 코드로 구현하는지  
> 비전공자도 이해할 수 있도록 단계별로 설명합니다.

---

## 1. 전체 기능 흐름도

```
사용자 입력
    │
    ▼
[프론트엔드] app.js
    │ 1. 입력 검증 (50자 이상인지 확인)
    │ 2. 로딩 화면 표시
    │ 3. 서버에 POST 요청 전송
    │
    ▼
[백엔드] server/routes/analyze.js
    │ 4. 요청 데이터 검증
    │ 5. OpenAI API 호출 (프롬프트 전송)
    │ 6. AI 응답을 구조화된 JSON으로 파싱
    │ 7. Supabase에 결과 저장
    │ 8. 프론트엔드에 결과 반환
    │
    ▼
[프론트엔드] app.js
    │ 9. 결과를 화면에 표시
    │   9a. 요점 정리 카드
    │   9b. 논리성 평가 카드 (점수 애니메이션)
    │   9c. 원문에 빨간색 하이라이트 적용
    │   9d. 전달력 프로그레스 바 채우기
    │
    ▼
분석 완료!
```

---

## 2. 기능 1: 텍스트 입력 및 요점 분석

### 2.1 프론트엔드 — 입력 처리 (`public/js/app.js`)

```javascript
// ============================================
// 📝 글자 수 카운터 (실시간 업데이트)
// ============================================
// 설명: 사용자가 글을 입력할 때마다 현재 글자 수를 화면에 표시합니다.
//       5,000자에 가까워지면 빨간색으로 경고를 보여줍니다.

const textArea = document.getElementById('input-text');
const charCount = document.getElementById('char-count');

textArea.addEventListener('input', function() {
  // 현재 입력된 글자 수를 세어서 화면에 표시
  const currentLength = this.value.length;
  charCount.textContent = currentLength.toLocaleString();

  // 4500자 이상이면 빨간색으로 경고
  if (currentLength >= 4500) {
    charCount.classList.add('char-counter--warning');
  } else {
    charCount.classList.remove('char-counter--warning');
  }
});


// ============================================
// 🚀 분석 요청 보내기
// ============================================
// 설명: "분석하기" 버튼을 누르면 실행됩니다.
//       1) 입력 검증 → 2) 로딩 표시 → 3) 서버에 요청 → 4) 결과 표시

const form = document.getElementById('analyze-form');

form.addEventListener('submit', async function(event) {
  // 기본 폼 제출 동작을 막습니다 (페이지 새로고침 방지)
  event.preventDefault();

  // --- 입력 검증 ---
  const text = document.getElementById('input-text').value.trim();
  const title = document.getElementById('input-title').value.trim();

  if (text.length < 50) {
    alert('최소 50자 이상 입력해주세요.');
    return; // 함수 종료 — 서버에 요청하지 않음
  }

  // --- 로딩 화면 표시 ---
  showLoading();

  try {
    // --- 서버에 분석 요청 보내기 ---
    const response = await fetch('/api/analyze', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ text, title })
    });

    // 서버 응답을 JSON으로 변환
    const result = await response.json();

    if (result.success) {
      // 성공 → 결과 화면 표시
      displayResults(result.data);
    } else {
      // 실패 → 에러 메시지 표시
      alert(result.error.message || '분석 중 오류가 발생했습니다.');
      hideLoading();
    }
  } catch (error) {
    // 네트워크 오류 등 예외 처리
    alert('서버와 연결할 수 없습니다. 잠시 후 다시 시도해주세요.');
    hideLoading();
  }
});
```

### 2.2 백엔드 — 분석 API (`server/routes/analyze.js`)

```javascript
// ============================================
// 📡 글 분석 API 엔드포인트
// ============================================
// 설명: 프론트엔드에서 보낸 텍스트를 받아서
//       OpenAI API에 분석을 요청하고, 결과를 되돌려줍니다.

const express = require('express');
const router = express.Router();
const { analyzeWithOpenAI } = require('../services/openai');
const { saveAnalysis } = require('../services/supabase');

router.post('/analyze', async (req, res) => {
  try {
    // 1단계: 요청 데이터 꺼내기
    const { text, title } = req.body;

    // 2단계: 입력 검증 (서버에서도 한 번 더 확인)
    if (!text || text.trim().length < 50) {
      return res.status(400).json({
        success: false,
        error: {
          code: 'INVALID_INPUT',
          message: '최소 50자 이상의 텍스트를 입력해주세요.'
        }
      });
    }

    if (text.length > 5000) {
      return res.status(400).json({
        success: false,
        error: {
          code: 'TEXT_TOO_LONG',
          message: '텍스트는 5,000자를 초과할 수 없습니다.'
        }
      });
    }

    // 3단계: OpenAI API로 분석 요청
    const analysisResult = await analyzeWithOpenAI(text);

    // 4단계: 결과를 Supabase에 저장
    await saveAnalysis({
      title: title || null,
      original_text: text,
      summary: analysisResult.summary,
      logic_score: analysisResult.logicScore,
      delivery_score: analysisResult.deliveryScore,
      logic_evaluation: analysisResult.logicEvaluation,
      unnecessary_parts: analysisResult.unnecessaryParts
    });

    // 5단계: 프론트엔드에 결과 반환
    res.json({
      success: true,
      data: analysisResult
    });

  } catch (error) {
    console.error('분석 API 오류:', error.message);
    res.status(500).json({
      success: false,
      error: {
        code: 'SERVER_ERROR',
        message: '분석 중 오류가 발생했습니다. 잠시 후 다시 시도해주세요.'
      }
    });
  }
});

module.exports = router;
```

---

## 3. 기능 2: 논리성 평가

### 3.1 OpenAI 프롬프트 설계

논리성 평가는 OpenAI API에 보내는 프롬프트(지시문)의 품질이 핵심입니다.

```javascript
// ============================================
// 🤖 OpenAI 분석 프롬프트
// ============================================
// 설명: 이 프롬프트가 AI에게 "어떻게 분석하라"고 지시하는 내용입니다.
//       4가지 분석(요점, 논리성, 불필요 부분, 전달력)을
//       한 번의 요청으로 모두 수행하도록 설계합니다.

const ANALYSIS_PROMPT = `당신은 전문 글쓰기 분석가입니다.
사용자가 입력한 글을 다음 4가지 관점에서 분석해주세요.

반드시 아래 JSON 형식으로만 응답하세요. 다른 텍스트를 추가하지 마세요.

{
  "summary": "글의 핵심 요점을 3~5문장으로 정리한 내용",
  "logicScore": 85,
  "logicEvaluation": {
    "strengths": ["강점 1", "강점 2"],
    "weaknesses": ["약점 1", "약점 2"],
    "improvements": ["개선점 1", "개선점 2"]
  },
  "unnecessaryParts": [
    {
      "text": "원문에서 불필요한 부분의 정확한 텍스트",
      "reason": "이 부분이 불필요한 이유"
    }
  ],
  "deliveryScore": 78,
  "deliveryFeedback": "전달력에 대한 종합 코멘트"
}

=== 평가 기준 ===

[논리성 점수 (logicScore: 0~100)]
- 원인과 결과 관계가 명확한가? (30점)
- 글 전체의 흐름(플롯)이 자연스러운가? (30점)
- 주장에 근거가 있는가? (20점)
- 문단 간 연결이 매끄러운가? (20점)

[불필요한 부분 (unnecessaryParts)]
- 주제와 무관한 내용
- 같은 내용의 반복
- 논리 전개를 방해하는 문장
- 불필요하다고 판단되는 부분이 없으면 빈 배열 []을 반환

[전달력 점수 (deliveryScore: 0~100)]
- 주제가 명확하게 드러나는가? (30점)
- 독자가 이해하기 쉬운 표현을 사용했는가? (30점)
- 적절한 예시나 근거를 제시했는가? (20점)
- 결론이 명확한가? (20점)

=== 분석할 글 ===
`;
```

### 3.2 프론트엔드 — 논리성 점수 표시

```javascript
// ============================================
// 🧠 논리성 점수 원형 차트 업데이트
// ============================================
// 설명: 논리성 점수를 원형 SVG 차트로 시각화합니다.
//       점수가 0에서 실제 값까지 서서히 올라가는 애니메이션을 적용합니다.

function updateLogicScore(score) {
  const progressCircle = document.getElementById('logic-score-progress');
  const scoreValue = document.getElementById('logic-score-value');

  // 원의 둘레 계산: 2 × π × 반지름(54) = 약 339.29
  const circumference = 2 * Math.PI * 54;

  // 점수에 따라 원이 얼마나 채워질지 계산
  // 예: 85점이면 → 339.29 × (1 - 0.85) = 50.89 만큼 남김
  const offset = circumference * (1 - score / 100);
  progressCircle.style.strokeDashoffset = offset;

  // 점수에 따라 색상 변경
  if (score >= 80) {
    progressCircle.style.stroke = 'var(--score-high)';    // 초록색
  } else if (score >= 50) {
    progressCircle.style.stroke = 'var(--score-medium)';  // 노란색
  } else {
    progressCircle.style.stroke = 'var(--score-low)';     // 빨간색
  }

  // 숫자 카운트업 애니메이션 (0 → 실제 점수)
  animateCountUp(scoreValue, 0, score, 1500);
}

// ============================================
// 🔢 숫자 카운트업 애니메이션 함수
// ============================================
// 설명: 숫자가 0에서 목표 값까지 서서히 올라가는 효과입니다.
//       예: 0 → 1 → 2 → ... → 85 (1.5초 동안)

function animateCountUp(element, start, end, duration) {
  const startTime = performance.now();

  function update(currentTime) {
    // 경과 시간 비율 계산 (0 → 1)
    const elapsed = currentTime - startTime;
    const progress = Math.min(elapsed / duration, 1);

    // easeOutQuad: 처음에 빠르고 나중에 느려지는 효과
    const easeProgress = 1 - (1 - progress) * (1 - progress);

    // 현재 표시할 숫자 계산
    const currentValue = Math.round(start + (end - start) * easeProgress);
    element.textContent = currentValue;

    // 아직 목표에 도달하지 않았으면 계속 실행
    if (progress < 1) {
      requestAnimationFrame(update);
    }
  }

  requestAnimationFrame(update);
}
```

---

## 4. 기능 3: 불필요한 부분 빨간색 표시

### 4.1 원문에 하이라이트 적용하기

```javascript
// ============================================
// 🔴 불필요한 부분 빨간색 하이라이트 적용
// ============================================
// 설명: AI가 찾아낸 불필요한 부분을 원문에서 찾아서
//       빨간색 글씨로 표시하고, 마우스를 올리면 이유를 보여줍니다.

function highlightUnnecessaryParts(originalText, unnecessaryParts) {
  const highlightContent = document.getElementById('highlight-content');
  const unnecessaryCount = document.getElementById('unnecessary-count');

  // 불필요한 부분이 없는 경우
  if (!unnecessaryParts || unnecessaryParts.length === 0) {
    highlightContent.innerHTML = `
      <p class="highlight-text__content">${escapeHtml(originalText)}</p>
      <p class="highlight-text__notice">✅ 불필요한 부분이 없습니다. 잘 쓰셨네요!</p>
    `;
    unnecessaryCount.textContent = '0개 발견';
    return;
  }

  // 불필요한 부분 개수 표시
  unnecessaryCount.textContent = `${unnecessaryParts.length}개 발견`;

  // 원문을 복사하여 작업 (원문 자체는 변경하지 않음)
  let highlightedText = escapeHtml(originalText);

  // 각 불필요한 부분을 빨간색 <span>으로 감싸기
  // 긴 텍스트부터 먼저 처리 (짧은 것이 긴 것의 일부일 수 있으므로)
  const sortedParts = [...unnecessaryParts].sort(
    (a, b) => b.text.length - a.text.length
  );

  sortedParts.forEach((part) => {
    const escapedPartText = escapeHtml(part.text);
    const escapedReason = escapeHtml(part.reason);

    // 원문에서 해당 텍스트를 찾아서 <span>으로 감싸기
    highlightedText = highlightedText.replace(
      escapedPartText,
      `<span class="unnecessary" data-reason="${escapedReason}">${escapedPartText}</span>`
    );
  });

  highlightContent.innerHTML = `<p class="highlight-text__content">${highlightedText}</p>`;
}


// ============================================
// 🛡️ HTML 이스케이프 함수 (보안용)
// ============================================
// 설명: 사용자 입력에 HTML 태그가 포함되어 있으면
//       그대로 표시하면 보안 위험(XSS 공격)이 있습니다.
//       이 함수는 위험한 문자를 안전한 형태로 변환합니다.

function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}
```

### 4.2 구현 시 주의사항

| 주의사항 | 설명 |
|----------|------|
| **정확한 텍스트 매칭** | AI가 반환한 `unnecessaryParts[].text`가 원문과 정확히 일치해야 하이라이트가 적용됩니다. 프롬프트에서 "원문의 정확한 텍스트를 반환하라"고 명시해야 합니다. |
| **HTML 이스케이프 순서** | 먼저 전체 텍스트를 이스케이프한 후, 불필요한 부분의 텍스트도 이스케이프하여 비교해야 합니다. |
| **긴 텍스트 우선 처리** | 불필요한 부분 배열을 텍스트 길이 내림차순으로 정렬한 후 replace하면, 짧은 텍스트가 긴 텍스트의 일부를 잘못 대체하는 문제를 방지합니다. |
| **중복 하이라이트 방지** | 이미 `<span>`으로 감싼 부분 안에서 또 replace되지 않도록 주의합니다. |

---

## 5. 기능 4: 전달력 백분율 점수

### 5.1 프로그레스 바 애니메이션

```javascript
// ============================================
// 📡 전달력 점수 프로그레스 바 업데이트
// ============================================
// 설명: 전달력 점수를 프로그레스 바(가로 막대)로 시각화합니다.
//       바가 왼쪽에서 오른쪽으로 서서히 채워지는 애니메이션을 적용합니다.

function updateDeliveryScore(score, feedback) {
  const progressBar = document.getElementById('delivery-progress');
  const scoreValue = document.getElementById('delivery-score-value');
  const description = document.getElementById('delivery-description');

  // 프로그레스 바 너비를 점수 %로 설정
  // CSS transition이 적용되어 자동으로 애니메이션됨
  setTimeout(() => {
    progressBar.style.width = score + '%';
  }, 300); // 0.3초 후 시작 (카드 등장 애니메이션과 겹치지 않도록)

  // 숫자 카운트업 애니메이션
  animateCountUp(scoreValue, 0, score, 1500);

  // 점수에 따라 바 색상 변경
  if (score >= 80) {
    progressBar.style.background = 'linear-gradient(90deg, #00B894, #55EFC4)';
  } else if (score >= 50) {
    progressBar.style.background = 'linear-gradient(90deg, #FDCB6E, #F9CA24)';
  } else {
    progressBar.style.background = 'linear-gradient(90deg, #FF6B6B, #EE5A24)';
  }

  // AI의 전달력 피드백 표시
  description.textContent = feedback;
}
```

### 5.2 점수별 등급 표시

```javascript
// ============================================
// 🏅 점수를 등급으로 변환하는 함수
// ============================================

function getScoreGrade(score) {
  if (score >= 90) return { grade: 'S', label: '탁월함', color: '#00B894' };
  if (score >= 80) return { grade: 'A', label: '우수함', color: '#55EFC4' };
  if (score >= 70) return { grade: 'B', label: '양호함', color: '#FDCB6E' };
  if (score >= 60) return { grade: 'C', label: '보통', color: '#F9CA24' };
  if (score >= 50) return { grade: 'D', label: '부족함', color: '#E17055' };
  return { grade: 'F', label: '미흡함', color: '#FF6B6B' };
}
```

---

## 6. 결과 표시 통합 함수

```javascript
// ============================================
// 📊 분석 결과를 화면에 표시하는 통합 함수
// ============================================
// 설명: 서버에서 받은 분석 결과를 4개의 카드에 각각 표시합니다.
//       이 함수 하나로 모든 결과 표시가 이루어집니다.

function displayResults(data) {
  // 로딩 숨기기, 결과 섹션 보이기
  hideLoading();
  showResultSection();

  // --- 1. 요점 정리 카드 ---
  const summaryContent = document.getElementById('summary-content');
  summaryContent.innerHTML = `<p class="summary-text">${escapeHtml(data.summary)}</p>`;

  // --- 2. 논리성 평가 카드 ---
  updateLogicScore(data.logicScore);
  displayLogicDetails(data.logicEvaluation);

  // --- 3. 불필요한 부분 빨간색 표시 ---
  const originalText = document.getElementById('input-text').value;
  highlightUnnecessaryParts(originalText, data.unnecessaryParts);

  // --- 4. 전달력 점수 ---
  updateDeliveryScore(data.deliveryScore, data.deliveryFeedback);
}


// ============================================
// 📋 논리성 평가 상세 내용 표시
// ============================================

function displayLogicDetails(evaluation) {
  // 강점 목록 표시
  const strengthsList = document.getElementById('logic-strengths');
  strengthsList.innerHTML = evaluation.strengths
    .map(item => `<li>${escapeHtml(item)}</li>`)
    .join('');

  // 약점 목록 표시
  const weaknessesList = document.getElementById('logic-weaknesses');
  weaknessesList.innerHTML = evaluation.weaknesses
    .map(item => `<li>${escapeHtml(item)}</li>`)
    .join('');

  // 개선점 목록 표시
  const improvementsList = document.getElementById('logic-improvements');
  improvementsList.innerHTML = evaluation.improvements
    .map(item => `<li>${escapeHtml(item)}</li>`)
    .join('');
}
```

---

## 7. 유틸리티 함수들

```javascript
// ============================================
// 🔧 화면 전환 유틸리티 함수들
// ============================================

// 로딩 화면 표시
function showLoading() {
  document.getElementById('input-section').classList.add('hidden');
  document.getElementById('loading-section').classList.remove('hidden');
  document.getElementById('result-section').classList.add('hidden');
}

// 로딩 화면 숨기기
function hideLoading() {
  document.getElementById('loading-section').classList.add('hidden');
}

// 결과 섹션 표시
function showResultSection() {
  document.getElementById('result-section').classList.remove('hidden');
}

// 다시 분석하기 (입력 화면으로 돌아가기)
document.getElementById('btn-retry').addEventListener('click', function() {
  document.getElementById('input-section').classList.remove('hidden');
  document.getElementById('result-section').classList.add('hidden');
  // 스크롤을 맨 위로
  window.scrollTo({ top: 0, behavior: 'smooth' });
});
```

---

## 8. 에러 처리 가이드

| 에러 상황 | 사용자에게 보여줄 메시지 | 처리 방법 |
|-----------|--------------------------|-----------|
| 텍스트 50자 미만 | "최소 50자 이상 입력해주세요." | 프론트엔드에서 차단 |
| 텍스트 5000자 초과 | "텍스트는 5,000자를 초과할 수 없습니다." | 프론트엔드 + 백엔드 검증 |
| OpenAI API 오류 | "AI 분석 중 오류가 발생했습니다. 잠시 후 다시 시도해주세요." | 백엔드에서 에러 캐치 |
| 네트워크 오류 | "서버와 연결할 수 없습니다." | 프론트엔드 catch 블록 |
| OpenAI 응답 파싱 실패 | "분석 결과를 처리하는 중 오류가 발생했습니다." | JSON.parse try/catch |
| API 호출 횟수 초과 | "요청이 너무 많습니다. 잠시 후 다시 시도해주세요." | Rate Limiter 응답 |

---

## 9. 기능 구현 체크리스트

| 체크 | 기능 | 검증 기준 |
|------|------|-----------|
| ☐ | 글자 수 카운터 | 입력할 때마다 숫자가 실시간 변경됨 |
| ☐ | 입력 검증 (50자 미만 차단) | 짧은 글 입력 시 에러 메시지 표시 |
| ☐ | 분석 API 호출 | 서버에 POST 요청이 정상 전송됨 |
| ☐ | 요점 정리 결과 표시 | 요점이 카드에 표시됨 |
| ☐ | 논리성 점수 원형 차트 | 점수가 0에서 올라가는 애니메이션 |
| ☐ | 논리성 강점/약점/개선점 | 3가지 항목이 분리되어 표시됨 |
| ☐ | 불필요한 부분 빨간색 표시 | 해당 텍스트가 빨간색 글씨로 보임 |
| ☐ | 빨간색 부분 툴팁 | 마우스 호버 시 이유가 보임 |
| ☐ | 전달력 프로그레스 바 | 바가 서서히 채워지는 애니메이션 |
| ☐ | 다시 분석하기 버튼 | 입력 화면으로 정상 복귀 |
| ☐ | 에러 처리 | 모든 에러 상황에서 사용자 친화적 메시지 |
