-- ────────────────────────────────────────────────────────────
-- LeNouveauCoin — PostgreSQL initialisation
-- Run automatically by docker-entrypoint-initdb.d on first boot.
-- ────────────────────────────────────────────────────────────

-- Required for French-aware full-text search.
CREATE EXTENSION IF NOT EXISTS unaccent;
-- The 'french' text search config uses unaccent internally
-- once unaccent is installed.
