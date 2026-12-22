# Vidéo : Résumé rapide du chapitre 00

- Durée cible : 3 min (limite FYC : 8 min). Estimation pour ce texte : entre 3 min 23 et 4 min 18 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : screencast du dossier du chapitre 0 sur Teams (accueil, test, guide) puis d'un terminal pour la commande du modèle. Police 18 pt au moins. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 467
- Place dans le parcours : chapitre 00, en tête du dossier sur Teams, à côté de la vidéo de présentation. Cette vidéo-ci s'adresse à l'apprenant qui a vu la présentation mais n'a pas envie de lire les trois documents du chapitre (retour du mentor, séance 3, FYC-129). Il sait déjà ce qu'est le cours et à qui il s'adresse. Il ne sait pas encore ce qu'il doit faire avant la séance 1. Juste après, il ouvre le test de positionnement.
- Ce que le spectateur doit retenir : trois étapes (accueil, test, installation), dans cet ordre, et la condition d'entrée en séance 1 : les quatre contrôles de l'environnement réussis.
- Sources : `cours/00-presentation/accueil.md` (rythme d'une séance, mini-exercices, TP), `consigne-positionnement.md` et `positionnement.md` (quatorze questions, dix minutes, « Je ne sais pas », seuils 9-10, 6-8, 5 ou moins), `installation.md` (Docker Desktop, Ollama et `llama3.2:3b` de 2,0 Go, `llama3.2:1b` sous 16 Go de RAM, pgvector, clé en ligne facultative, quatre contrôles). Aucun chiffre ne vient d'ailleurs.
- Cette vidéo ne redit pas la vidéo de présentation (accroche, équipe, pré-requis en détail) : elle est un mode d'emploi du chapitre.

## Script

[Écran : le dossier du chapitre 0 sur Teams, la page d'accueil ouverte]

Dans ce chapitre, vous n'allez rien apprendre de nouveau sur l'IA. Le but, c'est d'arriver à la séance 1 avec un environnement qui marche. Il dure quarante-cinq minutes, et si vous n'avez pas envie de tout lire, je vous donne l'essentiel dans cette vidéo.

[Écran : les trois documents du dossier, l'un après l'autre : accueil, test de positionnement, guide d'installation]

Donc je suis dans le dossier du chapitre, et on a trois documents, qui font trois étapes. La page d'accueil, cinq minutes. Le test de positionnement, dix minutes. Et l'installation, trente minutes, plus le téléchargement du modèle. C'est elle qui va prendre le plus de temps.

[Écran : la page d'accueil, défilement jusqu'à « Comment suivre le cours »]

Sur la page d'accueil, ce que je retiendrais, c'est le rythme. Chaque séance, on a une courte vidéo, un support écrit, un TP, puis un exercice et des questions. Dans le support, chaque section finit par un mini-exercice : répondez avant de lire la réponse, qui est en dessous. Et pour les TP, essayez avant d'ouvrir le corrigé.

[Écran : le test vierge, la case « Je ne sais pas » entourée]

Ensuite, j'ouvre le test de positionnement. Il y a quatorze questions, une dizaine de minutes, et il n'est pas noté. Il sert à vérifier les pré-requis : PHP objet, Laravel, HTTP et Git. Si vous ne savez pas, cochez « Je ne sais pas » plutôt que de deviner, sinon le résultat ne vous dira rien.

[Écran : le corrigé, section « Votre résultat »]

Après, on ouvre le corrigé, et on compte les bonnes réponses sur les dix premières questions. Neuf ou dix, vous êtes prêt. Entre six et huit, vous pouvez suivre. Cinq ou moins, je vous conseille de revoir d'abord les bases : à la fin du chapitre, la rubrique Ressources en donne une par question. Les quatre dernières portent sur le cours, donc les rater, c'est normal.

[Écran : le guide d'installation, les trois outils en liste]

Là, on est dans le guide d'installation. Pourquoi on installe maintenant ? Parce qu'au premier TP, si l'appel au modèle échoue, vous ne saurez pas si c'est votre code ou votre machine. Donc on vérifie avant. Il y a trois choses. Docker Desktop, qui fait tourner les TP, donc pas besoin d'installer PHP ni Composer. Ollama, qui fait tourner un modèle d'IA sur votre ordinateur, gratuitement et sans compte. Et PostgreSQL avec pgvector, pour la séance 2.

[Écran : terminal, la commande ollama pull llama3.2:3b, la barre de téléchargement]

Je passe dans le terminal. Le modèle des TP, c'est llama 3.2 en trois milliards de paramètres, et il pèse deux gigas. Si votre machine a moins de seize gigas de mémoire, prenez la version plus petite. Elle répond moins bien, mais tout reste faisable. La clé d'une IA en ligne, elle, est facultative : sans elle, tous les TP marchent avec Ollama.

[Écran : les quatre contrôles qui réussissent, l'un après l'autre]

Une fois que tout est installé, on lance les quatre contrôles : Docker, Ollama, Ollama vu depuis un conteneur, et pgvector. Les quatre doivent passer pour commencer la séance 1.

[Écran : retour sur le dossier du chapitre 0, le test de positionnement en surbrillance]

Donc commencez par le test, c'est dix minutes. Ensuite lancez le téléchargement du modèle, et lisez le guide pendant qu'il tourne. On se retrouve en séance 1.

[Pause de 3 secondes]

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | le dossier du chapitre 0 sur Teams, la page d'accueil ouverte | 0:24 |
| 0:24 | les trois documents du dossier, l'un après l'autre : accueil, test de positionnement, guide d'installation | 0:49 |
| 0:49 | la page d'accueil, défilement jusqu'à « Comment suivre le cours » | 1:21 |
| 1:21 | le test vierge, la case « Je ne sais pas » entourée | 1:51 |
| 1:51 | le corrigé, section « Votre résultat » | 2:27 |
| 2:27 | le guide d'installation, les trois outils en liste | 3:09 |
| 3:09 | terminal, la commande ollama pull llama3.2:3b, la barre de téléchargement | 3:44 |
| 3:44 | les quatre contrôles qui réussissent, l'un après l'autre | 4:00 |
| 4:00 | retour sur le dossier du chapitre 0, le test de positionnement en surbrillance | 4:18 |

Sous-titres : vérifier « llama 3.2 », « pgvector », « Ollama », « Docker Desktop » dans la transcription automatique.

## À faire au tournage

- Ouvrir le dossier du chapitre 0 tel que l'apprenant le voit sur Teams, avec les noms de fichiers définitifs.
- Avoir le test, le corrigé et le guide déjà ouverts dans trois onglets, et le terminal prêt avec `ollama pull llama3.2:3b` tapé sans le lancer (le téléchargement de 2,0 Go ne se rejoue pas pendant la prise : montrer le début de la barre de progression, ou un enregistrement déjà fait).
- Les quatre contrôles « qui réussissent » : à tourner sur une machine où l'environnement est installé. Au 18/12/2026, le script de vérification d'Erwin (FYC-38, PR #70) n'est pas mergé : la voix parle de « contrôles », pas du script. Si le script est mergé avant le tournage, on peut le montrer à l'écran et ajouter une phrase.
- Si une valeur diffère (taille du modèle, seuils du test, nombre de questions), corriger le script, pas la prise : la source est le chapitre.
- Si la prise dépasse 3 min, couper en premier la phrase sur la clé d'IA en ligne.
