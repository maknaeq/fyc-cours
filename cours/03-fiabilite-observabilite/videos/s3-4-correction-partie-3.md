# Vidéo : Correction du TP S3.4, partie 3 : des traces aux cas de référence

- Durée estimée : 2:16 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 296 (130 mots par minute)
- Ce que le spectateur doit retenir : un cas de référence décrit un comportement vérifiable, tiré de ce qu'on a observé.

## Script

[Écran : `grille-analyse-traces.md` vide, à côté d'un extrait du journal]

On a des traces, on va s'en servir. Si vous n'avez pas rempli votre grille d'analyse, mettez en pause : vos chiffres ne seront pas les miens.

[Écran : les lignes d'une requête, filtrées sur un `request_id`, les `duree_ms` surlignées]

Je prends un identifiant et je ne garde que ses lignes. La première question de la grille, c'est où passe le temps. Comparez la durée des outils et celle des appels au modèle. La recherche prend quelques millisecondes, le modèle beaucoup plus. Optimiser la recherche ne changerait donc rien ici.

[Écran : les `tokens_entree` et `tokens_sortie` surlignés, puis les lignes en échec]

Ensuite, où part l'argent. On regarde les tokens appel par appel, et on compte les échecs. Un essai qui échoue après un timeout peut quand même être facturé. Remplissez la grille pour les trois situations : normale, en ligne coupée, tout coupé.

[Écran : `cas-de-reference.md`, le tableau avec les cas 1 à 5]

Maintenant les deux nouveaux cas. Le fichier en contient déjà cinq. On n'écrit pas la réponse attendue mot à mot, parce que le modèle ne répond jamais deux fois pareil. On écrit la raison d'arrêt, les notes citées, les notes interdites et le nombre d'étapes.

[Écran : ajout de la ligne 6 : « Pourquoi l'export PDF est-il reporté ? », IA en ligne coupée]

Mon cas 6 vient du repli. La question porte sur l'export PDF, avec l'IA en ligne coupée. J'attends une réponse qui cite la note 11. Avec le petit modèle local, il arrive qu'il réponde juste sans citer, et l'agent dit alors qu'il ne sait pas. Je le note dans la colonne observée. Le cas n'est pas faux, il mesure justement ça.

[Écran : ajout de la ligne 7 : « Fais un point complet sur le projet Produit », limite d'étapes]

Le cas 7 vient de la requête la plus longue. Une demande large, qui fait écrire beaucoup. J'attends une réponse avec des sources, sous la limite d'étapes, et jamais une note du projet Infra pour Alice.

[Écran : la grille d'auto-évaluation, les cases cochées une à une]

Prenez vos propres traces, ajoutez vos deux cas, puis passez la grille d'auto-évaluation. Gardez ces cas : au prochain chapitre, vous les rejouerez plusieurs fois contre un vrai modèle pour obtenir un taux de réussite.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | `grille-analyse-traces.md` vide, à côté d'un extrait du journal |
| 0:12 | les lignes d'une requête, filtrées sur un `request_id`, les `duree_ms` surlignées |
| 0:35 | les `tokens_entree` et `tokens_sortie` surlignés, puis les lignes en échec |
| 0:54 | `cas-de-reference.md`, le tableau avec les cas 1 à 5 |
| 1:15 | ajout de la ligne 6 : « Pourquoi l'export PDF est-il reporté ? », IA en ligne coupée |
| 1:43 | ajout de la ligne 7 : « Fais un point complet sur le projet Produit », limite d'étapes |
| 2:00 | la grille d'auto-évaluation, les cases cochées une à une |

## À faire au tournage

- Des traces réelles de la partie 2 sous la main. Relire à voix haute les valeurs affichées avant la prise, et ajuster « quelques millisecondes » si besoin.
- La phrase sur le cas 6 dépend du modèle : garder ce qui se passe réellement.

Sous-titres : mots à vérifier dans la transcription automatique : `request_id`, `tokens_entree`, `duree_ms`, NoteFlow, Infra.
