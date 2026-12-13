-- Template for grouping articles by topic (Guardian)
\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT t.name AS topic,
       COUNT(*) AS number_of_articles
FROM article_topics at
JOIN topics t   ON t.id = at.topic_id
JOIN articles a ON a.id = at.article_id
WHERE a.source = 'guardian'
GROUP BY t.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;
