-- Template for number of occurrences of a string (Guardian)
\set idx random(1, 12)

SELECT id_from_source AS id,
       regexp_count(
           text_body,
           (ARRAY[
               'cheese', 'climate', 'election', 'football',
               'brexit', 'economy', 'rocket', 'president',
               'champion', 'crisis', 'leading', 'leader'
           ])[:idx],
           1,
           'i'
       ) AS occurrences
FROM articles
WHERE source = 'guardian'
ORDER BY occurrences DESC NULLS LAST;
