-- Exact search: the string must occur literally (no stemming, case-insensitive).
-- For word-boundary matching see text_search_regex.sql (\m ... \M).
SELECT id_from_source AS id,
       headline
FROM articles
WHERE source = 'guardian'
  AND (headline ILIKE '%rocket%' OR text_body ILIKE '%rocket%');
