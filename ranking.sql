-- Tune ts_rank weights: title > body > tags
SELECT id, title,
  ts_rank('{0.1,0.2,0.4,1.0}', search_vector, plainto_tsquery('english', $1)) AS rank
FROM documents
WHERE search_vector @@ plainto_tsquery('english', $1)
ORDER BY rank DESC LIMIT 20;

-- Headline highlighting
SELECT id, ts_headline('english', body, plainto_tsquery($1),
  'StartSel=<mark>, StopSel=</mark>, MaxWords=35, MinWords=15') AS excerpt
FROM documents WHERE search_vector @@ plainto_tsquery('english', $1);
