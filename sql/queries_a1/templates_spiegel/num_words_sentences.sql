-- Template: number of words, sentences and paragraphs in a text (Spiegel)
-- Picks a random article id. Words = runs of non-whitespace, sentences = upper-case start and . ! ? end.

\set n random(0, 37051)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT
    data->>'id' AS id,
    regexp_count(data->>'text', '\S+')                     AS count_words,
    regexp_count(data->>'text', '[[:upper:]][^.!?]*[.!?]') AS count_sentences,
    regexp_count(data->>'text', '[^\n]+')                  AS count_paragraphs
FROM "Spiegel"
WHERE data->>'id' = :id;
