-- Template for text search with exact match (Spiegel)
\set idx random(1, 10)

WITH q(term) AS (
    VALUES ((ARRAY[
        'Waffenruhe', 'Bundestag', 'Inflation', 'Ukraine', 'Klimawandel',
        'Wahl', 'Trump', 'Bahn', 'Polizei', 'Bayern'
    ])[:idx])
)
SELECT a.id_from_source AS id
FROM articles a, q
WHERE a.source = 'spiegel'
  AND (to_tsvector('german', a.headline)  @@ plainto_tsquery('german', q.term)
    OR to_tsvector('german', a.text_body) @@ plainto_tsquery('german', q.term));
