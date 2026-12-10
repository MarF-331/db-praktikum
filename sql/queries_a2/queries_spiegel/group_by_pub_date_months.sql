SELECT date_trunc('month', publication_date AT TIME ZONE 'Europe/Berlin') AS publication_month,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'spiegel'
GROUP BY publication_month
ORDER BY publication_month;
