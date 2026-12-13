-- Template for grouping articles by publication date (Guardian)
\set i random(1, 3)

SELECT date_trunc((ARRAY['day','hour','week'])[:i], publication_date, 'UTC') AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'guardian'
GROUP BY 1
ORDER BY 1;
