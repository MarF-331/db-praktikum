-- Template for simple filtering articles (Guardian)
\set min_words random(200, 2000)

SELECT headline
FROM articles
WHERE source = 'guardian'
  AND wordcount > :min_words;
