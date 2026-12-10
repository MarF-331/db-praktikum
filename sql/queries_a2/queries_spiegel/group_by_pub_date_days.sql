SELECT date_trunc('day', publication_date AT TIME ZONE 'Europe/Berlin') AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'spiegel'
GROUP BY publication_day
ORDER BY publication_day;
