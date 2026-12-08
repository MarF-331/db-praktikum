-- firstPublicationDate is ISO 8601 with Z (UTC). Read it as timestamptz and truncate in UTC,
-- so the result does not depend on the session time zone.
SELECT date_trunc('hour', (data->'fields'->>'firstPublicationDate')::timestamptz, 'UTC') AS publication_hour,
       COUNT(*) AS number_of_articles_published
FROM "Guardian"
GROUP BY 1
ORDER BY 1;
