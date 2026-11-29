-- Template for grouping articles by author in the Guardian dataset
-- Selects a random number of top authors and filters out those with fewer than a random minimum number of articles.

\set top_n random(10, 100)
\set min_articles random(1, 35)

SELECT trim(concat_ws(' ', t->>'firstName', t->>'lastName')) AS author,
       COUNT(*) AS number_of_articles
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
WHERE t->>'type' = 'contributor'
GROUP BY 1
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;