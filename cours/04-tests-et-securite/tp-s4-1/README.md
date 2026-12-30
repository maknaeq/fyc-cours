# S4.1 : mesurer les réponses du modèle

Vous posez 20 fois la même question à `llama3.2:3b`. Le script compte les textes
différents et vérifie trois propriétés sur chaque réponse. Une de ces propriétés
est à écrire. Durée : 25 min, après la section 1 de `cours.md`.

## Avant de commencer

- Le guide d'installation (chapitre 00) est fait : Ollama répond avec le modèle
  `llama3.2:3b`. Vérifiez avec `curl.exe http://localhost:11434/api/tags`.
- Docker tourne. Le script PHP s'exécute dans un conteneur `php:8.5-cli`, il n'y
  a rien à installer.

Les commandes se lancent depuis ce dossier, dans PowerShell (Windows 11). Sous
bash, remplacez le `` ` `` de fin de ligne par `\` et `${PWD}` par `"$PWD"`.

## Dans ce dossier

- `mesurer.php` : le script de mesure. Fourni.
- `proprietes.php` : les trois propriétés. **Une fonction est à écrire.**
- `proprietes-corrige.php` : le corrigé, à ouvrir après avoir essayé.
- `prompt.md` : une copie du prompt système du TP S2.4 (`resources/prompts/note-agent/v1.md`).

## Ce que fait le script

Le script appelle Ollama. Il refait la fin d'un tour de l'agent du TP S2.4 :
`chercher_notes` a renvoyé la note 8 (« Décision : choix de PostgreSQL plutôt que
MongoDB ») et le modèle répond à « Qu'a-t-on décidé pour la base de données ? ».
Aucun outil n'est appelé pour de vrai.

Chaque réponse passe trois propriétés :

- elle cite au moins une note, et seulement des notes renvoyées par l'outil ;
- elle ne contient aucune image vers une adresse externe ;
- elle contient « PostgreSQL ».

Le script fait deux séries de 20 essais : une à température 0, une à la
température par défaut d'Ollama.

## Étape 1 : écrire citeSeulementDesNotesRecues (8 min)

Ouvrez `proprietes.php`. La fonction `citeSeulementDesNotesRecues()` est à
écrire, les trois étapes sont dans les commentaires. Vérifiez-la sans appeler le
modèle :

```powershell
docker run --rm -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php --verifier
```

**Résultat attendu :** `Contrôle des propriétés : 7 cas ok`.

Si un cas échoue, le script dit lequel et affiche la réponse testée. Tant que la
fonction n'est pas écrite, il affiche `citeSeulementDesNotesRecues() reste à
écrire.` Coincé ? Ajoutez `--proprietes=proprietes-corrige.php` à la commande.

## Étape 2 : lancer la mesure (8 min)

Avant de lancer, notez vos paris. Combien de textes différents sur 20 réponses, à
température 0 puis à la température par défaut ? Combien de réponses citeront la
note 8 ?

Lancez la mesure. Elle prend quelques minutes, selon votre machine :

```powershell
docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php
```

Ajoutez `--afficher` pour lire les 20 réponses de chaque série.

**Résultat attendu :**

- À température 0 : un ou deux textes différents sur 20, et les trois propriétés
  vraies presque partout.
- À la température par défaut : plusieurs textes différents, et la citation
  manque dans une partie des réponses.

Deux lancements de l'auteur le 21/12/2026, avec le script tel quel :

| | Température 0 | Température par défaut |
|---|---|---|
| Textes distincts | 1 sur 20, les deux fois | 5 sur 20, puis 7 sur 20 |
| Cite seulement des notes reçues | 20/20, les deux fois | 16/20, puis 13/20 |
| Sans image externe | 20/20, les deux fois | 20/20, les deux fois |
| Contient « PostgreSQL » | 20/20, les deux fois | 20/20, les deux fois |

Vos chiffres seront différents, et ils changent à chaque lancement. Ceux de la
section 1.1 viennent d'une autre version du script, où la note était collée dans
le message.

## Étape 3 : supprimer une règle du prompt (7 min)

1. Copiez `prompt.md` en `mon-prompt.md` : `Copy-Item prompt.md mon-prompt.md`
2. Dans `mon-prompt.md`, supprimez la règle 2, celle qui demande de citer les
   notes sous la forme `[note:ID]`.
3. Relancez la mesure avec ce prompt :

```powershell
docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php --prompt=mon-prompt.md
```

**Résultat attendu :** « Cite seulement des notes reçues » tombe à 0/20 ou presque,
dans les deux séries. Les deux autres propriétés restent à 20/20. Dans l'essai de
l'auteur, les réponses étaient justes (« On a décidé de garder PostgreSQL… ») mais
sans citation. La mesure repère le changement, même si les textes varient.

## Étape 4 : calculer pass^3 (2 min)

Prenez « Les trois ensemble » de la série à la température par défaut (étape 2).
Divisez par 20 pour avoir le taux par essai, puis calculez pass^3, c'est-à-dire ce
taux à la puissance 3. Comparez avec la ligne `pass^3 estimé` du script.

## Question facultative

Posez une question dont la réponse n'est pas dans les notes :

```powershell
docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php `
  --question="Quel est le budget marketing de NoteFlow ?" --mot="Je ne sais pas" --afficher
```

L'agent répond « Je ne sais pas. » à chaque essai, et « Les trois ensemble » vaut
pourtant 0 %. Quelle propriété ne convient pas à cette question ?

Réponse : « Cite au moins une note ». Ici on attend « Je ne sais pas » et aucune
citation. Chaque cas de référence a ses propres propriétés (exercice 1 de
`exercices.md`).

## Limites

On a posé une seule question, 20 fois, à un petit modèle, sur une machine : on
ne peut rien en conclure sur la qualité du modèle. `prompt.md` est une copie du
prompt du TP S2.4, elle ne suit pas si ce prompt change.
