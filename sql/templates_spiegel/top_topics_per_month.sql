-- Template (own information requirement): top-k topics per month (Spiegel)
-- Random k between 1 and 10.

\set k random(1, 10)

SELECT publication_month, rank, topic, number_of_articles
FROM (
    SELECT date_trunc('month', (s.data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_month,
           t.topic,
           COUNT(*) AS number_of_articles,
           RANK() OVER (
               PARTITION BY date_trunc('month', (s.data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin')
               ORDER BY COUNT(*) DESC
           ) AS rank
    FROM "Spiegel" s
    CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t(topic)
    GROUP BY publication_month, t.topic
) ranked
WHERE rank <= :k
ORDER BY publication_month, rank;
