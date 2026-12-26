# Vidéo : Correction du TP S3.4, partie 2 : couper le fournisseur

- Durée estimée : 2:33 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 332 (130 mots par minute)
- Ce que le spectateur doit retenir : on vérifie le repli en coupant le réseau, puis on lit le journal pour voir ce qui s'est passé.

## Script

[Écran : la page de l'agent et, à côté, `tail -f storage/logs/laravel.log` filtré sur `llm.appel` et `outil.appel`]

Dans cette vidéo, on coupe vraiment la connexion et on regarde l'agent se replier. À droite, le journal défile. Si vous n'avez pas de clé, restez sur Ollama et arrêtez-le à la place : vous verrez les échecs, puis le mode sans IA.

[Écran : `.env` avec `LLM_PROVIDER=http` (clé masquée), une question posée, deux lignes `en-ligne` en `ok` et une ligne `outil.appel`]

D'abord le cas normal. Une question, un appel en ligne, la recherche, puis un second appel. Les trois lignes ont le même identifiant. On voit les tokens et le coût de chaque appel, et le second en envoie plus, parce qu'il contient le résultat de la recherche.

[Écran : on coupe le Wi-Fi, on repose la question]

Maintenant je coupe la connexion et je repose la même question. On voit trois échecs en ligne : ce sont les trois essais du retry. Ensuite une ligne locale qui réussit. L'utilisateur, lui, a juste eu une réponse, un peu plus lente. C'est pour ça qu'il faut surveiller le taux de repli : personne ne viendra se plaindre.

[Écran : on arrête Ollama, on repose la question : « L'IA est indisponible » et la liste des notes]

Cette fois j'arrête aussi Ollama. Trois échecs en ligne, trois échecs en local, et la page affiche les notes trouvées, sans synthèse. Le nombre d'essais est borné, et il n'y a qu'un niveau de retry. Un repli qui relance la chaîne en boucle ferait attendre l'utilisateur sans fin.

[Écran : `.env`, ajout de `LLM_CIRCUIT_SEUIL=3`, puis quatre questions d'affilée ; à la quatrième, aucune ligne]

Dernier point, le coupe-circuit. Je baisse son seuil à trois et je pose quatre questions de suite, tout étant coupé. Les trois premières écrivent leurs échecs. À la quatrième, le journal reste vide : les deux circuits sont ouverts, on n'appelle plus personne, et la réponse sans IA arrive tout de suite. Retenez que le circuit compte chaque appel au modèle qui a échoué après ses essais. Si seul internet est coupé, une question fait deux appels, et il s'ouvre donc plus vite.

[Terminal : `noteflow:ask ... --key=essai-1` deux fois, puis `queue:work --stop-when-empty`, puis le compte des propositions]

On vérifie enfin le rejeu. J'envoie deux fois la même demande avec la même clé, je lance le worker, et je compte : une proposition au plus pour cette clé.

[Écran : la grille d'auto-évaluation]

Remettez la connexion et retirez la ligne du seuil. Dans la dernière partie, on lit ces traces pour écrire deux cas de référence.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | la page de l'agent et, à côté, `tail -f storage/logs/laravel.log` filtré sur `llm.appel` et `outil.appel` |
| 0:19 | `.env` avec `LLM_PROVIDER=http` (clé masquée), une question posée, deux lignes `en-ligne` en `ok` et une ligne `outil.appel` |
| 0:41 | on coupe le Wi-Fi, on repose la question |
| 1:08 | on arrête Ollama, on repose la question : « L'IA est indisponible » et la liste des notes |
| 1:30 | `.env`, ajout de `LLM_CIRCUIT_SEUIL=3`, puis quatre questions d'affilée ; à la quatrième, aucune ligne |
| 2:08 | Terminal : `noteflow:ask ... --key=essai-1` deux fois, puis `queue:work --stop-when-empty`, puis le compte des propositions |
| 2:22 | la grille d'auto-évaluation |

## À faire au tournage

- Branche `fyc-tp-s3-correction`, clé Mistral dans `.env` (masquée), Ollama chauffé, `migrate:fresh --seed`, `cache:clear` entre deux prises.
- **Jamais essayé sous Sail avec une vraie coupure** : faire une répétition complète avant la prise. Si Sail ne joint plus Ollama sans Wi-Fi, mettre une adresse fausse dans `LLM_HTTP_BASE_URL` et le dire.
- Pour l'étape du circuit : arrêter Ollama aussi, poser les quatre questions en moins d'une minute, et vider le cache juste avant (`sail artisan cache:clear`).

Sous-titres : mots à vérifier dans la transcription automatique : `LLM_PROVIDER`, `LLM_CIRCUIT_SEUIL`, `noteflow:ask`, Mistral, Ollama, Sail.
