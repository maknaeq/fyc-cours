---
name: script-video
description: Écrit ou réécrit le script d'une vidéo du cours (présentation, pré-requis, intro de séquence, correction, conclusion) en langage parlé, avec plan de montage et minutage. Usage : /script-video <fichier.md> ou /script-video "sujet"
---

# Script de vidéo

Un script se dit à voix haute, face caméra, par une personne qui parle à une
autre. Il ne se lit pas. Tout ce qui suit découle de ça.

## Avant d'écrire

1. Lire `charte/regles-redaction.md` et le script existant s'il y en a un.
2. Fixer : qui parle, à qui, le type de vidéo (résumé, notion, démonstration,
   correction), la mise en scène (animations ou écran réel, voir « Animations ou
   écran réel »), et la seule chose que le spectateur doit retenir à la fin.
   Pour un résumé, lire en entier les textes résumés.
3. Ne pas écrire pour tenir une durée. Couper une explication ou un lien entre
   deux idées pour gagner du temps donne un mauvais script. Seules limites : 8 min
   par vidéo, 3 min pour la présentation du cours (FYC). La durée s'estime
   après coup avec `scripts/duree_video.py` (voir « Estimer la durée »),
   jamais de tête. Ce n'est pas un quota de mots à remplir.
4. Une idée par vidéo. Une correction ou une démo qui dépasse 8 min se découpe
   en 2 ou 3 vidéos, chacune avec son titre.

## Règles du parlé

- **On parle à quelqu'un.** « Vous » dès la première phrase pour s'adresser à
  lui (« mettez en pause », « lancez-le vous-même »), « on » pour ce qu'on
  observe ensemble à l'écran. Le spectateur est seul devant son écran, on s'adresse à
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

## Donner le contexte

Le spectateur n'a pas lu les documents et ne voit pas le plan du rédacteur.

- Dès l'ouverture, dire à quoi sert la vidéo et ce qu'on y trouve. Ne pas
  commencer par ce qu'elle n'apporte pas.
- Avant une action ou un changement d'écran, dire dans quel but. « Dans le
  terminal » seul ne dit rien ; « dans le terminal, il faut télécharger le
  modèle utilisé dans les TP » donne la raison.
- **L'intervenant est le prof.** Il explique un cours qu'il a écrit, il ne
  commente pas un document. Il donne l'information directement : « vous allez
  installer trois outils », pas « le guide vous fait installer trois outils ».
  À éviter aussi : « le guide parle de », « à la fin du guide », « la page
  d'accueil donne ».
- Renvoyer à une fiche du cours seulement quand le spectateur doit l'ouvrir :
  des commandes à copier, un test à faire, des ressources à consulter. On ne
  dicte pas une commande compliquée, on dit à quoi elle sert et où la trouver.
- Le spectateur est développeur : garder les mots du métier (« logs », « tags »),
  pas une traduction que personne n'emploie (« journal », « étiquettes »).
- Nommer ce qu'on compte : « trois outils à installer », pas « il y a trois
  choses ».
- Relier chaque paragraphe au précédent : le spectateur sait toujours où il en
  est et pourquoi on change de sujet.

### Vidéo de résumé

Elle remplace la lecture pour ceux qui n'ont pas envie de lire, et elle le dit
dès l'ouverture. Les autres vidéos s'arrêtent sur une notion ou un TP ; celle-ci
donne l'essentiel d'un chapitre.

- L'intervenant incarne le chapitre : la vidéo est le chapitre, en version
  courte et parlée. Elle ne décrit pas les textes, elle en donne le contenu.
- Suivre l'ordre du chapitre. Pour chaque partie : l'essentiel, à quoi ça sert,
  ce que le spectateur doit faire.
- Résumer l'ensemble du texte, pas un seul détail choisi dedans.
- Pas de TP déroulé pas à pas : une animation peut montrer une commande
  importante, la voix dit à quoi elle sert et renvoie à la fiche pour le reste.
- Finir par ce qui doit être fait ou acquis avant la suite.

Exemple : `cours/00-presentation/videos/resume-chapitre-00.md`.

## Animations ou écran réel

La mise en scène dépend du type de vidéo et s'indique dans la ligne « Format »
du script :

- vidéo pratique (démonstration, TP, correction de code) : écran réel ;
- vidéo explicative ou théorique (résumé, notion, introduction, conclusion) :
  animations. L'écran réel y est rare.

Demander à l'intervenant seulement si le type de la vidéo n'est pas clair.

**Écran réel** : l'intervenant contrôle son ordinateur pendant la prise. Il
peut dire ce qu'il fait en le faisant (« je lance un clic »), en donnant le but.

**Animations** : l'intervenant est en facecam et ne contrôle pas son ordinateur.
Le terminal, le code et les documents sont ajoutés au montage, à côté de lui ou
derrière lui. La voix explique ce qu'il faut faire ou ce qui se passe, et
l'animation l'illustre au même moment. Dans ce cas :

- Ne pas lui faire dire une action qu'il n'exécute pas : « je suis dans le
  dossier », « je passe dans le terminal », « j'ouvre le fichier ».
- Pour une action du spectateur : « dans le terminal, il faut lancer… »,
  « vous installez… ».
- Pour un phénomène à observer : « quand on lance un clic, au bout de trente
  secondes, on a une erreur 500 ».
- Pour du code : « dans le contrôleur, la méthode summarize lit d'abord… ».
- « Je » reste pour ce qui vient vraiment de lui : un avis, un conseil, une
  expérience.
- La phrase se comprend sans l'image : elle dit où on est et dans quel but.

| Écran réel seulement | Avec des animations |
|---|---|
| Je lance le téléchargement du modèle dans le terminal. | Dans le terminal, il faut lancer cette commande pour télécharger le modèle. |
| Je vais dans NoteController, dans la méthode summarize. | Dans NoteController, c'est la méthode summarize qui appelle l'IA. |
| Je règle nginx sur vingt secondes et je relance le même clic. | Si on règle nginx sur vingt secondes et qu'on refait le même clic, on a une erreur 504. |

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

- Il parle à la première personne pour donner son avis ou un conseil. Quand il
  contrôle vraiment son écran, il dit aussi ce qu'il fait en le faisant :
  « je vais dans le dossier », « je lance un clic ».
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

Ouvrir une vidéo de résumé (`cours/00-presentation/videos/resume-chapitre-00.md`) :

> Cette vidéo résume le chapitre 00. Si vous avez la flemme de tout lire, elle
> est faite pour vous. Dans les autres vidéos du cours, on s'arrête sur une
> notion ou on travaille sur un TP. Ici, je vous donne juste l'essentiel :
> comment le cours va se passer, et ce que vous devez avoir fait avant de
> commencer la séance 1.

Expliquer une différence, puis finir sur une action
(`cours/05-mise-en-production/videos/s5-3-correction-cas-pratique-partie-1.md`) :

> C'est la B. Pourtant, les deux parlent du même code. La version A décrit :
> elle dit ce qui existe. La version B justifie : elle dit ce que vous avez
> refusé, et pourquoi. Avec elle, le responsable peut être d'accord ou pas,
> parce qu'il voit votre argument.

> Avant de passer à la suite, reprenez vos trois premières rubriques. Vérifiez
> que chacune a un choix, une vraie alternative et une raison appuyée sur un
> fait, et complétez ce qui manque.

## Code et terminal à l'écran

- Le code à l'écran est lisible (police 18 pt au moins, thème clair ou
  contrasté), une seule fenêtre à la fois.
- La voix dit le but de la commande ou du code, puis pourquoi, pas chaque
  caractère. Elle ne lit pas la commande en entier : l'animation la montre.
- Une erreur se montre si elle apprend quelque chose : on lit le message, on
  explique la cause, on corrige.
- Les commandes et les sorties montrées viennent du cours ou d'une exécution
  réelle, jamais inventées.
- Une correction commence par « Si vous n'avez pas encore essayé, mettez en
  pause » et montre d'abord le raisonnement, puis le code.
- Le script décrit ce qui est montré entre crochets. Écran réel : `[Terminal :
  php artisan test]`. Animations : `[Animation, code : ajout de
  ->timeout(10)]`, `[Animation, terminal : php artisan test, puis sa sortie]`.

## Test obligatoire avant de livrer

Relire le script à voix haute, en entier, en chronométrant. Toute phrase où
l'on bute est réécrite. Si la vidéo dépasse la limite FYC, la découper ou
retirer une idée entière, sans toucher aux explications de celles qui restent.

## Estimer la durée

Une fois le texte écrit, lancer :

```bash
scripts/duree_video.py cours/NN-slug/videos/fichier.md
```

- Reporter le résultat et sa fourchette dans l'en-tête du script. Le calcul part
  des vidéos déjà montées de l'intervenant (`--debits` affiche les débits). Ne
  pas utiliser 110, 125 ou 140 mots par minute : ces valeurs donnaient des durées
  trop longues de 60 à 100 %.
- Les pauses s'écrivent en chiffres entre crochets, `[Pause de 6 secondes]`,
  pour être comptées.
- Une démonstration avec des silences non écrits dure plus longtemps que
  l'estimation (18 % de plus pour la vidéo sur le recall) : le dire dans
  l'en-tête.
- Si l'estimation est loin de la durée prévue au budget, le signaler dans la PR.
  Ne pas rallonger le texte pour l'atteindre.
- Après le montage, ajouter la durée réelle dans `scripts/durees-videos.csv` et
  dans `livrables/budget-video.md`. L'estimation suivante en tient compte.

## Format du fichier

```markdown
# Vidéo : Titre

- Durée estimée : environ X:XX, de X:XX à X:XX (`scripts/duree_video.py`, limite FYC : 8 min)
- Intervenant : ...
- Format : écran réel, ou facecam et animations
- Mots : N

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
