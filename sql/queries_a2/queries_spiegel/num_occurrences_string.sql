SELECT id_from_source AS id,
       regexp_count(text_body, 'trump', 1, 'i') AS occurrences
FROM articles
WHERE source = 'spiegel'
ORDER BY occurrences DESC NULLS LAST;
