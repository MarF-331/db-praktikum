SELECT date_trunc('hour', (data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_hour,
       COUNT(*) AS number_of_articles_published
FROM "Spiegel"
GROUP BY publication_hour
ORDER BY publication_hour;
