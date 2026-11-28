-- Template for number of occurrences of strings in texts
-- Selects a random id from guardian and counts the number of sentences and words in the bodyText field.

\set n random(0, 37000)

SELECT quote_literal(data->>'id') AS id
FROM "Guardian"
OFFSET :n LIMIT 1 \gset

SELECT 
    data->'id' AS id,
    data->'fields'->>'wordcount' AS wordcount,
    regexp_count(data->'fields'->>'bodyText', '[A-Z][^.!?]*[.!?]') as count_sentences
FROM "Guardian"
WHERE data->>'id' = :id;