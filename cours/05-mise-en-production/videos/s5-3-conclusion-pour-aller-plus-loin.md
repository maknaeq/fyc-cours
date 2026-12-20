# Vidéo : Conclusion « pour aller plus loin »

- Durée cible : 8 min (budget dans `livrables/budget-video.md`, limite FYC : 8 min par vidéo). Le script fait 4 min 47 au débit de référence de 145 mots par minute (4 min 57 à 140), pauses comprises. À chronométrer au débit réel de l'intervenant.
- Intervenant : Quentin Bauduin. Face caméra pour l'ouverture et la clôture, voix sur écran pour les quatre cartes. Ton d'une conclusion posée, sans slogan (voir la compétence `script-video`).
- Format : plan fixe face caméra pour les deux extrémités, diapositives pour le milieu. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 694 (140 mots par minute)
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

Vous avez fini le cours. Avant de vous laisser, je voudrais revenir sur une seule idée, parce que tout le reste en découle. Un agent IA s'isole comme n'importe quelle dépendance technique, derrière un port, avec des adaptateurs. Mais son comportement, lui, ne se laisse pas isoler. C'est ça qui oblige à changer la façon dont on teste, dont on observe et dont on sécurise.

[Écran : trois colonnes « Architecture », « Framework », « Modèle », qui se remplissent au fil de la voix]

Pour le voir, reprenons ce que vous avez fait, en le classant selon d'où ça vient. Une partie vient de l'architecture, et elle ne dépend pas de l'IA. Le port et les adaptateurs, les couches, le délai d'attente de chaque appel distant, la file et l'idempotence. Vous les auriez appliqués à un service de paiement. Une deuxième partie vient du framework : les attributs, les événements, la manière dont Laravel ou Spring organisent les outils. Ça change de syntaxe d'un langage à l'autre, et ce n'est pas là qu'est la difficulté.

[Écran : la colonne « Modèle » en surbrillance, trois lignes : tests, coût, injection]

La difficulté vient de la troisième colonne, le modèle. Il ne répond pas pareil d'un essai à l'autre. Donc un test devient un taux sur plusieurs essais, pas un vrai ou faux. Il coûte à chaque appel, donc on mesure le coût par requête avec une trace. Et il lit du texte non fiable. Donc on borne ce qu'il peut faire avec du code, au lieu de lui demander gentiment de ne pas obéir. Si vous ne gardez qu'une chose du cours, gardez cette répartition. Ce que vous maîtrisiez déjà, ce que le framework vous donne, et ce que le modèle change.

[Écran : titre « Pour aller plus loin », quatre cartes alignées]

Maintenant, pour aller plus loin, quatre sujets qu'on n'a fait qu'effleurer. Je les prends dans l'ordre où vous risquez de les rencontrer.

[Écran : la carte « MCP », le schéma hôte, client, serveur]

Le premier, c'est MCP, le Model Context Protocol. C'est un protocole qui standardise la façon dont un agent découvre et appelle des outils exposés par des serveurs. Ne le confondez pas avec le tool calling. À la fin, le modèle fait toujours du tool calling, comme vous l'avez écrit en séance 2. MCP, lui, règle d'où viennent les outils. Laravel et Spring AI savent l'exposer et le consommer. Il apporte la découverte dynamique, au prix d'une complexité de plus. Et la spécification change vite : relisez sa version en vigueur avant de vous y mettre.

[Écran : la carte « Plusieurs agents », deux schémas : un agent seul, un agent chef et des sous-agents]

Le deuxième, ce sont les systèmes à plusieurs agents. Le réflexe est d'en vouloir beaucoup. La recommandation d'OpenAI va dans l'autre sens : commencer par un agent unique, qu'on outille. N'en ajouter d'autres que s'il le faut. Anthropic, de son côté, a mesuré sur son système de recherche qu'un agent consomme environ quatre fois plus de tokens qu'un échange simple. Un système à plusieurs agents en consomme environ quinze fois plus. Ça ne se justifie que pour des tâches qui valent ce prix, comme une recherche qu'on peut mener en parallèle.

[Écran : la carte « IA-juge », une colonne « assertion de code » et une colonne « juge »]

Le troisième, c'est l'IA-juge : faire noter les réponses d'un modèle par un autre modèle. C'est tentant dès qu'un texte est trop libre pour une assertion. Les travaux de Zheng et de ses collègues montrent que ça peut s'approcher du jugement humain. Mais avec des biais connus, par exemple selon la position de la réponse ou sa longueur. La règle : commencer par des assertions de code partout où c'est possible. Ne confier un jugement à un modèle qu'après l'avoir comparé à des notes humaines.

[Écran : la carte « CaMeL », deux barres : 77 % et 84 %]

Le quatrième, CaMeL, est un travail de recherche de Google DeepMind sur l'injection de prompt. L'idée : séparer le programme que l'agent doit suivre des données qu'il lit. Ainsi, un texte piégé ne peut jamais changer le déroulement. Sur le banc d'essai AgentDojo, il résout soixante-dix-sept pour cent des tâches avec une sécurité prouvée, contre quatre-vingt-quatre pour cent sans défense. C'est un horizon, pas une recette à appliquer en quinze heures. Mais il dit où va la sécurité des agents : vers des garanties du code, pas vers de meilleures consignes.

[Écran : retour sur la liste des cinq séances, puis le dossier de dépôt de la fiche]

Voilà. Si vous voulez continuer, choisissez un seul de ces quatre sujets, et essayez-le sur NoteFlow, à petite échelle. Un petit serveur MCP avec l'outil de recherche, par exemple. Vous avez maintenant le port, les mesures et les tests pour savoir si ça change quelque chose. Merci d'avoir suivi le cours jusqu'ici.

## Plan de montage

À recaler sur la première prise. Temps calculés à 140 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | face caméra, ou voix sur la page d'accueil du cours, les cinq séances en liste | 0:27 |
| 0:27 | trois colonnes « Architecture », « Framework », « Modèle », qui se remplissent au fil de la voix | 1:06 |
| 1:06 | la colonne « Modèle » en surbrillance, trois lignes : tests, coût, injection | 1:50 |
| 1:50 | titre « Pour aller plus loin », quatre cartes alignées | 2:00 |
| 2:00 | la carte « MCP », le schéma hôte, client, serveur | 2:40 |
| 2:40 | la carte « Plusieurs agents », deux schémas : un agent seul, un agent chef et des sous-agents | 3:19 |
| 3:19 | la carte « IA-juge », une colonne « assertion de code » et une colonne « juge » | 3:56 |
| 3:56 | la carte « CaMeL », deux barres : 77 % et 84 % | 4:35 |
| 4:35 | retour sur la liste des cinq séances, puis le dossier de dépôt de la fiche | 4:57 |

Sous-titres : vérifier « NoteFlow », « LlmPort », « recall@5 », « Mistral », « idempotence » dans la transcription automatique.
