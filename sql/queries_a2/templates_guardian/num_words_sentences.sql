-- Template for counting words and sentences in articles (Guardian)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'guardian' \gset

\set n random(:low, :high)

SELECT id AS guardian_id FROM articles
WHERE source = 'guardian' AND id >= :n ORDER BY id LIMIT 1 \gset

\set batch random(50, 500)

SELECT id_from_source AS id,
       regexp_count(text_body, '\S+')               AS count_words,
       regexp_count(text_body, '[A-Z][^.!?]*[.!?]') AS count_sentences
FROM articles
WHERE source = 'guardian'
  AND text_body IS NOT NULL
  AND id >= :guardian_id
LIMIT :batch;
