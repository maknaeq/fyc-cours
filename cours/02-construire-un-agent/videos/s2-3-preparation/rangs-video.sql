-- Où se range chaque note attendue dans le classement complet (26 notes) ?
-- Pour les questions 7 à 9 de la vidéo S2.3. Rang 1 = la mieux classée ; vide = pas du tout
-- renvoyée (plein texte : la note ne contient aucune racine de la question).

WITH plein AS (
  SELECT q.id AS qid, n.id,
         row_number() OVER (PARTITION BY q.id ORDER BY ts_rank(n.tsv, r.tsq) DESC, n.id) AS rang
  FROM questions q
  CROSS JOIN LATERAL (
    SELECT to_tsquery('simple', string_agg(quote_literal(lexeme), ' | ')) AS tsq
    FROM unnest(to_tsvector('french', q.texte))
  ) r
  JOIN notes n ON n.tsv @@ r.tsq
  WHERE q.id >= 7
), sens AS (
  SELECT q.id AS qid, e.note_id AS id,
         row_number() OVER (PARTITION BY q.id ORDER BY e.embedding <=> q.embedding) AS rang
  FROM questions q
  CROSS JOIN note_embeddings e
  WHERE q.id >= 7
)
SELECT q.id AS question, p AS note_attendue,
       (SELECT rang FROM plein WHERE qid = q.id AND id = p) AS rang_mots,
       (SELECT rang FROM sens  WHERE qid = q.id AND id = p) AS rang_sens
FROM questions q, unnest(q.pertinentes) AS p
WHERE q.id >= 7
ORDER BY q.id, p;
