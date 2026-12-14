-- Template for text search with regex (Spiegel)
\set idx random(1, 6)

WITH p(pattern) AS (
    VALUES ((ARRAY[
        '\mwaffenruhe\M.*\mgaza',
        '\mkanzler\M',
        '\mmilliarden\M.*\meuro\M',
        '\mprozent\M',
        '\mtrump\M.*\mzölle',
        '[0-9]+ (tote|verletzte)'
    ])[:idx])
)
SELECT a.id_from_source AS id
FROM articles a, p
WHERE a.source = 'spiegel'
  AND (a.headline ~* p.pattern OR a.text_body ~* p.pattern);
