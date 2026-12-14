-- Template for counting words and sentences in articles (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT id AS spiegel_id FROM articles
WHERE source = 'spiegel' AND id >= :n ORDER BY id LIMIT 1 \gset

\set batch random(50, 500)

SELECT id_from_source AS id,
       regexp_count(text_body, '\S+')                     AS count_words,
       regexp_count(text_body, '[[:upper:]][^.!?]*[.!?]') AS count_sentences,
       regexp_count(text_body, '[^\n]+')                  AS count_paragraphs
FROM articles
WHERE source = 'spiegel'
  AND text_body IS NOT NULL
  AND id >= :spiegel_id
LIMIT :batch;
