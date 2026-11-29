# Exercices : chapitre 02

## Exercice 1 : Quels outils exposer à l'agent ?

**Objectif :** appliquer les règles de la section 1.6 (outils étroits, droits de l'utilisateur, accord avant d'écrire) à une liste d'outils candidats.
**Durée :** 10 min

### Énoncé

Un collègue propose huit outils pour l'agent de NoteFlow. Le besoin de l'agent
est le suivant : retrouver des notes, éviter les doublons et proposer de créer
des tâches à partir d'une note. Il n'enregistre aucune modification sans la
validation de l'utilisateur (voir `fil-rouge.md`).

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
| `modifier_note` | Non exposé | Le fil rouge interdit à l'agent de modifier une note. Le besoin est couvert par `etoffer_note`, qui propose un texte sans l'enregistrer. |
| `executer_sql` | Non exposé | Outil ouvert : l'agent pourrait lire ou modifier n'importe quelle table, sans filtre par droits. |
| `lire_notes_utilisateur` | Non exposé | L'identité est un argument rempli par le modèle, donc il pourrait demander les notes d'un autre utilisateur. |
| `envoyer_email` | Non exposé | Aucun besoin dans le cas métier. Un texte piégé lu par l'agent pourrait lui faire envoyer des données à l'extérieur. |
| `supprimer_projet` | Non exposé | Action irréversible, sans lien avec le besoin. |

**La démarche.** Le critère de départ est le besoin, pas le danger : un outil
qui ne sert à rien dans le cas métier n'est pas exposé, même s'il est pratique.
Parmi les outils utiles, on regarde ensuite s'ils lisent ou s'ils écrivent. Une
lecture est exposée avec les droits de l'utilisateur, une écriture demande son
accord. Les trois racines d'*Excessive Agency* d'OWASP se retrouvent dans la
liste : trop de fonctionnalités (`executer_sql`), trop de permissions
(`lire_notes_utilisateur`), trop d'autonomie (`supprimer_projet`, `modifier_note`
sans validation). Le scénario « assistant e-mail détourné » de la page
[LLM03:2026](https://genai.owasp.org/llm2026/llm032026-excessive-agency/)
correspond à `envoyer_email`.

**Erreurs fréquentes.**

- Garder un outil dangereux en ajoutant une consigne dans le prompt (« n'utilise
  `supprimer_projet` que si on te le demande »). Une consigne ne bloque rien
  (voir 1.6).
- Penser qu'une lecture est sans risque. Sans filtre par droits dans la requête,
  `chercher_notes` donnerait accès à toutes les notes.
- Remplacer la vérification du code par l'accord de l'utilisateur. L'accord
  s'ajoute à la validation des arguments et aux droits, il ne les remplace pas.

**Pour vérifier.** Pour chaque outil que vous avez gardé, vous devez pouvoir
citer la règle de la section 1.6 qui s'applique. Si ce n'est pas le cas, vous
avez probablement trop exposé.

**Et ensuite.** Au TP de la séquence S2.4, vous écrivez `chercher_notes` et
`creer_tache` avec ces règles. La confirmation de l'action revient en S2.2, et
le cas d'un texte piégé dans une note en séance 4.

## Exercice 2 : Workflow ou agent ? Les comptes-rendus de réunion

**Objectif :** repérer, dans une tâche en trois étapes, celle qui a vraiment besoin de l'IA, et justifier le choix entre un workflow et un agent (sections 2.1 à 2.4).
**Durée :** 12 min

### Énoncé

L'outil de visioconférence de l'équipe envoie à NoteFlow chaque compte-rendu de
réunion, par un appel à `POST /api/comptes-rendus`. Le texte est libre, écrit
par la personne qui prenait les notes. En voici un exemple :

```text
Point avec le client pilote, jeudi 26/11/2026
Présents : Alice, Bruno, Chloé
- Le client veut l'export PDF avant fin janvier. Bruno chiffre le travail d'ici vendredi.
- Alice relance le client pour les accès au serveur de test, avant le 04/12.
- On reparlera du mode hors ligne en janvier.
```

Pour chaque compte-rendu reçu, NoteFlow doit faire trois choses :

1. Trouver les actions décidées : qui fait quoi, et pour quand.
2. Vérifier chaque action. La personne fait-elle partie du projet ? La date
   est-elle valide et dans le futur ? Une tâche a-t-elle déjà été créée pour
   cette action à partir du même compte-rendu ?
3. Proposer les tâches retenues au responsable du projet, qui les confirme
   avant qu'elles soient créées.

Un collègue propose d'écrire un agent. Il lui donnerait les outils
`lire_compte_rendu`, `lister_membres`, `lister_taches_ouvertes` et
`creer_tache`, avec la consigne « Traite ce compte-rendu et crée les tâches
nécessaires ».

Répondez aux questions suivantes :

1. Pour chacune des trois étapes, dites si elle a besoin du modèle ou si le
   code suffit, et justifiez en une phrase.
2. Agent ou workflow ? Si c'est un workflow, lequel des cinq patterns du
   tableau de la section 2.1 ?
3. Dessinez les états par lesquels passe un compte-rendu, depuis son arrivée
   jusqu'à la fin du traitement. Pensez aussi aux cas où ça se passe mal.
4. Pour aller plus loin. Le responsable confirme trois tâches. Les deux
   premières sont créées, puis la base ne répond plus et la troisième échoue.
   Que fait-on des deux premières ?

### Indices

1. Pour chaque étape, demandez-vous si vous pourriez l'écrire avec un `if`,
   une requête SQL ou une règle de validation Laravel.
2. Relisez comment la boucle de la section 2.4 s'arrête avant une écriture. Un
   workflow peut faire la même chose.
3. Pour la question 4, relisez l'encart 2.6 sur la saga, puis demandez-vous si
   les trois tâches dépendent les unes des autres.

### Corrigé

**1. Les étapes.**

| Étape | Modèle ou code | Pourquoi |
|---|---|---|
| 1. Trouver les actions | Modèle | Le texte est libre. « Bruno chiffre le travail d'ici vendredi » est une action, « On reparlera du mode hors ligne en janvier » n'en est pas une, et aucune règle écrite à l'avance ne fait bien la différence. On demande une sortie structurée (section 1.1), avec pour chaque action un `titre`, un `responsable` et une `echeance`. Le code donne au modèle la date de la réunion, pour qu'il puisse transformer « d'ici vendredi » en 2026-11-27. |
| 2. Vérifier | Code | Ce sont des règles fixes : une requête sur les membres du projet, une règle de validation sur la date, une recherche des tâches déjà créées à partir de ce compte-rendu. Le modèle peut se tromper sur chacune, le code ne se trompe pas. |
| 3. Proposer et créer | Code | On enregistre une action en attente par tâche, comme la `PendingAction` de la section 2.4, et on crée les tâches après la confirmation. Il n'y a rien à décider pour le modèle. |

Le modèle ne sert qu'à une étape sur trois. C'est aussi la seule dont le
résultat n'est pas sûr, et c'est pour ça que l'étape 2 vient juste après.

**2. Un workflow, de type enchaînement (*prompt chaining*).** L'ordre des
étapes est toujours le même, et on le connaît avant même de recevoir le
compte-rendu. Entre l'appel au modèle et la création des tâches, le code fait
un contrôle, comme dans la première ligne du tableau de la section 2.1.

Avec l'agent du collègue, le modèle déciderait seul s'il appelle
`lister_membres`, et à quel moment. Il pourrait oublier de vérifier les
doublons, ou appeler `creer_tache` avant d'avoir tout vérifié. Il ferait aussi
plusieurs appels au modèle, alors qu'un seul suffit. Et la consigne « crée les
tâches nécessaires » laisse le modèle décider de ce qui est nécessaire, ce qui
est justement l'étape qu'on veut contrôler.

**3. Les états.** Voici une proposition :

```text
reçu ──► extraction ──► vérification ──► en attente de confirmation ──► terminé
             │                │
             ▼                ▼
          échoué       terminé (aucune action retenue)
```

- `reçu` : le compte-rendu est enregistré, et l'API répond tout de suite qu'il
  est pris en compte.
- `extraction` : l'appel au modèle est en cours.
- `vérification` : le code contrôle chaque action. S'il n'en reste aucune, le
  traitement passe directement à `terminé`.
- `en attente de confirmation` : les tâches proposées attendent le
  responsable. Il peut toutes les confirmer, en refuser une partie ou les
  refuser toutes.
- `terminé` : les tâches confirmées sont créées.
- `échoué` : le fournisseur n'a pas répondu, ou sa réponse ne respecte pas le
  schéma, même après une nouvelle tentative.

L'état est enregistré en base. Si le serveur redémarre pendant l'extraction,
on sait où reprendre, et l'utilisateur peut voir où en est son compte-rendu.
La façon de répondre tout de suite à l'API et de traiter le reste en
arrière-plan est vue en S3.1, avec les files d'attente.

**4. Pour aller plus loin : l'annulation.** Ici, les trois tâches ne dépendent
pas les unes des autres. Annuler les deux premières n'apporterait rien au
responsable. On les garde, on marque la troisième comme « à réessayer », et on
relance sa création plus tard. Pour que ce nouvel essai ne crée pas de
doublon, `creer_tache` doit être idempotent (clé d'idempotence, S3.1).

Une saga devient utile quand les étapes dépendent les unes des autres. Par
exemple, si chaque tâche doit être créée, puis liée à la note, puis signalée à
la personne responsable, un échec à la dernière étape oblige à défaire les
deux premières, avec une compensation pour chacune. Dans les deux cas, c'est
le code qui décide de ce qu'on annule, et pas le modèle.

**Erreurs fréquentes.**

- Laisser la vérification au modèle « parce qu'il a déjà le texte sous les
  yeux ». Il peut très bien accepter le 30 février, ou une personne qui ne
  fait pas partie du projet.
- Choisir un agent parce qu'il y a plusieurs outils. Le nombre d'outils ne
  compte pas. La vraie question est de savoir si l'ordre des étapes est connu
  à l'avance.
- Oublier les états d'échec dans le dessin. Si une extraction échoue sans
  laisser de trace, le compte-rendu est perdu sans que personne ne s'en rende
  compte.
- Annuler toutes les tâches dès que l'une d'elles échoue, sans se demander si
  elles dépendent les unes des autres.

**Et ensuite.** Au TP de la séquence S2.4, vous écrivez un vrai agent, pour les
questions libres dont on ne connaît pas l'ordre des étapes. Le traitement des
comptes-rendus en arrière-plan revient en S3.1, avec les files d'attente et
l'idempotence.
