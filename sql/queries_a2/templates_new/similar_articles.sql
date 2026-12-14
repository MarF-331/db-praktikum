-- Template for related articles by shared topics
SELECT min(id) AS low, max(id) AS high FROM articles \gset

\set n random(:low, :high)

SELECT id AS ref_id FROM articles
WHERE id >= :n ORDER BY id LIMIT 1 \gset

\set top_n random(5, 20)

SELECT other.id_from_source AS id,
       other.source,
       other.headline,
       COUNT(*) AS shared_topics
FROM article_topics ref
JOIN article_topics sim ON sim.topic_id = ref.topic_id
                       AND sim.article_id <> ref.article_id
JOIN articles other ON other.id = sim.article_id
WHERE ref.article_id = :ref_id
GROUP BY other.id, other.id_from_source, other.source, other.headline
ORDER BY shared_topics DESC, other.publication_date DESC
LIMIT :top_n;
