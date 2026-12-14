-- Articles that share the most topics with a given article (self-join on article_topics)
SELECT other.id_from_source AS id,
       other.headline,
       COUNT(*) AS shared_topics
FROM article_topics ref
JOIN article_topics sim ON sim.topic_id = ref.topic_id
                       AND sim.article_id <> ref.article_id
JOIN articles other ON other.id = sim.article_id
WHERE ref.article_id = (SELECT id FROM articles
                        WHERE source = 'spiegel' AND id_from_source = 'sp-1')
GROUP BY other.id, other.id_from_source, other.headline
ORDER BY shared_topics DESC, other.publication_date DESC
LIMIT 10;
