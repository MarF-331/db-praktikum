-- Template for length of text (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT id AS spiegel_id FROM articles
WHERE source = 'spiegel' AND id >= :n ORDER BY id LIMIT 1 \gset

SELECT id_from_source AS id,
       LENGTH(headline)  AS length_of_headline,
       LENGTH(intro)     AS length_of_intro,
       LENGTH(text_body) AS length_of_text
FROM articles
WHERE id = :spiegel_id;
