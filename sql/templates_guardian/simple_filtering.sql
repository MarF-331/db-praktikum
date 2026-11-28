-- Template for simple filtering of the Guardian dataset
-- Selects a random word count and returns the headlines of articles with a word count greater than the selected value.

\set rand_wordcount random(1, 8000)
SELECT data->'fields'->>'headline' AS headline 
FROM "Guardian" 
WHERE (data->'fields'->>'wordcount')::integer > :rand_wordcount;