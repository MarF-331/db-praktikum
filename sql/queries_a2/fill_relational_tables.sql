-- Fill table Topics
-- For Spiegel we use the field 'topics'
-- For Guardian we use the field 'webTitle' from objects of the tags array with type 'keyword'
INSERT INTO Topics (name)
SELECT
    s_topics
FROM "Spiegel", jsonb_array_elements_text(data->'topics') AS s_topics
UNION
SELECT
    g_tags->>'webTitle'
FROM "Guardian", jsonb_array_elements(data->'tags') AS g_tags
WHERE g_tags->>'type' = 'keyword';



-- Fill table Tones
-- Spiegel articles do not provide a tone
-- For Guardian we use the field 'webTitle' from objects of the tags array with type 'tone'
INSERT INTO Tones (name)
SELECT DISTINCT
    g_tags->>'webTitle'
FROM "Guardian", jsonb_array_elements(data->'tags') AS g_tags
WHERE g_tags->>'type' = 'tone';



-- Fill table Departments
-- For Spiegel we use the field 'departments' from the 'author' object
-- Guardian articles do not provide departments
INSERT INTO Departments (name)
SELECT DISTINCT
    s_departments
FROM "Spiegel", jsonb_array_elements_text(data->'author'->'departments') AS s_departments;



-- Fill table Authors
-- For Spiegel we use the values from the array 'names' from the 'author' object
-- For Guardian we use the field 'webTitle' from objects of the tags array with type 'contributor'
-- Every author is assigned to the source of the article they are mentioned in
INSERT INTO Authors (name, source)
SELECT
    s_names,
    'spiegel'::source_names
FROM "Spiegel", jsonb_array_elements_text(data->'author'->'names') AS s_names
UNION
SELECT
    g_tags->>'webTitle',
    'guardian'::source_names
FROM "Guardian", jsonb_array_elements(data->'tags') AS g_tags
WHERE g_tags->>'type' = 'contributor';



-- Fill table Articles with data from Spiegel
INSERT INTO Articles (
    source,
    id_from_source,
    web_url,
    channel,
    subchannel,
    created_date,
    publication_date,
    last_modified_date,
    author_abbreviation,
    wordcount,
    headline,
    headline_social,
    intro,
    text_body
)
SELECT
    'spiegel'::source_names,
    data->>'id',
    data->>'url',
    data->>'channel',
    data->>'subchannel',
    (data->>'date_created')::timestamptz,
    (data->>'date_published')::timestamptz,
    (data->>'date_modified')::timestamptz,
    NULLIF(data->'author'->>'abbreviation', ''),
    regexp_count(data->>'text', '\S+'),
    data->'headline'->>'main',
    data->'headline'->>'social',
    NULLIF(data->>'intro', ''),
    NULLIF(data->>'text', '')
FROM "Spiegel";



-- Fill table Articles with data from Guardian
INSERT INTO Articles (
    source,
    id_from_source,
    web_url,
    thumbnail_url,
    channel,
    publication_date,
    last_modified_date,
    wordcount,
    headline,
    intro,
    text_body
)
SELECT
    'guardian'::source_names,
    data->>'id',
    data->>'webUrl',
    data->'fields'->>'thumbnail',
    data->>'sectionName',
    (data->'fields'->>'firstPublicationDate')::timestamptz,
    (data->'fields'->>'lastModified')::timestamptz,
    (data->'fields'->>'wordcount')::integer,
    data->'fields'->>'headline',
    NULLIF(data->'fields'->>'trailText', ''),
    NULLIF(data->'fields'->>'bodyText', '')
FROM "Guardian";



-- Fill table Article_Authors
INSERT INTO Article_Authors (article_id, author_id)
SELECT DISTINCT
    ar.id, 
    au.id
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'author'->'names') AS s_names(name)
JOIN Articles ar ON ar.source = 'spiegel' AND ar.id_from_source = s.data->>'id'
JOIN Authors au ON au.source = 'spiegel' AND au.name = s_names.name;

INSERT INTO Article_Authors (article_id, author_id)
SELECT DISTINCT
    ar.id, 
    au.id
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS g_tags
JOIN Articles ar ON ar.source = 'guardian' AND ar.id_from_source = g.data->>'id'
JOIN Authors au ON au.source = 'guardian' AND au.name = g_tags->>'webTitle'
WHERE g_tags->>'type' = 'contributor';



-- Fill table Article_Topics
INSERT INTO Article_Topics (article_id, topic_id)
SELECT DISTINCT
    ar.id,
    tp.id
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'topics') AS s_topics(name)
JOIN Articles ar ON ar.source = 'spiegel' AND ar.id_from_source = s.data->>'id'
JOIN Topics tp ON tp.name = s_topics.name;

INSERT INTO Article_Topics (article_id, topic_id)
SELECT DISTINCT
    ar.id,
    tp.id
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS g_tags
JOIN Articles ar ON ar.source = 'guardian' AND ar.id_from_source = g.data->>'id'
JOIN Topics tp ON tp.name = g_tags->>'webTitle'
WHERE g_tags->>'type' = 'keyword';



-- Fill table Article_Tones
INSERT INTO Article_Tones (article_id, tone_id)
SELECT DISTINCT
    ar.id,
    tn.id
FROM "Guardian" g
CROSS JOIN LATERAL jsonb_array_elements(g.data->'tags') AS g_tags
JOIN Articles ar ON ar.source = 'guardian' AND ar.id_from_source = g.data->>'id'
JOIN Tones tn ON tn.name = g_tags->>'webTitle'
WHERE g_tags->>'type' = 'tone';



-- Fill table Article_Departments
INSERT INTO Article_Departments (article_id, department_id)
SELECT DISTINCT
    ar.id,
    dp.id
FROM "Spiegel" s
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'author'->'departments') AS s_departments(name)
JOIN Articles ar ON ar.source = 'spiegel' AND ar.id_from_source = s.data->>'id'
JOIN Departments dp ON dp.name = s_departments.name;



-- Fill table Article_Breadcrumbs
-- Only Spiegel articles provide breadcrumbs, which are stored in the field 'breadcrumbs' as an array of strings. 
-- The position of each breadcrumb is determined by its index in the array (starting from 1).
INSERT INTO Article_Breadcrumbs (article_id, position, name)
SELECT 
    a.id AS article_id,
    b.ordinality::INT AS position,
    b.elem AS name
FROM "Spiegel" s
JOIN Articles a 
    ON a.id_from_source = s.data->>'id'
    AND a.source = 'spiegel'
CROSS JOIN LATERAL jsonb_array_elements_text(s.data->'breadcrumbs') 
    WITH ORDINALITY AS b(elem, ordinality);