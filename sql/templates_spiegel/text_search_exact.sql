-- Template: full-text search (exact) in headline and text (Spiegel)
-- Picks a random search term from a list of terms that occur in the data.

\set idx random(1, 10)

SELECT data->>'id' AS id
FROM "Spiegel"
WHERE
    to_tsvector('german', data->'headline'->>'main') @@ plainto_tsquery('german', (ARRAY['Waffenruhe', 'Bundestag', 'Inflation', 'Ukraine', 'Klimawandel', 'Wahl', 'Trump', 'Bahn', 'Polizei', 'Bayern'])[:idx])
    OR
    to_tsvector('german', data->>'text') @@ plainto_tsquery('german', (ARRAY['Waffenruhe', 'Bundestag', 'Inflation', 'Ukraine', 'Klimawandel', 'Wahl', 'Trump', 'Bahn', 'Polizei', 'Bayern'])[:idx]);
