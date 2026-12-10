SELECT id_from_source AS id
FROM articles
WHERE source = 'spiegel'
  AND (headline  ~* '\mwaffenruhe\M.*\mgaza'
    OR text_body ~* '\mwaffenruhe\M.*\mgaza');
