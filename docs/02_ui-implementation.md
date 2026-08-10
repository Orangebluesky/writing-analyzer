# 02. UI 구현 지침

> 이 문서는 글쓰기 분석기의 화면(UI)을 어떻게 만들어야 하는지 상세히 설명합니다.  
> 디자인 컨셉, 색상, 레이아웃, 각 컴포넌트의 구조를 포함합니다.

---

## 1. 디자인 컨셉

### 1.1 전체 분위기

| 항목 | 설명 |
|------|------|
| **스타일** | 모던 미니멀리즘 + 글래스모피즘(Glassmorphism) |
| **배경** | 부드러운 그라데이션 배경 (보라색 ↔ 파란색 ↔ 청록색) |
| **카드** | 반투명 유리 효과 (`backdrop-filter: blur`) 카드 |
| **타이포그래피** | Google Fonts — `Pretendard` 또는 `Noto Sans KR` |
| **느낌** | 깨끗하고 전문적이면서도 따뜻한 느낌 |

### 1.2 컬러 팔레트

```css
:root {
  /* === 주요 색상 === */
  --color-primary: #6C5CE7;       /* 보라색 — 메인 색상 */
  --color-primary-light: #A29BFE; /* 연한 보라 */
  --color-secondary: #00B894;     /* 청록색 — 포인트 색상 */
  --color-accent: #FD79A8;        /* 분홍색 — 강조 색상 */

  /* === 배경 그라데이션 === */
  --bg-gradient: linear-gradient(135deg, #0F0C29 0%, #302B63 50%, #24243E 100%);

  /* === 텍스트 색상 === */
  --text-primary: #FFFFFF;         /* 흰색 — 주요 텍스트 */
  --text-secondary: #B2BEC3;       /* 연한 회색 — 보조 텍스트 */
  --text-danger: #FF6B6B;          /* 빨간색 — 불필요한 부분 표시용 */

  /* === 카드 배경 (글래스모피즘) === */
  --card-bg: rgba(255, 255, 255, 0.05);
  --card-border: rgba(255, 255, 255, 0.1);
  --card-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);

  /* === 점수 색상 === */
  --score-high: #00B894;     /* 80~100 → 초록 */
  --score-medium: #FDCB6E;   /* 50~79 → 노랑 */
  --score-low: #FF6B6B;      /* 0~49 → 빨강 */
}
```

---

## 2. 페이지 전체 레이아웃

```
┌──────────────────────────────────────────────────────────────┐
│                        🔝 헤더 (HEADER)                       │
│   [로고/아이콘]  글쓰기 분석기           [이력 보기 버튼]      │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│                   📝 입력 영역 (INPUT SECTION)                │
│                                                              │
│   ┌────────────────────────────────────────────────────┐     │
│   │  제목 입력 (선택)                                    │     │
│   ├────────────────────────────────────────────────────┤     │
│   │                                                    │     │
│   │  본문 텍스트 입력                                   │     │
│   │  (최소 50자 ~ 최대 5,000자)                        │     │
│   │                                                    │     │
│   │                                                    │     │
│   └────────────────────────────────────────────────────┘     │
│                                          글자 수: 0/5000     │
│                                                              │
│                    [ ✨ 분석하기 ]                             │
│                                                              │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│               📊 결과 영역 (RESULT SECTION)                   │
│               (분석 전에는 숨겨져 있음)                        │
│                                                              │
│   ┌──────────────┐  ┌──────────────┐                        │
│   │  📋 요점 정리  │  │  🧠 논리성    │                        │
│   │              │  │    평가       │                        │
│   │  • 핵심 내용  │  │  점수: 85점  │                        │
│   │  • ...       │  │  강점: ...   │                        │
│   └──────────────┘  └──────────────┘                        │
│                                                              │
│   ┌──────────────────────────────────────────────────┐      │
│   │  📄 원문 분석 (불필요한 부분 빨간색 표시)             │      │
│   │                                                    │      │
│   │  일반 텍스트 일반 텍스트 [빨간색: 불필요한 부분]      │      │
│   │  일반 텍스트 일반 텍스트 ...                        │      │
│   └──────────────────────────────────────────────────┘      │
│                                                              │
│   ┌──────────────────────────────────────────────────┐      │
│   │  📡 전달력 점수                                     │      │
│   │                                                    │      │
│   │      ████████████████░░░░  78%                    │      │
│   │      "주제가 대체로 잘 전달됩니다"                   │      │
│   └──────────────────────────────────────────────────┘      │
│                                                              │
├──────────────────────────────────────────────────────────────┤
│                        📌 푸터 (FOOTER)                       │
└──────────────────────────────────────────────────────────────┘
```

---

## 3. HTML 구조 (`index.html`)

### 3.1 기본 구조

```html
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="description" content="AI가 당신의 글을 분석합니다. 요점 정리, 논리성 평가, 전달력 점수를 확인하세요.">
  <title>글쓰기 분석기 — AI 기반 글 분석 서비스</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@300;400;500;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="/css/style.css">
</head>
<body>
  <!-- 헤더 -->
  <header id="header">...</header>

  <!-- 메인 콘텐츠 -->
  <main id="main">
    <!-- 입력 섹션 -->
    <section id="input-section">...</section>

    <!-- 로딩 섹션 (분석 중일 때만 표시) -->
    <section id="loading-section" class="hidden">...</section>

    <!-- 결과 섹션 (분석 완료 후 표시) -->
    <section id="result-section" class="hidden">...</section>
  </main>

  <!-- 이력 모달 -->
  <div id="history-modal" class="modal hidden">...</div>

  <!-- 푸터 -->
  <footer id="footer">...</footer>

  <script src="/js/app.js"></script>
</body>
</html>
```

---

## 4. 각 섹션 상세 구현

### 4.1 헤더 (Header)

```html
<header id="header" class="header">
  <div class="header__inner">
    <!-- 로고와 서비스명 -->
    <div class="header__logo">
      <span class="header__icon">✍️</span>
      <h1 class="header__title">글쓰기 분석기</h1>
    </div>
    <!-- 이력 보기 버튼 -->
    <button id="btn-history" class="btn btn--outline" type="button">
      📚 이력 보기
    </button>
  </div>
</header>
```

**CSS 스타일 요점**:
- `position: sticky; top: 0` → 스크롤해도 헤더가 상단에 고정
- 글래스모피즘 효과 적용 (`backdrop-filter: blur(20px)`)
- `z-index: 100` → 다른 요소 위에 표시

---

### 4.2 입력 섹션 (Input Section)

```html
<section id="input-section" class="section input-section">
  <div class="container">
    <!-- 안내 텍스트 -->
    <div class="input-section__intro">
      <h2>당신의 글을 분석해 드립니다</h2>
      <p>아래에 글을 입력하면 AI가 요점 정리, 논리성 평가,
         전달력 점수를 알려드립니다.</p>
    </div>

    <!-- 입력 폼 -->
    <form id="analyze-form" class="card card--glass">
      <!-- 제목 입력 (선택) -->
      <div class="form-group">
        <label for="input-title" class="form-label">
          글 제목 <span class="form-label__optional">(선택)</span>
        </label>
        <input
          type="text"
          id="input-title"
          class="form-input"
          placeholder="제목을 입력하세요"
          maxlength="100"
        >
      </div>

      <!-- 본문 입력 (필수) -->
      <div class="form-group">
        <label for="input-text" class="form-label">본문</label>
        <textarea
          id="input-text"
          class="form-textarea"
          placeholder="분석할 글을 입력하세요 (최소 50자)"
          minlength="50"
          maxlength="5000"
          required
        ></textarea>
        <!-- 글자 수 카운터 -->
        <div class="char-counter">
          <span id="char-count">0</span> / 5,000자
        </div>
      </div>

      <!-- 분석하기 버튼 -->
      <button type="submit" id="btn-analyze" class="btn btn--primary btn--lg">
        ✨ 분석하기
      </button>
    </form>
  </div>
</section>
```

**CSS 스타일 요점**:
- `textarea` 높이: 최소 300px, 사용자가 드래그로 크기 조절 가능 (`resize: vertical`)
- 글자 수 카운터: 오른쪽 하단 정렬, 5000자에 가까워지면 빨간색으로 변경
- 분석하기 버튼: 그라데이션 배경, 호버 시 밝아지는 애니메이션, 크기 1.05배 확대 효과

---

### 4.3 로딩 섹션 (Loading Section)

```html
<section id="loading-section" class="section loading-section hidden">
  <div class="container">
    <div class="loading-card card card--glass">
      <!-- 로딩 스피너 애니메이션 -->
      <div class="loading-spinner">
        <div class="spinner"></div>
      </div>
      <h3 class="loading-text">AI가 글을 분석하고 있습니다...</h3>
      <p class="loading-subtext">잠시만 기다려주세요 (약 5~10초 소요)</p>
    </div>
  </div>
</section>
```

**CSS 스타일 요점**:
- 스피너: CSS `@keyframes` 회전 애니메이션
- 텍스트에 `opacity` 깜빡임 애니메이션 적용
- 전체 화면 중앙 정렬

---

### 4.4 결과 섹션 (Result Section)

```html
<section id="result-section" class="section result-section hidden">
  <div class="container">
    <h2 class="section-title">📊 분석 결과</h2>

    <!-- === 4.4.1 요점 정리 카드 === -->
    <div id="summary-card" class="card card--glass result-card">
      <div class="result-card__header">
        <span class="result-card__icon">📋</span>
        <h3 class="result-card__title">요점 정리</h3>
      </div>
      <div id="summary-content" class="result-card__body">
        <!-- JS로 내용 삽입 -->
      </div>
    </div>

    <!-- === 4.4.2 논리성 평가 카드 === -->
    <div id="logic-card" class="card card--glass result-card">
      <div class="result-card__header">
        <span class="result-card__icon">🧠</span>
        <h3 class="result-card__title">논리성 평가</h3>
      </div>
      <div class="result-card__body">
        <!-- 원형 점수 표시 -->
        <div class="score-circle" id="logic-score-circle">
          <svg class="score-circle__svg" viewBox="0 0 120 120">
            <circle class="score-circle__bg" cx="60" cy="60" r="54"/>
            <circle class="score-circle__progress" cx="60" cy="60" r="54"
                    id="logic-score-progress"/>
          </svg>
          <span class="score-circle__value" id="logic-score-value">0</span>
        </div>
        <!-- 강점 / 약점 / 개선점 -->
        <div id="logic-details" class="logic-details">
          <div class="logic-detail">
            <h4>💪 강점</h4>
            <ul id="logic-strengths"></ul>
          </div>
          <div class="logic-detail">
            <h4>⚠️ 약점</h4>
            <ul id="logic-weaknesses"></ul>
          </div>
          <div class="logic-detail">
            <h4>💡 개선점</h4>
            <ul id="logic-improvements"></ul>
          </div>
        </div>
      </div>
    </div>

    <!-- === 4.4.3 원문 분석 카드 (빨간색 하이라이트) === -->
    <div id="highlight-card" class="card card--glass result-card">
      <div class="result-card__header">
        <span class="result-card__icon">📄</span>
        <h3 class="result-card__title">원문 분석</h3>
        <span class="badge" id="unnecessary-count">0개 발견</span>
      </div>
      <div id="highlight-content" class="result-card__body highlight-text">
        <!-- 원문에 빨간색 하이라이트가 적용된 HTML 삽입 -->
      </div>
      <!-- 범례 -->
      <div class="highlight-legend">
        <span class="highlight-legend__item">
          <span class="highlight-legend__color" style="background: var(--text-danger)"></span>
          논리 전개상 불필요한 부분 (마우스를 올려보세요)
        </span>
      </div>
    </div>

    <!-- === 4.4.4 전달력 점수 카드 === -->
    <div id="delivery-card" class="card card--glass result-card">
      <div class="result-card__header">
        <span class="result-card__icon">📡</span>
        <h3 class="result-card__title">전달력 점수</h3>
      </div>
      <div class="result-card__body">
        <!-- 프로그레스 바 -->
        <div class="progress-bar">
          <div class="progress-bar__fill" id="delivery-progress" style="width: 0%"></div>
        </div>
        <div class="delivery-score">
          <span class="delivery-score__value" id="delivery-score-value">0</span>
          <span class="delivery-score__unit">%</span>
        </div>
        <p id="delivery-description" class="delivery-description">
          <!-- JS로 점수 설명 삽입 -->
        </p>
      </div>
    </div>

    <!-- 다시 분석하기 버튼 -->
    <button id="btn-retry" class="btn btn--outline btn--lg" type="button">
      🔄 다시 분석하기
    </button>
  </div>
</section>
```

---

## 5. CSS 핵심 스타일 규칙

### 5.1 글래스모피즘 카드

```css
/* 반투명 유리 효과 카드 */
.card--glass {
  background: rgba(255, 255, 255, 0.05);       /* 거의 투명한 흰색 배경 */
  backdrop-filter: blur(20px);                  /* 뒤쪽 배경을 흐릿하게 */
  -webkit-backdrop-filter: blur(20px);          /* Safari 호환 */
  border: 1px solid rgba(255, 255, 255, 0.1);  /* 미세한 흰색 테두리 */
  border-radius: 16px;                          /* 둥근 모서리 */
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);  /* 부드러운 그림자 */
  padding: 32px;
  transition: transform 0.3s ease, box-shadow 0.3s ease;
}

/* 마우스를 올렸을 때 살짝 떠오르는 효과 */
.card--glass:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 48px rgba(0, 0, 0, 0.4);
}
```

### 5.2 불필요한 부분 빨간색 표시 스타일

```css
/* 불필요한 부분 텍스트 스타일 */
.unnecessary {
  color: #FF6B6B;                  /* 빨간색 글씨 */
  background: rgba(255, 107, 107, 0.1); /* 연한 빨간 배경 */
  border-bottom: 2px wavy #FF6B6B; /* 물결 모양 밑줄 */
  cursor: help;                    /* 마우스 커서를 '?' 모양으로 */
  position: relative;
  padding: 2px 4px;
  border-radius: 4px;
  transition: background 0.2s ease;
}

/* 마우스 올렸을 때 배경 강화 */
.unnecessary:hover {
  background: rgba(255, 107, 107, 0.2);
}

/* 마우스 올렸을 때 이유를 보여주는 툴팁 */
.unnecessary::after {
  content: attr(data-reason);      /* HTML의 data-reason 속성 값을 표시 */
  position: absolute;
  bottom: 100%;
  left: 50%;
  transform: translateX(-50%);
  background: #2D3436;
  color: #FFFFFF;
  padding: 8px 12px;
  border-radius: 8px;
  font-size: 13px;
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
  transition: opacity 0.2s ease;
  z-index: 10;
}

.unnecessary:hover::after {
  opacity: 1;
}
```

### 5.3 원형 점수 표시 (SVG 기반)

```css
/* 원형 점수 컨테이너 */
.score-circle {
  position: relative;
  width: 120px;
  height: 120px;
  margin: 0 auto 24px;
}

/* SVG 배경 원 */
.score-circle__bg {
  fill: none;
  stroke: rgba(255, 255, 255, 0.1);
  stroke-width: 8;
}

/* SVG 점수 진행 원 */
.score-circle__progress {
  fill: none;
  stroke: var(--color-primary);
  stroke-width: 8;
  stroke-linecap: round;
  stroke-dasharray: 339.292;    /* 2 × π × r (r=54) */
  stroke-dashoffset: 339.292;   /* 초기값: 꽉 차있지 않음 */
  transform: rotate(-90deg);
  transform-origin: center;
  transition: stroke-dashoffset 1.5s ease;
}

/* 중앙 점수 숫자 */
.score-circle__value {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  font-size: 32px;
  font-weight: 700;
  color: var(--text-primary);
}
```

### 5.4 프로그레스 바 (전달력 점수용)

```css
/* 프로그레스 바 컨테이너 */
.progress-bar {
  width: 100%;
  height: 24px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  overflow: hidden;
  margin-bottom: 16px;
}

/* 프로그레스 바 채워지는 부분 */
.progress-bar__fill {
  height: 100%;
  border-radius: 12px;
  background: linear-gradient(90deg, var(--color-primary), var(--color-secondary));
  transition: width 1.5s ease;
  position: relative;
}

/* 프로그레스 바 반짝이는 효과 */
.progress-bar__fill::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(255, 255, 255, 0.3),
    transparent
  );
  animation: shimmer 2s infinite;
}

@keyframes shimmer {
  0% { transform: translateX(-100%); }
  100% { transform: translateX(100%); }
}
```

---

## 6. 버튼 스타일

```css
/* 기본 버튼 */
.btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 12px 24px;
  border: none;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  font-family: inherit;
}

/* 메인 버튼 (분석하기) */
.btn--primary {
  background: linear-gradient(135deg, var(--color-primary), var(--color-accent));
  color: white;
  box-shadow: 0 4px 15px rgba(108, 92, 231, 0.4);
}

.btn--primary:hover {
  transform: scale(1.05);
  box-shadow: 0 6px 25px rgba(108, 92, 231, 0.6);
}

/* 테두리 버튼 (이력 보기, 다시 분석하기) */
.btn--outline {
  background: transparent;
  color: var(--text-primary);
  border: 1px solid var(--card-border);
}

.btn--outline:hover {
  background: rgba(255, 255, 255, 0.1);
}

/* 큰 버튼 */
.btn--lg {
  padding: 16px 48px;
  font-size: 18px;
}
```

---

## 7. 반응형 디자인 (Responsive)

### 7.1 중단점 (Breakpoints)

| 이름 | 너비 | 대상 기기 |
|------|------|-----------|
| 데스크탑 | 1024px 이상 | PC, 큰 화면 |
| 태블릿 | 768px ~ 1023px | iPad 등 |
| 모바일 | 767px 이하 | 스마트폰 |

### 7.2 미디어 쿼리 가이드

```css
/* === 태블릿 === */
@media (max-width: 1023px) {
  .container {
    padding: 0 24px;
  }

  .result-card {
    /* 카드를 세로로 쌓기 */
  }
}

/* === 모바일 === */
@media (max-width: 767px) {
  .container {
    padding: 0 16px;
  }

  .header__title {
    font-size: 18px;
  }

  .form-textarea {
    min-height: 200px;  /* 모바일에서는 높이를 줄임 */
  }

  .score-circle {
    width: 100px;
    height: 100px;
  }

  .btn--lg {
    width: 100%;        /* 모바일에서 버튼 전체 너비 */
    justify-content: center;
  }
}
```

---

## 8. 애니메이션 가이드

### 8.1 결과 카드 등장 애니메이션

```css
/* 아래에서 위로 올라오며 나타나는 효과 */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* 결과 카드에 순차적으로 적용 */
.result-card {
  animation: fadeInUp 0.6s ease forwards;
}

.result-card:nth-child(1) { animation-delay: 0.1s; }
.result-card:nth-child(2) { animation-delay: 0.3s; }
.result-card:nth-child(3) { animation-delay: 0.5s; }
.result-card:nth-child(4) { animation-delay: 0.7s; }
```

### 8.2 점수 카운트업 애니메이션

> 점수가 0에서 실제 값까지 서서히 올라가는 효과는 JavaScript로 구현합니다.  
> 자세한 구현은 `docs/03_feature-implementation.md`를 참고하세요.

---

## 9. 이력 모달 (History Modal)

```html
<div id="history-modal" class="modal hidden">
  <div class="modal__overlay"></div>
  <div class="modal__content card card--glass">
    <div class="modal__header">
      <h3>📚 분석 이력</h3>
      <button id="btn-close-modal" class="modal__close" type="button">&times;</button>
    </div>
    <div class="modal__body" id="history-list">
      <!-- JS로 이력 목록 삽입 -->
    </div>
  </div>
</div>
```

---

## 10. UI 구현 체크리스트

| 체크 | 항목 |
|------|------|
| ☐ | 그라데이션 배경이 적용되었는가 |
| ☐ | 글래스모피즘 카드가 정상 표시되는가 (Chrome, Safari) |
| ☐ | 글자 수 카운터가 실시간으로 변하는가 |
| ☐ | 분석하기 버튼에 호버 효과가 있는가 |
| ☐ | 결과 카드가 순차적으로 나타나는 애니메이션이 있는가 |
| ☐ | 불필요한 부분이 빨간색으로 표시되는가 |
| ☐ | 빨간색 부분에 마우스를 올리면 이유가 툴팁으로 보이는가 |
| ☐ | 원형 점수와 프로그레스 바가 정상 동작하는가 |
| ☐ | 모바일(iPhone SE)에서 화면이 깨지지 않는가 |
| ☐ | 태블릿(iPad)에서 화면이 깨지지 않는가 |
| ☐ | Google Fonts (Noto Sans KR)가 적용되었는가 |
