# Vidéo : Un port, deux fournisseurs, une ligne de configuration

- Durée estimée : environ 4 min 44 (budget de 5 min dans `livrables/budget-video.md`, limite FYC : 8 min). Elle ouvre le TP S1.3 (étape « Avant de commencer », 5 min).
- Intervenant : Kaan Topkaya, en facecam. Il ne contrôle pas son écran pendant la prise : il explique ce qui se passe, les écrans sont ajoutés au montage.
- Format : facecam et animations (code, `.env`, carton), avec trois captures réelles de l'application. Police 18 pt au moins, une seule fenêtre à la fois, sauf les deux adaptateurs côte à côte (voix seule). Les indications entre crochets ne se lisent pas.
- Mots : 645 (276 s de voix à 140 mots par minute, plus 8 s de pause pour le pari).
- Place dans le parcours : S1.3, tout début du TP, après le support écrit (sections 1.3 et 1.4 : le port, les adaptateurs, le branchement par la configuration) et après la vidéo d'intro de S1.1, qui a montré le contrôleur de départ. L'apprenant connaît PHP et Laravel. Il sait ce qu'est un port, il ne l'a pas encore écrit. Juste après la vidéo, il passe à l'étape 1 du TP : lire le contrôleur et noter ce qui l'empêche de basculer de fournisseur.
- Ce que le spectateur doit retenir : changer de fournisseur d'IA, c'est une ligne de configuration, parce que le cas d'usage ne connaît que le port, et que seul le fournisseur de services connaît les adaptateurs. Le contrat reste le même, les adaptateurs absorbent les différences (adresse, format de réponse, paramètres d'Ollama).
- Ce que la vidéo ne fait pas : elle montre le résultat, pas la façon de l'écrire. L'étape 2 du TP (écrire les adaptateurs) et l'étape 3 (sortir le cœur métier) restent à faire par l'apprenant, d'où la phrase d'ouverture qui lui demande de ne pas lire la branche corrigée avant d'avoir essayé.
- Source : l'archive `fyc-tp.zip` du dossier du chapitre, branche `fyc-tp-s1-correction` : `app/Application/SummarizeNote.php`, `app/Http/Controllers/NoteController.php` (méthode `summarize`), `app/Providers/LlmServiceProvider.php`, `config/llm.php`, `app/Infrastructure/Llm/` (`HttpLlmAdapter.php`, `OllamaAdapter.php`, `FakeLlmAdapter.php`). Tout ce que la voix dit est lisible à l'écran. Vérifié sur le dépôt : le `match` du fournisseur de services, les trois valeurs `fake`, `http`, `ollama`, le modèle `mistral-small-2603`, les chemins `/chat/completions` et `/api/chat`, la réponse lue dans `choices.0.message.content` et `message.content`, l'option `num_ctx`, `LlmCallFailed` levée par les trois adaptateurs et attrapée dans le contrôleur, la réponse fixe de la doublure. Le point sur Ollama (API compatible OpenAI mais pas tous les paramètres, fenêtre de contexte réglée de son côté) vient de la documentation d'Ollama, [OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility) et [Generate a chat message](https://docs.ollama.com/api/chat), déjà dans `livrables/bibliographie.md`. Les noms de fichiers à l'écran sont à revérifier si le dépôt bouge avant le tournage.

## Script

[Facecam, puis capture de l'application de notes, une note ouverte, le bouton « Resumer avec l'IA » entouré]

Dans cette vidéo, vous allez voir une application de notes changer d'IA grâce à une seule ligne de configuration.

On va d'abord résumer une note avec un modèle local, puis avec un modèle en ligne. Ensuite, on ira voir dans le code pourquoi ça marche.

L'application que je vous montre, c'est le TP une fois terminé. C'est vous qui allez écrire ce code juste après, donc essayez d'abord par vous-même avant d'ouvrir la correction.

[Animation, le fichier `.env` réduit à la ligne `LLM_PROVIDER=ollama`, puis capture de l'application : clic sur le bouton, le résumé s'affiche]

On commence avec le modèle local. Dans le fichier .env, LLM_PROVIDER vaut ollama, donc c'est un modèle qui tourne sur ma machine.

Quand on clique sur le bouton, la note part vers ce modèle.

Il faut attendre un peu, puis le résumé s'affiche, et il est enregistré avec la note.

[Facecam, puis animation, le fichier `.env` réduit à la ligne `LLM_PROVIDER`, 8 secondes de silence]

Maintenant, on veut passer sur Mistral, un modèle en ligne.

À votre avis, combien de lignes il faut changer, et dans combien de fichiers ?

Je vous laisse quelques secondes.

[Animation, dans `.env`, `ollama` remplacé par `http`, puis capture de l'application : nouveau clic, un nouveau résumé s'affiche]

Une seule ligne, dans un seul fichier.

On remplace ollama par http, et c'est tout, parce que ma clé Mistral est déjà renseignée.

On clique sur le même bouton, et cette fois, le résumé vient de l'API en ligne. Le code, lui, n'a pas bougé.

Si vous n'avez pas de clé, ce n'est pas grave : restez sur Ollama, c'est ce que je vous conseille pour le TP.

[Animation, code : `app/Application/SummarizeNote.php`, surlignage de `LlmPort $llm`, puis de l'appel à `complete` avec les deux messages]

Pour comprendre pourquoi ça marche, il faut partir de la classe qui résume une note, SummarizeNote.

Elle reçoit un LlmPort, et elle appelle sa méthode complete avec deux messages : la consigne, et le contenu de la note.

Dans cette classe, il n'y a pas d'adresse, pas de clé, pas de nom de modèle.

Elle demande un résumé, sans savoir quelle IA va lui répondre.

[Animation, code : la méthode `summarize` de `NoteController.php`, une douzaine de lignes, le `catch (LlmCallFailed)` surligné]

Le contrôleur aussi est devenu très simple.

Souvenez-vous de celui du départ : il choisissait le fournisseur, il contenait les adresses, et il lisait le JSON de la réponse.

Maintenant, il reçoit la requête et il lance le résumé.

Si l'IA ne répond pas, il attrape une seule exception, LlmCallFailed, et l'utilisateur voit un message clair au lieu d'une erreur 500.

[Animation, code : `app/Providers/LlmServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `config/llm.php`, les URL, la ligne de la clé et le modèle `mistral-small-2603` surlignés]

Il faut quand même que quelqu'un choisisse l'IA. C'est le rôle du service provider de Laravel.

Il lit la valeur de LLM_PROVIDER, et il crée l'adaptateur qui correspond : fake, http ou ollama.

Les adresses, la clé et les noms de modèles, eux, sont tous dans config/llm.php.

Pour Mistral, j'ai mis une version précise du modèle, et pas un alias comme latest.

Avec un alias, le modèle peut changer du jour au lendemain, sans que vous soyez prévenu.

[Animation, code : `HttpLlmAdapter.php` à gauche, `OllamaAdapter.php` à droite. Surlignage de `/chat/completions` et de `/api/chat`, puis de `choices.0.message.content` et de `message.content`, puis de `num_ctx`, puis des `LlmCallFailed`]

Voilà les deux adaptateurs côte à côte.

À gauche, c'est celui qui appelle Mistral. L'API de Mistral reprend le format de celle d'OpenAI, comme beaucoup d'autres fournisseurs.

Donc le même adaptateur peut servir pour eux aussi : il suffit de changer l'adresse, la clé et le modèle dans la configuration.

À droite, celui d'Ollama utilise une autre adresse, et le texte de la réponse n'est pas rangé au même endroit dans le JSON.

Ollama propose aussi une API à ce format-là, donc on aurait pu garder un seul adaptateur.

Mais elle ne prend pas en charge tous les paramètres, et la taille du contexte se règle autrement, avec num_ctx.

C'est pour ça que je préfère deux classes séparées.

Par contre, elles ont un point commun important : en cas de panne, les deux lèvent la même exception, LlmCallFailed.

Le reste de l'application n'a donc pas à savoir laquelle est branchée.

[Animation, `.env` avec `LLM_PROVIDER=fake`, puis capture de l'application : clic sur le bouton, le résumé « Réponse simulée par la doublure. » s'affiche]

Il reste le troisième adaptateur, fake.

Celui-là n'appelle aucune IA : il renvoie toujours la même phrase, « réponse simulée par la doublure ».

Ça paraît inutile, mais c'est ce qui va vous permettre de tester votre code sans réseau et sans modèle.

[Facecam, puis carton « À vous : trois adaptateurs, une ligne de configuration » et la commande `git switch fyc-tp-s1`]

À vous de jouer.

Placez-vous sur la branche de départ du TP et lancez les tests.

Ensuite, commencez par l'étape 1 : lisez le contrôleur, et notez tout ce qui vous empêche de changer d'IA aussi facilement.

## Plan de montage

| Temps | Plan | Écran |
|-------|------|-------|
| 0:00 | Facecam | facecam, puis capture de l'application de notes, une note ouverte, le bouton « Resumer avec l'IA » entouré |
| 0:31 | Capture | animation, le fichier `.env` réduit à la ligne `LLM_PROVIDER=ollama`, puis capture de l'application : clic sur le bouton, le résumé s'affiche |
| 0:53 | Facecam | facecam, puis animation, le fichier `.env` réduit à la ligne `LLM_PROVIDER`, 8 secondes de silence |
| 1:13 | Capture | animation, dans `.env`, `ollama` remplacé par `http`, puis capture de l'application : nouveau clic, un nouveau résumé s'affiche |
| 1:42 | Animation | animation, code : `app/Application/SummarizeNote.php`, surlignage de `LlmPort $llm`, puis de l'appel à `complete` avec les deux messages |
| 2:09 | Animation | animation, code : la méthode `summarize` de `NoteController.php`, une douzaine de lignes, le `catch (LlmCallFailed)` surligné |
| 2:35 | Animation | animation, code : `app/Providers/LlmServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `config/llm.php`, les URL, la ligne de la clé et le modèle `mistral-small-2603` surlignés |
| 3:08 | Animation | animation, code : `HttpLlmAdapter.php` à gauche, `OllamaAdapter.php` à droite. Surlignage de `/chat/completions` et de `/api/chat`, puis de `choices.0.message.content` et de `message.content`, puis de `num_ctx`, puis des `LlmCallFailed` |
| 4:11 | Capture | animation, `.env` avec `LLM_PROVIDER=fake`, puis capture de l'application : clic sur le bouton, le résumé « Réponse simulée par la doublure. » s'affiche |
| 4:29 | Facecam | facecam, puis carton « À vous : trois adaptateurs, une ligne de configuration » et la commande `git switch fyc-tp-s1` |

## À faire au tournage

- Facecam : tout le script d'une traite, y compris les passages où l'écran est montré, avec les 8 s de silence du pari.
- Captures de l'application : trois clips sans le son, navigateur seul, un par valeur de `LLM_PROVIDER` (`ollama`, `http`, `fake`), avec le clic et le résumé qui s'affiche. Le fichier `.env` réel n'est jamais filmé (il contient la clé Mistral) : ses plans sont des animations.
- Prérequis des captures : le dépôt du TP (archive `fyc-tp.zip`) sur la branche `fyc-tp-s1-correction`, `cp .env.example .env`, `./vendor/bin/sail up -d`, Ollama lancé avec `llama3.2:3b` **chauffé** avant la prise (commande `curl` de la section « Le premier appel à Ollama est lent » du `README.md`), sinon le premier résumé dépasse le délai d'attente et affiche une erreur. Une clé Mistral dans `LLM_HTTP_API_KEY`.
- Une note déjà créée, de quelques lignes, pour que le résumé soit lisible à l'écran.
- Les résumés affichés sont ceux du modèle au moment de la capture : le script ne les cite pas, sauf la réponse fixe de la doublure (`Réponse simulée par la doublure.`). Si une valeur affichée diffère, corriger le script, pas la capture.
- Le pari (8 s) : au montage, laisser la ligne du `.env` seule à l'écran, ne rien surligner, et garder le silence.
- Si la vidéo montée dépasse 5 min, retirer en premier l'idée de l'alias du modèle (« Pour Mistral, j'ai mis une version précise… » et la phrase suivante).
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier dans la transcription automatique LLM_PROVIDER, LlmPort, LlmCallFailed, SummarizeNote, `config/llm.php`, `num_ctx`, Mistral, Ollama, OpenAI.

Minutages calés sur 140 mots par minute et sur des temps d'écran estimés : à recaler sur la première prise.
