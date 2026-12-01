-- Recall@5 des deux recherches sur les questions de référence (S2.3).
--
-- Prérequis : notes, note_embeddings (avec leur colonne tsv et leurs vecteurs),
-- et la table questions (php questions.php, puis questions.sql).
--
-- La mesure porte sur toutes les notes, sans filtre de droits : on mesure la
-- qualité de la recherche, pas les droits. La dernière ligne de chaque
-- résultat (id vide) est la moyenne sur les cinq questions.
-- La question 6, sans réponse dans les notes, est écartée du calcul.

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
      -- À ÉCRIRE : les notes dont les racines correspondent à la question.
      -- L'ORDER BY et le LIMIT 5 sont déjà écrits plus bas.
      -- Colonnes attendues : id, score (plus le score est haut, mieux la note
      -- est classée). Indice : la requête « OU » avec ts_rank de la section 3.2,
      -- avec q.texte comme question.
      SELECT NULL::integer AS id, NULL::real AS score WHERE false
      ORDER BY score DESC, id
      LIMIT 5
    ) t
  ) top
  WHERE cardinality(q.pertinentes) > 0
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
      -- À ÉCRIRE : les notes les plus proches du vecteur de la question.
      -- L'ORDER BY et le LIMIT 5 sont déjà écrits plus bas.
      -- Colonnes attendues : id, score (plus le score est haut, mieux la note
      -- est classée). Indice : la requête de la section 3.3, avec
      -- q.embedding comme vecteur de la question. Pas de filtre de droits ici.
      SELECT NULL::integer AS id, NULL::real AS score WHERE false
      ORDER BY score DESC, id
      LIMIT 5
    ) t
  ) top
  WHERE cardinality(q.pertinentes) > 0
)
SELECT id, cinq_premieres, recall_5 FROM m
UNION ALL
SELECT NULL, NULL, round(avg(recall_5), 2) FROM m
ORDER BY id NULLS LAST;
