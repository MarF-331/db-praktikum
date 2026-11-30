-- Template: simple filtering on a single JSONB field (Spiegel)
-- Picks a random article, takes its subchannel and returns all headlines of that subchannel.

\set n random(0, 37051)

SELECT quote_literal(data->>'subchannel') AS subchannel
FROM "Spiegel"
OFFSET :n LIMIT 1 \gset

SELECT data->'headline'->>'main' AS headline
FROM "Spiegel"
WHERE LOWER(data->>'subchannel') = LOWER(:subchannel);
