-- Search ranking tuning: normalization flags, cover density, custom dictionaries

-- ts_rank normalization flags:
--   0  = raw rank (no normalization)
--   1  = divide rank by 1 + log(document_length)
--   2  = divide rank by document_length
--   4  = divide rank by mean harmonic distance between extents
--   8  = divide rank by number of unique words
--   16 = divide rank by 1 + log(number of unique words)
--   32 = divide rank by self (rank / (rank+1)) → bounded [0,1)

-- Cover density ranking (ts_rank_cd) rewards clustered query terms
SELECT
  id,
  title,
  ts_rank_cd(
    search_vector,
    to_tsquery('english', 'payment & invoice'),
    32   -- normalize to [0,1)
  ) AS rank_cd,
  ts_rank(
    search_vector,
    to_tsquery('english', 'payment & invoice'),
    32
  ) AS rank_plain
FROM documents
WHERE search_vector @@ to_tsquery('english', 'payment & invoice')
ORDER BY rank_cd DESC
LIMIT 20;

-- Phrase search with distance operator <->
SELECT id, title,
  ts_rank(search_vector, query) AS rank
FROM documents,
     to_tsquery('english', 'bank <-> transfer') query
WHERE search_vector @@ query
ORDER BY rank DESC;

-- Multi-language: use 'simple' config to avoid stemming artifacts
SELECT id, title,
  ts_rank(
    to_tsvector('simple', title || ' ' || body),
    to_tsquery('simple', 'pagos')
  ) AS rank
FROM documents
WHERE to_tsvector('simple', title || ' ' || body) @@ to_tsquery('simple', 'pagos')
ORDER BY rank DESC;

-- Weighted search: title hits rank higher than body
SELECT
  id,
  title,
  ts_rank(
    setweight(to_tsvector('english', title), 'A') ||
    setweight(to_tsvector('english', body),  'B'),
    to_tsquery('english', 'invoice')
  ) AS weighted_rank
FROM documents
ORDER BY weighted_rank DESC
LIMIT 10;
