-- Topics that occur in both sources, with the number of articles per source
SELECT t.name AS topic,
       COUNT(*) FILTER (WHERE a.source = 'spiegel')  AS spiegel_articles,
       COUNT(*) FILTER (WHERE a.source = 'guardian') AS guardian_articles
FROM topics t
JOIN article_topics at ON at.topic_id = t.id
JOIN articles a        ON a.id = at.article_id
GROUP BY t.name
HAVING COUNT(*) FILTER (WHERE a.source = 'spiegel')  > 0
   AND COUNT(*) FILTER (WHERE a.source = 'guardian') > 0
ORDER BY COUNT(*) DESC, topic
LIMIT 50;
