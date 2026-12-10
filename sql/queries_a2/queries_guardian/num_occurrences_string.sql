SELECT id_from_source AS id,
       regexp_count(text_body, 'cheese', 1, 'i') AS occurrences
FROM articles
WHERE source = 'guardian'
ORDER BY occurrences DESC NULLS LAST;
