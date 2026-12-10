SELECT channel,
       subchannel,
       COUNT(*) AS number_of_articles
FROM articles
WHERE source = 'spiegel'
GROUP BY ROLLUP (channel, subchannel)
ORDER BY channel NULLS FIRST, subchannel NULLS FIRST;
