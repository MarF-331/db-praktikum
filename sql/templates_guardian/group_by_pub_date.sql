-- Template for grouping articles by publication date
-- Selects a random index and groups the articles by the corresponding time interval.

\set idx random(1, 3)

SELECT date_trunc((ARRAY['day', 'hour', 'week'])[:idx], (data->'fields'->>'firstPublicationDate')::timestamptz) AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM "Guardian"
GROUP BY 1;