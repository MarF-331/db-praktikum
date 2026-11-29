-- Trending topics: the 3 most frequent topics of every month (window function over a grouped result)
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
WHERE rank <= 3
ORDER BY publication_month, rank;
