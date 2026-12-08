SELECT date_trunc('day', (data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM "Spiegel"
GROUP BY publication_day
ORDER BY publication_day;
