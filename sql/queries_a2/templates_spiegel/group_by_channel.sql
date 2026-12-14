-- Template for grouping articles by channel and subchannel (Spiegel)
\set min_articles random(1, 100)

SELECT channel,
       subchannel,
       COUNT(*) AS number_of_articles
FROM articles
WHERE source = 'spiegel'
GROUP BY ROLLUP (channel, subchannel)
HAVING COUNT(*) >= :min_articles
ORDER BY channel NULLS FIRST, subchannel NULLS FIRST;
