-- Template for grouping articles by topic in the Guardian dataset
-- Selects a random number of top topics and filters out those with fewer than a random minimum number of articles.

\set top_n random(10, 100)
\set min_articles random(1, 35)

SELECT t->>'webTitle' AS topic,
       COUNT(*) AS number_of_articles
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
WHERE t->>'type' = 'keyword'
GROUP BY 1
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;