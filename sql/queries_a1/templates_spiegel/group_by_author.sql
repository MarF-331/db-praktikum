-- Template: group articles by author (Spiegel)
-- Random number of top authors and random minimum number of articles per author.

\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT a.name AS author,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'author'->'names') AS a(name)
GROUP BY a.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;
