package models

import (
	"fmt"

	"gorm.io/gorm"
)

// EnsureSearchInfrastructure installs the trigram extension, a trigger-
// maintained tsvector column on listings, and a GIN index for full-text
// search.
//
// We use:
//   - unaccent (extension installed in init.sql)
//   - the 'french' text search config (built into Postgres, uses unaccent)
//   - setweight() to give title a higher weight (A) than description (B)
//     and city (C).
//
// We use a trigger (not GENERATED ALWAYS) because unaccent() is STABLE,
// not IMMUTABLE, and Postgres rejects STABLE expressions in generated
// columns.
func EnsureSearchInfrastructure(db *gorm.DB) error {
	stmts := []string{
		// trigram speeds up ILIKE / partial matches on titles
		`CREATE EXTENSION IF NOT EXISTS pg_trgm`,

		// tsvector column
		`ALTER TABLE listings
		 ADD COLUMN IF NOT EXISTS search_vector tsvector`,

		// Trigger function — sets search_vector on insert/update.
		`CREATE OR REPLACE FUNCTION listings_search_vector_update()
		 RETURNS trigger
		 LANGUAGE plpgsql
		AS $$
		BEGIN
		  NEW.search_vector :=
		    setweight(to_tsvector('french', unaccent(coalesce(NEW.title, ''))),       'A') ||
		    setweight(to_tsvector('french', unaccent(coalesce(NEW.description, ''))), 'B') ||
		    setweight(to_tsvector('french', unaccent(coalesce(NEW.city, ''))),        'C');
		  RETURN NEW;
		END
		$$`,

		// Bind the trigger
		`DROP TRIGGER IF EXISTS listings_search_vector_trg ON listings`,
		`CREATE TRIGGER listings_search_vector_trg
		 BEFORE INSERT OR UPDATE OF title, description, city
		 ON listings
		 FOR EACH ROW
		 EXECUTE FUNCTION listings_search_vector_update()`,

		// GIN index for FTS
		`CREATE INDEX IF NOT EXISTS listings_search_vector_idx
		 ON listings USING GIN (search_vector)`,

		// Trigram index for prefix / fuzzy lookups
		`CREATE INDEX IF NOT EXISTS listings_title_trgm_idx
		 ON listings USING GIN (title gin_trgm_ops)`,
	}

	for _, s := range stmts {
		if err := db.Exec(s).Error; err != nil {
			return fmt.Errorf("fts migration failed (%s): %w", firstLine(s), err)
		}
	}
	return nil
}

func firstLine(s string) string {
	for i, r := range s {
		if r == '\n' {
			return s[:i]
		}
	}
	return s
}
