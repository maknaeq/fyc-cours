# Vidéo : Résumé rapide du chapitre 00

- Durée cible : 3 min (budget : 3 min dans `livrables/budget-video.md`, limite FYC : 8 min par vidéo). Le script fait 3 min 01 au débit de référence de 145 mots par minute (3 min 10 à 140), pause de fin comprise. À chronométrer au débit réel de l'intervenant : si la prise dépasse 3 min, voir « À faire au tournage ».
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Ton de quelqu'un qui montre les documents du chapitre en direct et dit ce qu'il y trouve (voir la compétence `script-video`, section « Parler comme on montre »).
- Format : screencast du dossier du chapitre 0 sur Teams (accueil, test, guide) puis d'un terminal pour la commande du modèle. Police 18 pt au moins. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 436 (140 mots par minute)
- Place dans le parcours : chapitre 00, en tête du dossier sur Teams, à côté de la vidéo de présentation. Cette vidéo-ci s'adresse à l'apprenant qui a vu la présentation mais n'a pas envie de lire les trois documents du chapitre (retour du mentor, séance 3, FYC-129). Il sait déjà ce qu'est le cours et à qui il s'adresse. Il ne sait pas encore ce qu'il doit faire avant la séance 1. Juste après, il ouvre le test de positionnement.
- Ce que le spectateur doit retenir : trois étapes (accueil, test, installation), dans cet ordre, et la condition d'entrée en séance 1 : les quatre contrôles de l'environnement réussis.
- Sources : `cours/00-presentation/accueil.md` (rythme d'une séance, mini-exercices, TP), `consigne-positionnement.md` et `positionnement.md` (quatorze questions, dix minutes, « Je ne sais pas », seuils 9-10, 6-8, 5 ou moins), `installation.md` (Docker Desktop, Ollama et `llama3.2:3b` de 2,0 Go, `llama3.2:1b` sous 16 Go de RAM, pgvector, clé en ligne facultative, quatre contrôles). Aucun chiffre ne vient d'ailleurs.
- Cette vidéo ne redit pas la vidéo de présentation (accroche, équipe, pré-requis en détail) : elle est un mode d'emploi du chapitre.

## Script

[Écran : le dossier du chapitre 0 sur Teams, la page d'accueil ouverte]

Ce chapitre ne vous apprend rien de nouveau sur l'IA. Il sert à une chose : arriver à la séance 1 avec un environnement qui marche. Il dure quarante-cinq minutes, et si vous n'avez pas envie de tout lire, cette vidéo vous donne l'essentiel.

[Écran : les trois documents du dossier, l'un après l'autre : accueil, test de positionnement, guide d'installation]

Il y a trois étapes. La page d'accueil, cinq minutes. Le test de positionnement, dix minutes. Et l'installation, trente minutes, plus le temps de téléchargement du modèle. C'est elle qui prendra le plus de temps.

[Écran : la page d'accueil, défilement jusqu'à « Comment suivre le cours »]

La page d'accueil, vous pouvez la lire en diagonale. Retenez le rythme. Chaque séance, c'est une courte vidéo, un support écrit, un TP, puis un exercice et des questions. Dans le support, chaque section finit par un mini-exercice : répondez avant de lire la réponse, qui est juste en dessous. Et pour les TP, essayez avant d'ouvrir le corrigé.

[Écran : le test vierge, la case « Je ne sais pas » entourée]

Ensuite, le test de positionnement. Quatorze questions, une dizaine de minutes, et il n'est pas noté. Il vérifie que vous avez les pré-requis : PHP objet, Laravel, HTTP et Git. Si vous ne connaissez pas une réponse, cochez « Je ne sais pas » plutôt que de deviner. Votre résultat sera plus juste.

[Écran : le corrigé, section « Votre résultat »]

Puis vous ouvrez le corrigé et vous comptez vos bonnes réponses sur les dix premières questions. Neuf ou dix, vous êtes prêt. Entre six et huit, vous pouvez suivre. Cinq ou moins, revoyez d'abord les bases : la rubrique Ressources, à la fin du chapitre, vous donne une ressource par question. Les quatre dernières portent sur le cours : les rater est normal.

[Écran : le guide d'installation, les trois outils en liste]

Reste l'installation. Au premier TP, si un appel au modèle échoue, vous ne saurez pas si c'est votre code ou votre machine. Donc on vérifie avant. Vous installez trois choses. Docker Desktop, qui fait tourner les TP : pas besoin d'installer PHP ni Composer. Ollama, qui fait tourner un modèle d'IA sur votre ordinateur, gratuitement et sans compte. Et PostgreSQL avec pgvector, pour la séance 2.

[Écran : terminal, la commande ollama pull llama3.2:3b, la barre de téléchargement]

Le modèle des TP, c'est llama 3.2 en trois milliards de paramètres. Deux gigas à télécharger. Si votre machine a moins de seize gigas de mémoire, prenez la version plus légère. Elle répond moins bien, mais tout reste faisable. Une clé d'IA en ligne est facultative : sans elle, tous les TP marchent avec Ollama.

[Écran : les quatre contrôles qui réussissent, l'un après l'autre]

Quand tout est installé, vous lancez les quatre contrôles : Docker, Ollama, Ollama vu depuis un conteneur, et pgvector. Les quatre doivent réussir, c'est la condition pour entrer en séance 1.

[Écran : retour sur le dossier du chapitre 0, le test de positionnement en surbrillance]

Voilà pour le chapitre zéro. Commencez par le test, dix minutes. Puis lancez le téléchargement du modèle, et lisez le guide pendant qu'il tourne. On se retrouve en séance 1.

[Pause de 3 secondes, la page reste à l'écran]

## Plan de montage

À recaler sur la première prise. Temps calculés à 140 mots par minute.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | le dossier du chapitre 0 sur Teams, la page d'accueil ouverte | 0:18 |
| 0:18 | les trois documents du dossier, l'un après l'autre : accueil, test de positionnement, guide d'installation | 0:33 |
| 0:33 | la page d'accueil, défilement jusqu'à « Comment suivre le cours » | 0:59 |
| 0:59 | le test vierge, la case « Je ne sais pas » entourée | 1:21 |
| 1:21 | le corrigé, section « Votre résultat » | 1:48 |
| 1:48 | le guide d'installation, les trois outils en liste | 2:17 |
| 2:17 | terminal, la commande ollama pull llama3.2:3b, la barre de téléchargement | 2:40 |
| 2:40 | les quatre contrôles qui réussissent, l'un après l'autre | 2:54 |
| 2:54 | retour sur le dossier du chapitre 0, le test de positionnement en surbrillance | 3:09 |

Sous-titres : vérifier « llama 3.2 », « pgvector », « Ollama », « Docker Desktop » dans la transcription automatique.

## À faire au tournage

- Ouvrir le dossier du chapitre 0 tel que l'apprenant le voit sur Teams, avec les noms de fichiers définitifs.
- Avoir le test, le corrigé et le guide déjà ouverts dans trois onglets, et le terminal prêt avec `ollama pull llama3.2:3b` tapé sans le lancer (le téléchargement de 2,0 Go ne se rejoue pas pendant la prise : montrer le début de la barre de progression, ou un enregistrement déjà fait).
- Les quatre contrôles « qui réussissent » : à tourner sur une machine où l'environnement est installé. Au 18/12/2026, le script de vérification d'Erwin (FYC-38, PR #70) n'est pas mergé : la voix parle de « contrôles », pas du script. Si le script est mergé avant le tournage, on peut le montrer à l'écran et ajouter une phrase.
- Si une valeur diffère (taille du modèle, seuils du test, nombre de questions), corriger le script, pas la prise : la source est le chapitre.
- Si la prise dépasse 3 min, couper en premier la phrase sur la clé d'IA en ligne.
