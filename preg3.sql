-- Creamos tabla
CREATE TABLE articles(
	num INT PRIMARY KEY,
	id INT,
	title TEXT,
	publication TEXT,
	author TEXT,
	date DATE,
	year FLOAT,
	month FLOAT,
	url TEXT,
	content TEXT
)

-- Para importar los datos del CSV a la DB lo que hice fue un Script en Python
-- llamado "p3_seed_db.py" donde simplemente ejecutamos el script y automaticamente 
-- se insertan toda la data al SQL


-- Generar un nuevo atributo indexado que combine el título y el contenido de cada noticia, 
-- transformado en un vector de pesos (por ejemplo, to_tsvector(title || ' ' || content) ).

ALTER TABLE articles ADD COLUMN full_text_idx tsvector;

UPDATE articles
SET full_text_idx = to_tsvector('english', coalesce(title, '') || ' ' || coalesce(content, ''));

-- crear indice gin
CREATE INDEX gin_articles_idx ON articles USING GIN (full_text_idx);

-- consultas:
-- sin indice:
EXPLAIN ANALYZE
SELECT * FROM articles
WHERE to_tsvector('english', title || ' ' || content) @@ plainto_tsquery('english', 'trump');

-- con indice:
EXPLAIN ANALYZE
SELECT * FROM articles
WHERE full_text_idx @@ plainto_tsquery('english', 'trump');

-- creamos los subconjuntos
CREATE TABLE articles_1k AS SELECT * FROM articles ORDER BY random() LIMIT 1000;
CREATE TABLE articles_10k AS SELECT * FROM articles ORDER BY random() LIMIT 10000;
CREATE TABLE articles_25k AS SELECT * FROM articles ORDER BY random() LIMIT 25000;

-- Para 1k:
-- sin indice:
EXPLAIN ANALYZE
SELECT * FROM articles_1k
WHERE to_tsvector('english', title || ' ' || content) @@ plainto_tsquery('english', 'trump');

-- con indice:
EXPLAIN ANALYZE
SELECT * FROM articles_1k
WHERE full_text_idx @@ plainto_tsquery('english', 'trump');


-- Para 10k:
-- sin indice:
EXPLAIN ANALYZE
SELECT * FROM articles_10k
WHERE to_tsvector('english', title || ' ' || content) @@ plainto_tsquery('english', 'trump');

-- con indice:
EXPLAIN ANALYZE
SELECT * FROM articles_10k
WHERE full_text_idx @@ plainto_tsquery('english', 'trump');


-- Para 25k:
-- sin indice:
EXPLAIN ANALYZE
SELECT * FROM articles_25k
WHERE to_tsvector('english', title || ' ' || content) @@ plainto_tsquery('english', 'trump');

-- con indice:
EXPLAIN ANALYZE
SELECT * FROM articles_25k
WHERE full_text_idx @@ plainto_tsquery('english', 'trump');



-- Consultas para ver los Top k:

-- top 1
EXPLAIN ANALYZE
SELECT *,
       ts_rank(full_text_idx,
               plainto_tsquery('english', 'climate change')) AS rank
FROM articles
WHERE full_text_idx @@ plainto_tsquery('english', 'climate change')
ORDER BY rank DESC
LIMIT 1;

-- top 100
EXPLAIN ANALYZE
SELECT *,
       ts_rank(full_text_idx,
               plainto_tsquery('english', 'climate change')) AS rank
FROM articles
WHERE full_text_idx @@ plainto_tsquery('english', 'climate change')
ORDER BY rank DESC
LIMIT 100;

-- top 250
EXPLAIN ANALYZE
SELECT *,
       ts_rank(full_text_idx,
               plainto_tsquery('english', 'climate change')) AS rank
FROM articles
WHERE full_text_idx @@ plainto_tsquery('english', 'climate change')
ORDER BY rank DESC
LIMIT 250;


-- top 500
EXPLAIN ANALYZE
SELECT *,
       ts_rank(full_text_idx,
               plainto_tsquery('english', 'climate change')) AS rank
FROM articles
WHERE full_text_idx @@ plainto_tsquery('english', 'climate change')
ORDER BY rank DESC
LIMIT 500;