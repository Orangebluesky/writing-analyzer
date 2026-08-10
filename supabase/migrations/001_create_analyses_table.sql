-- ============================================
-- 📋 분석 결과 저장 테이블 생성
-- ============================================
-- 실행 방법: Supabase 대시보드 > SQL Editor에서 이 SQL을 실행하세요.
-- 순서: 이 파일이 가장 먼저 실행되어야 합니다.

CREATE TABLE IF NOT EXISTS analyses (
  -- 고유 식별자: 각 분석 결과를 구분하는 ID (자동 생성)
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,

  -- 글 제목 (선택 사항이므로 NULL 허용)
  title TEXT,

  -- 원본 텍스트 (사용자가 입력한 글)
  original_text TEXT NOT NULL,

  -- 요점 정리 결과
  summary TEXT NOT NULL,

  -- 논리성 점수 (0~100 사이의 정수만 허용)
  logic_score INTEGER NOT NULL CHECK (logic_score >= 0 AND logic_score <= 100),

  -- 전달력 점수 (0~100 사이의 정수만 허용)
  delivery_score INTEGER NOT NULL CHECK (delivery_score >= 0 AND delivery_score <= 100),

  -- 논리 평가 상세 내용 (JSON 형식: 강점, 약점, 개선점)
  logic_evaluation JSONB NOT NULL DEFAULT '{}',

  -- 불필요한 부분 목록 (JSON 배열: [{text, reason}, ...])
  unnecessary_parts JSONB NOT NULL DEFAULT '[]',

  -- 생성 시각 (자동으로 현재 시각이 기록됨)
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 날짜순 조회 성능을 위한 인덱스 (최신순 정렬 시 빠르게 조회)
CREATE INDEX IF NOT EXISTS idx_analyses_created_at
  ON analyses(created_at DESC);

-- RLS (Row Level Security) 활성화
-- 현재는 인증 없이 모든 요청 허용 (v1.0)
ALTER TABLE analyses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow all operations for now"
  ON analyses
  FOR ALL
  USING (true)
  WITH CHECK (true);
