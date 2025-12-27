-- Full-text search schema
-- Fix: original GIN index was on raw text; must index tsvector column for performance

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS documents (
  id            SERIAL PRIMARY KEY,
  title         TEXT        NOT NULL,
  body          TEXT        NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- Generated tsvector for fast FTS (fix: was computed at query time — no index benefit)
  search_vector TSVECTOR GENERATED ALWAYS AS (
    setweight(to_tsvector('english', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(body,  '')), 'B')
  ) STORED
);

-- GIN index on the generated tsvector column
CREATE INDEX IF NOT EXISTS idx_documents_fts     ON documents USING GIN (search_vector);
-- GIN trigram index for fuzzy/autocomplete search
CREATE INDEX IF NOT EXISTS idx_documents_title_trgm ON documents USING GIN (title gin_trgm_ops);
