SELECT data->>'id' AS id,
       regexp_count(data->>'text', 'trump', 1, 'i') AS occurrences
FROM "Spiegel"
ORDER BY occurrences DESC;
