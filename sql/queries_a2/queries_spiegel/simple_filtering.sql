SELECT headline
FROM articles
WHERE source = 'spiegel'
  AND LOWER(subchannel) = 'deutschland';
