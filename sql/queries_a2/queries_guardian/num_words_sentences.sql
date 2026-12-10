-- words:     runs of non-whitespace characters (heuristic, not the wordcount column)
-- sentences: start with an upper-case letter and end with . ! or ?
SELECT id_from_source AS id,
       regexp_count(text_body, '\S+')               AS count_words,
       regexp_count(text_body, '[A-Z][^.!?]*[.!?]') AS count_sentences
FROM articles
WHERE source = 'guardian'
  AND text_body IS NOT NULL;
