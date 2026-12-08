-- Template: length of texts (Spiegel)
-- Picks a random article id and returns the lengths of headline, intro and text.

\set n random(0, 37051)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT data->>'id' AS id,
       LENGTH(data->'headline'->>'main') AS length_of_headline,
       LENGTH(data->>'intro')            AS length_of_intro,
       LENGTH(data->>'text')             AS length_of_text
FROM "Spiegel"
WHERE data->>'id' = :id;
