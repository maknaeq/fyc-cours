# S5.2 : CI et déploiement de NoteFlow

Ces fichiers se copient dans votre dépôt NoteFlow (état fin de la séance 4).

| Fichier | Destination | Rôle |
|---|---|---|
| `tests.yml` | `.github/workflows/` | Étage 1 : tests avec doublures |
| `eval.yml` | `.github/workflows/` | Étage 2 : jeu de référence, modèle en ligne |
| `eval-ollama.yml` | `.github/workflows/` | Variante facultative avec un petit modèle local |
| `Dockerfile`, `.dockerignore`, `compose.prod.yaml` | racine du dépôt | Déploiement : web, worker, migration, base |

## Lancer la CI

1. Copiez les fichiers, puis poussez.
2. Pour l'étage 2, ajoutez le secret `LLM_HTTP_API_KEY` au dépôt et lancez
   `eval` depuis l'onglet Actions.

**Résultat attendu** : le workflow `tests` passe sans aucun secret.

## Déployer

1. Créez `.env.prod`, sans le committer (ajoutez-le au `.gitignore`) :

   ```text
   APP_KEY=base64:...
   LLM_PROVIDER=http
   LLM_HTTP_API_KEY=...
   ```

   La clé d'application vient de `php artisan key:generate --show`.
2. Définissez le mot de passe de la base, puis lancez :

   ```bash
   export DB_PASSWORD='à-choisir'
   docker compose -f compose.prod.yaml up -d --build
   ```

**Résultat attendu** : `curl -i http://localhost:8080/up` répond `200`, et
`docker compose -f compose.prod.yaml ps` montre `web`, `worker` et `db` actifs.

Cet exemple n'a ni HTTPS ni sauvegarde de la base : à ajouter avant une vraie
mise en production.

## Check-list de déploiement

- [ ] Jeu de référence rejoué si le modèle ou le prompt a changé
- [ ] `APP_DEBUG=false`, secrets hors du dépôt et de l'image
- [ ] Migrations passées
- [ ] Workers recréés ou rechargés (`php artisan reload`)
- [ ] Délai HTTP < `$timeout` du job < `retry_after`
- [ ] `/up` répond 200
- [ ] Alertes en place (support, section 1.2)
