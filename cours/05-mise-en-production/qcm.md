# QCM : chapitre 05

Six questions sur S5.1 et S5.2. Une seule bonne réponse par question.

## Question 1
<!-- obj: S5.1 / comprendre -->

Votre configuration nomme un identifiant de modèle daté. Que vous garantit ce choix ?

- [ ] Le modèle restera disponible tant que vous ne changez rien
- [x] Vous ne passez pas à une autre version sans le décider
- [ ] Les réponses à une même question seront identiques
- [ ] Le coût de chaque appel ne variera plus

**Explications :**

- A : Un modèle daté peut être déprécié puis retiré par le fournisseur (section 1.1 de S5.1).
- B : Épingler nomme une version précise : le changement passe par votre configuration.
- C : Un même modèle peut répondre différemment à deux appels (S4.1).
- D : Le coût dépend aussi du nombre de tokens envoyés et reçus.

## Question 2
<!-- obj: S5.1 / appliquer -->

Depuis trois semaines, les réponses citent de moins en moins souvent la bonne note. Aucune erreur HTTP, coût stable. Quelle mesure le révèle ?

- [ ] La part des appels terminés en échec
- [ ] La somme des coûts par jour
- [x] Le taux de réussite du jeu de référence
- [ ] La réponse de la route `/up`

**Explications :**

- A : Les appels réussissent : cette part reste à zéro.
- B : Le coût est stable, il ne signale rien.
- C : Le jeu de référence vérifie les notes attendues et montre la baisse (section 1.2 de S5.1).
- D : `/up` dit que l'application démarre, pas ce que répond le modèle.

## Question 3
<!-- obj: S5.1 / appliquer -->

Une équipe affiche un assistant dans son application et utilise un fournisseur en ligne. Elle ajoute un bandeau « assistant IA ». Que reste-t-il à traiter côté données ?

- [x] Ce qui part chez le fournisseur et ce qui est journalisé
- [ ] Rien, le bandeau couvre aussi le RGPD
- [ ] Seulement le classement du système en haut risque
- [ ] La suppression des mesures de durée et de coût des traces

**Explications :**

- A : La question et les extraits de notes sortent de l'infrastructure, et les journaux ne doivent pas garder les textes (section 1.3 de S5.1).
- B : Le bandeau informe l'utilisateur. Il ne limite aucune donnée.
- C : Le RGPD s'applique aux données personnelles, quel que soit ce classement.
- D : Ces mesures ne contiennent pas le texte des échanges.

## Question 4
<!-- obj: S5.2 / comprendre -->

Pourquoi l'évaluation avec le vrai modèle ne bloque-t-elle pas chaque _pull request_ ?

- [ ] GitHub Actions ne permet pas d'appeler une API externe
- [ ] Les doublures mesurent déjà la qualité du modèle
- [ ] Le jeu de référence ne sert qu'une fois, au premier déploiement
- [x] Elle coûte, elle est lente et son résultat varie

**Explications :**

- A : Un workflow peut appeler une API avec un secret du dépôt.
- B : Une doublure rejoue des réponses écrites par vous (S4.1) : elle ne dit rien de la qualité du modèle.
- C : On le rejoue à chaque changement de modèle ou de prompt.
- D : On la planifie ou on la lance à la main, puis on lit le résultat (section 2.1 de S5.2).

## Question 5
<!-- obj: S5.2 / appliquer -->

Une _pull request_ venant d'un _fork_ échoue : la variable `LLM_HTTP_API_KEY` est vide dans le job de tests. Que faites-vous ?

- [ ] Écrire la clé dans le fichier du workflow
- [x] Faire tourner les tests de ce job avec les doublures, sans clé
- [ ] Ajouter un second secret avec la même clé
- [ ] Planifier ce job avec `schedule` à la place

**Explications :**

- A : La clé serait lisible par tous ceux qui voient le dépôt.
- B : Les secrets ne sont pas transmis aux forks : l'étage 1 doit s'en passer (section 2.2 de S5.2).
- C : Aucun secret du dépôt n'est transmis à ce workflow, sauf `GITHUB_TOKEN`.
- D : La contribution ne serait plus testée avant la fusion.

## Question 6
<!-- obj: S5.2 / appliquer -->

Le nouveau code est sur le serveur, mais les jobs de l'agent se comportent comme avant. Quelle étape manque ?

- [ ] Relancer la migration de la base
- [ ] Vider le cache du navigateur
- [x] Recharger les workers
- [ ] Augmenter `retry_after`

**Explications :**

- A : Une migration change la base, pas le code chargé par le worker.
- B : Le job s'exécute sur le serveur.
- C : Un worker garde le code en mémoire jusqu'à son redémarrage : `php artisan reload` (section 2.3 de S5.2).
- D : `retry_after` règle le moment où la file redonne un job.
