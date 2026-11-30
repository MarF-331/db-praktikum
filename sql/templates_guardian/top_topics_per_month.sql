-- Template for top topics per month in the Guardian dataset
-- This query retrieves the top N topics (keyword tags) for each month based on the number of articles published.

\set k random(1, 10)

SELECT publication_month, rank, topic, number_of_articles
FROM (
    SELECT date_trunc('month', (g.data->'fields'->>'firstPublicationDate')::timestamptz, 'UTC') AS publication_month,
           t->>'webTitle' AS topic,
           COUNT(*) AS number_of_articles,
           RANK() OVER (
               PARTITION BY date_trunc('month', (g.data->'fields'->>'firstPublicationDate')::timestamptz, 'UTC')
               ORDER BY COUNT(*) DESC
           ) AS rank
    FROM "Guardian" g
    CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
    WHERE t->>'type' = 'keyword'
    GROUP BY publication_month, t->>'webTitle'
) ranked
WHERE rank <= :k
ORDER BY publication_month, rank;
