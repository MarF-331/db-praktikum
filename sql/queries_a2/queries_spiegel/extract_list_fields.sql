-- List fields rebuilt from the junction tables as PostgreSQL arrays.
-- Breadcrumbs keep their original order via the position column.
SELECT a.id_from_source AS id,
       ARRAY(SELECT t.name
             FROM article_topics at JOIN topics t ON t.id = at.topic_id
             WHERE at.article_id = a.id
             ORDER BY t.name) AS topics,
       ARRAY(SELECT au.name
             FROM article_authors aa JOIN authors au ON au.id = aa.author_id
             WHERE aa.article_id = a.id
             ORDER BY au.name) AS authors,
       ARRAY(SELECT d.name
             FROM article_departments ad JOIN departments d ON d.id = ad.department_id
             WHERE ad.article_id = a.id
             ORDER BY d.name) AS departments,
       ARRAY(SELECT b.name
             FROM article_breadcrumbs b
             WHERE b.article_id = a.id
             ORDER BY b.position) AS breadcrumbs
FROM articles a
WHERE a.source = 'spiegel';
