-- Empty intros/texts are stored as NULL, so NULLS LAST keeps them at the end.
SELECT id_from_source AS id,
       LENGTH(headline)  AS length_of_headline,
       LENGTH(intro)     AS length_of_intro,
       LENGTH(text_body) AS length_of_text
FROM articles
WHERE source = 'spiegel'
ORDER BY length_of_text DESC NULLS LAST;
