-- Template for topic pairs in the Guardian dataset
-- This query retrieves the top N pairs of topics (keyword tags) that co-occur in articles, based on the number of articles they appear in together.
  
\set top_n random(10, 200)

SELECT t1->>'webTitle' AS topic_1,
       t2->>'webTitle' AS topic_2,
       COUNT(*) AS number_of_articles
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t1
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t2
WHERE t1->>'type' = 'keyword'
  AND t2->>'type' = 'keyword'
  AND t1->>'id' < t2->>'id'        -- every unordered pair once, no tag paired with itself
GROUP BY t1->>'webTitle', t2->>'webTitle'
ORDER BY number_of_articles DESC
LIMIT :top_n;
