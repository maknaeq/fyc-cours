# Exercices

## Exercice 1 : Quels outils exposer à l'agent ?

**Objectif :** appliquer les règles de la section 1.6 de S2.1 (outils étroits, droits de l'utilisateur, accord avant d'écrire) à une liste d'outils candidats.
**Durée :** 10 min

### Énoncé

Un collègue propose huit outils pour l'agent de NoteFlow. Le besoin de l'agent
est le suivant : retrouver des notes, éviter les doublons et proposer de créer
des tâches à partir d'une note. Il n'enregistre aucune modification sans la
validation de l'utilisateur (voir [`fil-rouge.md`](fil-rouge.md)).

Pour chaque outil, choisissez un statut et justifiez-le en une phrase :

- **Exposé** : l'agent peut l'appeler, avec les droits de l'utilisateur courant.
- **Exposé avec accord** : l'agent propose l'appel, et l'utilisateur confirme
  l'action exacte avant qu'elle s'exécute.
- **Non exposé** : l'agent n'y a pas accès.

| Outil | Ce qu'il fait | Statut | Pourquoi |
|---|---|---|---|
| `chercher_notes(question)` | Cherche dans les notes | | |
| `lister_taches_ouvertes(projet)` | Liste les tâches ouvertes d'un projet | | |
| `creer_tache(titre, note_source, echeance)` | Crée une tâche liée à une note | | |
| `modifier_note(note_id, contenu)` | Remplace le contenu d'une note | | |
| `executer_sql(requete)` | Exécute une requête SQL sur la base | | |
| `lire_notes_utilisateur(utilisateur_id)` | Renvoie les notes d'un utilisateur | | |
| `envoyer_email(destinataire, objet, texte)` | Envoie un e-mail | | |
| `supprimer_projet(projet_id)` | Supprime un projet et ses tâches | | |

### Indices

1. Pour chaque outil, posez trois questions : NoteFlow en a-t-il besoin ? Que
   peut faire le modèle si l'appel est inattendu ? Qui décide de ce qui
   s'exécute, le code ou le modèle ?
2. Relisez la liste des quatre règles de la section 1.6.

### Corrigé

| Outil | Statut | Pourquoi |
|---|---|---|
| `chercher_notes` | Exposé | Lecture seule, et nécessaire au besoin. La requête filtre par les droits de l'utilisateur courant. |
| `lister_taches_ouvertes` | Exposé | Lecture seule, nécessaire pour éviter les doublons. Même filtre par droits, et un nombre de résultats limité. |
| `creer_tache` | Exposé avec accord | Elle écrit en base. L'utilisateur confirme l'action exacte (titre, note source, échéance) avant l'exécution. |
| `modifier_note` | Non exposé | Le [fil rouge](fil-rouge.md) interdit à l'agent de modifier une note. Le besoin est couvert par `etoffer_note`, qui propose un texte sans l'enregistrer. |
| `executer_sql` | Non exposé | Outil ouvert : l'agent pourrait lire ou modifier n'importe quelle table, sans filtre par droits. |
| `lire_notes_utilisateur` | Non exposé | L'identité est un argument rempli par le modèle, donc il pourrait demander les notes d'un autre utilisateur. |
| `envoyer_email` | Non exposé | Aucun besoin dans le cas métier. Un texte piégé lu par l'agent pourrait lui faire envoyer des données à l'extérieur. |
| `supprimer_projet` | Non exposé | Action irréversible, sans lien avec le besoin. |

**La démarche.** On commence par se demander si l'outil est utile : un outil
qui ne sert à rien dans le cas métier n'est pas exposé, même s'il est pratique.
Parmi les outils utiles, on regarde ensuite s'ils lisent ou s'ils écrivent. Une
lecture est exposée avec les droits de l'utilisateur, une écriture demande son
accord. Les trois racines d'*Excessive Agency* d'OWASP se retrouvent dans la
liste : trop de fonctionnalités (`executer_sql`), trop de permissions
(`lire_notes_utilisateur`), trop d'autonomie (`supprimer_projet`,
`modifier_note` sans validation). Le scénario « assistant e-mail détourné » de
la page
[LLM03:2026](https://genai.owasp.org/llm2026/llm032026-excessive-agency/)
correspond à `envoyer_email`.

**Erreurs fréquentes.**

- Garder un outil dangereux en ajoutant une consigne dans le prompt (« n'utilise
  `supprimer_projet` que si on te le demande »). Une consigne ne bloque rien
  (voir la section 1.6 de S2.1).
- Penser qu'une lecture est sans risque. Sans filtre par droits dans la requête,
  `chercher_notes` donnerait accès à toutes les notes.
- Remplacer la vérification du code par l'accord de l'utilisateur. L'accord
  s'ajoute à la validation des arguments et aux droits, il ne les remplace pas.

**Pour vérifier.** Pour chaque outil que vous avez gardé, vous devez pouvoir
citer la règle de la section 1.6 de S2.1 qui s'applique. Si ce n'est pas le cas, vous
avez probablement trop exposé.

**Et ensuite.** Au TP S2.4, vous écrivez `chercher_notes` et
`creer_tache` avec ces règles. La confirmation de l'action revient en S2.2, et
le cas d'un texte piégé dans une note dans S4.2.

## Exercice 2 : Workflow ou agent ? Les comptes-rendus de réunion

**Objectif :** repérer, dans une tâche en trois étapes, celle qui a vraiment besoin de l'IA, et justifier le choix entre un workflow et un agent (sections 2.1 à 2.4 de S2.2).
**Durée :** 12 min

### Énoncé

L'outil de visioconférence de l'équipe envoie à NoteFlow chaque compte-rendu de
réunion, par un appel à `POST /api/comptes-rendus`. Il arrive qu'il envoie deux
fois le même. Le texte est libre, écrit par la personne qui prenait les notes.
En voici un exemple :

```text
Point avec le client pilote, jeudi 26/11/2026
Présents : Alice, Bruno, Chloé
- Le client veut l'export PDF avant fin janvier. Bruno chiffre le travail d'ici vendredi.
- Alice relance le client pour les accès au serveur de test, avant le 04/12.
- On reparlera du mode hors ligne en janvier.
```

Pour chaque compte-rendu reçu, NoteFlow doit faire trois choses :

1. Trouver les actions décidées : qui fait quoi, et pour quand.
2. Vérifier les actions avant de les proposer.
3. Proposer les tâches retenues au responsable du projet, qui les confirme
   avant qu'elles soient créées.

Un collègue propose d'écrire un agent plutôt que de coder ces étapes. Il lui
donnerait les outils `lister_membres`, `lister_taches_ouvertes` et
`proposer_tache` (qui demande une confirmation, comme à la section 2.4 de S2.2), avec la consigne
« Trouve les actions de ce compte-rendu, vérifie que les personnes font partie
du projet, et propose les tâches ».

Répondez aux trois questions suivantes :

1. Pour chaque étape, dites si elle a besoin du modèle ou si le code suffit.
   Pour l'étape 2, listez ce que vous vérifieriez. Pour l'étape 1, qui doit
   transformer « d'ici vendredi » en date, le modèle ou le code ? Les deux
   choix se défendent : donnez le vôtre et sa limite.
2. Faut-il suivre la proposition du collègue ? Si vous choisissez un
   workflow, lequel des cinq patterns du tableau de la section 2.1 de S2.2 ?
3. Le traitement peut s'arrêter à plusieurs endroits. Un compte-rendu passe
   par les états `reçu`, `extraction`, `vérification`, `en attente de
   confirmation`, `terminé` et `échoué`. Pour chaque arrêt possible, dites
   dans quel état se trouve le compte-rendu, et ce que NoteFlow doit avoir
   enregistré à ce moment-là.

### Indices

1. Pour l'étape 2, écrivez d'abord la liste de vos vérifications. Pour
   chacune, demandez-vous si un `if`, une requête SQL ou une règle de
   validation Laravel suffirait.
2. Comparez la consigne du collègue avec les trois étapes. Qu'est-ce que
   l'agent déciderait, que le workflow fixe à l'avance ?
3. Pour la question 3, relisez la section 2.4. Au moment où l'on attend
   quelqu'un, que faut-il avoir gardé pour pouvoir continuer plus tard ?

### Corrigé

**1. Modèle ou code.**

| Étape | Modèle ou code | Pourquoi |
|---|---|---|
| 1. Trouver les actions | Modèle | Le texte est libre. « Bruno chiffre le travail d'ici vendredi » est une action, « On reparlera du mode hors ligne en janvier » n'en est pas une, et aucune règle écrite à l'avance ne fait bien la différence. On demande une sortie structurée (section 1.1 de S2.1), avec pour chaque action un `titre`, un `responsable` et une `echeance`. |
| 2. Vérifier | Code | Chaque vérification est une règle fixe (voir la liste ci-dessous). Le modèle pourrait se tromper sur chacune d'elles, alors qu'une requête ou une règle de validation ne se trompe pas. |
| 3. Proposer et créer | Code | On enregistre une action en attente par tâche, comme la `PendingAction` de la section 2.4 de S2.2, et on crée les tâches après la confirmation. Il n'y a rien à décider pour le modèle. |

Pour l'étape 2, on peut vérifier :

- que le compte-rendu n'a pas déjà été traité, en cherchant son identifiant en
  base, puisque l'outil de visioconférence l'envoie parfois deux fois ;
- que le responsable de chaque action fait partie du projet, avec une requête
  sur les membres ;
- que l'échéance est une date valide, dans le futur, avec une règle de
  validation ;
- que le titre n'est pas vide.

Pour la date, il y a deux façons de faire. La première consiste à donner la date
de la réunion au modèle et à lui demander directement une date au format
`AAAA-MM-JJ`. Il transforme alors « d'ici vendredi » en 2026-11-27, et « avant
le 04/12 » en 2026-12-04. C'est simple, mais il peut se tromper d'une semaine
sur un « vendredi prochain ». La seconde consiste à lui faire recopier
l'expression telle quelle, puis à la convertir dans le code avec une
bibliothèque de dates. Le résultat est sûr pour les formes simples, mais le code
ne sait pas quoi faire de « fin janvier » ou « avant la démo ». La première
solution, avec la vérification de l'étape 2 et la date affichée au responsable
avant sa confirmation, est la plus simple à mettre en place. L'important est que
la date soit vérifiée par le code et vue par un humain avant la création de la
tâche.

Le modèle ne sert donc qu'à une étape sur trois. C'est aussi la seule dont le
résultat n'est pas sûr, et c'est pour ça que l'étape 2 vient juste après.

**2. Un workflow, de type enchaînement (*prompt chaining*).** La proposition du
collègue fonctionnerait la plupart du temps. Mais l'ordre des étapes est
toujours le même, et on le connaît avant même de recevoir le compte-rendu. Avec
l'agent, c'est le modèle qui déciderait d'appeler `lister_membres` ou non, et à
quel moment. Il pourrait sauter la vérification d'une action, oublier de
regarder si le compte-rendu a déjà été traité, et il ferait plusieurs appels au
modèle alors qu'un seul suffit. Le comportement serait aussi plus difficile à
tester, puisqu'il pourrait changer d'un appel à l'autre. Dans le workflow, le
code fait le contrôle entre l'appel au modèle et la création des tâches, comme
dans la première ligne du tableau de la section 2.1.

**3. Les arrêts possibles.**

| Arrêt | État du compte-rendu | Ce qu'on a enregistré |
|---|---|---|
| Le compte-rendu a déjà été traité | inchangé (celui du premier envoi) | rien de nouveau. L'API renvoie l'état du premier envoi. |
| Le modèle ne répond pas, ou sa réponse ne respecte pas le schéma, même après une nouvelle tentative | `échoué` | l'erreur et le moment où elle s'est produite, pour pouvoir relancer le traitement plus tard |
| Aucune action ne passe la vérification | `terminé` | les actions écartées et la raison (personne hors du projet, date passée), pour que le responsable comprenne pourquoi rien ne lui est proposé |
| Les tâches attendent le responsable | `en attente de confirmation` | une action en attente par tâche, avec les arguments exacts qu'il verra et qui seront exécutés |
| Le responsable a confirmé ou refusé | `terminé` | les tâches créées, et les propositions refusées |

On enregistre l'état à chaque étape pour deux raisons. Si le serveur redémarre
pendant l'extraction, on sait où reprendre. Et l'utilisateur peut voir où en est
son compte-rendu au lieu d'attendre sans nouvelles.

**Erreurs fréquentes.**

- Laisser la vérification au modèle « parce qu'il a déjà le texte sous les
  yeux ». Il peut très bien accepter le 30 février, ou une personne qui ne
  fait pas partie du projet.
- Choisir un agent parce que la tâche a plusieurs étapes. Ce qui compte, c'est
  de savoir si l'ordre de ces étapes est connu à l'avance.
- Oublier l'envoi en double. Sans vérification de l'identifiant, le
  responsable reçoit deux fois les mêmes propositions.
- Ne prévoir que le cas où tout se passe bien. Si une extraction échoue sans
  laisser de trace, le compte-rendu est perdu sans que personne ne s'en rende
  compte.

**Pour aller plus loin.** Deux prolongements, liés à l'encart 2.6 de S2.2, qui ne sont
pas évalués.

Avec les arrêts de la question 3, vous pouvez dessiner la machine à états
complète du traitement :

```text
reçu ──► extraction ──► vérification ──► en attente de confirmation ──► terminé
             │                │
             ▼                ▼
          échoué       terminé (aucune action retenue)
```

Et si une création échoue au milieu ? Le responsable confirme trois tâches, les
deux premières sont créées, puis la base ne répond plus. Ici, les trois tâches
ne dépendent pas les unes des autres, donc annuler les deux premières
n'apporterait rien. On les garde, on marque la troisième comme « à réessayer »,
et on relance sa création plus tard. Pour que ce nouvel essai ne crée pas de
doublon, `creer_tache` doit être idempotent (S3.1). Une saga ne devient utile
que si les étapes dépendent les unes des autres. Ce serait le cas si chaque
tâche devait être créée, puis liée à la note, puis signalée à la personne
responsable : un échec à la dernière étape obligerait à défaire les deux
premières. Dans les deux cas, c'est le code qui décide de ce qu'on annule, pas
le modèle.

Enfin, on n'a pas cherché à savoir si une action ressemble à une tâche créée
ailleurs, par exemple dans un autre compte-rendu. Reconnaître deux phrases qui
disent la même chose avec des mots différents n'est plus une règle fixe. Il
faudrait un modèle, ou la recherche par similarité de S2.3.

**Et ensuite.** Au TP S2.4, vous écrivez un vrai agent, pour des
questions libres dont on ne connaît pas l'ordre des étapes. Le traitement des
comptes-rendus en arrière-plan revient en S3.1, avec les files d'attente et
l'idempotence.

## Exercice 3 : Quelle recherche choisir pour NoteFlow ?

**Objectif :** comparer la recherche plein texte et la recherche vectorielle avec le recall@5, et décider avec des chiffres (sections 3.2 à 3.5 de S2.3).
**Durée :** 20 min

### Énoncé

La spécification de la recherche (la note « Spécification : recherche par
similarité dans les notes ») demande de comparer les deux recherches avant de
choisir. Vous avez indexé les 26 notes (colonne `tsv` et table
`note_embeddings`). Le jeu de référence est écrit : cinq questions, chacune avec
les notes qui y répondent.

| N° | Question | Notes pertinentes | Pourquoi |
|---|---|---|---|
| 1 | Qu'a-t-on décidé pour la base de données ? | 8 | La décision PostgreSQL plutôt que MongoDB |
| 2 | Que faire quand quelqu'un supprime une note par erreur ? | 22, 16 | Le runbook de restauration, et la règle des 30 jours de l'historique des versions |
| 3 | Quand a-t-on le droit de mettre en production ? | 9, 23 | La décision de la rétrospective, et le process de revue de code qui la reprend |
| 4 | Comment demander l'accès aux données de production ? | 24, 1 | Le process d'accès à la base, et la note de bienvenue qui y renvoie |
| 5 | Pourquoi les utilisateurs ne trouvent-ils pas leurs notes ? | 6, 10 | Le point hebdo (recherche dans les titres seulement) et le point client (question entière sans résultat) |

Une sixième question, « Quelle est la capitale de l'Australie ? », n'a aucune
note pertinente : elle sert à la question 3 ci-dessous. `mesure-squelette.sql`
l'écarte du calcul.

1. Générez la table des questions : `php questions.php`, puis envoyez
   `questions.sql` à la base (même démarche que pour `embeddings.sql`).
2. Ouvrez `mesure-squelette.sql`. Il calcule, pour chaque question, les cinq
   premières notes de chaque recherche et le recall@5, puis la moyenne. Il
   manque dans chacune des deux requêtes le cœur de la recherche : écrivez-le.
3. Reportez dans un tableau le recall@5 de chaque question pour les deux
   recherches, et la moyenne.

Répondez ensuite :

1. Quelle recherche choisiriez-vous pour NoteFlow sur ces chiffres ? Un écart
   de cet ordre suffit-il pour trancher ?
2. Pour chaque note pertinente que l'une des recherches manque, cherchez son
   rang : est-elle absente des résultats, ou juste après la cinquième place ?
   Qu'en concluez-vous sur la mesure ?
3. Lancez les deux recherches sur la question 6. Que renvoie chacune ? Que
   doit faire l'application ?

### Indices

1. Plein texte : reprenez la requête « OU » avec `ts_rank` de la section 3.2.
   La question est `q.texte`.
2. Vectoriel : reprenez la requête de la section 3.3. Le score est une
   similarité, donc `1 - distance` : plus il est haut, mieux la note est
   classée. La distance, elle, se trie dans l'autre sens.
3. Commencez par une seule question (ajoutez `WHERE q.id = 1`) avant de lancer
   les cinq.
4. Pour la question 3, écrivez une requête plus simple que `mesure-squelette.sql` :
   pas de recall, seulement les notes renvoyées et leur score, avec
   `WHERE q.id = 6`.

### Corrigé

**Les mesures.** Avec `embeddinggemma` sur ces 26 notes, les cinq premières
notes de chaque recherche et le recall@5 sont :

| N° | Plein texte (cinq premières) | Recall@5 | Vectoriel (cinq premières) | Recall@5 |
|---|---|---|---|---|
| 1 | 8, 24, 1, 22, 3 | 1,00 | 8, 24, 7, 12, 11 | 1,00 |
| 2 | 22, 19, 25, 3, 15 | 0,50 | 22, 19, 21, 16, 15 | 1,00 |
| 3 | 22, 9, 18, 3, 14 | 0,50 | 23, 24, 3, 14, 9 | 1,00 |
| 4 | 24, 1, 23, 2, 26 | 1,00 | 24, 1, 23, 3, 10 | 1,00 |
| 5 | 7, 6, 12, 5, 13 | 0,50 | 21, 22, 12, 14, 15 | 0,00 |
| Moyenne | | **0,70** | | **0,80** |

Vos valeurs doivent être très proches : l'ordre des notes de score égal peut
différer, et les similarités varient au quatrième chiffre selon la machine.

**1. Le choix.** Le vectoriel gagne sur la moyenne (0,80 contre 0,70), mais
l'écart est d'une demi-note sur une seule question. Chaque question compte deux
notes au plus : manquer une note coûte 0,5 sur la question et 0,1 sur la
moyenne. Avec cinq questions, on voit qu'il y a un problème, mais on ne peut
pas dire quelle recherche est la meilleure. On remarque surtout que les deux ne
se trompent pas aux mêmes endroits : sur la question 5, le plein texte trouve
la note 6 en deuxième place et le vectoriel obtient 0. Une décision
défendable : garder les deux, le plein texte étant de toute façon le repli de
S3.2, et mesurer leur fusion (encart 3.7 de S2.3) avant de trancher.

**2. Les rangs.** Les notes manquées, avec leur rang dans la recherche
complète (les 26 notes classées) :

- Plein texte : la note 16 au rang 6, la note 23 au rang 9, la note 10 au
  rang 9. Aucune n'est absente : le OU les trouve toutes, mais le classement par
  fréquence des mots les range derrière des notes plus bavardes.
- Vectoriel : la note 6 au rang 6, la note 10 au rang 17. La note 6 est juste
  après la cinquième place.

Le recall@5 est donc un seuil brutal : une note au rang 6 compte comme ratée,
une note au rang 5 comme trouvée. Mesurer avec un autre k (@10) changerait le
verdict, c'est pourquoi on annonce le k avant de lancer la mesure. La note 10
(« la recherche ne trouve rien quand ils tapent une question entière ») est
mal classée par les deux : le sens de la question « pourquoi ne trouvent-ils
pas » est éloigné des mots de la note.

**3. La question hors corpus.** Le plein texte ne renvoie aucune note. Le
vectoriel en renvoie cinq, comme toujours, avec une meilleure similarité de
0,10 (la note 8). La recherche vectorielle ne sait pas répondre « rien » : c'est
l'application qui doit refuser, par exemple sous un seuil de similarité
calibré sur ces mêmes questions (section 3.6 de S2.3), ou en laissant le modèle dire
« je ne sais pas » en citant sa source.

**Les erreurs les plus probables.**

- Passer la question à `plainto_tsquery` ou `websearch_to_tsquery` : zéro note,
  recall de 0 pour toutes les questions (section 3.2 de S2.3).
- Trier le vectoriel par `score DESC` avec la distance au lieu de la
  similarité : on obtient les notes les plus éloignées.
- Inclure la question 6 dans la moyenne : elle n'a pas de notes pertinentes, le
  calcul divise par zéro.
- Retoucher la liste des notes pertinentes après avoir vu les résultats : le jeu
  de référence ne se corrige plus une fois les recherches lancées, sinon on
  juge pour confirmer.
