# Vidéo : Lecture guidée des deux dépôts : Laravel et Spring Boot

- Durée cible : environ 3 min (limite FYC : 8 min). Estimation pour ce texte : entre 3 min 00 et 3 min 47 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : screencast, police 18 pt au moins, thème contrasté, une seule fenêtre à la fois (deux fenêtres côte à côte quand le script le dit). Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 401
- Place dans le parcours : S1.1, dernière étape (10 min : 5 min de vidéo, 5 min de lecture), après le support écrit. L'apprenant a lu les sections 1.1 à 1.4 : couches, port, adaptateur, branchement par la configuration, et la section 1.4 lui a annoncé la comparaison avec Spring. Il connaît PHP et Laravel, pas forcément Java : la vidéo le dit et ne lui demande pas de lire du Java en détail. Il n'y a pas de TP Spring.
- Ce que le spectateur doit retenir : le cœur du métier est le même d'un framework à l'autre, seuls les adaptateurs et la façon de les brancher changent. Il repart avec une méthode : chercher le framework dans le domaine, et classer chaque différence en « framework » ou « métier ».
- Source : les dépôts de Timothé (`notion-lite-laravel.zip` et `notion-lite-spring.zip`, sous-dossier `1.4-depots-exemple` du dossier du chapitre, branches `main`). Vérifié sur les deux dépôts clonés pour ce script : `grep -rn Illuminate app/Domain` ne renvoie rien, aucun import `springframework` ni `jakarta` dans le package `domain` de Spring, mêmes constantes (120) et mêmes messages d'erreur dans `NoteTitle` et `NoteRuleViolation`, `SummarizeNote` identique dans les étapes avec `@Service` et `@Transactional` en plus côté Spring, `match` dans `AppServiceProvider` côté Laravel et `@ConditionalOnProperty` sur chaque adaptateur côté Spring. Les noms de fichiers à l'écran sont à revérifier si les dépôts bougent avant le tournage.

## Script

[Écran : deux éditeurs côte à côte, `notion-lite-laravel` à gauche, `notion-lite-spring` à droite, arborescences dépliées jusqu'au dossier du domaine]

Dans cette vidéo, on va lire le même gestionnaire de notes écrit deux fois, en Laravel et en Spring Boot. La question qu'on se pose, c'est : qu'est-ce qui vient du framework, et qu'est-ce qui vient du métier ? On va comparer la règle sur le titre d'une note, chercher le framework dans le domaine, comparer le résumé d'une note, et finir par le choix de l'adaptateur. Et vous n'avez pas besoin de savoir lire du Java.

[Écran : les deux dossiers du domaine ouverts côte à côte, silence de 5 secondes]

Donc à gauche j'ai le projet Laravel, à droite le projet Spring. Avant que j'ouvre quoi que ce soit, essayez de deviner : dans le dossier du domaine, qu'est-ce qui va changer d'un projet à l'autre ?

[Pause de 5 secondes]

[Écran : `NoteTitle.php` à gauche, `NoteTitle.java` à droite, la constante 120 surlignée, puis les deux messages d'erreur]

J'ouvre NoteTitle des deux côtés, en PHP et en Java. La syntaxe change, bien sûr. Mais la règle est la même : le titre est obligatoire, et il fait cent vingt caractères au plus. Même le message d'erreur est identique mot pour mot.

[Terminal à gauche : `grep -rn Illuminate app/Domain`. Terminal à droite : `grep -rn "springframework\|jakarta" src/main/java/com/example/notionlite/domain`. Aucune sortie des deux côtés, laisser 3 secondes]

Pour vérifier, je vais chercher le framework dans le domaine. À gauche, je cherche Illuminate, le nom des classes de Laravel. À droite, springframework et jakarta. Et là, on n'a rien, des deux côtés. Donc le domaine ne sait même pas dans quel framework il tourne.

[Pause de 3 secondes]

[Écran : `SummarizeNote.php` à gauche, `SummarizeNote.java` à droite, les annotations `@Service` et `@Transactional` surlignées côté Java]

Ensuite, j'ouvre SummarizeNote, ce qu'on appelle un cas d'usage : une action de l'application, ici résumer une note. Dans les deux versions, il reçoit le dépôt de notes et le port vers l'IA. Il retrouve la note, demande le résumé, et l'enregistre. La seule différence que je vois, ce sont les deux annotations de Spring au-dessus de la classe. En PHP, il n'y a aucune ligne de Laravel. Donc c'est le même métier.

[Écran : `AppServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `OllamaAdapter.java`, l'annotation `@ConditionalOnProperty`]

Là où ça change vraiment, c'est dans le branchement. Côté Laravel, je vais dans AppServiceProvider : on a un match, et le choix de l'adaptateur se fait à cet endroit. Côté Spring, c'est chaque adaptateur qui porte une annotation, qui veut dire : j'existe seulement si le fournisseur configuré, c'est le mien. La mécanique est différente, mais l'idée est la même : le choix est dans la configuration, pas dans le métier.

[Écran : le tableau « Ce qui change d'un framework à l'autre… et ce qui ne change pas » du README Spring, dernière ligne surlignée]

Après, j'ouvre le README du projet Spring. Ce tableau résume ce qu'on vient de voir, et sa dernière ligne dit que les règles métier sont identiques. Maintenant c'est à vous, pendant cinq minutes : ouvrez les deux dépôts, notez trois différences, et pour chacune, demandez-vous si elle vient du framework ou du métier.

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | deux éditeurs côte à côte, `notion-lite-laravel` à gauche, `notion-lite-spring` à droite, arborescences dépliées jusqu'au dossier du domaine | 0:42 |
| 0:42 | les deux dossiers du domaine ouverts côte à côte, silence de 5 secondes | 1:07 |
| 1:07 | `NoteTitle.php` à gauche, `NoteTitle.java` à droite, la constante 120 surlignée, puis les deux messages d'erreur | 1:31 |
| 1:31 | Terminal à gauche : `grep -rn Illuminate app/Domain`. Terminal à droite : `grep -rn "springframework\\|jakarta" src/main/java/com/example/notionlite/domain`. Aucune sortie des deux côtés, laisser 3 secondes | 1:59 |
| 1:59 | `SummarizeNote.php` à gauche, `SummarizeNote.java` à droite, les annotations `@Service` et `@Transactional` surlignées côté Java | 2:39 |
| 2:39 | `AppServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `OllamaAdapter.java`, l'annotation `@ConditionalOnProperty` | 3:18 |
| 3:18 | le tableau « Ce qui change d'un framework à l'autre… et ce qui ne change pas » du README Spring, dernière ligne surlignée | 3:47 |

## À faire au tournage

- Prérequis : les deux dépôts clonés, ouverts dans deux fenêtres. Rien à lancer : on ne montre que du code et deux commandes `grep`. Vérifier que les deux `grep` sont vides au moment de la prise (le dépôt Laravel contient bien `Illuminate` dans `app/Application/NoteService.php` pour `DB::transaction`, hors du domaine : ne pas chercher dans `app/` en entier).
- Ne pas expliquer la syntaxe Java : dire « vous n'avez pas besoin de savoir lire du Java » est dans le script, et on s'y tient.
- Le texte est écrit pour être dit **pendant** que les fichiers s'ouvrent côte à côte : continuer à parler pendant les changements d'écran. Seule vraie pause : celle de la prédiction (5 s).
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier les noms propres et le code lu à voix haute dans la transcription automatique.
