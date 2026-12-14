-- Template for co-author pairs
\set s random(1, 2)
\set min_together random(1, 5)
\set top_n random(10, 50)

SELECT a1.name AS author_1,
       a2.name AS author_2,
       COUNT(*) AS articles_together
FROM article_authors aa1
JOIN article_authors aa2 ON aa2.article_id = aa1.article_id
                        AND aa2.author_id > aa1.author_id
JOIN authors a1 ON a1.id = aa1.author_id
JOIN authors a2 ON a2.id = aa2.author_id
WHERE a1.source = (ARRAY['spiegel','guardian'])[:s]::source_names
GROUP BY a1.name, a2.name
HAVING COUNT(*) >= :min_together
ORDER BY articles_together DESC, author_1, author_2
LIMIT :top_n;
