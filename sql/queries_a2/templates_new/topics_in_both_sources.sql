-- Template for topics covered by both sources
\set min_per_source random(1, 20)
\set top_n random(10, 100)

SELECT t.name AS topic,
       COUNT(*) FILTER (WHERE a.source = 'spiegel')  AS spiegel_articles,
       COUNT(*) FILTER (WHERE a.source = 'guardian') AS guardian_articles
FROM topics t
JOIN article_topics at ON at.topic_id = t.id
JOIN articles a        ON a.id = at.article_id
GROUP BY t.name
HAVING COUNT(*) FILTER (WHERE a.source = 'spiegel')  >= :min_per_source
   AND COUNT(*) FILTER (WHERE a.source = 'guardian') >= :min_per_source
ORDER BY COUNT(*) DESC, topic
LIMIT :top_n;
