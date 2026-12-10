-- publication_date is timestamptz. Truncate in UTC, so the result does not depend on the session time zone.
SELECT date_trunc('day', publication_date, 'UTC') AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'guardian'
GROUP BY 1
ORDER BY 1;
