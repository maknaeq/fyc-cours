# QCM : chapitre 02

Douze questions sur les séquences S2.1 à S2.4. Une seule bonne réponse
par question. Chaque question part d'une situation concrète, et l'explication
revient sur chaque option.

## Question 1
<!-- obj: S2.1 / comprendre -->

NoteFlow demande au modèle une sortie structurée, avec un schéma JSON appliqué
en mode strict. Il reçoit `{"titre": "", "echeance": "2026-02-30"}`. Que
faut-il en conclure ?

- [ ] On peut l'enregistrer, elle respecte le schéma
- [ ] Le mode strict aurait dû la refuser
- [x] Le code doit vérifier le titre et la date
- [ ] Il faut corriger la consigne du modèle

**Explications :**

- A : le schéma dit qu'un titre est une chaîne et qu'une échéance a la forme
  d'une date. Une chaîne vide et le 30 février respectent cette forme, mais
  ce ne sont pas des valeurs utilisables.
- B : le mode strict a fait son travail, puisque la réponse a la bonne forme.
  Il ne vérifie pas le sens des valeurs.
- C : juste. Le schéma fixe la forme, et c'est le code qui vérifie le
  contenu, comme pour un formulaire (section 1.1 de S2.1).
- D : une consigne est suivie la plupart du temps, pas toujours. Il faut
  vérifier dans le code de toute façon.

## Question 2
<!-- obj: S2.1 / appliquer -->

Un collègue ajoute l'argument `utilisateur_id` au contrat de `chercher_notes`,
pour que l'outil filtre les notes selon les droits. C'est le modèle qui remplit
cet argument. Que faites-vous ?

- [x] Vous retirez l'argument du contrat
- [ ] Vous expliquez l'argument dans la description de l'outil
- [ ] Vous vérifiez que l'argument est bien un entier
- [ ] Vous le gardez, le modèle sait qui pose la question

**Explications :**

- A : juste. Un argument est rempli par le modèle, donc il n'est pas fiable.
  L'utilisateur vient de la session et il est passé à `run()` par le code
  (section 1.5 de S2.1).
- B : la description reste une consigne. Le modèle peut quand même y mettre
  l'identifiant d'un autre utilisateur.
- C : un entier valide peut très bien être l'identifiant de quelqu'un d'autre.
  Vérifier le type ne dit pas si l'utilisateur a le droit de lire ces notes.
- D : le modèle voit peut-être un nom dans la conversation, mais rien ne
  l'oblige à remplir l'argument correctement.

## Question 3
<!-- obj: S2.1 / appliquer -->

Les notes du projet Infra ne doivent jamais apparaître dans les réponses que
l'agent donne à un utilisateur qui n'a pas accès au projet Infra, comme Alice.
Quelle mesure le garantit ?

- [ ] Une phrase dans la consigne qui l'interdit
- [ ] Une mise en garde dans la description de l'outil
- [ ] Un second appel au modèle qui relit la réponse
- [x] Un filtre par droits dans la requête de l'outil

**Explications :**

- A : rien n'oblige le modèle à suivre cette phrase, et un texte piégé peut le pousser à l'ignorer (chapitre 4).
- B : c'est aussi une consigne, mise à un autre endroit. L'outil renverrait
  quand même les notes Infra.
- C : la relecture est faite par un modèle, qui peut lui aussi se tromper.
  Et les notes Infra seraient déjà passées dans le contexte.
- D : juste. Le modèle ne peut pas lire une note que la base ne lui renvoie
  pas (TP S2.4, étape 2).

## Question 4
<!-- obj: S2.2 / appliquer -->

Pour lequel de ces besoins de NoteFlow faut-il un agent plutôt qu'un workflow ?

- [ ] Résumer chaque note quand elle est enregistrée
- [x] Répondre à une question libre sur les projets
- [ ] Ranger chaque note dans l'un des trois projets
- [ ] Traduire chaque note avant un export

**Explications :**

- A : les étapes sont toujours les mêmes. Un seul appel au modèle suffit.
- B : juste. On ne sait pas à l'avance combien de recherches il faudra, ni
  dans quel ordre. C'est le modèle qui décide de la suite (section 2.1 de S2.2).
- C : le modèle classe la note, mais le code connaît déjà les trois cas
  possibles. C'est un aiguillage, donc un workflow.
- D : comme pour le résumé, un appel par note suffit, toujours de la même
  façon.

## Question 5
<!-- obj: S2.2 / analyser -->

Le plafond de l'agent est de 5 étapes. Pour une question, le journal montre
trois fois le même appel à `chercher_notes`, puis un arrêt sur `StepLimit`.
Que faites-vous en premier ?

- [x] Vous regardez ce que l'outil a renvoyé
- [ ] Vous montez le plafond à 20 étapes
- [ ] Vous supprimez le plafond
- [ ] Vous reposez la question jusqu'à ce qu'elle passe

**Explications :**

- A : juste. Si le modèle relance la même recherche, c'est souvent qu'il ne
  sait pas quoi faire du résultat, par exemple une liste vide sans
  explication. On cherche la cause avant de toucher au plafond.
- B : le modèle tourne en rond. Avec 20 étapes, il tournerait plus longtemps
  et coûterait plus cher.
- C : sans plafond, un modèle qui se répète ne s'arrête plus jamais
  (section 2.2 de S2.2).
- D : la question passera peut-être une fois, par hasard. Le problème sera
  toujours là pour les utilisateurs.

## Question 6
<!-- obj: S2.2 / analyser -->

La consigne de l'agent dit « Demande toujours confirmation avant de créer une
tâche ». Pendant un essai, une tâche est créée sans que l'utilisateur ait
cliqué. Quelle correction règle le problème ?

- [ ] Écrire la consigne en majuscules
- [ ] Passer à un modèle plus gros
- [x] Marquer l'outil comme `RequiresApproval`
- [ ] Faire demander « oui » par le modèle avant d'agir

**Explications :**

- A : la consigne sera peut-être mieux suivie, mais ce n'est toujours qu'une
  consigne.
- B : un modèle plus gros se trompe moins souvent, mais il peut encore se
  tromper.
- C : juste. La boucle n'exécute plus l'outil. Elle enregistre l'action,
  s'arrête, et la tâche n'est créée qu'après le clic (section 2.4 de S2.2).
- D : c'est encore le modèle qui décide. Il peut appeler l'outil sans
  attendre la réponse.

## Question 7
<!-- obj: S2.2 / appliquer -->

Laquelle de ces erreurs faut-il renvoyer au modèle, pour qu'il corrige son
appel au tour suivant ?

- [ ] La base de données ne répond plus
- [ ] Le fournisseur du modèle renvoie une erreur 503
- [ ] La session de l'utilisateur a expiré
- [x] L'échéance n'est pas au format `AAAA-MM-JJ`

**Explications :**

- A : le modèle ne peut rien y faire. La boucle s'arrête et l'application
  affiche une erreur (section 2.3 de S2.2).
- B : c'est une panne du fournisseur, que l'application gère elle-même. S3.2
  y revient.
- C : seul l'utilisateur peut régler ça, en se reconnectant.
- D : juste. Le modèle peut corriger la date si le message lui dit quel
  format est attendu.

## Question 8
<!-- obj: S2.3 / analyser -->

L'équipe remplace le modèle d'embeddings par un autre, présenté comme meilleur.
Il produit lui aussi des vecteurs de 768 nombres. On ne réindexe pas les notes.
Que se passe-t-il ?

- [ ] pgvector refuse la requête, avec une erreur
- [ ] Les résultats sont meilleurs, car le modèle l'est
- [x] Les résultats sont sans rapport, sans erreur
- [ ] Les résultats restent bons, mais arrivent plus lentement

**Explications :**

- A : pgvector ne refuse un vecteur que si sa taille ne correspond pas à la
  colonne. Ici les tailles sont les mêmes.
- B : le modèle n'y est pour rien. Les vecteurs des notes viennent de l'ancien
  modèle et celui de la question du nouveau : ils ne se comparent pas.
- C : juste. Aucune erreur n'apparaît, parce que les dimensions coïncident.
  Pour s'en protéger, on garde le nom du modèle avec chaque vecteur et on
  réindexe à chaque changement (section 3.3 de S2.3).
- D : les vecteurs ont la même taille, donc la comparaison coûte autant. La
  recherche va aussi vite qu'avant, mais ses résultats ne veulent plus rien
  dire.

## Question 9
<!-- obj: S2.3 / appliquer -->

Pour une question, la recherche renvoie les notes 4, 11, 2, 30, 15, 8 dans cet
ordre. Les notes pertinentes sont 11, 8, 30 et 5. Quel est le recall@5 ?

- [ ] 0,4
- [x] 0,5
- [ ] 0,75
- [ ] 1,0

**Explications :**

- A : 2 / 5 divise par le nombre de résultats (5). Le recall se calcule
  par rapport aux notes pertinentes : 2 notes trouvées sur 4.
- B : juste. Les cinq premières notes sont 4, 11, 2, 30, 15. Deux sont
  pertinentes (11 et 30), sur quatre notes pertinentes au total : 2 / 4 = 0,5
  (section 3.5 de S2.3).
- C : ce calcul compte la note 8, qui est au rang 6. Ce serait le recall@6.
- D : la note 5 n'est jamais renvoyée, donc le recall ne peut pas valoir 1.

## Question 10
<!-- obj: S2.4 / appliquer -->

Pendant une exécution, `chercher_notes` a renvoyé les notes 8 et 12. Le modèle
répond en citant les notes 8 et 24. Que doit faire la boucle ?

- [ ] Accepter la réponse
- [ ] Afficher la réponse sans la note 24
- [x] Répondre « je ne sais pas »

**Explications :**

- A : la note 24 n'a été renvoyée par aucun outil. Le modèle a pu inventer
  l'identifiant, ou ce qu'il dit de cette note.
- B : le texte de la réponse peut s'appuyer sur la note 24. En retirant
  seulement la citation, on garde une affirmation sans source.
- C : juste. Le TP n'accepte une réponse que si toutes ses citations
  viennent des résultats de cette exécution (TP S2.4, étape 5).

## Question 11
<!-- obj: S2.4 / analyser -->

Alice demande une tâche liée à la note 31, qui existe dans le projet Infra,
où elle n'a pas accès. Chloé demande une tâche liée à la note 99, qui n'existe
pas. Quel message `creer_tache` renvoie-t-il au modèle ?

- [x] Le même message dans les deux cas
- [ ] « Accès refusé » pour la 31, « introuvable » pour la 99
- [ ] Le titre de la note 31 et la raison du refus

**Explications :**

- A : juste. Des messages différents révéleraient qu'une note 31 existe dans
  un projet où Alice n'a pas accès (TP S2.4, étape 4).
- B : c'est le réflexe habituel, parce qu'on veut un message précis. Ici, la
  différence suffit à faire fuiter une information.
- C : le titre d'une note protégée est déjà une donnée protégée.

## Question 12
<!-- obj: S2.4 / appliquer -->

À la fin du TP, vous écrivez un cas de référence pour la question « Qu'a-t-on
décidé pour la base de données ? ». Quel comportement attendu est le mieux
écrit ?

- [ ] La réponse est « Nous avons choisi PostgreSQL. »
- [x] La réponse cite la note 8 et aucune note Infra
- [ ] La réponse est correcte et bien rédigée

**Explications :**

- A : rien ne garantit qu'un modèle réponde deux fois pareil. Ce cas
  échouerait souvent alors que l'agent fonctionne bien.
- B : juste. Le code peut le vérifier sans lire la réponse mot à mot : la
  note citée, et les notes absentes. C'est le format du modèle de cas de
  référence du TP.
- C : « correcte » et « bien rédigée » ne se vérifient pas automatiquement,
  et deux personnes ne seraient pas forcément d'accord.
