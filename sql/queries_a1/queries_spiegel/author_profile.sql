
SELECT a.name AS author,
       COUNT(*) AS number_of_articles,
       ROUND(AVG(m.words)) AS avg_words_per_article,
       ROUND(AVG(m.sentences), 1) AS avg_sentences_per_article,
       ROUND(SUM(m.words)::numeric / NULLIF(SUM(m.sentences), 0), 1) AS avg_words_per_sentence
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'author'->'names') AS a(name)
CROSS JOIN LATERAL (
    SELECT regexp_count(s.data->>'text', '\S+') AS words,
           regexp_count(s.data->>'text', '[[:upper:]][^.!?]*[.!?]') AS sentences
) AS m
WHERE s.data->>'text' <> ''
GROUP BY a.name
ORDER BY number_of_articles DESC;
