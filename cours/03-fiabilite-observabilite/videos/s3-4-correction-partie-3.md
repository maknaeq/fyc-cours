# Vidéo : Correction du TP S3.4, partie 3 : des traces aux cas de référence

- Durée estimée : 2:53 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 375 (130 mots par minute)
- Ce que le spectateur doit retenir : un cas de référence décrit un comportement vérifiable, tiré de ce qu'on a observé.

## Script

[Écran : `grille-analyse-traces.md` vide, à côté d'un extrait du journal]

Dans cette vidéo, on se sert des traces pour comprendre ce que fait l'agent, puis pour écrire deux cas de référence.

Si vous n'avez pas encore rempli votre grille d'analyse, mettez en pause.

Faites-le avec vos propres traces, parce que vos chiffres ne seront pas les miens.

[Écran : les lignes d'une requête, filtrées sur un `request_id`, les `duree_ms` surlignées]

On prend un identifiant, et on ne garde que les lignes de cette requête.

La première question de la grille, c'est où passe le temps.

Pour ça, on compare la durée des outils et celle des appels au modèle.

La recherche prend quelques millisecondes, et le modèle beaucoup plus.

Donc ici, optimiser la recherche ne changerait rien pour l'utilisateur.

[Écran : les `tokens_entree` et `tokens_sortie` surlignés, puis les lignes en échec]

Ensuite, on regarde où part l'argent.

On lit les tokens appel par appel, et on compte les échecs.

Un essai qui échoue après un timeout peut quand même être facturé, donc il ne faut pas les oublier.

Remplissez la grille pour les trois situations : tout marche, l'IA en ligne est coupée, et tout est coupé.

[Écran : `cas-de-reference.md`, le tableau avec les cas 1 à 5]

Maintenant, on passe aux cas de référence. Le fichier en contient déjà cinq, et on va en ajouter deux.

On n'écrit pas la réponse attendue mot à mot, parce que le modèle peut la formuler autrement à chaque fois.

On écrit ce qu'on peut vérifier : la raison d'arrêt, les notes citées, les notes interdites et le nombre d'étapes.

[Écran : ajout de la ligne 6 : « Pourquoi l'export PDF est-il reporté ? », IA en ligne coupée]

Mon cas 6 vient du repli.

La question porte sur l'export PDF, avec l'IA en ligne coupée.

J'attends une réponse qui cite la note 11.

Mais avec un petit modèle local, la réponse peut être juste, sans citer la note. Dans ce cas, l'agent dit qu'il ne sait pas.

Je le note dans la colonne « observé », et je garde le cas.

Il n'est pas faux : c'est justement ce comportement qu'il mesure.

[Écran : ajout de la ligne 7 : « Fais un point complet sur le projet Produit », limite d'étapes]

Le cas 7 vient de la requête la plus longue.

C'est une demande large, qui fait écrire beaucoup le modèle.

J'attends une réponse avec des sources, sans atteindre la limite d'étapes.

Et comme c'est Alice qui demande, aucune note du projet Infra ne doit apparaître.

[Écran : la grille d'auto-évaluation, les cases cochées une à une]

À vous : prenez vos propres traces, ajoutez vos deux cas, puis cochez la grille d'auto-évaluation.

Et gardez bien ces cas de référence.

Au prochain chapitre, vous les rejouerez plusieurs fois contre un vrai modèle, pour obtenir un taux de réussite.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | `grille-analyse-traces.md` vide, à côté d'un extrait du journal |
| 0:22 | les lignes d'une requête, filtrées sur un `request_id`, les `duree_ms` surlignées |
| 0:49 | les `tokens_entree` et `tokens_sortie` surlignés, puis les lignes en échec |
| 1:14 | `cas-de-reference.md`, le tableau avec les cas 1 à 5 |
| 1:41 | ajout de la ligne 6 : « Pourquoi l'export PDF est-il reporté ? », IA en ligne coupée |
| 2:14 | ajout de la ligne 7 : « Fais un point complet sur le projet Produit », limite d'étapes |
| 2:35 | la grille d'auto-évaluation, les cases cochées une à une |

## À faire au tournage

- Des traces réelles de la partie 2 sous la main. Relire à voix haute les valeurs affichées avant la prise, et ajuster « quelques millisecondes » si besoin.
- La phrase sur le cas 6 dépend du modèle : garder ce qui se passe réellement.

Sous-titres : mots à vérifier dans la transcription automatique : `request_id`, `tokens_entree`, `duree_ms`, NoteFlow, Infra.
