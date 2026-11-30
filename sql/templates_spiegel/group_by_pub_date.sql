-- Template: group articles by publication date at a random granularity (Spiegel)
-- Picks hour, day, week or month.

\set idx random(1, 4)

SELECT date_trunc((ARRAY['hour', 'day', 'week', 'month'])[:idx], (data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_period,
       COUNT(*) AS number_of_articles_published
FROM "Spiegel"
GROUP BY 1
ORDER BY 1;
