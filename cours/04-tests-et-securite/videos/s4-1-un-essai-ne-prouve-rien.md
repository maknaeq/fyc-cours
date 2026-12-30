# Vidéo : Pourquoi un test d'IA qui passe une fois ne prouve rien

- Durée estimée : environ 2 min 45 (ticket : 1 min 30, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : motion design
- Mots : 524
- Place dans le parcours : S4.1, avec la section 1.4 du support
- Issue : FYC-154
- À retenir : mesurer un taux sur plusieurs essais
- Sources : sections 1.1 et 1.4 du chapitre 04 ; He et Thinking Machines Lab (2025) ; Anthropic, Demystifying evals for AI agents (dans la bibliographie)

## Script

[Écran : Titre : « Pourquoi un test d'IA qui passe une fois ne prouve rien ». Un test passe au vert]

Vous posez une question à l'agent, la réponse est bonne, le test passe. Est-ce que ça veut dire que ça marche ? Pas forcément. Au prochain essai, avec la même question, la réponse peut être différente.

[Écran : « température 0 » puis « 1 000 essais : 80 textes différents »]

Vous pouvez penser qu'il suffit de mettre la température à 0. Ça réduit les variations, mais ce n'est pas une garantie. L'équipe de Thinking Machines a posé 1 000 fois la même question à un modèle à température 0, et elle a obtenu 80 textes différents. D'après eux, ça vient surtout du nombre de requêtes que le serveur traite en même temps.

[Écran : La même question posée 20 fois : 16 réponses avec [note:8], 4 sans]

Prenons un exemple sur NoteFlow. On demande ce qui a été décidé pour la base de données, et on veut que la réponse cite la note 8. Sur 20 essais, la citation est là 16 fois, donc 80 % de réussite. Si vous lancez le test une seule fois, vous tombez souvent sur un essai réussi, et vous ne voyez pas les 4 autres.

[Écran : Deux définitions : « pass@k : au moins une réussite sur k » et « pass^k : k réussites sur k »]

Il y a deux façons de compter sur plusieurs essais. La première, pass@k, c'est la chance de réussir au moins une fois. La deuxième, pass^k, c'est la chance de réussir à chaque fois.

[Écran : Avec 80 % par essai et 3 essais : pass@3 = 99 %, pass^3 = 51 %]

Avec nos 80 %, sur 3 essais, on a 99 % de chances de réussir au moins une fois. Mais seulement 51 % de réussir les trois. C'est le même agent, et les deux chiffres ne disent pas du tout la même chose.

[Écran : Un utilisateur pose une question et lit une seule réponse. pass^k est entouré]

Votre utilisateur, lui, pose sa question et lit la réponse qu'il reçoit. Il ne choisit pas la meilleure sur trois. Ce qui compte, c'est que ça marche à chaque fois, donc c'est pass^k qu'il faut regarder.

[Écran : 0,9 multiplié cinq fois par lui-même, résultat 59 %]

Même un bon taux baisse vite. Un cas qui réussit 9 fois sur 10 n'a qu'environ 59 % de chances de réussir 5 fois de suite. Ces calculs supposent que les essais sont indépendants, et 20 essais, c'est peu. Prenez ces chiffres comme des estimations.

[Écran : Une liste de cas : question, utilisateur, ce qu'on vérifie]

En pratique, on garde une liste de cas, le jeu de référence. Pour chaque cas, il y a la question, l'utilisateur qui la pose et ce qu'on vérifie, par exemple la note citée ou un « Je ne sais pas ». On lance chaque cas plusieurs fois et on note le taux.

[Écran : Une erreur relevée dans une trace devient un nouveau cas]

Pour choisir ces cas, partez des erreurs que vous avez vraiment vues dans les traces, pas de cas imaginés. Si un utilisateur a reçu une réponse sans citation, cette question devient un cas. Comme ça, vous testez des problèmes qui existent.

[Écran : Deux personnes lisent la même réponse et donnent le même verdict]

Et un bon cas est clair. Deux personnes qui connaissent le sujet doivent donner le même verdict sur la réponse. Si elles ne sont pas d'accord, le problème vient du cas, et il faut préciser ce qu'on attend. Pour NoteFlow, dix cas suffisent pour s'exercer. Anthropic conseille d'en prendre entre 20 et 50 pour commencer un vrai jeu.

[Écran : Deux colonnes : « Régression » près de 100 %, « Capacité » avec des taux bas]

On peut ranger ces cas en deux groupes. Ceux que l'agent réussit déjà servent à la régression : leur taux doit rester proche de 100 %, et s'il baisse, un changement a cassé quelque chose. Les cas difficiles servent à mesurer ce qu'on veut encore améliorer.

[Écran : Carton : « Mesurer un taux sur plusieurs essais »]

Donc quand un test d'IA passe une fois, relancez-le plusieurs fois et regardez le taux.

Sous-titres : vérifier « NoteFlow », « pass@k » (dit « passe at k ») et « pass^k » (dit « passe puissance k »).
