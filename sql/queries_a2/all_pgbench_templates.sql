-- All pgbench templates for Assignment 2 (relational schema)

-- ====================================================================
-- templates_guardian/extract_list_fields.sql
-- ====================================================================
-- Template for extracting list fields (Guardian)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'guardian' \gset

\set n random(:low, :high)

SELECT id AS guardian_id FROM articles
WHERE source = 'guardian' AND id >= :n ORDER BY id LIMIT 1 \gset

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
WHERE a.id = :guardian_id;
-- ====================================================================
-- templates_guardian/group_by_author.sql
-- ====================================================================
-- Template for grouping articles by author (Guardian)
\set top_n random(10, 100)
\set min_articles random(1, 10)

SELECT au.name AS author,
       COUNT(*) AS number_of_articles
FROM article_authors aa
JOIN authors au ON au.id = aa.author_id
WHERE au.source = 'guardian'
GROUP BY au.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;

-- ====================================================================
-- templates_guardian/group_by_pub_date.sql
-- ====================================================================
-- Template for grouping articles by publication date (Guardian)
\set i random(1, 3)

SELECT date_trunc((ARRAY['day','hour','week'])[:i], publication_date, 'UTC') AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'guardian'
GROUP BY 1
ORDER BY 1;

-- ====================================================================
-- templates_guardian/group_by_topic.sql
-- ====================================================================
-- Template for grouping articles by topic (Guardian)
\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT t.name AS topic,
       COUNT(*) AS number_of_articles
FROM article_topics at
JOIN topics t   ON t.id = at.topic_id
JOIN articles a ON a.id = at.article_id
WHERE a.source = 'guardian'
GROUP BY t.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;

-- ====================================================================
-- templates_guardian/length_text.sql
-- ====================================================================
-- Template for length of text (Guardian)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'guardian' \gset

\set n random(:low, :high)

SELECT id AS guardian_id FROM articles
WHERE source = 'guardian' AND id >= :n ORDER BY id LIMIT 1 \gset

SELECT id_from_source AS id,
       LENGTH(text_body) AS length_of_body_text
FROM articles
WHERE articles.id = :guardian_id;
-- ====================================================================
-- templates_guardian/num_occurrences_string.sql
-- ====================================================================
-- Template for number of occurrences of a string (Guardian)
\set idx random(1, 12)

SELECT id_from_source AS id,
       regexp_count(
           text_body,
           (ARRAY[
               'cheese', 'climate', 'election', 'football',
               'brexit', 'economy', 'rocket', 'president',
               'champion', 'crisis', 'leading', 'leader'
           ])[:idx],
           1,
           'i'
       ) AS occurrences
FROM articles
WHERE source = 'guardian'
ORDER BY occurrences DESC NULLS LAST;

-- ====================================================================
-- templates_guardian/num_words_sentences.sql
-- ====================================================================
-- Template for counting words and sentences in articles (Guardian)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'guardian' \gset

\set n random(:low, :high)

SELECT id AS guardian_id FROM articles
WHERE source = 'guardian' AND id >= :n ORDER BY id LIMIT 1 \gset

\set batch random(50, 500)

SELECT id_from_source AS id,
       regexp_count(text_body, '\S+')               AS count_words,
       regexp_count(text_body, '[A-Z][^.!?]*[.!?]') AS count_sentences
FROM articles
WHERE source = 'guardian'
  AND text_body IS NOT NULL
  AND id >= :guardian_id
LIMIT :batch;

-- ====================================================================
-- templates_guardian/simple_filtering.sql
-- ====================================================================
-- Template for simple filtering articles (Guardian)
\set min_words random(200, 2000)

SELECT headline
FROM articles
WHERE source = 'guardian'
  AND wordcount > :min_words;

-- ====================================================================
-- templates_guardian/text_search_exact.sql
-- ====================================================================
-- Template for text search with exact match (Guardian)
\set idx random(1, 12)

SELECT id_from_source AS id,
       headline
FROM articles
WHERE source = 'guardian'
  AND (
      headline ILIKE '%' || (ARRAY['cheese','climate','election','football','brexit','economy','rocket','president','champion','crisis','leading','leader'])[:idx] || '%'
      OR
      text_body ILIKE '%' || (ARRAY['cheese','climate','election','football','brexit','economy','rocket','president','champion','crisis','leading','leader'])[:idx] || '%'
  );
-- ====================================================================
-- templates_guardian/text_search_regex.sql
-- ====================================================================
-- Template for text search with regex (Guardian)
\set idx random(1, 12)

WITH p(pattern) AS (
    VALUES ((ARRAY[
        'rocket.*moon',
        'climate.*change',
        'climate.*emissions',
        '\mcrashed\M.*\mpeople\M',
        'prime minister.*resign',
        'supreme court.*ruling',
        'uk.*economy',
        'donald trump.*election',
        'labour.*conservative',
        'premier league.*champions',
        '\mscore\M.*[0-9]+',
        '\myear\M.*[0-9]+'
    ])[:idx])
)
SELECT a.id_from_source AS id
FROM articles a, p
WHERE a.source = 'guardian'
  AND (a.headline ~* p.pattern OR a.text_body ~* p.pattern);
-- ====================================================================
-- templates_spiegel/extract_list_fields.sql
-- ====================================================================
-- Template for extracting list fields (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT id AS spiegel_id FROM articles
WHERE source = 'spiegel' AND id >= :n ORDER BY id LIMIT 1 \gset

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
WHERE a.id = :spiegel_id;

-- ====================================================================
-- templates_spiegel/group_by_author.sql
-- ====================================================================
-- Template for grouping articles by author (Spiegel)
\set top_n random(10, 100)
\set min_articles random(1, 10)

SELECT au.name AS author,
       COUNT(*) AS number_of_articles
FROM article_authors aa
JOIN authors au ON au.id = aa.author_id
WHERE au.source = 'spiegel'
GROUP BY au.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;

-- ====================================================================
-- templates_spiegel/group_by_channel.sql
-- ====================================================================
-- Template for grouping articles by channel and subchannel (Spiegel)
\set min_articles random(1, 100)

SELECT channel,
       subchannel,
       COUNT(*) AS number_of_articles
FROM articles
WHERE source = 'spiegel'
GROUP BY ROLLUP (channel, subchannel)
HAVING COUNT(*) >= :min_articles
ORDER BY channel NULLS FIRST, subchannel NULLS FIRST;

-- ====================================================================
-- templates_spiegel/group_by_pub_date.sql
-- ====================================================================
-- Template for grouping articles by publication date (Spiegel)
\set i random(1, 4)

SELECT date_trunc((ARRAY['hour','day','week','month'])[:i], publication_date AT TIME ZONE 'Europe/Berlin') AS publication_period,
       COUNT(*) AS number_of_articles_published
FROM articles
WHERE source = 'spiegel'
GROUP BY 1
ORDER BY 1;

-- ====================================================================
-- templates_spiegel/group_by_topic.sql
-- ====================================================================
-- Template for grouping articles by topic (Spiegel)
\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT t.name AS topic,
       COUNT(*) AS number_of_articles
FROM article_topics at
JOIN topics t   ON t.id = at.topic_id
JOIN articles a ON a.id = at.article_id
WHERE a.source = 'spiegel'
GROUP BY t.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;

-- ====================================================================
-- templates_spiegel/length_text.sql
-- ====================================================================
-- Template for length of text (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT id AS spiegel_id FROM articles
WHERE source = 'spiegel' AND id >= :n ORDER BY id LIMIT 1 \gset

SELECT id_from_source AS id,
       LENGTH(headline)  AS length_of_headline,
       LENGTH(intro)     AS length_of_intro,
       LENGTH(text_body) AS length_of_text
FROM articles
WHERE id = :spiegel_id;

-- ====================================================================
-- templates_spiegel/num_occurrences_string.sql
-- ====================================================================
-- Template for number of occurrences of a string (Spiegel)
\set idx random(1, 12)

SELECT id_from_source AS id,
       regexp_count(
           text_body,
           (ARRAY[
               'trump', 'regierung', 'krieg', 'euro',
               'polizei', 'kinder', 'merz', 'ukraine',
               'klima', 'fußball', 'bahn', 'steuer'
           ])[:idx],
           1,
           'i'
       ) AS occurrences
FROM articles
WHERE source = 'spiegel'
ORDER BY occurrences DESC NULLS LAST;

-- ====================================================================
-- templates_spiegel/num_words_sentences.sql
-- ====================================================================
-- Template for counting words and sentences in articles (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT id AS spiegel_id FROM articles
WHERE source = 'spiegel' AND id >= :n ORDER BY id LIMIT 1 \gset

\set batch random(50, 500)

SELECT id_from_source AS id,
       regexp_count(text_body, '\S+')                     AS count_words,
       regexp_count(text_body, '[[:upper:]][^.!?]*[.!?]') AS count_sentences,
       regexp_count(text_body, '[^\n]+')                  AS count_paragraphs
FROM articles
WHERE source = 'spiegel'
  AND text_body IS NOT NULL
  AND id >= :spiegel_id
LIMIT :batch;

-- ====================================================================
-- templates_spiegel/simple_filtering.sql
-- ====================================================================
-- Template for simple filtering articles (Spiegel)
SELECT min(id) AS low, max(id) AS high FROM articles WHERE source = 'spiegel' \gset

\set n random(:low, :high)

SELECT quote_literal(subchannel) AS subchannel FROM articles
WHERE source = 'spiegel' AND subchannel IS NOT NULL AND id >= :n
ORDER BY id LIMIT 1 \gset

SELECT headline
FROM articles
WHERE source = 'spiegel'
  AND LOWER(subchannel) = LOWER(:subchannel);

-- ====================================================================
-- templates_spiegel/text_search_exact.sql
-- ====================================================================
-- Template for text search with exact match (Spiegel)
\set idx random(1, 10)

WITH q(term) AS (
    VALUES ((ARRAY[
        'Waffenruhe', 'Bundestag', 'Inflation', 'Ukraine', 'Klimawandel',
        'Wahl', 'Trump', 'Bahn', 'Polizei', 'Bayern'
    ])[:idx])
)
SELECT a.id_from_source AS id
FROM articles a, q
WHERE a.source = 'spiegel'
  AND (to_tsvector('german', a.headline)  @@ plainto_tsquery('german', q.term)
    OR to_tsvector('german', a.text_body) @@ plainto_tsquery('german', q.term));

-- ====================================================================
-- templates_spiegel/text_search_regex.sql
-- ====================================================================
-- Template for text search with regex (Spiegel)
\set idx random(1, 6)

WITH p(pattern) AS (
    VALUES ((ARRAY[
        '\mwaffenruhe\M.*\mgaza',
        '\mkanzler\M',
        '\mmilliarden\M.*\meuro\M',
        '\mprozent\M',
        '\mtrump\M.*\mzölle',
        '[0-9]+ (tote|verletzte)'
    ])[:idx])
)
SELECT a.id_from_source AS id
FROM articles a, p
WHERE a.source = 'spiegel'
  AND (a.headline ~* p.pattern OR a.text_body ~* p.pattern);

-- ====================================================================
-- templates_new/co_authors.sql
-- ====================================================================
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

-- ====================================================================
-- templates_new/similar_articles.sql
-- ====================================================================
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

-- ====================================================================
-- templates_new/topics_in_both_sources.sql
-- ====================================================================
-- Template for topics covered by both sources
\set min_per_source random(1, 20)
\set top_n random(10, 100)

SELECT t.name AS topic,
       COUNT(*) FILTER (WHERE a.source = 'spiegel')  AS spiegel_articles,
       COUNT(*) FILTER (WHERE a.source = 'guardian') AS guardian_articles
FROM topics t
JOIN article_topics at ON at.topic_id = t.id
JOIN articles a        ON a.id = at.article_id
GROUP BY t.name
HAVING COUNT(*) FILTER (WHERE a.source = 'spiegel')  >= :min_per_source
   AND COUNT(*) FILTER (WHERE a.source = 'guardian') >= :min_per_source
ORDER BY COUNT(*) DESC, topic
LIMIT :top_n;

