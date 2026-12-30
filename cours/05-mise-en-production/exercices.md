# Exercices

## Exercice 1 : Préparer la mise en production de NoteFlow

**Objectif :** appliquer les sections 1.1 et 1.2 de S5.1, puis 2.1 et 2.3 de S5.2, à une demande de changement réelle.
**Durée :** 10 min

### Énoncé

Votre équipe veut déployer vendredi une version de NoteFlow qui contient quatre changements :

1. la règle 3 du prompt `resources/prompts/note-agent/v1.md` est reformulée directement dans le fichier ;
2. la variable `LLM_HTTP_MODEL` passe de `mistral-small-2603` à `mistral-small-latest` ;
3. le `$timeout` du job `RunNoteAgent` passe de 150 à 200 secondes, et `DB_QUEUE_RETRY_AFTER` reste à 180 ;
4. la commande de déploiement se limite à `git pull`, `composer install` et `php artisan migrate --force`.

Pour chaque changement :

- dites ce qui peut mal se passer ;
- proposez la correction ;
- dites si la CI de l'étage 1 (avec doublures) le détecterait.

### Indices

1. Pour les changements 1 et 2, demandez-vous comment revenir à la situation d'hier.
2. Pour le changement 3, comparez les deux durées.
3. Pour le changement 4, pensez à ce qui reste en mémoire sur le serveur.

### Corrigé

| Changement | Risque | Correction | Détecté par l'étage 1 ? |
|---|---|---|---|
| 1. `v1.md` modifié | La version `v1` des traces désigne deux textes différents. Le retour en arrière demande de modifier le fichier | Créer `v2.md`, l'évaluer, puis passer `LLM_PROMPT_NOTE_AGENT` à `v2` | Non : la doublure ne lit pas le sens du prompt |
| 2. Alias `-latest` | Le modèle servi peut changer sans déploiement | Garder un identifiant daté, évaluer avant d'en changer | Non : l'étage 1 n'appelle pas le modèle |
| 3. `$timeout` à 200 s | 200 dépasse `retry_after` (180). La file peut redonner un job encore en cours | Garder `$timeout` sous `retry_after`, par exemple `retry_after` à 240 | Non, sauf test qui compare les deux valeurs |
| 4. Déploiement incomplet | La configuration en cache et les workers gardent l'ancien état | Ajouter `php artisan optimize` puis `php artisan reload` | Non : la CI ne déploie pas |

La démarche : pour chaque changement, on cherche ce qui modifie le comportement, puis comment on le verrait et comment on reviendrait en arrière.

Aucun des quatre n'est détecté par l'étage 1 tel qu'il est écrit. Une CI verte ne suffit donc pas pour déployer, car elle ne vérifie que le code. Les changements 1 et 2 demandent l'étage 2 avant la mise en production.

Erreurs fréquentes : croire que la doublure teste le prompt, et oublier que le worker exécute encore l'ancien code après `git pull`.
