-- Template for simple filtering articles (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT quote_literal(subchannel) AS subchannel FROM articles
WHERE source = 'spiegel' AND subchannel IS NOT NULL AND id >= :n
ORDER BY id LIMIT 1 \gset

SELECT headline
FROM articles
WHERE source = 'spiegel'
  AND LOWER(subchannel) = LOWER(:subchannel);
