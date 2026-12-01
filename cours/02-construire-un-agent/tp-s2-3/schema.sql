-- NoteFlow, séquence S2.3 : les tables du fil rouge, sans la recherche.
-- La colonne `tsv` et la table `note_embeddings` ne sont pas ici : vous les
-- écrivez pendant la séquence.

CREATE TABLE projects (
  id   integer PRIMARY KEY,
  name text NOT NULL UNIQUE
);

CREATE TABLE users (
  id    integer PRIMARY KEY,
  name  text NOT NULL UNIQUE,
  email text NOT NULL
);

-- Qui lit quel projet : le filtre par droits s'appuie sur cette table.
CREATE TABLE project_user (
  project_id integer NOT NULL REFERENCES projects (id),
  user_id    integer NOT NULL REFERENCES users (id),
  PRIMARY KEY (project_id, user_id)
);

CREATE TABLE notes (
  id         integer PRIMARY KEY,
  title      text NOT NULL,
  content    text NOT NULL,
  tags       text,
  project_id integer NOT NULL REFERENCES projects (id)
);

INSERT INTO projects (id, name) VALUES (1, 'Produit'), (2, 'Équipe'), (3, 'Infra');

INSERT INTO users (id, name, email) VALUES
  (1, 'alice', 'alice@noteflow.test'),
  (2, 'bruno', 'bruno@noteflow.test'),
  (3, 'chloe', 'chloe@noteflow.test'),
  (4, 'malik', 'malik@noteflow.test'),
  (5, 'sarah', 'sarah@noteflow.test'),
  (6, 'tom',   'tom@noteflow.test');

-- Le projet Infra n'est lisible que par Bruno et Chloé : Alice ne doit jamais
-- voir ses notes, ni par la recherche ni par l'agent.
INSERT INTO project_user (project_id, user_id) VALUES
  (1, 1), (2, 1),
  (1, 2), (2, 2), (3, 2),
  (2, 3), (3, 3),
  (1, 4), (2, 4),
  (1, 5), (2, 5),
  (1, 6), (2, 6);
