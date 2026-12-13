-- Template for length of text (Guardian)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'guardian' \gset

\set n random(:low, :high)

SELECT id AS guardian_id FROM articles
WHERE source = 'guardian' AND id >= :n ORDER BY id LIMIT 1 \gset

SELECT id_from_source AS id,
       LENGTH(text_body) AS length_of_body_text
FROM articles
WHERE articles.id = :guardian_id;