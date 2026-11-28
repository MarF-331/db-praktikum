\set idx random(1, 12)
SELECT data->>'id' AS id,
       regexp_count(
            data->'fields'->>'bodyText', 
            (ARRAY['cheese', 'rocket', 'car', 'festival', 'christmas', 'president', 'new', 'today', 'soccer', 'golf', 'sport', 'event'])[:idx], 
            1, 
            'i') as occurrences
FROM "Guardian"
ORDER BY occurrences DESC;