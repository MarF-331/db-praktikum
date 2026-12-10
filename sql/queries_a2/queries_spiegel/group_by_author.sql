SELECT au.name AS author,
       COUNT(*) AS number_of_articles
FROM article_authors aa
JOIN authors au ON au.id = aa.author_id
WHERE au.source = 'spiegel'
GROUP BY au.name
ORDER BY number_of_articles DESC;
