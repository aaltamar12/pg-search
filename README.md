# pg-search

Full-text search patterns in PostgreSQL using built-in FTS + pg_trgm extension.

## Patterns demonstrated

- `tsvector` generated columns + GIN index for fast FTS
- `ts_rank` / `ts_rank_cd` with custom weight vectors (A–D)
- `ts_headline` for search result excerpts
- `pg_trgm` trigram similarity for typo-tolerant fuzzy search
- Autocomplete via `similarity()` + GIN trigram index

## How to run

```bash
# Prerequisites: PostgreSQL 15+, pg_trgm extension
psql -U postgres -c "CREATE EXTENSION IF NOT EXISTS pg_trgm;"
psql -U postgres -f db/schema.sql
psql -U postgres -f seed.sql
psql -U postgres -f ranking.sql
psql -U postgres -f search_ranking_tuning.sql
```

## Files

| File | Purpose |
|------|---------|
| `db/schema.sql` | Tables + tsvector column + GIN indexes |
| `ranking.sql` | Weighted ts_rank + ts_headline excerpts |
| `search_ranking_tuning.sql` | Normalization flags, cover density, tuning |
| `seed.sql` | Sample documents for testing |
