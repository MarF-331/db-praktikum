SELECT data->>'id' AS id
FROM "Spiegel"
WHERE data->'headline'->>'main' ~* '\mwaffenruhe\M.*\mgaza'
    OR data->>'text' ~* '\mwaffenruhe\M.*\mgaza';
