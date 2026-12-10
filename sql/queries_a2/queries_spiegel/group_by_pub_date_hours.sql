SELECT date_trunc('hour', publication_date AT TIME ZONE 'Europe/Berlin') AS publication_hour,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'spiegel'
GROUP BY publication_hour
ORDER BY publication_hour;
