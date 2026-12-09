SELECT date_trunc('week', (data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_week,
       COUNT(*) AS number_of_articles_published
FROM "Spiegel"
GROUP BY publication_week
ORDER BY publication_week;
