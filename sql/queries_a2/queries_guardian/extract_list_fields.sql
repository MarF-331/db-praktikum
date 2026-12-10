-- The relational schema stores no Guardian tag ids, so the list fields are rebuilt
-- from the junction tables: topics (keyword tags), tones (tone tags) and authors (contributor tags).
SELECT a.id_from_source AS id,
       ARRAY(SELECT t.name
             FROM article_topics at JOIN topics t ON t.id = at.topic_id
             WHERE at.article_id = a.id
             ORDER BY t.name) AS topics,
       ARRAY(SELECT tn.name
             FROM article_tones atn JOIN tones tn ON tn.id = atn.tone_id
             WHERE atn.article_id = a.id
             ORDER BY tn.name) AS tones,
       ARRAY(SELECT au.name
             FROM article_authors aa JOIN authors au ON au.id = aa.author_id
             WHERE aa.article_id = a.id
             ORDER BY au.name) AS authors
FROM articles a
WHERE a.source = 'guardian';
