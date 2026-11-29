SELECT data->>'id' AS id
FROM "Spiegel"
WHERE
    to_tsvector('german', data->'headline'->>'main') @@ plainto_tsquery('german', 'Waffenruhe')
    OR
    to_tsvector('german', data->>'text') @@ plainto_tsquery('german', 'Waffenruhe');
