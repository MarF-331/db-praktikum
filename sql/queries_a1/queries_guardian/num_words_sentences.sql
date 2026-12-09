-- words:     runs of non-whitespace characters (heuristic as required on slide 9, footnote 7; not the wordcount metadata field)
-- sentences: start with an upper-case letter and end with . ! or ?
SELECT data->>'id' AS id,
       regexp_count(data->'fields'->>'bodyText', '\S+')               AS count_words,
       regexp_count(data->'fields'->>'bodyText', '[A-Z][^.!?]*[.!?]') AS count_sentences
FROM "Guardian"
WHERE data->'fields'->>'bodyText' <> '';
