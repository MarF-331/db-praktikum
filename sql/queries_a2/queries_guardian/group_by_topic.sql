-- Topics are shared by both sources, so the source filter goes through articles.
SELECT t.name AS topic,
       COUNT(*) AS number_of_articles
FROM article_topics at
JOIN topics t   ON t.id = at.topic_id
JOIN articles a ON a.id = at.article_id
WHERE a.source = 'guardian'
GROUP BY t.name
ORDER BY number_of_articles DESC;
