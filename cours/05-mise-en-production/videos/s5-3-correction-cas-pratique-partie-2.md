# Vidéo : Correction du cas pratique, partie 2

- Durée cible : 7 min (limite FYC : 8 min). Estimation pour ce texte : entre 4 min 50 et 6 min 09 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : screencast de la fiche de référence (document Word ou PDF) et de la grille, police 18 pt au moins, une seule fenêtre à la fois. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 677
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

On reprend la correction avec les rubriques 4, 5 et 6. Comme avant, si votre fiche n'est pas finie, mettez en pause et revenez après.

[Écran : la rubrique 4, les trois niveaux de repli en incrustation : IA en ligne, IA locale, mode sans IA]

Rubrique 4 : la résilience. La fiche choisit trois niveaux de repli. D'abord l'IA en ligne, ensuite l'IA locale, et après un mode sans IA, qui retrouve quand même des notes par le plein texte. La création d'une tâche porte une clé d'idempotence, donc la rejouer ne la crée pas deux fois. Et chaque requête laisse une trace, avec ses tokens et son coût. L'alternative écartée, c'est de réessayer automatiquement sur toute erreur. Sans limite, ça aggrave une panne du fournisseur, et sans cette clé, ça crée une tâche en double.

[Écran : le calcul du coût, ligne par ligne, avec les hypothèses à gauche]

Ensuite, le coût, et c'est là que je vois le plus de risque de rester vague. La fiche pose ses hypothèses. Huit personnes, dix requêtes par jour, vingt et un jours par mois, donc mille six cent quatre-vingts requêtes. Trois appels au modèle par requête, avec trois mille tokens en entrée et trois cents en sortie à chaque appel. Les prix viennent de la documentation de Mistral, relevés le vingt décembre : quinze centimes de dollar le million de tokens en entrée, soixante centimes en sortie. Ça fait environ deux millièmes de dollar par requête, et trois dollars vingt par mois. Avec cinq appels au lieu de trois, on monte à cinq dollars trente.

[Écran : le chiffre « 3,20 $ » entouré, puis « hypothèses » et « prix daté » surlignés]

Le chiffre tout seul, je pense qu'il compte peu. Ce qui compte, c'est que votre responsable puisse refaire le calcul avec ses hypothèses à lui. Et après, les traces vous donneront le vrai nombre d'appels.

[Écran : la rubrique 5, trois cases : « contenu non fiable », « données privées », « change un état »]

Rubrique 5 : tests et sécurité. La fiche commence par nommer trois choses sur NoteFlow. Il lit du contenu qu'on ne maîtrise pas, les notes. Il accède à des données privées, les notes de l'équipe. Et il peut changer quelque chose, en créant une tâche. Quand on a les trois, la règle de deux dit qu'on ne laisse pas l'agent agir sans validation humaine. L'alternative écartée est tentante : écrire dans le prompt de ne pas obéir aux textes piégés.

[Écran : la suite de la rubrique 5, quatre garde-fous en liste]

Le problème, c'est qu'aucune défense par prompt n'est fiable à elle seule. Donc la fiche limite les dégâts avec du code. Les droits sont dans la requête SQL. L'utilisateur confirme l'action exacte avant la création de la tâche. Et l'affichage n'a aucun moyen d'envoyer des données vers l'extérieur. Tout ça, on le teste sans modèle, avec la doublure. Une consigne dans un prompt, on ne peut pas la tester comme ça.

[Écran : la rubrique 6, le schéma des deux étages de la chaîne : à chaque commit / planifié]

Rubrique 6 : la mise en production. La fiche choisit une chaîne en deux étages. À chaque commit, les tests avec la doublure, sans clé ni réseau, et ils bloquent. À côté, à heure fixe, la suite contre un vrai modèle, qui ne bloque pas mais qui alerte. Pourquoi ne pas tout lancer à chaque commit ? Parce qu'un vrai modèle ne répond pas pareil d'un essai à l'autre, et que chaque exécution coûte. Un test qui échoue au hasard, on finit par l'ignorer. Et quand le fournisseur met son modèle à jour, c'est la suite planifiée qui le voit. La fiche ajoute une ligne sur l'article 50 de l'AI Act : les utilisateurs savent qu'ils parlent à un assistant IA.

[Écran : à gauche le code de l'application avec le plafond d'étapes, à droite la documentation du Laravel AI SDK]

Après, je mets à côté le Laravel AI SDK. Ce que vous avez écrit à la main, il le propose avec des attributs et des événements : un plafond d'étapes, un délai d'attente, des événements pendant l'exécution. Ce sont les mêmes pièces, rangées ailleurs. Votre fiche n'a pas à dire lequel est le meilleur. Elle doit dire pourquoi, sur NoteFlow, vous avez écrit ces pièces vous-mêmes, et ce que vous gagneriez à les confier au SDK.

[Écran : la grille, puis la liste des trois erreurs fréquentes]

Pour vous noter, reprenez la grille. Trois points par rubrique, avec la plus basse des trois notes, et deux points en plus si la fiche tient en deux pages et reconnaît une erreur. Les trois fautes à chercher : décrire au lieu de justifier, l'alternative de façade, et un chiffre donné sans sa limite. Notez ce que vous changeriez, puis passez au test final.

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | la fiche de référence, rubrique 4 ouverte | 0:14 |
| 0:14 | la rubrique 4, les trois niveaux de repli en incrustation : IA en ligne, IA locale, mode sans IA | 1:03 |
| 1:03 | le calcul du coût, ligne par ligne, avec les hypothèses à gauche | 2:05 |
| 2:05 | le chiffre « 3,20 $ » entouré, puis « hypothèses » et « prix daté » surlignés | 2:25 |
| 2:25 | la rubrique 5, trois cases : « contenu non fiable », « données privées », « change un état » | 3:08 |
| 3:08 | la suite de la rubrique 5, quatre garde-fous en liste | 3:47 |
| 3:47 | la rubrique 6, le schéma des deux étages de la chaîne : à chaque commit / planifié | 4:53 |
| 4:53 | à gauche le code de l'application avec le plafond d'étapes, à droite la documentation du Laravel AI SDK | 5:34 |
| 5:34 | la grille, puis la liste des trois erreurs fréquentes | 6:09 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral », « idempotence » dans la transcription automatique.
