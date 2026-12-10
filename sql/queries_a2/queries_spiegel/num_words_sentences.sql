-- words:      runs of non-whitespace characters (separated by spaces / line breaks)
-- sentences:  start with an upper-case letter (incl. Ä, Ö, Ü) and end with . ! or ?
-- paragraphs: non-empty lines
SELECT id_from_source AS id,
       regexp_count(text_body, '\S+')                     AS count_words,
       regexp_count(text_body, '[[:upper:]][^.!?]*[.!?]') AS count_sentences,
       regexp_count(text_body, '[^\n]+')                  AS count_paragraphs
FROM articles
WHERE source = 'spiegel'
  AND text_body IS NOT NULL;
