-- Template: full-text search with regular expressions in headline and text (Spiegel)
-- Picks a random pattern from a list.

\set idx random(1, 6)

SELECT data->>'id' AS id
FROM "Spiegel"
WHERE data->'headline'->>'main' ~* (ARRAY['\mwaffenruhe\M.*\mgaza', '\mkanzler\M', '\mmilliarden\M.*\meuro\M', '\mprozent\M', '\mtrump\M.*\mzölle', '[0-9]+ (tote|verletzte)'])[:idx]
   OR data->>'text'             ~* (ARRAY['\mwaffenruhe\M.*\mgaza', '\mkanzler\M', '\mmilliarden\M.*\meuro\M', '\mprozent\M', '\mtrump\M.*\mzölle', '[0-9]+ (tote|verletzte)'])[:idx];
