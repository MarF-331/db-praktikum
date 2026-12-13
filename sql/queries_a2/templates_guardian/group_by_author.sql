-- Template for grouping articles by author (Guardian)
\set top_n random(10, 100)
\set min_articles random(1, 10)

SELECT au.name AS author,
       COUNT(*) AS number_of_articles
FROM article_authors aa
JOIN authors au ON au.id = aa.author_id
WHERE au.source = 'guardian'
GROUP BY au.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;
