# TP S3.1 : l'agent dans un job, sans doublon

Durée : 15 min. Point de départ : la branche `fyc-tp-s2-correction` du dépôt
`fyc-tp`.

Un job peut être exécuté deux fois : un worker s'arrête en cours de route, ou
la demande est envoyée deux fois. Vous passez l'agent en job de file, puis vous
faites en sorte qu'un rejeu ne crée pas de seconde proposition de tâche.

## Préparation

Commitez votre travail, puis copiez le contenu de `depart/` à la racine du
projet.

```bash
cp -r chemin/vers/tp-s3-1/depart/. .
./vendor/bin/sail artisan migrate
./vendor/bin/sail artisan test tests/Tp3/RejeuTest.php
```

**Résultat attendu** : 3 tests en échec, avec le message « reste à écrire ».

Fournis : la colonne unique `idempotency_key`, `NoteAgent` qui transmet la clé,
la commande `noteflow:ask` et les tests.

## Étape 1 : le job (6 min)

Écrivez `handle()` dans `app/Jobs/RunNoteAgent.php`.

**Résultat attendu** : les tests « ne rappelle pas le modèle » et « deux
demandes différentes » passent. Celui de la coupure échoue encore.

## Étape 2 : la clé en base (4 min)

Complétez `PendingAction::propose()` dans `app/Models/PendingAction.php`. Le
cache évite de payer deux fois le modèle ; la contrainte en base empêche le
doublon quand le cache n'a rien reçu.

**Résultat attendu** : les 3 tests passent.

## Étape 3 : rejouer avec un vrai worker (5 min)

Dans `.env`, réglez les délais pour qu'ils s'emboîtent : appel HTTP (60 s),
puis job (150 s), puis `retry_after` (180 s).

```dotenv
LLM_OLLAMA_TIMEOUT=60
DB_QUEUE_RETRY_AFTER=180
```

Envoyez deux fois la même demande, puis lancez le worker :

```bash
./vendor/bin/sail artisan noteflow:ask "Crée la tâche : envoyer la grille tarifaire" --key=essai-1
./vendor/bin/sail artisan noteflow:ask "Crée la tâche : envoyer la grille tarifaire" --key=essai-1
./vendor/bin/sail artisan queue:work --stop-when-empty
./vendor/bin/sail artisan tinker --execute="echo App\Models\PendingAction::where('idempotency_key', 'essai-1')->count();"
```

**Résultat attendu** : deux jobs traités, et au plus une proposition en base.
Le nombre vaut 0 si le modèle n'a pas demandé `creer_tache` : changez alors de
clé et reformulez la demande.

Le délai du job borne toute la boucle : cinq appels de 60 s dépasseraient les
150 s, et le worker arrêterait le job.

## Corrigé

Le dossier `corrige/` contient les deux fichiers remplis. La clé identifie la
demande, pas les arguments de l'outil : au rejeu, le modèle peut écrire un
autre titre pour la même tâche.
