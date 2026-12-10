SELECT id_from_source AS id
FROM articles
WHERE source = 'spiegel'
  AND (to_tsvector('german', headline)  @@ plainto_tsquery('german', 'Waffenruhe')
    OR to_tsvector('german', text_body) @@ plainto_tsquery('german', 'Waffenruhe'));
