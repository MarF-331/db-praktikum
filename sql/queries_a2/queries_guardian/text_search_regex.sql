SELECT id_from_source AS id
FROM articles
WHERE source = 'guardian'
  AND (headline ~* 'rocket.*moon' OR text_body ~* 'rocket.*moon');
