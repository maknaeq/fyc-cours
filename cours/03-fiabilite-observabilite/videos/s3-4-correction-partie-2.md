# Vidéo : Correction du TP S3.4, partie 2 : couper le fournisseur

- Durée estimée : 3:34 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 463 (130 mots par minute)
- Ce que le spectateur doit retenir : on vérifie le repli en coupant le réseau, puis on lit le journal pour voir ce qui s'est passé.

## Script

[Écran : la page de l'agent et, à côté, `tail -f storage/logs/laravel.log` filtré sur `llm.appel` et `outil.appel`]

Dans cette vidéo, on coupe vraiment la connexion, et on regarde comment l'agent réagit.

À droite, vous avez les logs qui défilent en direct.

Si vous n'avez pas de clé, restez sur Ollama, et arrêtez-le à la place. Vous verrez les échecs, puis le mode sans IA.

[Écran : `.env` avec `LLM_PROVIDER=http` (clé masquée), une question posée, deux lignes `en-ligne` en `ok` et une ligne `outil.appel`]

On commence par le cas normal, quand tout marche.

Pour une question, il y a un premier appel en ligne, puis la recherche, puis un second appel.

Les trois lignes ont le même identifiant, donc on sait qu'elles vont ensemble.

On voit aussi les tokens et le coût de chaque appel.

Le second en envoie plus, parce qu'il contient en plus le résultat de la recherche.

[Écran : on coupe le Wi-Fi, on repose la question]

Maintenant, on coupe la connexion, et on repose la même question.

Cette fois, on a trois échecs en ligne : ce sont les trois essais du retry.

Juste après, il y a une ligne locale qui réussit : c'est Ollama qui a pris le relais.

Et si l'agent fait un second appel, on retrouve la même suite.

L'utilisateur, lui, a eu sa réponse, juste un peu plus lentement.

C'est pour ça qu'il faut surveiller le taux de repli : personne ne viendra vous dire que l'IA en ligne est en panne.

[Écran : on arrête Ollama, on repose la question : « L'IA est indisponible » et la liste des notes]

On va plus loin, et on arrête aussi Ollama.

On a trois échecs en ligne, puis trois échecs en local.

Et la page affiche les notes trouvées par la recherche, sans synthèse.

Ce qui compte ici, c'est que le nombre d'essais est limité, et qu'il n'y a qu'un seul niveau de retry.

Si le repli relançait toute la chaîne en boucle, l'utilisateur attendrait sans fin.

[Écran : `.env`, ajout de `LLM_CIRCUIT_SEUIL=3`, puis quatre questions d'affilée ; à la quatrième, aucune ligne]

Il reste le coupe-circuit.

Pour le voir s'ouvrir, on baisse son seuil à trois, et on pose quatre questions de suite, avec tout coupé.

Les trois premières écrivent leurs échecs dans les logs.

À la quatrième, il n'y a plus rien : les deux circuits sont ouverts, donc on n'appelle plus personne.

Et la réponse sans IA arrive tout de suite.

Attention à ce que le circuit compte : un appel au modèle qui a échoué après tous ses essais.

Si seul internet est coupé, une question fait souvent deux appels, donc il s'ouvre plus vite.

[Écran : connexion rétablie, Ollama relancé, ligne `LLM_CIRCUIT_SEUIL` retirée. Terminal : `noteflow:ask ... --key=essai-1` deux fois, puis `queue:work --stop-when-empty`, puis le compte des propositions]

Maintenant, on rétablit la connexion, on relance Ollama, et on retire la ligne du seuil.

On peut vérifier le dernier point : le rejeu.

On envoie deux fois la même demande, avec la même clé, puis on lance le worker.

Dans la base, il y a au plus une proposition pour cette clé.

La demande a été envoyée deux fois, mais elle n'a pas été traitée deux fois.

[Écran : la grille d'auto-évaluation]

Avant de continuer, vérifiez que vous avez bien rétabli la connexion chez vous, et retiré la ligne du seuil.

Gardez aussi vos logs : dans la dernière partie, on s'en sert pour écrire deux cas de référence.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | la page de l'agent et, à côté, `tail -f storage/logs/laravel.log` filtré sur `llm.appel` et `outil.appel` |
| 0:22 | `.env` avec `LLM_PROVIDER=http` (clé masquée), une question posée, deux lignes `en-ligne` en `ok` et une ligne `outil.appel` |
| 0:52 | on coupe le Wi-Fi, on repose la question |
| 1:33 | on arrête Ollama, on repose la question : « L'IA est indisponible » et la liste des notes |
| 2:03 | `.env`, ajout de `LLM_CIRCUIT_SEUIL=3`, puis quatre questions d'affilée ; à la quatrième, aucune ligne |
| 2:46 | connexion rétablie, Ollama relancé, ligne `LLM_CIRCUIT_SEUIL` retirée. Terminal : `noteflow:ask ... --key=essai-1` deux fois, puis `queue:work --stop-when-empty`, puis le compte des propositions |
| 3:17 | la grille d'auto-évaluation |

## À faire au tournage

- Branche `fyc-tp-s3-correction`, clé Mistral dans `.env` (masquée), Ollama chauffé, `migrate:fresh --seed`, `cache:clear` entre deux prises.
- **Jamais essayé sous Sail avec une vraie coupure** : faire une répétition complète avant la prise. Si Sail ne joint plus Ollama sans Wi-Fi, mettre une adresse fausse dans `LLM_HTTP_BASE_URL` et le dire.
- Pour l'étape du circuit : arrêter Ollama aussi, poser les quatre questions en moins d'une minute, et vider le cache juste avant (`sail artisan cache:clear`).
- Pour le rejeu : rétablir d'abord la connexion et Ollama, puis vider le cache. Sinon l'appel au modèle échoue et aucune proposition n'est créée.

Sous-titres : mots à vérifier dans la transcription automatique : `LLM_PROVIDER`, `LLM_CIRCUIT_SEUIL`, `noteflow:ask`, Mistral, Ollama, Sail.
