-- Exact search: the string must occur literally (no stemming, case-insensitive).
-- For word-boundary matching see text_search_regex.sql (\m ... \M).
SELECT data->>'id' AS id,
       data->'fields'->>'headline' AS headline
FROM "Guardian"
WHERE data->'fields'->>'headline' ILIKE '%rocket%'
   OR data->'fields'->>'bodyText' ILIKE '%rocket%';
