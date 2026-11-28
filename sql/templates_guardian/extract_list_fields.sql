\set n random(0, 37000)

SELECT quote_literal(data->>'id') AS id
FROM "Guardian"
OFFSET :n LIMIT 1 \gset

SELECT
    ARRAY(
        SELECT jsonb_array_elements(data->'tags')->>'id'
    ) AS tag_ids
FROM "Guardian"
WHERE data->>'id' = :id;