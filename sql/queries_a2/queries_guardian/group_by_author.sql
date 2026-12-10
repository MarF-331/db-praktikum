-- Author name = webTitle of the contributor tag (A1 combined firstName and lastName).
SELECT au.name AS author,
       COUNT(*) AS number_of_articles
FROM article_authors aa
JOIN authors au ON au.id = aa.author_id
WHERE au.source = 'guardian'
GROUP BY au.name
ORDER BY number_of_articles DESC;
