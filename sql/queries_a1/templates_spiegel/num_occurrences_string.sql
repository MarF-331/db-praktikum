-- Template: number of occurrences of a string in texts (Spiegel)
-- Picks a random word from a list and counts its occurrences per article (case-insensitive).

\set idx random(1, 12)

SELECT data->>'id' AS id,
       regexp_count(
            data->>'text',
            (ARRAY['trump', 'regierung', 'krieg', 'euro', 'polizei', 'kinder', 'merz', 'ukraine', 'klima', 'fußball', 'bahn', 'steuer'])[:idx],
            1,
            'i') AS occurrences
FROM "Spiegel"
ORDER BY occurrences DESC;
