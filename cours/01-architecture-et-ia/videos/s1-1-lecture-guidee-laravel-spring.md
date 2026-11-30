# Vidéo : Lecture guidée des deux dépôts : Laravel et Spring Boot

- Durée cible : environ 3 min (budget de 5 min dans `livrables/budget-video.md`, limite FYC : 8 min). Elle précède 5 min de lecture autonome.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Ton : celui d'une personne qui fait la démonstration en direct et dit ce qu'elle fait, avec « on » et « je » (compétence `script-video`, section « Parler comme on montre »).
- Format : screencast, police 18 pt au moins, thème contrasté, une seule fenêtre à la fois (deux fenêtres côte à côte quand le script le dit). Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 398 (140 mots par minute). La voix couvre toute la démonstration et se tait seulement pour la prédiction (5 secondes) et pour laisser lire les deux `grep` vides (3 secondes).
- Place dans le parcours : S1.1, dernière étape (10 min : 5 min de vidéo, 5 min de lecture), après le support écrit. L'apprenant a lu les sections 1.1 à 1.4 : couches, port, adaptateur, branchement par la configuration, et la section 1.4 lui a annoncé la comparaison avec Spring. Il connaît PHP et Laravel, pas forcément Java : la vidéo le dit et ne lui demande pas de lire du Java en détail. Il n'y a pas de TP Spring.
- Ce que le spectateur doit retenir : le cœur du métier est le même d'un framework à l'autre, seuls les adaptateurs et la façon de les brancher changent. Il repart avec une méthode : chercher le framework dans le domaine, et classer chaque différence en « framework » ou « métier ».
- Source : les dépôts de Timothé ([sorantino/notion-lite-laravel](https://github.com/sorantino/notion-lite-laravel) et [sorantino/notion-lite-spring](https://github.com/sorantino/notion-lite-spring), branches `main`). Vérifié sur les deux dépôts clonés pour ce script : `grep -rn Illuminate app/Domain` ne renvoie rien, aucun import `springframework` ni `jakarta` dans le package `domain` de Spring, mêmes constantes (120) et mêmes messages d'erreur dans `NoteTitle` et `NoteRuleViolation`, `SummarizeNote` identique dans les étapes avec `@Service` et `@Transactional` en plus côté Spring, `match` dans `AppServiceProvider` côté Laravel et `@ConditionalOnProperty` sur chaque adaptateur côté Spring. Les noms de fichiers à l'écran sont à revérifier si les dépôts bougent avant le tournage.

## Script

[Écran : deux éditeurs côte à côte, `notion-lite-laravel` à gauche, `notion-lite-spring` à droite, arborescences dépliées jusqu'au dossier du domaine]

Dans cette vidéo, on va lire le même gestionnaire de notes écrit deux fois, en Laravel et en Spring Boot. On cherche une seule chose : ce qui vient du framework, et ce qui vient du métier. On va d'abord comparer la règle d'un titre de note, puis chercher le framework dans le domaine. Ensuite, on comparera le cas d'usage qui résume une note, et on finira par la façon dont chaque framework choisit son adaptateur. Et rassurez-vous, vous n'avez pas besoin de savoir lire du Java.

[Écran : les deux dossiers du domaine ouverts côte à côte, silence de 5 secondes]

Alors, avant d'ouvrir quoi que ce soit, faites une prédiction. Si j'ouvre le dossier du domaine dans les deux projets, qu'est-ce qui va changer ?

[Écran : `NoteTitle.php` à gauche, `NoteTitle.java` à droite, la constante 120 surlignée, puis les deux messages d'erreur]

Voilà. Ici, à gauche, on a NoteTitle en PHP, et à droite en Java. La syntaxe change, bien sûr. Mais la règle est la même : un titre est obligatoire, et il fait cent vingt caractères au plus. Le message d'erreur est même mot pour mot identique, dans les deux langages.

[Terminal à gauche : `grep -rn Illuminate app/Domain`. Terminal à droite : `grep -rn "springframework\|jakarta" src/main/java/com/example/notionlite/domain`. Aucune sortie des deux côtés, laisser 3 secondes]

Pour le vérifier, on va chercher le framework dans le domaine. À gauche, on cherche Illuminate, le nom des classes de Laravel. À droite, on cherche springframework et jakarta. Et là, rien, des deux côtés. Donc le domaine ne sait même pas dans quel framework il tourne.

[Écran : `SummarizeNote.php` à gauche, `SummarizeNote.java` à droite, les annotations `@Service` et `@Transactional` surlignées côté Java]

Maintenant, on passe au cas d'usage qui résume une note. Dans les deux versions, il reçoit le dépôt de notes et le port vers l'IA. Il retrouve la note, demande le résumé, et l'enregistre. La seule différence visible, ce sont deux annotations de Spring, au-dessus de la classe en Java. En PHP, la classe ne contient aucune ligne de Laravel. Donc là encore, c'est le même métier.

[Écran : `AppServiceProvider.php`, le `match` sur `config('llm.provider')`, puis `OllamaAdapter.java`, l'annotation `@ConditionalOnProperty`]

Là où ça diffère vraiment, c'est dans le branchement. Dans Laravel, le choix de l'adaptateur se fait à un seul endroit, un match dans le fournisseur de services. Dans Spring, c'est chaque adaptateur qui le déclare, avec une annotation qui veut dire : j'existe seulement si le fournisseur configuré est le mien. Ce sont deux mécaniques différentes, mais la même idée : le choix vit dans la configuration, pas dans le métier.

[Écran : le tableau « Ce qui change d'un framework à l'autre… et ce qui ne change pas » du README Spring, dernière ligne surlignée]

Voilà, ce tableau du README résume tout, et sa dernière ligne dit l'essentiel : les règles métier sont identiques. À vous de jouer maintenant, pendant cinq minutes. Ouvrez les deux dépôts, parcourez ce tableau, et notez trois différences. Pour chacune, demandez-vous si elle vient du framework ou du métier.

## Plan de montage

| Temps | Plan | Écran |
|-------|------|-------|
| 0:00 | Screencast | Deux éditeurs côte à côte, arborescences dépliées jusqu'au domaine |
| 0:37 | Screencast | Les deux dossiers du domaine, silence de 5 s après la question |
| 0:53 | Screencast | `NoteTitle.php` et `NoteTitle.java`, constante 120 surlignée, puis les deux messages d'erreur |
| 1:14 | Screencast | Deux terminaux, les deux `grep` sans sortie, laisser 3 s |
| 1:38 | Screencast | `SummarizeNote.php` et `.java` côte à côte, `@Service` et `@Transactional` surlignés |
| 2:06 | Screencast | `AppServiceProvider.php` (le `match`), puis `OllamaAdapter.java` (`@ConditionalOnProperty`) |
| 2:37 | Incrustation | Tableau du README Spring, dernière ligne surlignée, puis carton « À vous : trois différences, framework ou métier ? » |

## À faire au tournage

- Prérequis : les deux dépôts clonés, ouverts dans deux fenêtres. Rien à lancer : on ne montre que du code et deux commandes `grep`. Vérifier que les deux `grep` sont vides au moment de la prise (le dépôt Laravel contient bien `Illuminate` dans `app/Application/NoteService.php` pour `DB::transaction`, hors du domaine : ne pas chercher dans `app/` en entier).
- Ne pas expliquer la syntaxe Java : dire « vous n'avez pas besoin de savoir lire du Java » est dans le script, et on s'y tient.
- Le texte est écrit pour être dit **pendant** que les fichiers s'ouvrent côte à côte : continuer à parler pendant les changements d'écran. Seule vraie pause : celle de la prédiction (5 s).
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier les noms propres et le code lu à voix haute dans la transcription automatique.

Minutages calés sur 140 mots par minute et sur des temps d'écran estimés : à recaler sur la première prise.
