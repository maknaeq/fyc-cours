---
name: script-video
description: Écrit ou réécrit le script d'une vidéo du cours (présentation, pré-requis, intro de séquence, correction, conclusion) en langage parlé, avec plan de montage et minutage. Usage : /script-video <fichier.md> ou /script-video "sujet"
---

# Script de vidéo

Un script se dit à voix haute, face caméra, par une personne qui parle à une
autre. Il ne se lit pas. Tout ce qui suit découle de ça.

## Avant d'écrire

1. Lire `charte/regles-redaction.md` et le script existant s'il y en a un.
2. Fixer : qui parle, à qui, combien de temps (le FYC impose 8 min max, 3 min
   pour la présentation du cours), et la seule chose que le spectateur doit
   retenir à la fin.
3. Estimer la durée après coup, pas avant : un intervenant en démonstration
   dit 110 à 140 mots par minute, navigation comprise. Ce n'est pas un quota de
   mots à remplir. La durée réelle se relève sur la vidéo montée.
4. Une idée par vidéo. Viser 4 à 6 min, jamais plus de 8. Une correction ou une
   démo plus longue se découpe en 2 ou 3 vidéos, chacune avec son titre.

## Règles du parlé

- **On parle à quelqu'un.** « Vous » dès la première phrase pour s'adresser à
  lui (« mettez en pause », « lancez-le vous-même »), « on » pour ce qu'on fait
  ensemble à l'écran. Le spectateur est seul devant son écran, on s'adresse à
  lui, pas à un public.
- **Une phrase, une idée, un souffle.** Si on ne peut pas la dire d'une
  traite, elle est trop longue. Pas de proposition relative en cascade, pas
  de parenthèse.
- **Pas de rupture artificielle.** Interdits : « Il s'appelle… », « Pourquoi
  ce sujet ? Parce que… », « Un : … Deux : … », les titres lus, les
  transitions du type « Passons maintenant à ». On enchaîne comme dans une
  conversation : la phrase suivante découle de la précédente.
- **Le titre n'est pas une phrase.** On ne dit pas le titre exact du cours,
  on dit ce que le cours fait. Le titre est à l'écran.
- **Les personnes, pas les postes.** Pour présenter une équipe, on ne récite
  pas « X a écrit ça, Y a fait ça ». On dit qu'on est quatre, ce qui nous
  réunit, et éventuellement une phrase sur la répartition en une seule
  respiration. Les prénoms et rôles vont à l'écran.
- **Pas de contexte scolaire non demandé.** On ne dit pas « nous sommes
  étudiants en première année » sauf si le format l'impose. Le spectateur
  s'inscrit à un cours, pas à une promo.
- **Concret avant abstrait.** Une situation vécue (« vous cliquez, rien ne
  répond pendant trente secondes ») avant le concept (« la latence »).
- **Les listes se disent en phrases.** Trois éléments maximum à l'oral, reliés
  par du sens, pas par des numéros. Au-delà, c'est une incrustation à
  l'écran et on n'en dit que l'essentiel.
- **Les contractions et les tournures orales sont permises** : « ça », « on »,
  « c'est », « pas besoin de ». Le vouvoiement reste.
- **Une seule question rhétorique par script**, au maximum, et on y répond
  dans la phrase suivante.
- **Finir sur une action** : ce que le spectateur fait juste après.
- **Montrer avant d'expliquer.** On fait apparaître le phénomène à l'écran
  (la requête qui bloque, l'agent qui obéit à l'injection), puis on explique.

## Parler comme on montre

On écrit à la voix de la personne qui tourne, à partir d'un enregistrement
d'elle et d'exemples, pas à partir de fréquences de mots. Ne pas viser un
nombre de connecteurs, une longueur de phrase moyenne ou des « d'accord ? » :
un tic ajouté pour atteindre un chiffre s'entend tout de suite.

- Chaque phrase se rattache à ce qui est à l'écran au moment où on la dit.
- Un concept par vidéo, défini au moment où il apparaît à l'écran.
- L'intervenant donne son avis et ce qu'il recommande, avec la raison. L'avis
  vient de lui : une opinion ou un souvenir proposé par le rédacteur est signalé
  dans la PR, pour qu'il le garde ou le retire.

### Autre intervenant que Quentin

La voix de Quentin n'est pas celle de Kaan, Timothé ou Erwin. Avant d'écrire
pour l'un d'eux, lui demander un vocal technique de 3 à 5 minutes (il explique
un de ses projets, écran ouvert) et en tirer son profil, sur le modèle
ci-dessous.

### Profil de voix : Quentin

- Il dit ce qu'il fait en le faisant, à la première personne : « je vais dans
  le dossier », « je vois que… », « je lance un clic ».
- Son connecteur naturel est « donc ». Viennent ensuite « ensuite », « après »
  et « là ».
- Il explique d'abord, puis nomme le terme : « …on appelle ça du tool
  calling ».
- Il donne son avis avec son contexte : « aujourd'hui on a de meilleures
  solutions, parce que… ».
- Il annonce le plan à l'ouverture. Une question suivie de sa réponse lui va.
- Une analogie de temps en temps, et des diminutifs (« une petite manip »).
- Le cours garde le « vous ».

À ne pas écrire pour lui :

- « en fait », « entre guillemets » ;
- « du coup », « enfin… pardon », « tout ce qui est », les reprises en milieu de
  phrase ;
- « Alors voilà », « regardez », « Bon, », « juste ici ».

### Exemples validés par Quentin

Extraits de son script sur le délai d'un appel d'IA
(`cours/01-architecture-et-ia/videos/s1-2-timeout-reel.md`).

Poser le décor, devant l'arborescence :

> Donc je suis dans le dossier etude. Dedans, on a l'appli de notes, nginx
> devant, PHP derrière avec huit processus, et un petit service qui joue le
> rôle du fournisseur d'IA. Son seul travail, c'est de répondre lentement.

Lire un résultat et donner son avis :

> Là, je vois cURL error 28, operation timed out, après trente secondes. Donc
> ce n'est pas PHP, c'est le client HTTP de Laravel qui a abandonné. Il a un
> délai de trente secondes par défaut, et personne ne l'a choisi. […]
> Franchement, c'est le genre de réglage qu'on ne va jamais regarder.

Finir :

> Donc on a trois délais, posés par trois couches différentes, et aucun n'a été
> choisi pour cet appel. Comment les régler correctement, on le verra en
> séance 3.

## Screencast et live coding

- Le code à l'écran est lisible (police 18 pt au moins, thème clair ou
  contrasté), une seule fenêtre à la fois.
- On dit ce qu'on fait avant de le taper (« on ajoute un délai au client
  HTTP »), puis pourquoi, pas chaque caractère.
- Une erreur en direct se garde si elle apprend quelque chose : on lit le
  message, on explique la cause, on corrige.
- Une correction commence par « Si vous n'avez pas encore essayé, mettez en
  pause » et montre d'abord le raisonnement, puis le code.
- Le script indique les actions entre crochets : `[Code : ajouter
  ->timeout(10)]`, `[Terminal : php artisan test]`.

## Test obligatoire avant de livrer

Relire le script à voix haute, en entier, en chronométrant. Toute phrase où
l'on bute est réécrite. Si la durée dépasse la cible, couper des phrases
entières, pas des mots.

## Format du fichier

```markdown
# Vidéo : Titre

- Durée cible : X min (limite FYC : ...)
- Intervenant : ...
- Format : plan fixe, face caméra, incrustations entre crochets
- Mots : N (140 mots par minute)

## Script

[Écran : ...]

Texte parlé, un paragraphe par respiration longue.

## Plan de montage

| Temps | Plan | Écran |
|---|---|---|

Sous-titres : mots à vérifier dans la transcription automatique.
```

Les crochets `[Écran : ...]` ne se lisent pas. Ils indiquent au monteur ce
qui apparaît.

## Ce que le skill ne fait pas

Tourner, monter, sous-titrer. Il livre un texte qu'une personne peut dire
d'une traite, et un plan pour le monteur.
