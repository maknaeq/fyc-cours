# Vidéo : Correction du cas pratique, partie 2

- Durée cible : 7 min (budget dans `livrables/budget-video.md`, limite FYC : 8 min par vidéo). Le script fait 4 min 38 au débit de référence de 145 mots par minute (4 min 48 à 140), pauses comprises. À chronométrer au débit réel de l'intervenant.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Ton de quelqu'un qui corrige en direct et dit ce qu'il voit (voir la compétence `script-video`, section « Parler comme on montre »).
- Format : screencast de la fiche de référence (document Word ou PDF) et de la grille, police 18 pt au moins, une seule fenêtre à la fois. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 671 (140 mots par minute)
- Place dans le parcours : séquence S5.3, juste après la partie 1. L'apprenant a vu les rubriques 1 à 3 et sait lire la grille. Il corrige les rubriques 4 à 6 de sa fiche, s'évalue, puis passe le test final.
- Ce que le spectateur doit retenir : un coût se donne avec ses hypothèses et la date de son prix ; la sécurité d'un agent se borne avec du code, pas avec une consigne ; la chaîne de déploiement suit une propriété de l'agent (le non-déterminisme).
- Sources : `cours/05-mise-en-production/cas-pratique.md` (fiche de référence commentée, grille, erreurs fréquentes) ; corrigé de l'exercice 3 du chapitre 02 (`exercices.md`) pour les mesures de recall ; entrée Mistral de `livrables/bibliographie.md` pour les prix. Règle de deux : séquence S4.2.

## À faire au tournage

- Ouvrir la rubrique 4 de la fiche de référence, avec le calcul du coût à l'écran ligne par ligne. Le calcul vient de `cas-pratique.md` : 1 680 requêtes, 3 appels, 3 000 tokens en entrée, 300 en sortie, 0,15 $ et 0,60 $ par million de tokens (documentation Mistral du 20/12/2026). **Relire les prix sur la page du modèle avant de tourner** : ils bougent.
- Le passage sur le Laravel AI SDK ne montre que ce que le chapitre 02 et la documentation du SDK établissent (plafond d'étapes `#[MaxSteps]`, délai `#[Timeout]`, événements). Avant de tourner, vérifier la version courante du SDK.
- L'article 50 de l'AI Act n'est cité que pour l'information de l'utilisateur ; ne pas citer de date.
- Si la prise dépasse la cible, couper en premier le passage sur le SDK.
- Non tourné ni chronométré à voix haute : à faire à la première prise.

## Script

[Écran : la fiche de référence, rubrique 4 ouverte]

Partie 2 de la correction, avec les rubriques 4, 5 et 6. Même règle qu'avant : si votre fiche n'est pas finie, mettez en pause, et revenez après.

[Écran : la rubrique 4, les trois niveaux de repli en incrustation : IA en ligne, IA locale, mode sans IA]

Rubrique 4, la résilience. Le choix : trois niveaux de repli. L'IA en ligne d'abord, puis l'IA locale, puis un mode sans IA qui retrouve quand même des notes par le plein texte. La création d'une tâche porte une clé d'idempotence. Chaque requête laisse une trace, avec ses tokens et son coût. L'alternative écartée, c'est un simple nouvel essai automatique sur toute erreur. La raison : sans limite, il aggrave une panne du fournisseur, et sans clé d'idempotence, il crée une tâche en double.

[Écran : le calcul du coût, ligne par ligne, avec les hypothèses à gauche]

Maintenant le coût, parce que c'est là que les fiches sont le plus souvent vagues. La fiche pose ses hypothèses. Huit personnes, dix requêtes par jour, vingt et un jours par mois : mille six cent quatre-vingts requêtes. Trois appels au modèle par requête, avec trois mille tokens en entrée et trois cents en sortie à chaque appel. Les prix viennent de la documentation de Mistral, relevés le vingt décembre. Quinze centimes de dollar le million de tokens en entrée, soixante centimes en sortie. Une requête coûte environ deux millièmes de dollar. Le mois, environ trois dollars vingt. Avec cinq appels au lieu de trois, on monte à cinq dollars trente.

[Écran : le chiffre « 3,20 $ » entouré, puis « hypothèses » et « prix daté » surlignés]

Le chiffre lui-même compte peu. Ce qui compte, c'est que le responsable puisse refaire le calcul avec ses propres hypothèses. Et que la trace de vos requêtes vous donne un jour le vrai nombre d'appels. Un coût sans hypothèses ne se discute pas.

[Écran : la rubrique 5, trois cases : « contenu non fiable », « données privées », « change un état »]

Rubrique 5, tests et sécurité. La fiche commence par nommer les trois propriétés de NoteFlow. Il lit du contenu non fiable : les notes. Il accède à des données privées : les notes de l'équipe. Et il peut changer un état, avec la création de tâche. Ces trois propriétés réunies, c'est ce que la règle de deux interdit de laisser sans validation humaine. Ensuite vient l'alternative écartée, et c'est une vraie tentation : écrire dans le prompt de ne pas obéir aux textes piégés.

[Écran : la suite de la rubrique 5, quatre garde-fous en liste]

Aucune défense par prompt n'est fiable à elle seule, c'est le point à retenir. La fiche borne donc l'impact avec du code. Les droits sont dans la requête SQL. L'action exacte est confirmée avant la création de la tâche. Le rendu n'a aucun canal vers l'extérieur. Et tout ça se teste sans modèle, avec la doublure, ce qui n'est pas possible pour une consigne dans un prompt.

[Écran : la rubrique 6, le schéma des deux étages de la chaîne : à chaque commit / planifié]

Rubrique 6, la mise en production. Le choix : une chaîne en deux étages. À chaque commit, les tests déterministes avec la doublure, sans clé ni réseau, qui bloquent. À côté, planifiée, la suite contre un vrai modèle, qui ne bloque pas mais qui alerte. L'alternative écartée : tout lancer à chaque commit. La raison : un vrai modèle ne répond pas pareil d'un essai à l'autre, et chaque exécution coûte. Un test qui échoue au hasard apprend à ignorer la chaîne. Et quand le fournisseur met son modèle à jour, c'est la suite planifiée qui le voit. La fiche ajoute une ligne sur l'article 50 de l'AI Act : les utilisateurs savent qu'ils parlent à un assistant IA.

[Écran : à gauche le code de l'application avec le plafond d'étapes, à droite la documentation du Laravel AI SDK]

Un dernier regard sur le Laravel AI SDK. Ce que vous avez écrit à la main, il le propose sous forme d'attributs et d'événements. Un plafond d'étapes, un délai d'attente, des événements émis pendant l'exécution. Mêmes pièces, rangées ailleurs. Votre fiche n'a pas à dire que l'un est meilleur. Elle doit dire pourquoi, pour NoteFlow, vous avez posé ces pièces vous-mêmes, et ce que vous gagneriez à les confier au SDK.

[Écran : la grille, puis la liste des trois erreurs fréquentes]

Pour vous noter, reprenez la grille. Trois points par rubrique, selon la plus basse des trois notes. Plus deux points si la fiche tient en deux pages et avoue une erreur. Trois fautes reviennent partout : décrire au lieu de justifier, l'alternative de façade, et le chiffre donné sans sa limite. Notez ce que vous changeriez dans votre fiche, puis passez au test final.

## Plan de montage

À recaler sur la première prise. Temps calculés à 140 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | la fiche de référence, rubrique 4 ouverte | 0:12 |
| 0:12 | la rubrique 4, les trois niveaux de repli en incrustation : IA en ligne, IA locale, mode sans IA | 0:48 |
| 0:48 | le calcul du coût, ligne par ligne, avec les hypothèses à gauche | 1:35 |
| 1:35 | le chiffre « 3,20 $ » entouré, puis « hypothèses » et « prix daté » surlignés | 1:54 |
| 1:54 | la rubrique 5, trois cases : « contenu non fiable », « données privées », « change un état » | 2:30 |
| 2:30 | la suite de la rubrique 5, quatre garde-fous en liste | 2:58 |
| 2:58 | la rubrique 6, le schéma des deux étages de la chaîne : à chaque commit / planifié | 3:49 |
| 3:49 | à gauche le code de l'application avec le plafond d'étapes, à droite la documentation du Laravel AI SDK | 4:20 |
| 4:20 | la grille, puis la liste des trois erreurs fréquentes | 4:47 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral », « idempotence » dans la transcription automatique.
