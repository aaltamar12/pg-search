-- Full text search on transactions
ALTER TABLE tesote_transactions
  ADD COLUMN search_vector TSVECTOR;

-- Generated column (auto-updated)
ALTER TABLE tesote_transactions
  ADD COLUMN search_vector_generated TSVECTOR
  GENERATED ALWAYS AS (
    setweight(to_tsvector('english', COALESCE(description, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(notes, '')), 'B') ||
    setweight(to_tsvector('simple', COALESCE(counterparty_name, '')), 'A')
  ) STORED;

CREATE INDEX transactions_fts_idx ON tesote_transactions USING GIN (search_vector_generated);

-- Trigger for manual vector (alternative to generated column)
CREATE OR REPLACE FUNCTION transactions_search_vector_update() RETURNS TRIGGER AS $$
BEGIN
  NEW.search_vector :=
    setweight(to_tsvector('english', COALESCE(NEW.description, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(NEW.notes, '')), 'B') ||
    setweight(to_tsvector('simple', COALESCE(NEW.counterparty_name, '')), 'A');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER transactions_search_vector_trigger
  BEFORE INSERT OR UPDATE ON tesote_transactions
  FOR EACH ROW EXECUTE FUNCTION transactions_search_vector_update();
