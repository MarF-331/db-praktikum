-- Template: group articles by topic (Spiegel)
-- Random number of top topics and random minimum number of articles per topic.

\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT t.topic,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t(topic)
GROUP BY t.topic
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;
