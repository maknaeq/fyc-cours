# Vidéo : Lecture guidée des deux dépôts : Laravel et Spring Boot

- Durée estimée : entre 3:57 et 5:01 (140 à 110 mots par minute, pauses comprises ; limite FYC : 8 min), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, en facecam. Il ne contrôle pas son ordinateur pendant la prise.
- Format : facecam et animations ajoutées au montage, qui illustrent ce que dit la voix. Les indications entre crochets ne se lisent pas.
- Mots : 542
- Place dans le parcours : S1.1, dernière étape (10 min : 5 min de vidéo, 5 min de lecture), après le support écrit. L'apprenant a lu les sections 1.1 à 1.4 : couches, port, adaptateur, branchement par la configuration, et la section 1.4 lui a annoncé la comparaison avec Spring. Il connaît PHP et Laravel, pas forcément Java : la vidéo le dit et ne lui demande pas de lire du Java en détail. Il n'y a pas de TP Spring.
- Ce que le spectateur doit retenir : le cœur du métier est le même d'un framework à l'autre, seuls les adaptateurs et la façon de les brancher changent. Il repart avec une méthode : chercher le framework dans le domaine, et classer chaque différence en « framework » ou « métier ».
- Source : les dépôts de Timothé (`notion-lite-laravel.zip` et `notion-lite-spring.zip`, sous-dossier `1.4-depots-exemple` du dossier du chapitre, branches `main`). Vérifié sur les deux dépôts clonés pour ce script : `grep -rn Illuminate app/Domain` ne renvoie rien, aucun import `springframework` ni `jakarta` dans le package `domain` de Spring, mêmes constantes (120) et mêmes messages d'erreur dans `NoteTitle` et `NoteRuleViolation`, `SummarizeNote` identique dans les étapes avec `@Service` et `@Transactional` en plus côté Spring, `match` dans `AppServiceProvider` côté Laravel et `@ConditionalOnProperty` sur chaque adaptateur côté Spring. Les noms de fichiers à l'écran sont à revérifier si les dépôts bougent avant le tournage.

## Script

[Facecam, puis animation : une même application de notes, le logo Laravel à gauche, le logo Spring Boot à droite]

On vient de voir comment séparer le métier du reste : les couches, le port, et les adaptateurs. Maintenant, on va vérifier que ça ne dépend pas de Laravel. Pour ça, j'ai pris un petit gestionnaire de notes qui existe en deux versions, une en Laravel et une en Spring Boot, le framework Java. On va les comparer pour voir ce qui vient du framework et ce qui vient du métier. Et si vous n'avez jamais fait de Java, ce n'est pas un problème : vous n'aurez pas besoin de lire la syntaxe en détail.

[Animation : les deux arborescences côte à côte, les mêmes couches, le dossier du domaine surligné]

Les deux projets sont découpés avec les mêmes couches. Celle qui nous intéresse d'abord, c'est le domaine, parce que c'est là que se trouvent les règles du métier. Avant de voir le code, essayez de deviner ce qui va changer dans ce dossier d'un projet à l'autre.

[Pause de 5 secondes]

[Animation, code : `NoteTitle.php` à gauche, `NoteTitle.java` à droite, la constante 120 surlignée, puis les deux messages d'erreur]

On commence par une règle simple, celle du titre d'une note. Dans les deux projets, elle se trouve dans une classe NoteTitle. La syntaxe change, puisqu'on passe de PHP à Java, mais la règle est la même : le titre est obligatoire, et il fait cent vingt caractères maximum. Même le message d'erreur est identique.

[Animation, terminal : à gauche `grep -rn Illuminate app/Domain`, à droite `grep -rnE "springframework|jakarta" src/main/java/com/example/notionlite/domain`. Aucun résultat des deux côtés]

Mais une seule classe, ça ne prouve pas grand-chose. Pour vérifier tout le domaine, il suffit d'y chercher les noms du framework. Côté Laravel, on cherche Illuminate, qui apparaît dès qu'on utilise une classe de Laravel. Côté Spring, on cherche springframework et jakarta. Et on ne trouve rien, ni d'un côté ni de l'autre. Donc les règles du métier ne savent pas dans quel framework elles tournent. C'est un test que vous pouvez refaire sur vos propres projets.

[Animation, code : `SummarizeNote.php` à gauche, `SummarizeNote.java` à droite. Les trois étapes s'allument des deux côtés, puis `@Service` et `@Transactional` côté Java]

Ensuite, on remonte d'une couche, avec le résumé d'une note. La classe s'appelle SummarizeNote, et c'est ce qu'on appelle un cas d'usage : une action que l'application sait faire. Dans les deux versions, les étapes sont les mêmes. On retrouve la note, on demande le résumé à l'IA en passant par le port, et on l'enregistre. La différence, c'est que côté Java, il y a deux annotations de Spring au-dessus de la classe. Donc ici, le framework commence à apparaître, mais il ne change rien aux étapes.

[Animation, code : `AppServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `OllamaAdapter.java`, l'annotation `@ConditionalOnProperty`]

Là où les deux projets sont vraiment différents, c'est pour choisir l'adaptateur, donc décider si on appelle une IA en ligne, Ollama, ou la doublure de test. Dans Laravel, ce choix se fait à un seul endroit, dans AppServiceProvider, avec un match qui lit la configuration. Dans Spring, c'est chaque adaptateur qui porte une annotation. Elle dit en gros : utilise-moi seulement si c'est mon fournisseur qui est configuré. Les deux mécaniques n'ont rien à voir, mais l'idée est la même : on change de fournisseur dans la configuration, sans toucher au métier.

[Animation : deux colonnes, « Vient du métier » (règle du titre, étapes du résumé) et « Vient du framework » (annotations, choix de l'adaptateur)]

Donc le métier est le même dans les deux projets. Ce qui change, c'est la façon de brancher les éléments entre eux. Et c'est pour ça que ce que vous apprenez dans ce cours vous servira aussi en dehors de Laravel.

[Facecam, puis animation : le dossier `1.4-depots-exemple` et ses deux archives]

Maintenant, c'est à vous. Les deux projets sont dans le dossier du chapitre, dans 1.4-depots-exemple. Prenez cinq minutes pour les parcourir et trouver trois différences. Pour chacune, demandez-vous si elle vient du framework ou du métier. Vous pourrez ensuite vérifier avec le README de chaque projet, où les fichiers sont déjà classés.

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Facecam, puis animation : une même application de notes, le logo Laravel à gauche, le logo Spring Boot à droite | 0:45 |
| 0:45 | Animation : les deux arborescences côte à côte, les mêmes couches, le dossier du domaine surligné | 1:12 |
| 1:12 | Animation, code : `NoteTitle.php` à gauche, `NoteTitle.java` à droite, la constante 120 surlignée, puis les deux messages d'erreur | 1:38 |
| 1:38 | Animation, terminal : à gauche `grep -rn Illuminate app/Domain`, à droite `grep -rnE "springframework\|jakarta" src/main/java/com/example/notionlite/domain`. Aucun résultat des deux côtés | 2:16 |
| 2:16 | Animation, code : `SummarizeNote.php` à gauche, `SummarizeNote.java` à droite. Les trois étapes s'allument des deux côtés, puis `@Service` et `@Transactional` côté Java | 2:57 |
| 2:57 | Animation, code : `AppServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `OllamaAdapter.java`, l'annotation `@ConditionalOnProperty` | 3:41 |
| 3:41 | Animation : deux colonnes, « Vient du métier » (règle du titre, étapes du résumé) et « Vient du framework » (annotations, choix de l'adaptateur) | 4:00 |
| 4:00 | Facecam, puis animation : le dossier `1.4-depots-exemple` et ses deux archives | 4:25 |

Sous-titres : vérifier « NoteTitle », « Illuminate », « jakarta », « SummarizeNote », « AppServiceProvider » et « Spring Boot » dans la transcription automatique.

## À faire au tournage et au montage

- Reprendre dans les animations le vrai code des deux dépôts, branches `main`, et relancer les deux `grep` avant le montage : ils doivent rester vides. Le dépôt Laravel contient `Illuminate` hors du domaine : ne pas chercher dans `app/` en entier.
- Ne pas expliquer la syntaxe Java.
- La pause de 5 secondes sert à deviner : ne rien surligner pendant ce temps.
- Code, commandes et textes animés : police 18 pt au moins, chaque élément calé sur le mot qui le nomme.
