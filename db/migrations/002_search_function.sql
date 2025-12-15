CREATE OR REPLACE FUNCTION search_transactions(
  p_workspace_id  UUID,
  p_query         TEXT,
  p_limit         INT DEFAULT 25,
  p_offset        INT DEFAULT 0
)
RETURNS TABLE (
  id              UUID,
  description     TEXT,
  amount_cents    BIGINT,
  occurred_at     TIMESTAMPTZ,
  rank            FLOAT4,
  headline        TEXT
) AS $$
DECLARE
  tsquery_val TSQUERY := plainto_tsquery('english', p_query);
BEGIN
  RETURN QUERY
  SELECT
    t.id,
    t.description,
    t.amount_cents,
    t.occurred_at,
    ts_rank_cd(t.search_vector_generated, tsquery_val) AS rank,
    ts_headline('english', t.description, tsquery_val,
      'MaxWords=15, MinWords=5, StartSel=<mark>, StopSel=</mark>'
    ) AS headline
  FROM tesote_transactions t
  WHERE t.workspace_id = p_workspace_id
    AND t.search_vector_generated @@ tsquery_val
  ORDER BY rank DESC, t.occurred_at DESC
  LIMIT p_limit OFFSET p_offset;
END;
$$ LANGUAGE plpgsql STABLE;
