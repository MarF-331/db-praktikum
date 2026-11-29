-- words:      runs of non-whitespace characters (separated by spaces / line breaks)
-- sentences:  start with an upper-case letter (incl. Ä, Ö, Ü) and end with . ! or ?
-- paragraphs: non-empty lines
SELECT
    data->>'id' AS id,
    regexp_count(data->>'text', '\S+')                       AS count_words,
    regexp_count(data->>'text', '[[:upper:]][^.!?]*[.!?]')   AS count_sentences,
    regexp_count(data->>'text', '[^\n]+')                    AS count_paragraphs
FROM "Spiegel"
WHERE data->>'text' <> '';
