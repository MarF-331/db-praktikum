SELECT t.topic,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t(topic)
GROUP BY t.topic
ORDER BY number_of_articles DESC;
