SELECT data->>'id' AS id,
       LENGTH(data->'headline'->>'main') AS length_of_headline,
       LENGTH(data->>'intro')            AS length_of_intro,
       LENGTH(data->>'text')             AS length_of_text
FROM "Spiegel"
ORDER BY length_of_text DESC;
