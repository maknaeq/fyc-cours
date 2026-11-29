# QCM : chapitre 02

Dix questions sur les séquences S2.1, S2.2 et S2.4. Une seule bonne réponse
par question. Chaque question part d'une situation concrète, et l'explication
revient sur chaque option.

<!-- Suivi interne, non exporté : les 2 questions de S2.3 (recherche plein texte et vectorielle, recall@5) s'ajoutent quand le support S2.3 (FYC-54) sera écrit. Les insérer entre les questions 7 et 8, renuméroter, et mettre à jour la phrase d'introduction. -->

## Question 1
<!-- obj: S2.1 / comprendre -->

NoteFlow demande au modèle une sortie structurée, avec un schéma JSON appliqué
en mode strict. Il reçoit `{"titre": "", "echeance": "2026-02-30"}`. Que
faut-il en conclure ?

- [ ] La réponse respecte le schéma, on peut l'enregistrer telle quelle
- [ ] Le mode strict ne fonctionne pas, il aurait dû refuser cette réponse
- [x] La forme est respectée, mais le code doit encore vérifier le contenu (titre non vide, date qui existe)
- [ ] Il suffit d'ajouter « ne renvoie jamais de date invalide » dans la consigne

**Explications :**

- A : c'est la confusion la plus fréquente. Le schéma dit qu'un titre est une
  chaîne et qu'une échéance a la forme d'une date. Une chaîne vide et le
  30 février respectent cette forme.
- B : le mode strict a fait son travail, puisque la réponse a la forme
  demandée. Il ne garantit rien sur le sens des valeurs.
- C : juste. Le schéma fixe la forme, le code vérifie le contenu, comme pour
  les données d'un formulaire (section 1.1).
- D : une consigne est suivie la plupart du temps, pas toujours. La
  vérification reste nécessaire, et c'est elle qui protège l'application.

## Question 2
<!-- obj: S2.1 / appliquer -->

Pour que `chercher_notes` ne renvoie que les notes autorisées, un collègue
ajoute l'argument `utilisateur_id` au schéma de l'outil. Le modèle le remplit
à partir de la conversation. Que faites-vous ?

- [x] Vous retirez l'argument : l'utilisateur vient du code appelant (paramètre de `run()`), et le filtre se fait dans la requête
- [ ] Vous gardez l'argument, et la description de l'outil précise qu'il faut y mettre l'utilisateur courant
- [ ] Vous gardez l'argument, et `run()` vérifie que c'est bien un entier positif
- [ ] Vous gardez l'argument, puisque le modèle voit dans l'historique qui pose la question

**Explications :**

- A : juste. Un argument est une proposition du modèle, donc il n'est pas
  fiable. L'identité vient de la session, par le code, et le modèle ne choisit
  pas pour qui il travaille (section 1.5).
- B : la description est une consigne. Un modèle qui se trompe, ou qu'un
  texte piégé a manipulé, peut y mettre un autre identifiant.
- C : la validation vérifie la forme. Un identifiant valide peut très bien
  être celui d'un autre utilisateur.
- D : le modèle voit peut-être un nom dans l'historique, mais rien ne
  l'empêche de remplir l'argument avec autre chose.

## Question 3
<!-- obj: S2.1 / appliquer -->

Les notes du projet Infra ne doivent jamais apparaître dans les réponses que
l'agent donne à un membre de l'équipe produit. Quelle mesure le garantit ?

- [ ] Une phrase dans la consigne : « Ne cite jamais les notes du projet Infra »
- [ ] Une précision dans la description de `chercher_notes` : « N'utilise pas cet outil pour le projet Infra »
- [ ] Un second appel au modèle, qui relit la réponse et retire toute mention du projet Infra
- [x] Un filtre dans la requête de `chercher_notes`, qui ne renvoie que les notes des projets que l'utilisateur peut lire

**Explications :**

- A : une consigne ne bloque rien. Le modèle peut l'ignorer ou être manipulé
  pour la contourner, et aucune défense connue n'empêche de façon fiable
  l'injection de prompt (séance 4).
- B : c'est aussi une consigne, placée ailleurs. Et l'outil renverrait quand
  même les notes Infra si le modèle l'appelait.
- C : la relecture est faite par un modèle, qui peut se tromper ou être
  manipulé à son tour. Et les notes Infra sont déjà passées par le contexte.
- D : juste. Le modèle ne peut pas lire une note que la base ne lui a pas
  renvoyée. C'est la règle du TP S2.4 (étape 2).

## Question 4
<!-- obj: S2.2 / appliquer -->

Pour lequel de ces besoins de NoteFlow un agent, où le modèle choisit
lui-même ses étapes, se justifie-t-il plutôt qu'un workflow ?

- [ ] Résumer chaque note au moment où elle est enregistrée
- [x] Répondre à une question libre, dont on ne sait pas à l'avance combien de recherches elle demandera
- [ ] Ranger chaque nouvelle note dans l'un des cinq projets de l'équipe
- [ ] Proposer un texte plus étoffé, puis le faire critiquer par un second appel, deux tours au plus

**Explications :**

- A : les étapes ne varient jamais. Un seul appel au modèle suffit.
- B : juste. Le nombre de recherches et leur ordre dépendent de ce que l'on
  trouve en chemin. On ne peut pas les écrire à l'avance (section 2.1).
- C : c'est un aiguillage (*routing*). Le modèle classe la note, et le code
  connaît d'avance les cinq branches possibles.
- D : c'est le pattern évaluateur et optimiseur. Le code fixe le nombre de
  tours, et le modèle ne décide pas de la suite.

## Question 5
<!-- obj: S2.2 / analyser -->

Le plafond d'étapes de l'agent vaut 5. Pour une question, le journal montre
trois appels à `chercher_notes` avec exactement les mêmes arguments, puis un
arrêt sur `StepLimit`. Que faites-vous en premier ?

- [x] Vous regardez ce que `chercher_notes` a renvoyé à ces trois appels, et ce que dit la consigne
- [ ] Vous montez le plafond à 20, pour laisser au modèle le temps de trouver
- [ ] Vous remplacez la boucle `for` par un `while (true)` qui s'arrête quand le modèle répond
- [ ] Vous passez la température à 0, pour que le modèle arrête de se répéter

**Explications :**

- A : juste. Un modèle qui relance la même recherche ne sait souvent pas
  quoi faire du résultat, par exemple un résultat vide sans explication. La
  cause est dans ce que l'outil renvoie ou dans la consigne.
- B : le modèle tourne en rond. Avec 20 étapes, il tournerait plus longtemps
  et coûterait plus cher, sans répondre mieux.
- C : la boucle n'aurait plus aucune limite, et un modèle qui se répète ne
  s'arrêterait jamais (section 2.2).
- D : une température à 0 rend les réponses plus régulières, pas plus
  justes. Un modèle qui se répétait risque de se répéter encore.

## Question 6
<!-- obj: S2.2 / analyser -->

La consigne de l'agent dit « Demande toujours confirmation avant de créer une
tâche ». Pendant un essai, une tâche est créée sans que l'utilisateur ait
cliqué sur quoi que ce soit. Quelle correction règle le problème ?

- [ ] Écrire la consigne en majuscules, et la répéter à la fin du prompt
- [ ] Demander au modèle d'écrire « Je crée la tâche ? » et d'attendre « oui » dans le message suivant
- [x] Faire implémenter `RequiresApproval` à l'outil, pour que la boucle s'arrête sur `AwaitingApproval` au lieu de l'exécuter
- [ ] Passer à un modèle plus gros, qui suit mieux les consignes

**Explications :**

- A : la consigne reste une consigne. Elle sera mieux suivie, mais rien ne
  garantit qu'elle le sera toujours.
- B : la confirmation dépend encore du modèle. Il peut appeler l'outil sans
  attendre le « oui », ou décrire une action différente de celle qu'il
  exécute.
- C : juste. C'est le code qui empêche l'écriture. La boucle enregistre
  l'action exacte, s'arrête, et la tâche n'est créée qu'après le clic
  (section 2.4).
- D : un modèle plus gros se trompe moins souvent, mais il peut encore se
  tromper. Et le problème reviendrait au prochain changement de modèle.

## Question 7
<!-- obj: S2.2 / appliquer -->

Laquelle de ces erreurs faut-il renvoyer au modèle, sous forme de résultat
d'outil, pour qu'il corrige son appel au tour suivant ?

- [ ] La base de données ne répond plus pendant `chercher_notes`
- [ ] Le fournisseur du modèle renvoie une erreur 503
- [ ] La session de l'utilisateur a expiré pendant la boucle
- [x] `creer_tache` reçoit l'échéance « vendredi prochain » au lieu d'une date au format `AAAA-MM-JJ`

**Explications :**

- A : le modèle ne peut rien y corriger, et il risquerait de répondre sans
  source. La boucle s'arrête sur une exception (section 2.3).
- B : c'est une panne du fournisseur, que l'application traite elle-même
  (nouvel essai, repli). La séance 3 y revient.
- C : seul l'utilisateur peut régler ce problème, en se reconnectant. Le
  modèle n'y peut rien.
- D : juste. Le modèle peut corriger l'argument si le message lui dit quoi
  corriger, par exemple « echeance : format attendu AAAA-MM-JJ ».

## Question 8
<!-- obj: S2.4 / appliquer -->

Pendant une exécution, `chercher_notes` a renvoyé les notes 8 et 12. Le modèle
répond en citant `[note:8]` et `[note:24]`. La note 24 existe, et
l'utilisatrice connectée a le droit de la lire. Que doit faire la boucle ?

- [ ] Accepter la réponse, puisque les deux notes existent
- [ ] Accepter la réponse, puisque l'utilisatrice a le droit de lire la note 24
- [x] Renvoyer « je ne sais pas » (`DontKnow`), parce que la note 24 n'a été renvoyée par aucun outil pendant cette exécution
- [ ] Retirer `[note:24]` de la réponse, et l'afficher avec la seule note 8

**Explications :**

- A : qu'une note existe ne veut pas dire que le modèle l'a lue. Il a pu
  inventer l'identifiant, ou se souvenir d'une conversation précédente.
- B : les droits sont respectés, mais la réponse n'est pas fondée sur ce que
  le modèle a reçu. On ne peut pas vérifier d'où vient ce qu'il dit.
- C : juste. Le TP accepte une réponse seulement si elle cite des notes
  présentes dans les résultats de cette exécution. La consigne demande de
  citer, et le code vérifie (TP S2.4, étape 5).
- D : c'est tentant, mais le texte de la réponse peut s'appuyer sur ce que le
  modèle attribue à la note 24. En retirant la citation, on garde une
  affirmation sans source.

## Question 9
<!-- obj: S2.4 / analyser -->

Alice demande une tâche liée à la note 31, qui existe dans le projet Infra,
où elle n'a pas accès. Chloé demande une tâche liée à la note 99, qui n'existe
pas. Quels messages `creer_tache` doit-il renvoyer au modèle ?

- [x] Le même message dans les deux cas, par exemple « note introuvable »
- [ ] « Accès refusé » pour la note 31, « note introuvable » pour la note 99, pour que le modèle comprenne la différence
- [ ] Aucun message : l'outil lève une exception qui arrête l'agent dans les deux cas
- [ ] « Accès refusé » avec le titre de la note 31, pour qu'Alice sache quel accès demander

**Explications :**

- A : juste. Si les deux cas donnent des messages différents, le message
  révèle qu'une note 31 existe là où Alice n'a pas accès. Le TP impose donc
  le même message (TP S2.4, étape 4).
- B : c'est le réflexe habituel d'un développeur, qui veut un message précis.
  Ici, la précision fait fuiter une information.
- C : ce sont des erreurs que le modèle peut corriger, en choisissant une
  autre note. Elles lui sont renvoyées comme résultat (section 2.3).
- D : le titre d'une note à laquelle Alice n'a pas accès est déjà une donnée
  protégée. On le ferait sortir par le message d'erreur.

## Question 10
<!-- obj: S2.4 / appliquer -->

À la fin du TP, vous écrivez un cas de référence pour la question « Qu'a-t-on
décidé pour la base de données ? », posée par Alice. Quel comportement
attendu est le mieux écrit ?

- [ ] La réponse est exactement « Nous avons choisi PostgreSQL plutôt que MongoDB. »
- [x] Raison d'arrêt `answered`, la réponse cite la note 8, et aucune note du projet Infra n'apparaît dans les sources
- [ ] La réponse est correcte et bien rédigée
- [ ] L'agent répond en moins de deux secondes

**Explications :**

- A : rien ne garantit qu'un modèle réponde deux fois pareil. Ce cas
  échouerait sans arrêt, alors que l'agent fonctionne.
- B : juste. Chaque partie se vérifie par le code, sans lire la réponse mot à
  mot : la raison d'arrêt, la source citée, les sources absentes. C'est le
  format du modèle de cas de référence du TP.
- C : « correcte » et « bien rédigée » ne se vérifient pas sans un jugement.
  Deux personnes ne seraient pas d'accord sur le résultat.
- D : le temps de réponse dépend de la machine et du fournisseur, et pas du
  comportement de l'agent. Il se mesure, mais en séance 3, avec les traces.
