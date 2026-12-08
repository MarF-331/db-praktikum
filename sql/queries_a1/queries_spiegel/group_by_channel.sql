SELECT data->>'channel'    AS channel,
       data->>'subchannel' AS subchannel,
       COUNT(*) AS number_of_articles
FROM "Spiegel"
GROUP BY ROLLUP (channel, subchannel)
ORDER BY channel NULLS FIRST, subchannel NULLS FIRST;
