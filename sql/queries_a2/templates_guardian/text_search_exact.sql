-- Template for text search with exact match (Guardian)
\set idx random(1, 12)

SELECT id_from_source AS id,
       headline
FROM articles
WHERE source = 'guardian'
  AND (
      headline ILIKE '%' || (ARRAY['cheese','climate','election','football','brexit','economy','rocket','president','champion','crisis','leading','leader'])[:idx] || '%'
      OR
      text_body ILIKE '%' || (ARRAY['cheese','climate','election','football','brexit','economy','rocket','president','champion','crisis','leading','leader'])[:idx] || '%'
  );