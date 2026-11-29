SELECT
    data->>'id' AS id,
    ARRAY(SELECT jsonb_array_elements_text(data->'topics'))                 AS topics,
    ARRAY(SELECT jsonb_array_elements_text(data->'author'->'names'))        AS authors,
    ARRAY(SELECT jsonb_array_elements_text(data->'author'->'departments'))  AS departments,
    ARRAY(SELECT jsonb_array_elements_text(data->'breadcrumbs'))            AS breadcrumbs
FROM "Spiegel";
