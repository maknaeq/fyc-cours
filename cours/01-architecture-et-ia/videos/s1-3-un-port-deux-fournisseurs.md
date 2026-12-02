# Vidéo : Un port, deux fournisseurs, une ligne de configuration

- Durée cible : environ 4 min 15 (budget de 5 min dans `livrables/budget-video.md`, limite FYC : 8 min). Elle ouvre le TP S1.3 (étape « Avant de commencer », 5 min).
- Intervenant : Kaan Topkaya, voix sur écran, pas de face caméra. Ton : celui d'une personne qui fait la démonstration en direct et dit ce qu'elle fait, avec « on » et « je » (compétence `script-video`, section « Parler comme on montre »).
- Format : screencast, police 18 pt au moins, thème contrasté, une seule fenêtre à la fois (deux fenêtres côte à côte quand le script le dit). Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 575 (246 s de voix à 140 mots par minute, plus 8 s de pause pour le pari). La voix couvre toute la démonstration et se tait seulement pour le pari.
- Place dans le parcours : S1.3, tout début du TP, après le support écrit (sections 1.3 et 1.4 : le port, les adaptateurs, le branchement par la configuration) et après la vidéo d'intro de S1.1, qui a montré le contrôleur de départ. L'apprenant connaît PHP et Laravel. Il sait ce qu'est un port, il ne l'a pas encore écrit. Juste après la vidéo, il passe à l'étape 1 du TP : lire le contrôleur et noter ce qui l'empêche de basculer de fournisseur.
- Ce que le spectateur doit retenir : changer de fournisseur d'IA, c'est une ligne de configuration, parce que le cas d'usage ne connaît que le port, et que seul le fournisseur de services connaît les adaptateurs. Le contrat reste le même, les adaptateurs absorbent les différences (adresse, format de réponse, paramètres d'Ollama).
- Ce que la vidéo ne fait pas : elle montre le résultat, pas la façon de l'écrire. L'étape 2 du TP (écrire les adaptateurs) et l'étape 3 (sortir le cœur métier) restent à faire par l'apprenant, d'où la phrase d'ouverture qui lui demande de ne pas lire la branche corrigée avant d'avoir essayé.
- Source : l'archive `fyc-tp.zip` du dossier du chapitre, branche `fyc-tp-s1-correction` : `app/Application/SummarizeNote.php`, `app/Http/Controllers/NoteController.php` (méthode `summarize`), `app/Providers/LlmServiceProvider.php`, `config/llm.php`, `app/Infrastructure/Llm/` (`HttpLlmAdapter.php`, `OllamaAdapter.php`, `FakeLlmAdapter.php`). Tout ce que la voix dit est lisible à l'écran. Vérifié sur le dépôt : le `match` du fournisseur de services, les trois valeurs `fake`, `http`, `ollama`, le modèle `mistral-small-2603`, les chemins `/chat/completions` et `/api/chat`, la réponse lue dans `choices.0.message.content` et `message.content`, l'option `num_ctx`, `LlmCallFailed` levée par les trois adaptateurs et attrapée dans le contrôleur, la réponse fixe de la doublure. Le point sur Ollama (API compatible OpenAI mais pas tous les paramètres, fenêtre de contexte réglée de son côté) vient de la documentation d'Ollama, [OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility) et [Generate a chat message](https://docs.ollama.com/api/chat), déjà dans `livrables/bibliographie.md`. Les noms de fichiers à l'écran sont à revérifier si le dépôt bouge avant le tournage.

## Script

[Écran : l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA » entouré]

Dans cette vidéo, on va voir la même application de notes parler à deux IA différentes, en changeant une seule ligne. On va résumer une note avec un modèle local, puis avec un modèle en ligne. Ensuite, on ira lire le code pour comprendre pourquoi ça marche. Attention, ce que je vous montre est la version terminée du TP, celle que vous allez écrire vous-même. Donc ne la lisez pas avant d'avoir essayé.

[Écran : le fichier `.env`, la ligne `LLM_PROVIDER=ollama` surlignée, puis retour au navigateur, clic sur le bouton, le résumé s'affiche]

Alors, voilà la note. Dans le fichier .env, on a LLM_PROVIDER égal ollama, donc ici, c'est un modèle qui tourne sur ma machine. Je clique sur le bouton, on attend la réponse, et voilà. Le résumé s'affiche, et il est enregistré avec la note.

[Écran : le fichier `.env` seul, la ligne `LLM_PROVIDER` bien visible, 8 secondes de silence]

Maintenant, je veux passer sur Mistral, le modèle en ligne. Avant que je le fasse, faites un pari : combien de lignes je dois changer, et dans combien de fichiers ?

[Écran : dans `.env`, `ollama` remplacé par `http` (la clé est déjà renseignée), puis navigateur, nouveau clic, un nouveau résumé s'affiche]

Une seule ligne, dans un seul fichier. Je remplace ollama par http, la clé de Mistral est déjà renseignée, et je clique de nouveau. Et là, le résumé vient de l'API en ligne, sans que j'aie touché à une ligne de code. Si vous n'avez pas de clé, restez sur Ollama : c'est la valeur conseillée pour le TP.

[Écran : `app/Application/SummarizeNote.php`, surlignage de `LlmPort $llm`, puis de l'appel à `complete` avec les deux messages]

Voyons maintenant pourquoi ça marche. Ouvrons le cas d'usage qui résume une note. Il reçoit un LlmPort, et il appelle complete avec deux messages, la consigne et la note. Et regardez : il n'y a ni adresse, ni clé, ni nom de modèle. Il ne sait pas à qui il parle.

[Écran : la méthode `summarize` de `NoteController.php`, une douzaine de lignes, le `catch (LlmCallFailed)` surligné]

Le contrôleur, lui, ne fait plus que du HTTP. Il reçoit la requête et il appelle le cas d'usage. Il attrape une seule exception, LlmCallFailed, pour afficher un message lisible au lieu d'une erreur 500. Souvenez-vous du contrôleur de départ : il choisissait le fournisseur, écrivait les adresses et lisait le JSON. Tout ça a disparu d'ici.

[Écran : `app/Providers/LlmServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `config/llm.php`, les URL, la clé et le modèle `mistral-small-2603` surlignés]

Le seul endroit qui connaît les fournisseurs, c'est le fournisseur de services. Il lit LLM_PROVIDER, et selon la valeur, il fabrique l'adaptateur fake, http ou ollama. Les adresses, la clé et le modèle se trouvent dans config/llm.php, et nulle part ailleurs. Le modèle en ligne y est épinglé sur un identifiant daté, pas sur un alias. En effet, un alias peut changer de modèle sans prévenir.

[Écran : `HttpLlmAdapter.php` à gauche, `OllamaAdapter.php` à droite. Surlignage de `/chat/completions` et de `/api/chat`, puis de `choices.0.message.content` et de `message.content`, puis de `num_ctx` et des `LlmCallFailed`]

Maintenant, regardons ce qui change vraiment : les deux adaptateurs, côte à côte. Celui en ligne appelle chat/completions, le format d'OpenAI, et lit la réponse dans choices, zéro, message, content. Celui d'Ollama appelle api/chat, et lit message, content. On aurait pu brancher Ollama sur le premier, puisqu'il propose aussi une API compatible OpenAI. Mais il ne prend pas en charge tous les paramètres d'OpenAI. Sa fenêtre de contexte se règle aussi de son côté, avec num_ctx. Donc on garde deux classes. En revanche, elles ont la même sortie de secours : quelle que soit la panne, elles lèvent LlmCallFailed. Une ligne de configuration change donc l'adaptateur, mais pas le contrat.

[Écran : `.env` avec `LLM_PROVIDER=fake`, clic sur le bouton, le résumé « Réponse simulée par la doublure. » s'affiche]

Il reste le troisième adaptateur. Je mets fake, je clique, et le résumé est toujours le même : réponse simulée par la doublure. Pas de réseau, pas de modèle, et c'est ce qui rendra vos tests possibles.

[Incrustation : carton « À vous : trois adaptateurs, une ligne de configuration », puis la commande `git switch fyc-tp-s1`]

Voilà pour la démonstration : un port, trois adaptateurs, et une ligne pour choisir. À vous maintenant. Ouvrez la branche de départ du TP, lancez les tests, et commencez par l'étape un : lire le contrôleur, et noter tout ce qui vous empêche de faire cette bascule.

## Plan de montage

| Temps | Plan | Écran |
|-------|------|-------|
| 0:00 | Screencast | l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA » entouré |
| 0:31 | Screencast | le fichier `.env`, la ligne `LLM_PROVIDER=ollama` surlignée, puis retour au navigateur, clic sur le bouton, le résumé s'affiche |
| 0:50 | Screencast | le fichier `.env` seul, la ligne `LLM_PROVIDER` bien visible, 8 secondes de silence |
| 1:11 | Screencast | dans `.env`, `ollama` remplacé par `http` (la clé est déjà renseignée), puis navigateur, nouveau clic, un nouveau résumé s'affiche |
| 1:36 | Screencast | `app/Application/SummarizeNote.php`, surlignage de `LlmPort $llm`, puis de l'appel à `complete` avec les deux messages |
| 1:58 | Screencast | la méthode `summarize` de `NoteController.php`, une douzaine de lignes, le `catch (LlmCallFailed)` surligné |
| 2:23 | Screencast | `app/Providers/LlmServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `config/llm.php`, les URL, la clé et le modèle `mistral-small-2603` surlignés |
| 2:51 | Screencast | `HttpLlmAdapter.php` à gauche, `OllamaAdapter.php` à droite. Surlignage de `/chat/completions` et de `/api/chat`, puis de `choices.0.message.content` et de `message.content`, puis de `num_ctx` et des `LlmCallFailed` |
| 3:38 | Screencast | `.env` avec `LLM_PROVIDER=fake`, clic sur le bouton, le résumé « Réponse simulée par la doublure. » s'affiche |
| 3:54 | Screencast | carton « À vous : trois adaptateurs, une ligne de configuration », puis la commande `git switch fyc-tp-s1` |

## À faire au tournage

- Prérequis : le dépôt du TP (archive `fyc-tp.zip`) sur la branche `fyc-tp-s1-correction`, `cp .env.example .env`, `./vendor/bin/sail up -d`, Ollama lancé avec `llama3.2:3b` **chauffé** avant la prise (commande `curl` de la section « Le premier appel à Ollama est lent » du `README.md`), sinon le premier résumé dépasse le délai d'attente et affiche une erreur. Une clé Mistral dans `LLM_HTTP_API_KEY`, à masquer à l'écran (ne montrer que `LLM_PROVIDER` dans `.env`, ou flouter la ligne de la clé au montage).
- Une note déjà créée, de quelques lignes, pour que le résumé soit lisible à l'écran.
- Les résumés affichés sont ceux du modèle au moment de la prise : le script ne les cite pas. Ce qu'il dit et qui dépend de l'exécution : « le résumé s'affiche », « le résumé est toujours le même » avec la doublure (réponse fixe `Réponse simulée par la doublure.`). Si une valeur affichée diffère, corriger le script, pas la prise.
- Le pari (8 s) : laisser `.env` seul à l'écran, ne rien surligner.
- Si la prise dépasse 5 min, couper en premier la phrase « Souvenez-vous du contrôleur de départ… » puis celle sur l'alias du modèle.
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier dans la transcription automatique LLM_PROVIDER, LlmPort, LlmCallFailed, `chat/completions`, `api/chat`, `num_ctx`, Mistral, Ollama, OpenAI.

Minutages calés sur 140 mots par minute et sur des temps d'écran estimés : à recaler sur la première prise.
