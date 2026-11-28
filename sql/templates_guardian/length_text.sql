\set n random(0, 37000)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT LENGTH(data->>'text') AS text_length
FROM "Spiegel"
WHERE data->>'id' = :id;