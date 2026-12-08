-- Topic co-occurrence: which two keyword tags appear together in the same article most often (self-join of a JSONB array)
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
LIMIT 50;
