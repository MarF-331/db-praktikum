-- Template for grouping articles by publication date (Spiegel)
\set i random(1, 4)

SELECT date_trunc((ARRAY['hour','day','week','month'])[:i], publication_date AT TIME ZONE 'Europe/Berlin') AS publication_period,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'spiegel'
GROUP BY 1
ORDER BY 1;
