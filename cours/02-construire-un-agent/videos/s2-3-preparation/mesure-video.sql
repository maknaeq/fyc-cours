-- Recall@5 des deux recherches sur les trois questions de la vidéo S2.3 (numéros 7 à 9).
--
-- Même requête que mesure-corrige.sql du TP, limitée aux questions 7 à 9.
-- Prérequis : le TP S2.3 fait (notes, tsv, note_embeddings, table questions) et
-- les questions de la vidéo chargées (php questions-video.php, puis questions-video.sql).
-- La dernière ligne de chaque résultat (id vide) est la moyenne.

-- 1. Plein texte
WITH m AS (
  SELECT q.id, top.ids AS cinq_premieres,
         round(
           (SELECT count(*) FROM unnest(q.pertinentes) AS p WHERE p = ANY (top.ids))::numeric
           / cardinality(q.pertinentes), 2) AS recall_5
  FROM questions q
  CROSS JOIN LATERAL (
    SELECT coalesce(array_agg(t.id ORDER BY t.score DESC, t.id), '{}') AS ids
    FROM (
      SELECT n.id, ts_rank(n.tsv, r.tsq) AS score
      FROM notes n
      CROSS JOIN (
        SELECT to_tsquery('simple', string_agg(quote_literal(lexeme), ' | ')) AS tsq
        FROM unnest(to_tsvector('french', q.texte))
      ) r
      WHERE n.tsv @@ r.tsq
      ORDER BY score DESC, id
      LIMIT 5
    ) t
  ) top
  WHERE cardinality(q.pertinentes) > 0 AND q.id >= 7
)
SELECT id, cinq_premieres, recall_5 FROM m
UNION ALL
SELECT NULL, NULL, round(avg(recall_5), 2) FROM m
ORDER BY id NULLS LAST;

-- 2. Vectoriel (recherche exacte, sans index)
WITH m AS (
  SELECT q.id, top.ids AS cinq_premieres,
         round(
           (SELECT count(*) FROM unnest(q.pertinentes) AS p WHERE p = ANY (top.ids))::numeric
           / cardinality(q.pertinentes), 2) AS recall_5
  FROM questions q
  CROSS JOIN LATERAL (
    SELECT coalesce(array_agg(t.id ORDER BY t.score DESC, t.id), '{}') AS ids
    FROM (
      SELECT e.note_id AS id, 1 - (e.embedding <=> q.embedding) AS score
      FROM note_embeddings e
      ORDER BY score DESC, id
      LIMIT 5
    ) t
  ) top
  WHERE cardinality(q.pertinentes) > 0 AND q.id >= 7
)
SELECT id, cinq_premieres, recall_5 FROM m
UNION ALL
SELECT NULL, NULL, round(avg(recall_5), 2) FROM m
ORDER BY id NULLS LAST;
