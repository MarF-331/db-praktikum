-- Template (own information requirement): most frequent topic pairs (Spiegel)
-- Random number of result rows.

\set top_n random(10, 200)

SELECT t1.topic AS topic_1,
       t2.topic AS topic_2,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t1(topic)
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t2(topic)
WHERE t1.topic < t2.topic
GROUP BY t1.topic, t2.topic
ORDER BY number_of_articles DESC
LIMIT :top_n;
