# Vidéo : Conclusion « pour aller plus loin »

- Durée cible : 8 min (limite FYC : 8 min). Estimation pour ce texte : entre 4 min 33 et 5 min 47 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : plan fixe face caméra pour les deux extrémités, diapositives pour le milieu. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 636
- Place dans le parcours : séquence S5.3, dernière ressource du cours, après le test final. L'apprenant a fini les cinq séances et rendu sa fiche. Il sait construire, tester et déployer un agent derrière un port. Il ne connaît pas MCP, les systèmes à plusieurs agents, l'IA-juge ni CaMeL. Après la vidéo, il choisit un sujet à essayer seul sur NoteFlow.
- Ce que le spectateur doit retenir : l'agent IA s'isole comme une dépendance technique, mais son comportement oblige à adapter tests, observabilité et sécurité ; et quatre sujets pour continuer (MCP, plusieurs agents, IA-juge, CaMeL).
- Sources : `livrables/bibliographie.md` : Schluntz et Zhang (2024) pour la distinction workflow et agent ; Model Context Protocol (2026) pour MCP ; Zheng et al. (2023) pour l'IA-juge ; entrées ajoutées par cette PR pour OpenAI (2025), Anthropic Engineering (2025) et Debenedetti et al. (2025, CaMeL). Chiffres dits à voix haute : 4 fois et 15 fois plus de tokens (Anthropic), 77 % contre 84 % de tâches résolues sur AgentDojo (CaMeL). Chaque chiffre est un résultat de la source citée, pas un ordre de grandeur général.

## À faire au tournage

- Les chiffres d'Anthropic (4 fois, 15 fois) et de CaMeL (77 %, 84 %) viennent des pages citées, relues le 20/12/2026. Les relire avant de tourner.
- MCP : la spécification change vite ; ouvrir la version en vigueur le jour du tournage et corriger la phrase si le protocole a changé de forme.
- Les « cartes » à l'écran sont des diapositives simples : un titre, un schéma de quelques boîtes (à construire par l'équipe, règle du projet).
- Si la prise dépasse la cible, couper en premier la carte « IA-juge ».
- Non tourné ni chronométré à voix haute : à faire à la première prise.

## Script

[Écran : face caméra, ou voix sur la page d'accueil du cours, les cinq séances en liste]

Vous êtes au bout du cours. Avant de finir, je reviens sur une idée, parce que le reste en découle. Un agent IA, on l'isole comme n'importe quelle dépendance technique, derrière un port, avec des adaptateurs. Mais son comportement, lui, on ne peut pas l'isoler. Donc il faut changer la façon de tester, d'observer et de sécuriser.

[Écran : trois colonnes « Architecture », « Framework », « Modèle », qui se remplissent au fil de la voix]

Pour le voir, je reprends ce que vous avez fait, et je le range selon d'où ça vient. Une partie vient de l'architecture, et elle ne dépend pas de l'IA : le port et les adaptateurs, les couches, le délai sur chaque appel distant, la file et l'idempotence. Vous auriez fait pareil avec un service de paiement. Une deuxième partie vient du framework : les attributs, les événements, la façon dont Laravel ou Spring organisent les outils. La syntaxe change, mais ce n'est pas là qu'est la difficulté.

[Écran : la colonne « Modèle » en surbrillance, trois lignes : tests, coût, injection]

La difficulté vient de la troisième colonne, le modèle. Il ne répond pas pareil d'un essai à l'autre, donc un test devient un taux de réussite sur plusieurs essais. Il coûte à chaque appel, donc on mesure le coût de chaque requête avec une trace. Et il lit du texte qu'on ne maîtrise pas, donc on borne ce qu'il peut faire avec du code. S'il y a une chose à garder, c'est ce tri : ce que vous saviez déjà faire, ce que le framework vous donne, et ce que le modèle change.

[Écran : titre « Pour aller plus loin », quatre cartes alignées]

Ensuite, pour aller plus loin, j'ai choisi quatre sujets qu'on a à peine touchés.

[Écran : la carte « MCP », le schéma hôte, client, serveur]

Le premier, c'est un protocole qui standardise la façon dont un agent découvre et appelle des outils exposés par des serveurs. On appelle ça MCP, le Model Context Protocol. Ce n'est pas la même chose que le tool calling : le modèle fait toujours du tool calling, comme en séance 2, et MCP règle d'où viennent les outils. Laravel et Spring AI savent l'exposer et le consommer. Ça ajoute de la complexité, et la spécification change vite, donc relisez la version du moment.

[Écran : la carte « Plusieurs agents », deux schémas : un agent seul, un agent chef et des sous-agents]

Le deuxième, ce sont les systèmes à plusieurs agents. On a vite envie d'en mettre partout. OpenAI recommande l'inverse : commencer avec un seul agent, lui donner des outils, et n'en ajouter que s'il le faut. Anthropic a mesuré, sur son système de recherche, qu'un agent consomme environ quatre fois plus de tokens qu'un échange simple, et un système à plusieurs agents environ quinze fois plus. Donc ça se justifie pour des tâches qui valent ce prix, comme une recherche qu'on peut mener en parallèle.

[Écran : la carte « IA-juge », une colonne « assertion de code » et une colonne « juge »]

Le troisième, c'est de faire noter les réponses d'un modèle par un autre modèle. On appelle ça une IA-juge. C'est tentant quand un texte est trop libre pour une assertion. Les travaux de Zheng et de ses collègues montrent que ça peut s'approcher du jugement humain, mais avec des biais, par exemple selon la position ou la longueur de la réponse. Moi, je commencerais par des assertions dans le code, et je comparerais le juge à des notes humaines avant de lui faire confiance.

[Écran : la carte « CaMeL », deux barres : 77 % et 84 %]

Le quatrième, c'est CaMeL, un travail de recherche de Google DeepMind sur l'injection de prompt. L'idée, c'est de séparer le programme que l'agent doit suivre des données qu'il lit, pour qu'un texte piégé ne change pas le déroulement. Sur le banc d'essai AgentDojo, il résout soixante-dix-sept pour cent des tâches avec une sécurité prouvée, contre quatre-vingt-quatre pour cent sans défense. Ce n'est pas une recette à appliquer demain, mais ça montre où ça va : des garanties dans le code plutôt que de meilleures consignes.

[Écran : retour sur la liste des cinq séances, puis le dossier de dépôt de la fiche]

Pour continuer, je vous conseille d'en choisir un seul, et de l'essayer en petit sur NoteFlow. Un petit serveur MCP avec l'outil de recherche, par exemple. Vous avez le port, les mesures et les tests pour savoir si ça change quelque chose. Merci d'avoir suivi le cours.

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | face caméra, ou voix sur la page d'accueil du cours, les cinq séances en liste | 0:31 |
| 0:31 | trois colonnes « Architecture », « Framework », « Modèle », qui se remplissent au fil de la voix | 1:19 |
| 1:19 | la colonne « Modèle » en surbrillance, trois lignes : tests, coût, injection | 2:10 |
| 2:10 | titre « Pour aller plus loin », quatre cartes alignées | 2:17 |
| 2:17 | la carte « MCP », le schéma hôte, client, serveur | 3:03 |
| 3:03 | la carte « Plusieurs agents », deux schémas : un agent seul, un agent chef et des sous-agents | 3:49 |
| 3:49 | la carte « IA-juge », une colonne « assertion de code » et une colonne « juge » | 4:35 |
| 4:35 | la carte « CaMeL », deux barres : 77 % et 84 % | 5:21 |
| 5:21 | retour sur la liste des cinq séances, puis le dossier de dépôt de la fiche | 5:47 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral », « idempotence » dans la transcription automatique.
