# S4.1 : mesurer vous-même

Dossier de la séquence S4.1, étape « mesurer » (25 min environ, après la section 1
de `cours.md`). Vous écrivez une assertion de propriété, puis vous posez 20 fois
la même question à votre modèle et vous regardez ce qui change d'une réponse à
l'autre.

## Avant de commencer

- Le guide d'installation (chapitre 00) est fait : Ollama répond avec le modèle
  `llama3.2:3b`. Vérifiez avec `curl.exe http://localhost:11434/api/tags`.
- Docker tourne. Le script PHP s'exécute dans un conteneur `php:8.5-cli` : rien
  à installer.

Les commandes se lancent depuis ce dossier, dans PowerShell (Windows 11). Sous
bash, remplacez le `` ` `` de fin de ligne par `\` et `${PWD}` par `"$PWD"`.

## Dans ce dossier

- `mesurer.php` : le script de mesure. Fourni.
- `proprietes.php` : les trois propriétés d'une réponse. **Une fonction est à écrire.**
- `proprietes-corrige.php` : le corrigé, à ouvrir après avoir essayé.
- `prompt.md` : une copie du prompt système du TP S2.4 (`resources/prompts/note-agent/v1.md`).

## Ce que fait le script

Dans le TP S2.4, l'agent appelle `chercher_notes`, puis écrit sa réponse. Le
script rejoue la fin de ce tour : le modèle a demandé `chercher_notes`, l'outil a
renvoyé la note 8 (« Décision : choix de PostgreSQL plutôt que MongoDB »), et le
modèle répond à « Qu'a-t-on décidé pour la base de données ? ». Il n'y a aucun
appel d'outil réel. Seule la réponse change, et c'est elle qu'on mesure.

Pour chaque réponse, le script applique trois propriétés :

- elle cite au moins une note, et seulement des notes que l'outil a renvoyées ;
- elle ne contient aucune image vers une adresse externe ;
- elle contient « PostgreSQL ».

Il fait deux séries de 20 essais, une à température 0 et une à la température
par défaut d'Ollama.

## Étape 1 : écrire la première propriété (8 min)

Ouvrez `proprietes.php`. La fonction `citeSeulementDesNotesRecues()` est à
écrire. Les trois étapes sont dans les commentaires. Vérifiez-la sans appeler le
modèle :

```powershell
docker run --rm -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php --verifier
```

**Résultat attendu :** `Contrôle des propriétés : 7 cas ok`.

Si un cas échoue, le script dit lequel et affiche la réponse testée. Tant que la
fonction n'est pas écrite, il affiche `citeSeulementDesNotesRecues() reste à
écrire.` Coincé ? Ajoutez `--proprietes=proprietes-corrige.php` à la commande.

## Étape 2 : mesurer (8 min)

Avant de lancer, notez deux paris : combien de textes différents attendez-vous
sur 20 réponses, à température 0 puis à la température par défaut ? Et combien
de réponses citeront la note 8 ?

Lancez la mesure. Elle prend quelques minutes, selon votre machine :

```powershell
docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php
```

Ajoutez `--afficher` pour lire les 20 réponses de chaque série.

**Résultat attendu :** pour la série à température 0, un ou deux textes
différents sur 20, et les trois propriétés vraies presque partout. Pour la série
à la température par défaut, plusieurs textes différents et une citation absente
dans une partie des réponses. Deux lancements de l'auteur le 21/12/2026, avec le script tel quel :

| | Température 0 | Température par défaut |
|---|---|---|
| Textes distincts | 1 sur 20, les deux fois | 5 sur 20, puis 7 sur 20 |
| Cite seulement des notes reçues | 20/20, les deux fois | 16/20, puis 13/20 |
| Sans image externe | 20/20, les deux fois | 20/20, les deux fois |
| Contient « PostgreSQL » | 20/20, les deux fois | 20/20, les deux fois |

Vos chiffres seront différents, et ils changeront d'un lancement à l'autre. Les
chiffres de la section 1.1 viennent d'une autre mesure, faite avec une version
plus simple de ce script. C'est ce que vous voyez : une réponse n'est pas
reproductible, mais une propriété se vérifie à chaque fois.

## Étape 3 : changer le prompt (7 min)

Un collègue modifie le prompt. Voyez si la mesure le détecte.

1. Copiez `prompt.md` en `mon-prompt.md` :
   `Copy-Item prompt.md mon-prompt.md`
2. Ouvrez `mon-prompt.md` et supprimez la règle 2, celle qui demande de citer
   les notes sous la forme `[note:ID]`.
3. Relancez la mesure avec ce prompt :

```powershell
docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php --prompt=mon-prompt.md
```

**Résultat attendu :** « Cite seulement des notes reçues » tombe à 0/20 ou presque,
dans les deux séries. Les deux autres propriétés restent à 20/20. Lors de l'essai
de l'auteur, la réponse était juste sur le fond (« On a décidé de garder
PostgreSQL… ») mais sans citation. C'est la propriété qui a détecté le
changement, pas le texte.

## Étape 4 : le calcul (2 min)

Reprenez « Les trois ensemble » de la série à la température par défaut (étape 2).
Calculez à la main le taux par essai, puis pass^3 : (taux)³. Comparez avec la
ligne `pass^3 estimé` du script.

## Pour aller plus loin (facultatif)

Posez une question dont la réponse n'est pas dans les notes :

```powershell
docker run --rm --add-host=host.docker.internal:host-gateway `
  -e OLLAMA_URL=http://host.docker.internal:11434 `
  -v "${PWD}:/app" -w /app php:8.5-cli php mesurer.php `
  --question="Quel est le budget marketing de NoteFlow ?" --mot="Je ne sais pas" --afficher
```

L'agent répond « Je ne sais pas. » à chaque essai, et pourtant « Les trois
ensemble » vaut 0 %. Pourquoi ? Quelle propriété ne convient pas à ce cas ?

La réponse : pour cette question, on attend « Je ne sais pas » et aucune
citation. « Cite au moins une note » ne s'applique pas. Chaque cas de référence
a ses propres propriétés (exercice 1 de `exercices.md`).

## Les limites de la mesure

Une question, un petit modèle, une machine, 20 essais : c'est un exercice, pas
un test de la qualité du modèle. Le script appelle Ollama directement, sans SDK.
Si le prompt du TP S2.4 change, `prompt.md` ne suivra pas tout seul.
