# Vidéo : Conclusion « pour aller plus loin »

- Durée estimée : entre 5:11 et 6:36 (140 à 110 mots par minute, pauses comprises ; limite FYC : 8 min), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, en facecam. Il ne contrôle pas son ordinateur pendant la prise.
- Format : facecam et animations ajoutées au montage, qui illustrent ce que dit la voix. Les indications entre crochets ne se lisent pas.
- Mots : 726
- Place dans le parcours : séquence S5.3, dernière ressource du cours, après le test final. L'apprenant a fini les cinq séances et rendu sa fiche. Il sait construire, tester et déployer un agent derrière un port. Il ne connaît pas MCP, les systèmes à plusieurs agents, l'IA-juge ni CaMeL. Après la vidéo, il choisit un sujet à essayer seul sur NoteFlow.
- Ce que le spectateur doit retenir : l'agent IA s'isole comme une dépendance technique, mais son comportement oblige à adapter tests, observabilité et sécurité ; et quatre sujets pour continuer (MCP, plusieurs agents, IA-juge, CaMeL).
- Sources : `livrables/bibliographie.md` : Schluntz et Zhang (2024) pour la distinction workflow et agent ; Model Context Protocol (2026) pour MCP ; Zheng et al. (2023) pour l'IA-juge ; entrées ajoutées par cette PR pour OpenAI (2025), Anthropic Engineering (2025) et Debenedetti et al. (2025, CaMeL). Chiffres dits à voix haute : 4 fois et 15 fois plus de tokens (Anthropic), 77 % contre 84 % de tâches résolues sur AgentDojo (CaMeL). Chaque chiffre est un résultat de la source citée, pas un ordre de grandeur général.

## Script

[Facecam]

Vous êtes arrivé au bout du cours, bravo. Dans cette dernière vidéo, je voudrais faire deux choses avec vous : revenir sur l'idée la plus importante à garder, et vous donner quatre sujets pour continuer si vous avez envie d'aller plus loin.

L'idée à garder, c'est qu'un agent IA s'isole comme n'importe quel service extérieur, derrière un port, avec des adaptateurs. Mais son comportement, lui, reste imprévisible, même bien isolé. C'est pour ça qu'on a dû changer notre façon de tester, de surveiller et de sécuriser l'application.

[Animation : trois colonnes, « Architecture », « Framework », « Modèle ». Les deux premières se remplissent au fil de la voix]

Si on reprend tout ce que vous avez construit, on peut le ranger en trois catégories. La première, c'est l'architecture : les couches, le port et les adaptateurs, les délais sur les appels, la file d'attente. Tout ça n'a rien de spécifique à l'IA. Vous auriez fait la même chose pour brancher un service de paiement.

La deuxième, c'est ce que le framework vous apporte, par exemple la façon de déclarer un outil dans Laravel ou dans Spring. Ça change d'un framework à l'autre, mais ça s'apprend avec la documentation.

[Animation : la colonne « Modèle » en surbrillance, trois lignes : tests, coût, sécurité]

La troisième, c'est ce que le modèle change, et c'est là que se trouve la vraie difficulté. Il ne répond pas toujours pareil, donc on ne regarde plus si un test passe une fois, on mesure un taux de réussite sur plusieurs essais. Il coûte de l'argent à chaque appel, donc on garde une trace de chaque requête. Et il lit des textes qu'on ne maîtrise pas, donc on limite ce qu'il peut faire avec du code. Si demain vous travaillez sur un autre projet avec une IA, posez-vous la question avec ces trois catégories, ça vous dira où concentrer vos efforts.

[Animation : titre « Pour aller plus loin », quatre cartes : MCP, plusieurs agents, IA-juge, CaMeL]

Pour la suite, j'ai choisi quatre sujets qu'on a peu ou pas abordés dans le cours. Vous n'avez pas besoin de tout retenir, l'idée est de vous donner envie d'en creuser un.

[Animation : la carte « MCP », un agent relié à plusieurs serveurs d'outils]

Le premier part d'un problème simple. Dans NoteFlow, vous avez écrit les outils de l'agent dans votre application. Si une autre application veut les utiliser, il faut tout refaire. Il existe un protocole pour exposer des outils une seule fois, et permettre à plusieurs agents de s'en servir. On appelle ça MCP, pour Model Context Protocol. Le modèle continue de choisir ses outils comme vous l'avez vu en séance 2, c'est la façon de les partager qui change. Laravel et Spring AI savent déjà l'utiliser. Par contre, le protocole évolue vite, donc vérifiez toujours la version avant de suivre un tutoriel.

[Animation : la carte « Plusieurs agents » : un échange simple, un agent (4 fois plus de tokens), plusieurs agents (15 fois plus)]

Le deuxième, ce sont les systèmes à plusieurs agents, où chacun s'occupe d'une partie du travail. C'est tentant, mais ça coûte cher. Anthropic l'a mesuré sur son système de recherche : un agent consomme environ quatre fois plus de tokens qu'un échange simple, et plusieurs agents, environ quinze fois plus. OpenAI conseille d'ailleurs de commencer avec un seul agent bien outillé, et d'en ajouter seulement si c'est nécessaire.

[Animation : la carte « IA-juge », un modèle note la réponse d'un autre, à côté de la note d'un humain]

Le troisième concerne les tests. Certaines réponses sont difficiles à vérifier avec du code, par exemple savoir si un résumé est complet. On peut alors demander à un autre modèle de noter la réponse. On appelle ça une IA-juge. Ses notes peuvent être proches de celles d'un humain, mais elle a des biais : par exemple, elle peut préférer une réponse juste parce qu'elle est plus longue. Donc je vous conseille de vérifier avec du code tout ce qui peut l'être, et de comparer votre juge à des notes humaines avant de lui faire confiance.

[Animation : la carte « CaMeL », le programme d'un côté, les données lues de l'autre, puis deux barres : 77 % et 84 %]

Et le quatrième concerne la sécurité, avec un travail de recherche qui s'appelle CaMeL. L'idée, c'est de séparer ce que l'agent doit faire des textes qu'il lit. Comme ça, un texte piégé ne peut plus changer le déroulement prévu. Dans leurs tests, les chercheurs résolvent soixante-dix-sept pour cent des tâches avec une sécurité qu'on peut prouver, contre quatre-vingt-quatre pour cent sans aucune défense. Donc on perd un peu en efficacité, mais on gagne de vraies garanties. Ce n'est pas encore quelque chose que je vous dirais de mettre en production, mais ça montre dans quelle direction on va.

[Facecam, puis animation : une seule carte reste, « MCP », avec l'outil de recherche de NoteFlow]

Si vous voulez continuer, choisissez un seul de ces sujets, et essayez-le en petit sur NoteFlow. Par exemple, vous pouvez rendre votre outil de recherche accessible avec MCP. Vous avez déjà les tests et les traces, donc vous verrez tout de suite ce que ça change. Merci d'avoir suivi ce cours, et bonne continuation dans vos projets.

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Facecam | 0:41 |
| 0:41 | Animation : trois colonnes, « Architecture », « Framework », « Modèle ». Les deux premières se remplissent au fil de la voix | 1:24 |
| 1:24 | Animation : la colonne « Modèle » en surbrillance, trois lignes : tests, coût, sécurité | 2:13 |
| 2:13 | Animation : titre « Pour aller plus loin », quatre cartes : MCP, plusieurs agents, IA-juge, CaMeL | 2:28 |
| 2:28 | Animation : la carte « MCP », un agent relié à plusieurs serveurs d'outils | 3:17 |
| 3:17 | Animation : la carte « Plusieurs agents » : un échange simple, un agent (4 fois plus de tokens), plusieurs agents (15 fois plus) | 3:49 |
| 3:49 | Animation : la carte « IA-juge », un modèle note la réponse d'un autre, à côté de la note d'un humain | 4:34 |
| 4:34 | Animation : la carte « CaMeL », le programme d'un côté, les données lues de l'autre, puis deux barres : 77 % et 84 % | 5:21 |
| 5:21 | Facecam, puis animation : une seule carte reste, « MCP », avec l'outil de recherche de NoteFlow | 5:48 |

Sous-titres : vérifier « MCP », « CaMeL », « Anthropic », « OpenAI », « NoteFlow » et « Spring AI » dans la transcription automatique.

## À faire au tournage et au montage

- Les chiffres d'Anthropic (4 fois, 15 fois) et de CaMeL (77 %, 84 %) viennent des pages citées, relues le 20/12/2026. Les relire avant de tourner.
- MCP : la spécification change vite. Ouvrir la version en vigueur le jour du tournage et corriger la phrase si le protocole a changé de forme.
- Les schémas des cartes sont construits par l'équipe (règle du projet).
- Non chronométré à voix haute : à faire à la première prise.
- Code, commandes et textes animés : police 18 pt au moins, chaque élément calé sur le mot qui le nomme.
