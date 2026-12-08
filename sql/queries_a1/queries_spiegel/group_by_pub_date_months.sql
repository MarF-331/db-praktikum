SELECT date_trunc('month', (data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_month,
       COUNT(*) AS number_of_articles_published
FROM "Spiegel"
GROUP BY publication_month
ORDER BY publication_month;
