# Exercices

## Exercice 1 : Un job exécuté deux fois

**Objectif :** trouver pourquoi un job de l'agent est rejoué et empêcher le doublon (S3.1).
**Durée :** 8 min

### Énoncé

L'agent tourne dans un job. La file est configurée ainsi :

| Réglage | Valeur |
|---|---|
| `retry_after` de la file | 90 s |
| `$timeout` du job | 150 s |
| `$tries` du job | 3 |
| Workers | 2 |

Le job n'a pas de clé d'idempotence. Une question demande à créer une tâche, et
le modèle est lent : chaque exécution dure 100 s.

1. Que se passe-t-il à la 90e seconde ?
2. Combien de propositions de tâche sont enregistrées à la fin ?
3. Proposez deux corrections : une sur les délais, une dans le code.

### Indices

1. `retry_after` compte le temps depuis qu'un worker a pris le job, pas depuis une panne.
2. Au moment où le second worker prend le job, le premier a-t-il écrit son résultat ?

### Corrigé

1. La file considère le job comme perdu et le redonne au second worker. Le
   premier travaille toujours.
2. Deux. Le premier worker finit à 100 s et supprime le job. Le second a déjà
   commencé : il rappelle le modèle et enregistre une seconde proposition à
   190 s. L'utilisateur qui confirme les deux crée deux tâches.
3. Les délais : appel HTTP, puis job, puis `retry_after`, du plus court au plus
   long, par exemple 60 s, 150 s et 180 s. La
   [documentation des files](https://laravel.com/docs/13.x/queues#job-expiration)
   prévient qu'un délai de worker plus long que `retry_after` peut faire traiter
   un job deux fois. Le code : une clé d'idempotence créée à la demande, portée
   par le job, avec une colonne unique sur `pending_actions`.

Un cache du résultat ne suffit pas ici : le second worker démarre à 90 s, avant
que le premier ait écrit quoi que ce soit. Seule la contrainte en base refuse le
doublon. Elle n'évite pas de payer le modèle deux fois : ce sont les délais qui
l'évitent.

## Exercice 2 : Compter les appels pendant une panne

**Objectif :** prévoir le nombre d'appels envoyés à un fournisseur en panne, avec retry et coupe-circuit (S3.2).
**Durée :** 10 min

### Énoncé

L'IA en ligne répond 503 à chaque appel. Ollama répond normalement. Les
réglages sont ceux des décorateurs de S3.2 :

- 3 essais par appel ;
- seuil du circuit : 3 ; pause : 30 s ; les échecs sont comptés sur 60 s.

Six questions arrivent à 0 s, 5 s, 10 s, 15 s, 20 s et 50 s. Chacune demande un
seul appel au modèle. On néglige la durée des appels et des attentes.

1. Pour chaque question, combien d'appels partent vers l'IA en ligne ?
2. Combien au total ? Combien sans coupe-circuit ?
3. Que changeriez-vous pour que la question de 50 s n'envoie qu'un appel ?

### Indices

1. Le circuit compte une fois par question en échec, pas une fois par essai.
2. L'appel d'essai passe par le même décorateur de retry que les autres.

### Corrigé

| Question | État du circuit | Appels en ligne | Qui répond |
|---|---|---|---|
| 0 s | fermé, 0 échec | 3 | local |
| 5 s | fermé, 1 échec | 3 | local |
| 10 s | fermé, 2 échecs, puis ouvert jusqu'à 40 s | 3 | local |
| 15 s | ouvert | 0 | local |
| 20 s | ouvert | 0 | local |
| 50 s | pause finie, un essai, puis rouvert | 3 | local |

Au total, 12 appels partent vers l'IA en ligne. Sans coupe-circuit, il y en
aurait 18.

À 50 s, le circuit laisse passer **une question** d'essai, et cette question
refait ses 3 essais. Pour n'envoyer qu'un appel, il faut que le retry sache qu'il
s'agit d'un essai et le limite à une tentative. Le code du TP ne le fait pas : on
accepte 2 appels de plus toutes les 30 s pour garder deux décorateurs
indépendants.

## Exercice 3 : Pourquoi cette requête coûte-t-elle plus cher ?

**Objectif :** expliquer le coût et la durée d'une requête à partir de ses traces (S3.3).
**Durée :** 10 min

### Énoncé

Trois requêtes réelles à l'agent de NoteFlow, avec `llama3.2:3b` en local sur
une machine sans carte graphique. Les identifiants sont abrégés. Dans la
requête C, l'IA en ligne a été rendue injoignable.

**A.** « Qu'a-t-on décidé pour la base de données ? »

```text
8181  llm.appel    local     ok     entrée 776    sortie 50    28 507 ms
8181  outil.appel  chercher_notes                                   6 ms
8181  llm.appel    local     ok     entrée 1 093  sortie 100   29 694 ms
```

**B.** « Fais un point complet : décisions, tâches ouvertes, incidents et
spécifications du projet Produit. »

```text
21d8  llm.appel    local     ok     entrée 788    sortie 33     5 687 ms
21d8  outil.appel  chercher_notes                                   3 ms
21d8  llm.appel    local     ok     entrée 1 099  sortie 383   63 667 ms
```

**C.** « Pourquoi l'export PDF est-il reporté ? »

```text
10e2  llm.appel    en-ligne  echec                                  3 ms
10e2  llm.appel    en-ligne  echec                                  2 ms
10e2  llm.appel    en-ligne  echec                                  1 ms
10e2  llm.appel    local     ok     entrée 774    sortie 24     3 492 ms
10e2  outil.appel  chercher_notes                                   4 ms
10e2  llm.appel    en-ligne  echec                                  1 ms
10e2  llm.appel    en-ligne  echec                                  2 ms
10e2  llm.appel    en-ligne  echec                                  3 ms
10e2  llm.appel    local     ok     entrée 957    sortie 69    21 833 ms
```

Le modèle local ne coûte rien par appel. Calculez ce que ces requêtes auraient
coûté chez un fournisseur en ligne à 0,15 $ par million de tokens en entrée et
0,60 $ en sortie, pour les mêmes nombres de tokens.

1. Quel est le coût de chaque requête ?
2. De combien B est-elle plus chère que A, et pourquoi ?
3. C est la moins chère. Qu'est-ce qui doit pourtant vous alerter ?
4. Avec un délai HTTP de 60 s (S3.1), qu'arrive-t-il à B ?

### Indices

1. Comparez l'entrée et la sortie de A et de B séparément.
2. Comptez les lignes en échec de C.

### Corrigé

1. A : 1 869 tokens en entrée et 150 en sortie, soit 0,00037 $. B : 1 887 et
   416, soit 0,00053 $. C : 1 731 et 93, soit 0,00032 $.
2. B coûte 44 % de plus. Les entrées sont presque égales. La sortie passe de
   150 à 416 tokens, et un token de sortie coûte quatre fois plus : la demande
   « un point complet » fait écrire une réponse longue.
3. Six essais en échec pour une seule question : l'IA en ligne ne répond plus et
   seul le repli permet de répondre. Ici les échecs sont immédiats. Avec des
   timeouts, chaque essai attendrait le délai complet, et le fournisseur
   pourrait facturer des appels dont vous n'avez pas reçu la réponse.
4. Son second appel dure 63,7 s : il est coupé à 60 s, puis réessayé. Il faut
   raccourcir la réponse demandée ou allonger les délais, dans l'ordre vu en
   S3.1.

Ces montants sont petits. Multipliez par le nombre de requêtes du mois avec la
[grille de coût](s3-3/grille-cout-mensuel.md).
