SELECT date_trunc('week', publication_date AT TIME ZONE 'Europe/Berlin') AS publication_week,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'spiegel'
GROUP BY publication_week
ORDER BY publication_week;
