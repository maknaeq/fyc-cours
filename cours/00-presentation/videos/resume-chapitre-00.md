# Vidéo : Résumé rapide du chapitre 00

- Durée : pas de cible, le texte passe avant (limite FYC : 8 min). Estimation : entre 5:49 et 7:24 (140 à 110 mots par minute), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, en facecam. Il ne contrôle pas son ordinateur pendant la prise.
- Format : facecam et animations ajoutées au montage (documents, outils, terminal), qui illustrent ce que dit la voix. Les indications entre crochets ne se lisent pas.
- Mots : 808
- Place dans le parcours : chapitre 00, en tête du dossier sur Teams, à côté de la vidéo de présentation. Elle s'adresse à l'apprenant qui n'a pas envie de lire les textes du chapitre (retour du mentor, séance 3, FYC-129).
- Ce que le spectateur doit retenir : comment le cours se déroule, pourquoi faire le test, quels outils installer, et ce qui doit être prêt avant la séance 1.
- Sources : `accueil.md`, `consigne-positionnement.md`, `positionnement.md`, `installation.md` et la rubrique « Ressources » du `README.md`, dans `cours/00-presentation/`. Aucun chiffre ne vient d'ailleurs.

## Script

[Facecam, puis animation : le titre du chapitre 00 et ses trois parties qui apparaissent une par une]

Cette vidéo résume le chapitre 00. Si vous avez la flemme de tout lire, elle est faite pour vous. Dans les autres vidéos du cours, on s'arrête sur une notion ou on travaille sur un TP. Ici, je vous donne juste l'essentiel : comment le cours va se passer, et ce que vous devez avoir fait avant de commencer la séance 1.

D'abord, je vais vous présenter le cours. Ensuite, vous ferez un test de positionnement pour vérifier que vous avez les bases. Et pour finir, vous installerez les outils dont vous aurez besoin pendant les TP.

[Animation : l'application NoteFlow, puis les cinq séances du plan]

Dans ce cours, vous allez apprendre à intégrer un agent IA dans une application web Laravel, et à faire en sorte qu'on puisse la maintenir, la tester et la sécuriser. Pour ça, vous allez travailler sur NoteFlow, une application de prise de notes. Vous la découvrez en séance 2, et vous la faites évoluer jusqu'à sa mise en ligne.

Le cours est découpé en cinq séances, et elles sont toutes organisées de la même façon : un support écrit avec quelques vidéos courtes, un TP, puis des questions et un exercice. Dans le support, il y a un petit exercice à la fin de chaque section, avec la réponse juste en dessous. Essayez de répondre avant de la lire. Pour les TP, c'est pareil : cherchez d'abord, et ouvrez le corrigé après.

[Animation : les quatre prérequis, un par un : PHP objet, Laravel, HTTP et API REST, Git]

Pour suivre tout ça, il faut connaître le PHP orienté objet, les bases de Laravel, le fonctionnement de HTTP et des API REST, et savoir utiliser Git. Si vous n'êtes pas sûr d'avoir le niveau, c'est justement à ça que sert le test de positionnement.

[Animation : une question du test, la case « Je ne sais pas » se coche]

Il y a quatorze questions, et ce n'est pas noté. Les dix premières portent sur les prérequis dont je viens de parler. Les quatre dernières portent sur ce que vous allez apprendre dans le cours, donc c'est normal de ne pas savoir y répondre.

Quand vous ne connaissez pas une réponse, cochez « Je ne sais pas ». Si vous répondez au hasard et que vous tombez juste, vous passerez à côté d'une notion qu'il fallait revoir.

[Animation : le compteur de points sur 10 et les trois niveaux de résultat]

Ensuite, vous comparez vos réponses avec le corrigé, et vous comptez vos points sur les dix premières questions. À partir de neuf, vous avez les bases. Entre six et huit, vous pouvez suivre le cours, en relisant les explications des questions ratées. À cinq ou moins, je vous conseille de revoir PHP et Laravel avant de continuer, sinon le cours risque d'être difficile à suivre.

[Animation : la rubrique « Ressources », une question reliée à sa documentation]

Et pour savoir quoi réviser, je vous ai mis une ressource pour chaque question sur les prérequis. Vous les retrouvez dans la rubrique Ressources, à la fin du chapitre.

[Facecam, puis animation : les trois outils à installer, avec leur logo]

Une fois que vous savez que vous avez le niveau, il reste à préparer votre ordinateur. On le fait maintenant pour une raison simple : si un appel à l'IA échoue pendant votre premier TP, il faut pouvoir chercher l'erreur dans votre code, sans vous demander si c'est l'installation qui pose problème.

Vous allez installer trois outils. Le premier, c'est Docker Desktop. Il fait tourner les projets des TP dans des conteneurs, donc vous n'avez pas besoin d'installer PHP ou Composer sur votre machine.

Le deuxième, c'est Ollama. Il permet de faire tourner un modèle d'IA directement sur votre ordinateur, gratuitement et sans créer de compte. Une fois Ollama installé, il faut télécharger deux modèles.

[Animation, terminal : `ollama pull llama3.2:3b`, puis `ollama pull embeddinggemma`, avec les barres de téléchargement]

Dans le terminal, vous lancez une commande par modèle : la première pour Llama 3.2, qui répond aux questions, et la deuxième pour EmbeddingGemma, qui servira en séance 2 à chercher dans les notes. Si votre ordinateur a moins de seize gigas de mémoire, prenez la version plus légère de Llama. Elle répond en général un peu moins bien, mais elle demande moins de mémoire.

[Animation : PostgreSQL et pgvector, deux textes proches qui se rapprochent]

Et le troisième outil, c'est PostgreSQL, la base de données, avec son extension pgvector. Elle permet de chercher des textes qui se ressemblent, et on s'en sert aussi à partir de la séance 2.

Si vous voulez, vous pouvez aussi utiliser une IA en ligne, comme Mistral, avec une clé d'accès. C'est facultatif : ça permet de comparer avec Ollama, et tous les TP se font très bien sans.

[Animation, terminal : les quatre contrôles, validés l'un après l'autre]

Une fois que tout est installé, il reste à vérifier que ça marche, avec quatre contrôles. On vérifie que Docker fonctionne, qu'Ollama répond, que les conteneurs arrivent à communiquer avec Ollama, et que pgvector est bien installé. Je ne vais pas vous dicter les commandes : elles sont toutes dans la fiche d'installation, avec le résultat que vous devez obtenir.

[Animation : les trois parties du chapitre se cochent, puis retour en facecam]

Pour résumer, avant la séance 1, vous devez savoir comment le cours est organisé, avoir fait le test et revu ce qui vous manquait, et avoir réussi les quatre contrôles de l'installation. Vous pouvez commencer par le test de positionnement. Et pour l'installation, gardez la fiche ouverte à côté de vous, vous n'aurez qu'à copier les commandes. On se retrouve en séance 1.

[Pause de 3 secondes]

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Facecam, puis animation : le titre du chapitre 00 et ses trois parties qui apparaissent une par une | 0:46 |
| 0:46 | Animation : l'application NoteFlow, puis les cinq séances du plan | 1:48 |
| 1:48 | Animation : les quatre prérequis, un par un : PHP objet, Laravel, HTTP et API REST, Git | 2:10 |
| 2:10 | Animation : une question du test, la case « Je ne sais pas » se coche | 2:46 |
| 2:46 | Animation : le compteur de points sur 10 et les trois niveaux de résultat | 3:17 |
| 3:17 | Animation : la rubrique « Ressources », une question reliée à sa documentation | 3:31 |
| 3:31 | Facecam, puis animation : les trois outils à installer, avec leur logo | 4:26 |
| 4:26 | Animation, terminal : `ollama pull llama3.2:3b`, puis `ollama pull embeddinggemma`, avec les barres de téléchargement | 4:57 |
| 4:57 | Animation : PostgreSQL et pgvector, deux textes proches qui se rapprochent | 5:29 |
| 5:29 | Animation, terminal : les quatre contrôles, validés l'un après l'autre | 5:58 |
| 5:58 | Animation : les trois parties du chapitre se cochent, puis retour en facecam | 6:31 |

Sous-titres : vérifier « NoteFlow », « Llama 3.2 », « EmbeddingGemma », « pgvector », « Ollama » et « Docker Desktop » dans la transcription automatique.

## À faire au montage

- Reprendre dans les animations les textes et les commandes exacts du chapitre, police 18 pt au moins.
- Caler chaque élément animé sur le mot qui le nomme.
- Si le script de vérification (FYC-38) remplace les quatre contrôles dans le guide avant le tournage, adapter les passages qui en parlent.
- Si une valeur diffère (seuils du test, nombre de questions, modèles), corriger le script : la source est le chapitre.
