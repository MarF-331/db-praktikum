SELECT t->>'webTitle' AS author,
       COUNT(*) AS number_of_articles,
       ROUND(AVG(m.words))                                        AS avg_words_per_article,
       ROUND(AVG(m.sentences), 1)                                 AS avg_sentences_per_article,
       ROUND(SUM(m.words)::numeric / NULLIF(SUM(m.sentences), 0), 1) AS avg_words_per_sentence
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
CROSS JOIN LATERAL (
    SELECT regexp_count(g.data->'fields'->>'bodyText', '\S+')                AS words,
           regexp_count(g.data->'fields'->>'bodyText', '[A-Z][^.!?]*[.!?]')  AS sentences
) AS m
WHERE t->>'type' = 'contributor'
  AND g.data->'fields'->>'bodyText' <> ''
GROUP BY t->>'webTitle'
ORDER BY number_of_articles DESC;
