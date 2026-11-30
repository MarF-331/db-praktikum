-- ===== sql/templates_guardian/author_profile.sql =====
-- Template for author profile in the Guardian dataset
-- This query retrieves the top N authors (contributors) based on the number of articles they have written, along with their average words per article, average sentences per article, and average words per sentence.

\set top_n random(10, 200)
\set min_articles random(5, 50)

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
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n


-- ===== sql/templates_guardian/extract_list_fields.sql =====
-- Template for extracting list fields from the Guardian dataset
-- Selects a random id from the Guardian dataset and extracts the list of tag ids associated with that article.

\set n random(0, 37000)

SELECT quote_literal(data->>'id') AS id
FROM "Guardian"
OFFSET :n LIMIT 1 \gset

SELECT
    ARRAY(
        SELECT jsonb_array_elements(data->'tags')->>'id'
    ) AS tag_ids
FROM "Guardian"
WHERE data->>'id' = :id;

-- ===== sql/templates_guardian/group_by_author.sql =====
-- Template for grouping articles by author in the Guardian dataset
-- Selects a random number of top authors and filters out those with fewer than a random minimum number of articles.

\set top_n random(10, 100)
\set min_articles random(1, 35)

SELECT trim(concat_ws(' ', t->>'firstName', t->>'lastName')) AS author,
       COUNT(*) AS number_of_articles
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
WHERE t->>'type' = 'contributor'
GROUP BY 1
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;

-- ===== sql/templates_guardian/group_by_pub_date.sql =====
-- Template for grouping articles by publication date
-- Selects a random index and groups the articles by the corresponding time interval.

\set idx random(1, 3)

SELECT date_trunc((ARRAY['day', 'hour', 'week'])[:idx], (data->'fields'->>'firstPublicationDate')::timestamptz) AS publication_day,
       COUNT(*) AS number_of_articles_published
FROM "Guardian"
GROUP BY 1;

-- ===== sql/templates_guardian/group_by_topic.sql =====
-- Template for grouping articles by topic in the Guardian dataset
-- Selects a random number of top topics and filters out those with fewer than a random minimum number of articles.

\set top_n random(10, 100)
\set min_articles random(1, 35)

SELECT t->>'webTitle' AS topic,
       COUNT(*) AS number_of_articles
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
WHERE t->>'type' = 'keyword'
GROUP BY 1
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;

-- ===== sql/templates_guardian/length_text.sql =====
-- Template for calculating the length of text
-- Selects a random id from the Guardian dataset and calculates the length of the bodyText field for that article.

\set n random(0, 37000)

SELECT quote_literal(data->>'id') AS id
FROM "Guardian"
OFFSET :n LIMIT 1 \gset

SELECT LENGTH(data->'fields'->>'bodyText') AS text_length
FROM "Guardian"
WHERE data->>'id' = :id;

-- ===== sql/templates_guardian/num_occurrences_string.sql =====
-- Template for counting occurrences of specific words in the Guardian dataset
-- Selects a random index and counts the occurrences of the corresponding word in the bodyText field.

\set idx random(1, 12)
SELECT data->>'id' AS id,
       regexp_count(
            data->'fields'->>'bodyText', 
            (ARRAY['cheese', 'rocket', 'car', 'festival', 'christmas', 'president', 'new', 'today', 'soccer', 'golf', 'sport', 'event'])[:idx], 
            1, 
            'i') as occurrences
FROM "Guardian"
ORDER BY occurrences DESC;

-- ===== sql/templates_guardian/num_words_sentences.sql =====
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

-- ===== sql/templates_guardian/simple_filtering.sql =====
-- Template for simple filtering of the Guardian dataset
-- Selects a random word count and returns the headlines of articles with a word count greater than the selected value.

\set rand_wordcount random(1, 8000)
SELECT data->'fields'->>'headline' AS headline 
FROM "Guardian" 
WHERE (data->'fields'->>'wordcount')::integer > :rand_wordcount;

-- ===== sql/templates_guardian/text_search_exact.sql =====
-- Template for exact text search in the Guardian dataset
-- Selects a random index and searches for the corresponding word in the headline or bodyText fields.

\set idx random(1, 9)
SELECT data->>'id' AS id
FROM "Guardian"
WHERE 
    to_tsvector('english', data->'fields'->>'headline') @@ plainto_tsquery('english', (ARRAY['president', 'rocket', 'cheeseburger', 'car', 'worst', 'dinosaur', 'computer', 'new year', 'easter'])[:idx])
    OR
    to_tsvector('english', data->'fields'->>'bodyText') @@ plainto_tsquery('english', (ARRAY['president', 'rocket', 'cheeseburger', 'car', 'worst', 'dinosaur', 'computer', 'new year', 'easter'])[:idx])

-- ===== sql/templates_guardian/text_search_regex.sql =====
-- Template for regex text search in the Guardian dataset
-- Selects a random index and searches for the corresponding regex pattern in the headline or bodyText fields.

\set idx random(1, 6)
SELECT data->'id' AS id
FROM "Guardian"
WHERE data->'fields'->>'headline' ~* (ARRAY['rocket.*moon', '\mpresident\M', '\mpolicy\M', '\mcrashed\M.*\mpeople\M', '\mscore\M.*[0-9]+', '\myear\M.*[0-9]+'])[:idx]
    OR data->'fields'->>'bodyText' ~* (ARRAY['rocket.*moon', '\mpresident\M', '\mpolicy\M', '\mcrashed\M.*\mpeople\M', '\mscore\M.*[0-9]+', '\myear\M.*[0-9]+'])[:idx];


-- ===== sql/templates_guardian/top_topics_per_month.sql =====
-- Template for top topics per month in the Guardian dataset
-- This query retrieves the top N topics (keyword tags) for each month based on the number of articles published.

\set k random(1, 10)

SELECT publication_month, rank, topic, number_of_articles
FROM (
    SELECT date_trunc('month', (g.data->'fields'->>'firstPublicationDate')::timestamptz, 'UTC') AS publication_month,
           t->>'webTitle' AS topic,
           COUNT(*) AS number_of_articles,
           RANK() OVER (
               PARTITION BY date_trunc('month', (g.data->'fields'->>'firstPublicationDate')::timestamptz, 'UTC')
               ORDER BY COUNT(*) DESC
           ) AS rank
    FROM "Guardian" g
    CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t
    WHERE t->>'type' = 'keyword'
    GROUP BY publication_month, t->>'webTitle'
) ranked
WHERE rank <= :k
ORDER BY publication_month, rank;


-- ===== sql/templates_guardian/topic_pairs.sql =====
-- Template for topic pairs in the Guardian dataset
-- This query retrieves the top N pairs of topics (keyword tags) that co-occur in articles, based on the number of articles they appear in together.
  
\set top_n random(10, 200)

SELECT t1->>'webTitle' AS topic_1,
       t2->>'webTitle' AS topic_2,
       COUNT(*) AS number_of_articles
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t1
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS t2
WHERE t1->>'type' = 'keyword'
  AND t2->>'type' = 'keyword'
  AND t1->>'id' < t2->>'id'        -- every unordered pair once, no tag paired with itself
GROUP BY t1->>'webTitle', t2->>'webTitle'
ORDER BY number_of_articles DESC
LIMIT :top_n;


-- ===== sql/templates_spiegel/author_profile.sql =====
-- Template (own information requirement): author profile (Spiegel)
-- Random number of top authors with a random minimum number of articles.

\set top_n random(10, 100)
\set min_articles random(5, 50)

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
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;


-- ===== sql/templates_spiegel/extract_list_fields.sql =====
-- Template: extract JSONB list fields into PostgreSQL arrays (Spiegel)
-- Picks a random article id and extracts its topics, authors, departments and breadcrumbs as arrays.

\set n random(0, 37051)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT
    data->>'id' AS id,
    ARRAY(SELECT jsonb_array_elements_text(data->'topics'))                AS topics,
    ARRAY(SELECT jsonb_array_elements_text(data->'author'->'names'))       AS authors,
    ARRAY(SELECT jsonb_array_elements_text(data->'author'->'departments')) AS departments,
    ARRAY(SELECT jsonb_array_elements_text(data->'breadcrumbs'))           AS breadcrumbs
FROM "Spiegel"
WHERE data->>'id' = :id;


-- ===== sql/templates_spiegel/group_by_author.sql =====
-- Template: group articles by author (Spiegel)
-- Random number of top authors and random minimum number of articles per author.

\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT a.name AS author,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'author'->'names') AS a(name)
GROUP BY a.name
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;


-- ===== sql/templates_spiegel/group_by_pub_date.sql =====
-- Template: group articles by publication date at a random granularity (Spiegel)
-- Picks hour, day, week or month.

\set idx random(1, 4)

SELECT date_trunc((ARRAY['hour', 'day', 'week', 'month'])[:idx], (data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_period,
       COUNT(*) AS number_of_articles_published
FROM "Spiegel"
GROUP BY 1
ORDER BY 1;


-- ===== sql/templates_spiegel/group_by_topic.sql =====
-- Template: group articles by topic (Spiegel)
-- Random number of top topics and random minimum number of articles per topic.

\set top_n random(10, 100)
\set min_articles random(1, 50)

SELECT t.topic,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t(topic)
GROUP BY t.topic
HAVING COUNT(*) >= :min_articles
ORDER BY number_of_articles DESC
LIMIT :top_n;


-- ===== sql/templates_spiegel/length_text.sql =====
-- Template: length of texts (Spiegel)
-- Picks a random article id and returns the lengths of headline, intro and text.

\set n random(0, 37051)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT data->>'id' AS id,
       LENGTH(data->'headline'->>'main') AS length_of_headline,
       LENGTH(data->>'intro')            AS length_of_intro,
       LENGTH(data->>'text')             AS length_of_text
FROM "Spiegel"
WHERE data->>'id' = :id;


-- ===== sql/templates_spiegel/num_occurrences_string.sql =====
-- Template: number of occurrences of a string in texts (Spiegel)
-- Picks a random word from a list and counts its occurrences per article (case-insensitive).

\set idx random(1, 12)

SELECT data->>'id' AS id,
       regexp_count(
            data->>'text',
            (ARRAY['trump', 'regierung', 'krieg', 'euro', 'polizei', 'kinder', 'merz', 'ukraine', 'klima', 'fußball', 'bahn', 'steuer'])[:idx],
            1,
            'i') AS occurrences
FROM "Spiegel"
ORDER BY occurrences DESC;


-- ===== sql/templates_spiegel/num_words_sentences.sql =====
-- Template: number of words, sentences and paragraphs in a text (Spiegel)
-- Picks a random article id. Words = runs of non-whitespace, sentences = upper-case start and . ! ? end.

\set n random(0, 37051)

SELECT quote_literal(data->>'id') AS id
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT
    data->>'id' AS id,
    regexp_count(data->>'text', '\S+')                     AS count_words,
    regexp_count(data->>'text', '[[:upper:]][^.!?]*[.!?]') AS count_sentences,
    regexp_count(data->>'text', '[^\n]+')                  AS count_paragraphs
FROM "Spiegel"
WHERE data->>'id' = :id;


-- ===== sql/templates_spiegel/simple_filtering.sql =====
-- Template: simple filtering on a single JSONB field (Spiegel)
-- Picks a random article, takes its subchannel and returns all headlines of that subchannel.

\set n random(0, 37051)

SELECT quote_literal(data->>'subchannel') AS subchannel
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT data->'headline'->>'main' AS headline
FROM "Spiegel"
WHERE LOWER(data->>'subchannel') = LOWER(:subchannel);


-- ===== sql/templates_spiegel/text_search_exact.sql =====
-- Template: full-text search (exact) in headline and text (Spiegel)
-- Picks a random search term from a list of terms that occur in the data.

\set idx random(1, 10)

SELECT data->>'id' AS id
FROM "Spiegel"
WHERE
    to_tsvector('german', data->'headline'->>'main') @@ plainto_tsquery('german', (ARRAY['Waffenruhe', 'Bundestag', 'Inflation', 'Ukraine', 'Klimawandel', 'Wahl', 'Trump', 'Bahn', 'Polizei', 'Bayern'])[:idx])
    OR
    to_tsvector('german', data->>'text') @@ plainto_tsquery('german', (ARRAY['Waffenruhe', 'Bundestag', 'Inflation', 'Ukraine', 'Klimawandel', 'Wahl', 'Trump', 'Bahn', 'Polizei', 'Bayern'])[:idx]);


-- ===== sql/templates_spiegel/text_search_regex.sql =====
-- Template: full-text search with regular expressions in headline and text (Spiegel)
-- Picks a random pattern from a list.

\set idx random(1, 6)

SELECT data->>'id' AS id
FROM "Spiegel"
WHERE data->'headline'->>'main' ~* (ARRAY['\mwaffenruhe\M.*\mgaza', '\mkanzler\M', '\mmilliarden\M.*\meuro\M', '\mprozent\M', '\mtrump\M.*\mzölle', '[0-9]+ (tote|verletzte)'])[:idx]
   OR data->>'text'             ~* (ARRAY['\mwaffenruhe\M.*\mgaza', '\mkanzler\M', '\mmilliarden\M.*\meuro\M', '\mprozent\M', '\mtrump\M.*\mzölle', '[0-9]+ (tote|verletzte)'])[:idx];


-- ===== sql/templates_spiegel/top_topics_per_month.sql =====
-- Template (own information requirement): top-k topics per month (Spiegel)
-- Random k between 1 and 10.

\set k random(1, 10)

SELECT publication_month, rank, topic, number_of_articles
FROM (
    SELECT date_trunc('month', (s.data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin') AS publication_month,
           t.topic,
           COUNT(*) AS number_of_articles,
           RANK() OVER (
               PARTITION BY date_trunc('month', (s.data->>'date_published')::timestamptz AT TIME ZONE 'Europe/Berlin')
               ORDER BY COUNT(*) DESC
           ) AS rank
    FROM "Spiegel" s
    CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t(topic)
    GROUP BY publication_month, t.topic
) ranked
WHERE rank <= :k
ORDER BY publication_month, rank;


-- ===== sql/templates_spiegel/topic_pairs.sql =====
-- Template (own information requirement): most frequent topic pairs (Spiegel)
-- Random number of result rows.

\set top_n random(10, 200)

SELECT t1.topic AS topic_1,
       t2.topic AS topic_2,
       COUNT(*) AS number_of_articles
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t1(topic)
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS t2(topic)
WHERE t1.topic < t2.topic
GROUP BY t1.topic, t2.topic
ORDER BY number_of_articles DESC
LIMIT :top_n;


