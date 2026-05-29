-- Lab 9 BD2 - Alejandro Marcelo
-- P1 (completa) + P2 (avance: setup)

-- =================== P1 ===================
-- psql -d postgres -f lab9.sql

\timing on

CREATE EXTENSION IF NOT EXISTS pg_trgm;

DROP TABLE IF EXISTS articles_p1;
CREATE TABLE articles_p1 (body text, body_indexed text);
CREATE INDEX articles_p1_gin
  ON articles_p1 USING gin (body_indexed gin_trgm_ops);

-- Repetir para N = 100, 1000, 10000, 100000, 1000000, 10000000
TRUNCATE articles_p1;
INSERT INTO articles_p1(body)
SELECT md5(random()::text) FROM generate_series(1, 100);
UPDATE articles_p1 SET body_indexed = body;
VACUUM ANALYZE articles_p1;

EXPLAIN ANALYZE
SELECT count(*) FROM articles_p1 WHERE body ILIKE '%abc%';

EXPLAIN ANALYZE
SELECT count(*) FROM articles_p1 WHERE body_indexed ILIKE '%abc%';


-- =================== P2 (avance) ===================
-- Pre: createdb dvdrental && pg_restore -d dvdrental dvdrental.tar
-- \c dvdrental

ALTER TABLE film
  ADD COLUMN full_text_idx tsvector
  GENERATED ALWAYS AS (
    to_tsvector('english', title || ' ' || description)
  ) STORED;

CREATE INDEX film_full_text_gin
  ON film USING gin (full_text_idx);

VACUUM ANALYZE film;

-- Probar que devuelve filas
SELECT film_id, title FROM film
WHERE full_text_idx @@ to_tsquery('english', 'documentary & epic')
LIMIT 5;

-- Sin indice: to_tsvector en runtime
EXPLAIN ANALYZE
SELECT film_id, title FROM film
WHERE to_tsvector('english', title || ' ' || description)
      @@ to_tsquery('english', 'documentary & epic');

-- Con indice
EXPLAIN ANALYZE
SELECT film_id, title FROM film
WHERE full_text_idx @@ to_tsquery('english', 'documentary & epic');
