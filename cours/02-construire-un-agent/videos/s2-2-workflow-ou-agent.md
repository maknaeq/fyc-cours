# Vidéo : Workflow ou agent, qui décide de la suite ?

- Durée estimée : environ 2 min (ticket : 2 min 30, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design à partir du schéma `assets/workflow-agent.png`
- Mots : 281
- Place dans le parcours : S2.2, avec la section 2.1 du support, après la vidéo sur la boucle
- Issue : FYC-143
- À retenir : si on peut écrire les étapes à l'avance, on fait un workflow
- Sources : section 2.1 du chapitre 02 ; Anthropic, Building effective agents (dans la bibliographie)

## Script

[Écran : Animation : le titre « Workflow ou agent ? », puis une liste de comptes-rendus de réunion dans NoteFlow]

Chaque soir, NoteFlow relit les comptes-rendus de réunion de la journée. Il doit trouver les actions décidées, vérifier qu'elles n'ont pas déjà une tâche, et proposer les tâches qui manquent. On peut construire ça de deux façons.

[Écran : Ligne du haut du schéma : le bloc « Workflow, le code décide », puis les trois étapes une par une]

La première, c'est d'écrire ces trois étapes dans le code. Étape 1, le modèle lit le compte-rendu et en sort les actions. Étape 2, le code cherche si une tâche existe déjà. Étape 3, le code propose celles qui manquent.

[Écran : Les trois étapes prennent les noms « Extraire les actions », « Chercher les tâches », « Proposer ». Une icône modèle apparaît sur la première seulement]

Le modèle est appelé une seule fois par compte-rendu, à la première étape. L'ordre ne change jamais, parce que c'est vous qui l'avez écrit. On appelle ça un workflow.

[Écran : La question « Qui s'occupe de l'export PDF, et est-ce qu'on a une tâche pour ça ? » s'affiche]

Maintenant, un utilisateur pose cette question. Est-ce qu'une recherche dans les notes suffit ? Est-ce qu'il en faut trois ? Est-ce qu'il faut regarder les tâches ? Vous ne le savez pas quand vous écrivez le code.

[Écran : Ligne du bas du schéma : « Agent, le modèle décide », les flèches « choisit » et « résultat » tournent deux fois entre Modèle et Outils]

La deuxième façon, c'est de donner les outils au modèle. Il en choisit un, il lit le résultat, et il décide de la suite. C'est un agent. Le code vérifie toujours chaque appel et fixe les limites, mais c'est le modèle qui choisit l'étape suivante.

[Écran : Les deux lignes du schéma ensemble. La question « Qui choisit l'étape suivante ? » au milieu]

Pour savoir dans quel cas vous êtes, regardez qui choisit l'étape suivante. Si c'est votre code, c'est un workflow. Si c'est le modèle, c'est un agent.

[Écran : Sur la ligne Agent, trois étiquettes apparaissent : « peut se tromper », « coûte un appel », « à tester »]

L'agent a l'air plus simple, puisqu'on n'a pas à écrire les étapes. Mais chaque étape laissée au modèle est une étape où il peut se tromper, qui coûte un appel, et qu'il faudra tester.

[Écran : Carton : « Pouvez-vous écrire les étapes à l'avance ? Oui : workflow. Non : agent. »]

Donc commencez par vous demander si vous pouvez écrire les étapes à l'avance. Si oui, faites un workflow. Sinon, prenez un agent.

[Écran : Carton : « Support S2.2, section 2.1 : mini-exercice »]

Pour vérifier, faites le mini-exercice de la section 2.1, il prend deux minutes.

## Plan de montage

| Temps | Écran |
|---|---|
| 0:00 | Animation : le titre « Workflow ou agent ? », puis une liste de comptes-rendus de réunion dans NoteFlow |
| 0:14 | Ligne du haut du schéma : le bloc « Workflow, le code décide », puis les trois étapes une par une |
| 0:29 | Les trois étapes prennent les noms « Extraire les actions », « Chercher les tâches », « Proposer ». Une icône modèle apparaît sur la première seulement |
| 0:40 | La question « Qui s'occupe de l'export PDF, et est-ce qu'on a une tâche pour ça ? » s'affiche |
| 0:53 | Ligne du bas du schéma : « Agent, le modèle décide », les flèches « choisit » et « résultat » tournent deux fois entre Modèle et Outils |
| 1:10 | Les deux lignes du schéma ensemble. La question « Qui choisit l'étape suivante ? » au milieu |
| 1:20 | Sur la ligne Agent, trois étiquettes apparaissent : « peut se tromper », « coûte un appel », « à tester » |
| 1:33 | Carton : « Pouvez-vous écrire les étapes à l'avance ? Oui : workflow. Non : agent. » |
| 1:42 | Carton : « Support S2.2, section 2.1 : mini-exercice » |

Sous-titres : vérifier « workflow » et « NoteFlow ».
