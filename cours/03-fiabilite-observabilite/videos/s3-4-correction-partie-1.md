# Vidéo : Correction du TP S3.4, partie 1 : journaliser l'agent

- Durée estimée : 2:58 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 386 (130 mots par minute)
- Ce que le spectateur doit retenir : une ligne par appel et par outil, le même identifiant partout, et aucun contenu.

## Script

[Écran : la fiche du TP S3.4]

Cette vidéo corrige la première partie du TP : faire dire à l'agent ce qu'il a fait. La deuxième coupe le fournisseur, et la troisième transforme les traces en cas de référence. Si vous n'avez pas encore essayé, mettez en pause.

[Écran : `storage/logs/laravel.log` avant le TP, après une question : rien sur les appels au modèle]

Avant le TP, on pose une question à l'agent, il répond, et le journal ne dit rien. On ne sait pas combien d'appels sont partis, ni lequel a pris du temps. On veut trois choses : un identifiant par requête, une ligne par appel au modèle, et une ligne par outil.

[Écran : `app/Http/Middleware/AssignRequestId.php`, la ligne `Context::add` surlignée]

On commence par l'identifiant. Ce middleware tire un UUID et le met dans le contexte de Laravel. Ensuite, Laravel l'ajoute tout seul à chaque ligne de journal de la requête. On n'a donc pas à le passer de classe en classe. Sans lui, les lignes de deux utilisateurs se mélangent et on ne peut plus reconstituer une requête. C'est l'erreur la plus courante sur ce TP.

[Écran : `app/Infrastructure/Llm/TracedLlm.php`, la méthode `next`]

Pour les appels au modèle, on écrit un décorateur, comme le retry. Il note l'heure, il appelle le suivant, et il écrit une ligne. En cas d'échec, il écrit aussi une ligne, puis il relance l'exception. Si vous avalez l'exception ici, le retry et le repli ne voient plus rien et ne se déclenchent plus.

[Écran : la méthode `ecrire`, puis `cout`, puis `config/ia.php`]

Dans la ligne, on met le fournisseur, le modèle demandé, la version du prompt et la durée. Quand l'appel réussit, on ajoute le modèle servi, les tokens et le coût. Les prix sont dans la configuration, en dollars par million de tokens. En local ils valent zéro, et c'est normal. Regardez aussi ce qui n'y est pas : ni les messages, ni la réponse. Ils contiennent vos notes.

[Écran : `AgentServiceProvider.php`, la méthode `niveau`, `TracedLlm` dans `RetryLlm`]

La place du décorateur compte. Il est contre l'adaptateur, à l'intérieur du retry. Avec trois essais, on obtient donc trois lignes. Si on le mettait à l'extérieur, on n'en verrait qu'une, et les essais payés seraient invisibles.

[Écran : `app/Application/Agent/NoteAgent.php`, le `Log::info('outil.appel'` surligné]

Il reste les outils. Dans la boucle, on chronomètre l'exécution et on écrit le nom de l'outil et sa durée. Pas les arguments, pas le résultat : la recherche renvoie des extraits de notes.

[Terminal : `./vendor/bin/sail artisan test tests/Tp3/TracesTest.php`, 5 tests verts]

On lance les tests des traces, et les cinq passent. Comparez votre code avec le corrigé, surtout la place du décorateur et le contenu des lignes. Dans la vidéo suivante, on coupe le fournisseur.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | la fiche du TP S3.4 |
| 0:18 | `storage/logs/laravel.log` avant le TP, après une question : rien sur les appels au modèle |
| 0:42 | `app/Http/Middleware/AssignRequestId.php`, la ligne `Context::add` surlignée |
| 1:12 | `app/Infrastructure/Llm/TracedLlm.php`, la méthode `next` |
| 1:38 | la méthode `ecrire`, puis `cout`, puis `config/ia.php` |
| 2:09 | `AgentServiceProvider.php`, la méthode `niveau`, `TracedLlm` dans `RetryLlm` |
| 2:26 | `app/Application/Agent/NoteAgent.php`, le `Log::info('outil.appel'` surligné |
| 2:42 | Terminal : `./vendor/bin/sail artisan test tests/Tp3/TracesTest.php`, 5 tests verts |

## À faire au tournage

- Branche `fyc-tp-s3-correction` pour le code corrigé ; `fyc-tp-s2-correction` pour le journal vide du début.
- `./vendor/bin/sail up -d`, `migrate:fresh --seed`, Ollama lancé et chauffé.

Sous-titres : mots à vérifier dans la transcription automatique : `request_id`, `TracedLlm`, `RetryLlm`, `Context`, UUID, Ollama.
