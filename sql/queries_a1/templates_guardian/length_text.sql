-- Template for calculating the length of text
-- Selects a random id from the Guardian dataset and calculates the length of the bodyText field for that article.

\set n random(0, 37000)

SELECT quote_literal(data->>'id') AS id
FROM "Guardian"
OFFSET :n LIMIT 1 \gset

SELECT LENGTH(data->'fields'->>'bodyText') AS text_length
FROM "Guardian"
WHERE data->>'id' = :id;