# Vidéo : Correction du TP S3.4, partie 1 : journaliser l'agent

- Durée estimée : 3:34 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 464 (130 mots par minute)
- Ce que le spectateur doit retenir : une ligne par appel et par outil, le même identifiant partout, et aucun contenu.

## Script

[Écran : la fiche du TP S3.4]

Dans cette vidéo, on corrige la première partie du TP : faire écrire à l'agent ce qu'il fait, dans les logs.

Si vous n'avez pas encore essayé, mettez en pause, et revenez après.

Il y a trois vidéos de correction. Dans la deuxième, on coupera le fournisseur, et dans la troisième, on transformera les traces en cas de référence.

[Écran : `storage/logs/laravel.log` avant le TP, après une question : rien sur les appels au modèle]

Avant le TP, on pose une question à l'agent, il répond, mais les logs ne disent rien.

On ne sait pas combien d'appels sont partis, ni lequel a pris du temps.

Donc on veut trois choses : un identifiant par requête, une ligne par appel au modèle, et une ligne par outil.

[Écran : `app/Http/Middleware/AssignRequestId.php`, la ligne `Context::add` surlignée]

On commence par l'identifiant. Ce middleware génère un UUID, et il le met dans le contexte de Laravel.

Ensuite, Laravel l'ajoute tout seul à chaque ligne de log de la requête. Pas besoin de le passer de classe en classe.

Sans cet identifiant, les lignes de deux utilisateurs se mélangent, et on ne peut plus suivre une requête du début à la fin.

C'est l'erreur la plus courante sur ce TP.

[Écran : `app/Infrastructure/Llm/TracedLlm.php`, la méthode `next`]

Pour les appels au modèle, on écrit un décorateur : une classe qui entoure l'appel, comme pour le retry.

Il note l'heure de départ, il appelle le modèle, et il écrit une ligne.

Si l'appel échoue, il écrit quand même une ligne, puis il relance l'exception.

C'est important de la relancer : sinon, le retry et le repli ne voient pas la panne, et ils ne se déclenchent plus.

[Écran : la méthode `ecrire`, puis `cout`, puis `config/ia.php`]

Dans chaque ligne, on met le fournisseur, le modèle demandé, la version du prompt et la durée.

Quand l'appel réussit, on ajoute le modèle qui a vraiment répondu, les tokens et le coût.

Les prix sont dans la configuration, en dollars par million de tokens. En local, ils sont à zéro, et c'est normal.

Par contre, on n'écrit jamais les messages, ni la réponse.

Ils contiennent le texte de vos notes, et ça n'a rien à faire dans les logs.

[Écran : `AgentServiceProvider.php`, la méthode `niveau`, `TracedLlm` dans `RetryLlm`]

La place de ce décorateur compte beaucoup.

On le met juste autour de l'adaptateur, à l'intérieur du retry.

Comme ça, si le retry fait trois essais, on a trois lignes.

À l'extérieur, on n'en aurait qu'une seule, et on ne verrait pas les essais qui ont échoué.

[Écran : `app/Application/Agent/NoteAgent.php`, le `Log::info('outil.appel'` surligné]

Il reste les outils. Dans la boucle de l'agent, on mesure le temps d'exécution, et on écrit le nom de l'outil et sa durée.

On n'écrit pas les arguments, ni le résultat, parce que la recherche renvoie des extraits de notes.

[Terminal : `./vendor/bin/sail artisan test tests/Tp3/TracesTest.php`, 5 tests verts]

Pour vérifier, on lance les tests des traces, et les cinq passent.

Maintenant, comparez votre code avec le corrigé.

Regardez surtout où vous avez placé le décorateur, et ce que vous écrivez dans chaque ligne.

Dans la prochaine vidéo, on coupe le fournisseur, et on regarde comment l'agent réagit.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | la fiche du TP S3.4 |
| 0:27 | `storage/logs/laravel.log` avant le TP, après une question : rien sur les appels au modèle |
| 0:50 | `app/Http/Middleware/AssignRequestId.php`, la ligne `Context::add` surlignée |
| 1:23 | `app/Infrastructure/Llm/TracedLlm.php`, la méthode `next` |
| 1:54 | la méthode `ecrire`, puis `cout`, puis `config/ia.php` |
| 2:31 | `AgentServiceProvider.php`, la méthode `niveau`, `TracedLlm` dans `RetryLlm` |
| 2:53 | `app/Application/Agent/NoteAgent.php`, le `Log::info('outil.appel'` surligné |
| 3:12 | Terminal : `./vendor/bin/sail artisan test tests/Tp3/TracesTest.php`, 5 tests verts |

## À faire au tournage

- Branche `fyc-tp-s3-correction` pour le code corrigé ; `fyc-tp-s2-correction` pour le journal vide du début.
- `./vendor/bin/sail up -d`, `migrate:fresh --seed`, Ollama lancé et chauffé.

Sous-titres : mots à vérifier dans la transcription automatique : `request_id`, `TracedLlm`, `RetryLlm`, `Context`, UUID, Ollama.
