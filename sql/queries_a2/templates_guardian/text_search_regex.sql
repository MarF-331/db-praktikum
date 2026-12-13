-- Template for text search with regex (Guardian)
\set idx random(1, 12)

WITH p(pattern) AS (
    VALUES ((ARRAY[
        'rocket.*moon',
        'climate.*change',
        'climate.*emissions',
        '\mcrashed\M.*\mpeople\M',
        'prime minister.*resign',
        'supreme court.*ruling',
        'uk.*economy',
        'donald trump.*election',
        'labour.*conservative',
        'premier league.*champions',
        '\mscore\M.*[0-9]+',
        '\myear\M.*[0-9]+'
    ])[:idx])
)
SELECT a.id_from_source AS id
FROM articles a, p
WHERE a.source = 'guardian'
  AND (a.headline ~* p.pattern OR a.text_body ~* p.pattern);