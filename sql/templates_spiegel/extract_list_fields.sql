-- Template: extract JSONB list fields into PostgreSQL arrays (Spiegel)
-- Picks a random article id and extracts its topics, authors, departments and breadcrumbs as arrays.

\set n random(0, 37051)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT
    data->>'id' AS id,
    ARRAY(SELECT jsonb_array_elements_text(data->'topics'))                AS topics,
    ARRAY(SELECT jsonb_array_elements_text(data->'author'->'names'))       AS authors,
    ARRAY(SELECT jsonb_array_elements_text(data->'author'->'departments')) AS departments,
    ARRAY(SELECT jsonb_array_elements_text(data->'breadcrumbs'))           AS breadcrumbs
FROM "Spiegel"
WHERE data->>'id' = :id;
