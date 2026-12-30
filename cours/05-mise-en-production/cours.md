# Chapitre 05 : Mettre en prod et conclure

> Durée estimée : 3 h (dont 65 min pour les séquences 1 et 2) · Objectifs : versionner et épingler ce qui change le comportement de l'agent, définir des alertes, informer l'utilisateur, écrire une CI à deux étages et déployer le worker de file.

## 1. Exploiter une IA en production

### 1.1 Épingler le modèle et versionner le prompt

Un jour, tous les appels de NoteFlow échouent alors que vous n'avez rien déployé : le fournisseur a retiré le modèle que vous utilisiez.

Deux réglages changent le comportement de l'agent sans toucher au PHP : le modèle et le prompt. Les deux se gèrent comme du code.

| Élément | Où dans NoteFlow | Règle |
|---|---|---|
| Modèle en ligne | `config/llm.php`, `LLM_HTTP_MODEL` | Un identifiant daté (`mistral-small-2603`), pas un alias `-latest` |
| Modèle local | `LLM_OLLAMA_MODEL` | Un tag précis (`llama3.2:3b`) |
| Prompt | `resources/prompts/note-agent/v1.md` | Un fichier par version, on n'écrase pas une version servie |
| Version servie | `LLM_PROMPT_NOTE_AGENT` | On change la configuration, pas le fichier |

**Épingler** un modèle, c'est nommer une version précise dans la configuration. Cela évite un changement surprise, mais pas le retrait. Les fournisseurs publient des dates : chez Mistral, par exemple, `mistral-large-2512` est déprécié le 31 octobre 2026 et retiré le 30 avril 2027 ([Mistral AI](https://docs.mistral.ai/getting-started/models/)). Après le retrait, il faut avoir migré.

Pour changer de prompt ou de modèle :

1. Créer `v2.md`, sans modifier `v1.md`.
2. Rejouer le jeu de référence (S4.1) avec l'ancienne puis la nouvelle version.
3. Comparer les taux de réussite, le coût et la durée.
4. Passer la configuration à `v2`. Pour revenir en arrière, on remet `v1`.

```text
resources/prompts/
└── note-agent/
    ├── v1.md   # servi aujourd'hui
    └── v2.md   # candidat, évalué avant de servir
```

Après un changement de configuration en production, il faut relancer `php artisan optimize` puis recharger les workers (section 2.3 de S5.2).

### 1.2 Détecter un incident et une dérive

On parle d'**incident** quand quelque chose casse d'un coup, par exemple quand le fournisseur répond 503. Une **dérive** se remarque moins : les réponses se dégradent un peu chaque semaine, sans erreur HTTP.

Les traces de S3.3 donnent déjà de quoi surveiller : `resultat`, `duree_ms`, `cout_usd`, `modele_servi` et `prompt`.

| Alerte | Ce qu'on mesure | Seuil de départ | Type | Première action |
|---|---|---|---|---|
| Échecs d'appel | Part des appels avec `resultat` à `echec` | Plus de 5 % sur 15 min | Incident | Vérifier le fournisseur et le repli |
| Coût | Somme de `cout_usd` par jour | Plus du double de la médiane des 7 derniers jours | Incident ou dérive | Chercher une boucle ou un prompt plus long |
| Qualité | Taux de réussite du jeu de référence | 10 points sous la dernière mesure validée | Dérive | Comparer modèle et version de prompt |

Ces seuils sont des exemples. On les règle après quelques semaines de mesures : une alerte qui sonne tous les jours finit ignorée.

Les chiffres ne suffisent pas. Relisez aussi quelques traces à la main chaque semaine, avec les retours des utilisateurs.

**Mini-exercice (3 min).** Le taux d'échec est à 0 %, le coût est stable, mais les utilisateurs disent que les réponses citent souvent la mauvaise note. Quelle alerte aurait pu le voir ?

> **Réponse :** la troisième. Les deux premières ne regardent pas le contenu des réponses.

### 1.3 Informer l'utilisateur et limiter les données

Depuis le 2 août 2026, l'article 50 du règlement européen sur l'IA (_AI Act_) s'applique. Un système conçu pour échanger avec des personnes doit les informer qu'elles échangent avec une IA, sauf si c'est évident vu le contexte ([Commission européenne, FAQ sur l'article 50](https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act)). Cette obligation ne dépend pas du classement « à haut risque ».

Pour NoteFlow, un bandeau dans la page de l'agent suffit à rendre l'information visible :

```blade
<p role="note">Vous échangez avec un assistant IA. Vérifiez ses réponses dans les notes citées.</p>
```

Le RGPD s'applique dès que des données personnelles passent par l'agent. Avec un fournisseur en ligne, la question, le prompt et les extraits de notes placés dans le contexte sortent de votre infrastructure.

- Envoyer seulement les extraits utiles, et seulement ceux que l'utilisateur a le droit de lire (section 3.4 de S2.3).
- Ne pas journaliser les prompts ni les réponses complètes. Les traces gardent des mesures.
- Si les données ne doivent pas sortir, utiliser un modèle local.

### 1.4 Ce qu'il faut retenir

- Épinglez le modèle, versionnez le prompt et relancez l'évaluation avant de changer l'un des deux.
- Une alerte pour l'incident, une mesure de qualité pour la dérive.
- L'utilisateur sait qu'il parle à une IA, et les journaux ne gardent pas ses textes.

## 2. CI et déploiement

### 2.1 Deux étages de tests

Vous voulez tester chaque _pull request_. Mais un appel au vrai modèle coûte de l'argent, prend du temps et ne répond pas deux fois pareil. On sépare donc les tests en deux étages.

| | Étage 1 | Étage 2 |
|---|---|---|
| Contenu | Tests du code, avec doublures | Jeu de référence, avec le vrai modèle |
| Déclenchement | Chaque `push` et `pull_request` | Planifié ou lancé à la main |
| Clé d'API | Aucune | Un secret du dépôt |
| Échec | Bloque la fusion | Se lit et s'analyse |

![CI à deux étages : l'étage 1 bloque la fusion, l'étage 2 se lit à part](assets/ci-deux-etages.png){width=100%}

L'étage 2 ne bloque pas chaque fusion, mais il doit tourner. Lancez-le avant tout changement de modèle ou de prompt.

### 2.2 Le workflow GitHub Actions

Étage 1, dans `.github/workflows/tests.yml` :

```yaml
name: tests
on: [push, pull_request]

jobs:
  tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: shivammathur/setup-php@v2
        with:
          php-version: '8.5'
      - run: composer install --no-interaction
      - run: cp .env.example .env && php artisan key:generate
      - run: php artisan test
```

Les tests de NoteFlow remplacent le modèle par des doublures : ce workflow n'a besoin ni de clé ni d'Ollama.

À lui seul, un workflow en échec n'empêche pas la fusion. Il faut déclarer le job `tests` comme vérification obligatoire dans la protection de la branche principale.

Étage 2, dans `.github/workflows/eval.yml` :

```yaml
name: eval
on:
  workflow_dispatch:
  schedule:
    - cron: '17 5 * * 1' # le lundi, 05 h 17 UTC

jobs:
  eval:
    runs-on: ubuntu-latest
    env:
      LLM_PROVIDER: http
      LLM_HTTP_API_KEY: ${{ secrets.LLM_HTTP_API_KEY }}
    steps:
      - uses: actions/checkout@v7
      - uses: shivammathur/setup-php@v2
        with:
          php-version: '8.5'
      - run: composer install --no-interaction
      - run: cp .env.example .env && php artisan key:generate
      - run: php vendor/bin/phpunit tests/Eval
```

Deux pièges ([GitHub Docs](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)) :

- `schedule` ne tourne que sur la branche par défaut. Il peut être retardé, voire abandonné, en cas de forte charge : évitez le début d'heure.
- Une _pull request_ venant d'un _fork_ ne reçoit pas les secrets. L'étage 1 doit donc fonctionner sans.

Les fichiers complets, avec le `docker compose` de déploiement, sont dans
[`tp-s5`](tp-s5/README.md).

### 2.3 Déployer le worker de file

L'agent peut tourner dans un job (`RunNoteAgent`, S3.1). Un worker est un processus qui reste en mémoire : après un déploiement, il exécute encore l'ancien code tant qu'on ne l'a pas redémarré ([Laravel, Queues](https://laravel.com/docs/13.x/queues)).

Check-list de déploiement :

1. Installer les dépendances et migrer la base (`php artisan migrate --force`).
2. Mettre en cache la configuration (`php artisan optimize`).
3. Recharger les processus longs (`php artisan reload`).
4. Vérifier qu'un gestionnaire de processus, comme Supervisor, relance `php artisan queue:work`.
5. Vérifier les délais : délai HTTP, puis `$timeout` du job, puis `retry_after` de la file, du plus court au plus long.
6. Appeler la route `/up` : elle répond 200 si l'application démarre.

Attention au point 5. `RunNoteAgent` a un `$timeout` de 150 secondes, et `retry_after` vaut 90 secondes par défaut. Il faut l'augmenter, par exemple avec `DB_QUEUE_RETRY_AFTER=180`. Sinon la file peut redonner à un worker un job encore en cours.

`/up` ne dit rien du fournisseur de modèle. Ce sont les alertes de la section 1.2 de S5.1 qui le surveillent.

### 2.4 Encart : un modèle local en CI

On peut lancer Ollama dans la CI avec un petit modèle. Cela vérifie que la chaîne fonctionne : format des réponses, appels d'outils, garde-fous. Cela ne mesure pas la qualité du modèle de production, car les résultats d'un modèle ne se transposent pas à un autre. Le téléchargement du modèle allonge aussi le job.

### 2.5 Ce qu'il faut retenir

- L'étage 1 tourne sans clé d'API et bloque la fusion. L'étage 2 utilise le vrai modèle et se lance à part.
- Après un déploiement, on recharge les workers.
- `retry_after` reste supérieur au délai du job.

Il reste à justifier ces choix : c'est le cas pratique.

## Pour aller plus loin

- [Laravel, Deployment](https://laravel.com/docs/13.x/deployment) : optimisation, rechargement des services et route `/up`.
- [Laravel, Queues](https://laravel.com/docs/13.x/queues) : workers, délais et configuration de Supervisor.
- [GitHub, Secure use reference](https://docs.github.com/en/actions/reference/security/secure-use) : protéger les secrets et les actions d'un workflow.
