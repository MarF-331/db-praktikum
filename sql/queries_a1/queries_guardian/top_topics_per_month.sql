-- Trending topics: the 3 most frequent keyword tags of every month (window function over a grouped result)
SELECT publication_month, rank, topic, number_of_articles
FROM (
    SELECT date_trunc('month', (g.data->'fields'->>'firstPublicationDate')::timestamptz AT TIME ZONE 'UTC') AS publication_month,
           t->>'webTitle' AS topic,
           COUNT(*) AS number_of_articles,
           RANK() OVER (
               PARTITION BY date_trunc('month', (g.data->'fields'->>'firstPublicationDate')::timestamptz AT TIME ZONE 'UTC')
               ORDER BY COUNT(*) DESC
           ) AS rank
    FROM "Guardian" g
    CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
    WHERE t->>'type' = 'keyword'
    GROUP BY publication_month, t->>'webTitle'
) ranked
WHERE rank <= 3
ORDER BY publication_month, rank;
