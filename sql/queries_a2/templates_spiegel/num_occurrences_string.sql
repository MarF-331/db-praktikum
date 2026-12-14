-- Template for number of occurrences of a string (Spiegel)
\set idx random(1, 12)

SELECT id_from_source AS id,
       regexp_count(
           text_body,
           (ARRAY[
               'trump', 'regierung', 'krieg', 'euro',
               'polizei', 'kinder', 'merz', 'ukraine',
               'klima', 'fußball', 'bahn', 'steuer'
           ])[:idx],
           1,
           'i'
       ) AS occurrences
FROM articles
WHERE source = 'spiegel'
ORDER BY occurrences DESC NULLS LAST;
