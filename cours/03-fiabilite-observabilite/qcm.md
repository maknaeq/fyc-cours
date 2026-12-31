# QCM : chapitre 03

Dix questions sur S3.1 à S3.3. Une seule bonne réponse par question.

## Question 1
<!-- obj: S3.1 / comprendre -->

Un utilisateur attend la réponse de l'agent, qui prend parfois 40 secondes. Le serveur web coupe les requêtes à 30 secondes. Que faites-vous ?

- [ ] Augmenter le nombre d'essais de l'appel
- [x] Exécuter l'agent dans un job de file et afficher le résultat quand il est prêt
- [ ] Mettre la réponse en cache avant de poser la question
- [ ] Baisser le `retry_after` de la file

**Explications :**

- A : des essais de plus allongent la requête, qui est déjà coupée.
- B : le job n'est plus limité par la durée de la requête HTTP. Il a ses propres délais (S3.1).
- C : la réponse n'existe pas encore, il n'y a rien à mettre en cache.
- D : ce réglage concerne la file, pas la requête web. Trop court, il fait rejouer des jobs.

## Question 2
<!-- obj: S3.1 / appliquer -->

Quel réglage des délais évite qu'un job soit rejoué pendant qu'il tourne encore ?

- [x] HTTP 60 s, job 150 s, `retry_after` 180 s
- [ ] HTTP 180 s, job 150 s, `retry_after` 60 s
- [ ] HTTP 60 s, job 180 s, `retry_after` 150 s
- [ ] HTTP 150 s, job 150 s, `retry_after` 150 s

**Explications :**

- A : chaque délai est plus court que celui qui l'englobe.
- B : le job est redonné à un autre worker au bout de 60 s, et l'appel HTTP peut durer plus que le job.
- C : à 150 s la file redonne le job alors qu'il a encore 30 s pour finir.
- D : sans marge, la file peut redonner le job avant que le worker l'ait arrêté.

## Question 3
<!-- obj: S3.1 / appliquer -->

Un job est rejoué. Au second passage, le modèle propose la même tâche avec un titre un peu différent. Quelle clé d'idempotence empêche le doublon ?

- [ ] Une empreinte du titre de la tâche
- [x] Un identifiant créé une fois à la demande, transporté par le job
- [ ] Un identifiant créé au début de chaque exécution du job
- [ ] L'heure à laquelle l'outil est appelé

**Explications :**

- A : le titre a changé, l'empreinte aussi.
- B : tous les rejeux portent la même valeur, quoi que réponde le modèle.
- C : chaque rejeu aurait une nouvelle clé.
- D : l'heure change à chaque passage.

## Question 4
<!-- obj: S3.2 / comprendre -->

Laquelle de ces erreurs mérite un nouvel essai ?

- [ ] 401 : clé refusée
- [ ] 422 : requête invalide
- [ ] 429 pour crédits épuisés
- [x] 503 : modèle surchargé

**Explications :**

- A : la même clé sera refusée de la même façon.
- B : la même requête sera invalide à chaque essai.
- C : attendre quelques secondes ne recharge pas le compte.
- D : l'erreur est temporaire. On réessaie après un délai (section 2.1 de S3.2).

## Question 5
<!-- obj: S3.2 / appliquer -->

Le fournisseur répond 429 avec `Retry-After: 6`. Le tirage avec jitter donne 1,2 seconde. Combien de temps attendez-vous avant l'essai suivant ?

- [ ] 1,2 seconde
- [ ] 7,2 secondes
- [x] 6 secondes
- [ ] Aucun, on passe au fournisseur suivant

**Explications :**

- A : c'est moins que le minimum demandé, l'appel sera refusé.
- B : les deux valeurs ne s'additionnent pas dans la fonction `attente()`.
- C : `Retry-After` est un minimum : on prend le plus grand des deux (section 2.2 de S3.2).
- D : 6 secondes restent sous la limite de 10 secondes du TP.

## Question 6
<!-- obj: S3.2 / appliquer -->

Le job a `$tries` à 3 et le décorateur fait 3 essais. Le fournisseur est en panne et il n'y a ni repli ni coupe-circuit. Combien d'appels une question peut-elle lui envoyer ?

- [ ] 3
- [ ] 6
- [ ] 27
- [x] 9

**Explications :**

- A : ce serait le cas avec `$tries` à 1.
- B : les essais se multiplient, ils ne s'additionnent pas.
- C : il faudrait un troisième niveau de retry.
- D : 3 exécutions du job × 3 essais. C'est pourquoi on garde un seul niveau de retry.

## Question 7
<!-- obj: S3.2 / comprendre -->

Pourquoi l'état du coupe-circuit est-il gardé dans le cache partagé et non dans une propriété de la classe ?

- [x] Pour que tous les processus voient les mêmes échecs
- [ ] Pour que la réponse du modèle soit réutilisée
- [ ] Parce qu'une propriété PHP ne peut pas contenir un compteur
- [ ] Pour que le circuit ne se referme jamais

**Explications :**

- A : le serveur web et les workers sont des processus séparés. Chacun aurait son compteur (section 2.3 de S3.2).
- B : le coupe-circuit ne garde aucune réponse.
- C : elle le peut, mais sa valeur reste dans un seul processus.
- D : le circuit se referme après un essai réussi.

## Question 8
<!-- obj: S3.3 / comprendre -->

Une ligne de journal contient `modele_demande` et `modele_servi`. Pourquoi les deux ?

- [ ] Pour doubler la ligne en cas de perte
- [x] Le fournisseur peut servir une autre version que le nom demandé, par exemple derrière un alias
- [ ] Le modèle demandé est celui du repli
- [ ] Pour calculer la durée de l'appel

**Explications :**

- A : un champ différent n'est pas une copie de secours.
- B : sans le modèle servi, un changement de version passe inaperçu.
- C : le repli se lit dans le champ `fournisseur`.
- D : la durée est dans `duree_ms`.

## Question 9
<!-- obj: S3.3 / appliquer -->

Une requête coûte dix fois plus que les autres. Ses lignes partagent le même `request_id`. Que regardez-vous en premier ?

- [ ] La version de PHP
- [ ] La longueur de la question posée, seule
- [x] Le nombre d'appels au modèle et les tokens en entrée de chacun
- [ ] Le nom de l'utilisateur

**Explications :**

- A : elle est la même pour toutes les requêtes.
- B : l'historique renvoyé à chaque tour pèse souvent plus que la question.
- C : le coût vient du nombre d'étapes et du contexte, puis des retries et du modèle servi.
- D : le journal n'a pas besoin de ce champ pour expliquer un coût.

## Question 10
<!-- obj: S3.3 / appliquer -->

Que doit contenir par défaut la ligne de journal d'un outil ?

- [x] Le nom de l'outil et sa durée
- [ ] Les arguments et le résultat complets
- [ ] Le prompt système et la réponse du modèle
- [ ] La clé d'accès au fournisseur

**Explications :**

- A : assez pour voir ce qui a été appelé et ce qui est lent, sans copier les données.
- B : ils peuvent contenir le texte des notes. Ne les écrivez dans le journal que si vous en avez vraiment besoin.
- C : même risque, avec plus de volume.
- D : un secret n'a jamais sa place dans un journal.
