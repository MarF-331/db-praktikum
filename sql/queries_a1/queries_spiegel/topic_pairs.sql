-- Topic co-occurrence: which two topics appear together in the same article most often (self-join of a JSONB array)
SELECT t1.topic AS topic_1,
       t2.topic AS topic_2,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t1(topic)
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t2(topic)
WHERE t1.topic < t2.topic          -- every unordered pair once, no topic paired with itself
GROUP BY t1.topic, t2.topic
ORDER BY number_of_articles DESC
LIMIT 50;
