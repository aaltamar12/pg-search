-- Trigram similarity for fuzzy search / autocomplete
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX transactions_description_trgm_idx
  ON tesote_transactions USING GIN (description gin_trgm_ops);

-- Autocomplete function with similarity scoring
CREATE OR REPLACE FUNCTION suggest_transactions(p_workspace_id UUID, p_prefix TEXT, p_limit INT DEFAULT 10)
RETURNS TABLE (suggestion TEXT, frequency BIGINT) AS $$
BEGIN
  RETURN QUERY
  SELECT description, COUNT(*) as frequency
  FROM tesote_transactions
  WHERE workspace_id = p_workspace_id
    AND description ILIKE p_prefix || '%'
  GROUP BY description
  ORDER BY frequency DESC, similarity(description, p_prefix) DESC
  LIMIT p_limit;
END;
$$ LANGUAGE plpgsql STABLE;
