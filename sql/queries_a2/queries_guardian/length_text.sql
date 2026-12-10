-- Empty texts are stored as NULL, so NULLS LAST keeps them at the end.
SELECT id_from_source AS id,
       LENGTH(text_body) AS length_of_body_text
FROM articles
WHERE source = 'guardian'
ORDER BY length_of_body_text DESC NULLS LAST;
