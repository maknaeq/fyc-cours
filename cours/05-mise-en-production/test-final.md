# Test final

Quarante questions, 40 minutes. Elles couvrent les huit objectifs du cours, mélangés d'un chapitre à l'autre. Chaque question part d'une situation et n'a qu'une bonne réponse. Répondez à tout avant d'ouvrir le corrigé, puis lisez l'explication de chaque erreur.

## Question 1

<!-- obj: O4 -->

Un job d'analyse de documents a un appel HTTP limité à 90 s et un `$timeout` de 200 s. La file a un `retry_after` de 120 s. Quel risque courez-vous ?

- [ ] Le job est supprimé de la file à 120 s et son résultat est perdu
- [ ] L'appel HTTP est coupé avant que le job ait commencé
- [ ] Aucun, tant que chaque appel au modèle pris séparément répond en moins des 90 secondes prévues
- [x] La file redonne le job à un second worker alors que le premier travaille encore

**Explications :**

- A : La file ne supprime pas le travail en cours, elle le redistribue.
- B : Le délai HTTP ne court qu'à partir de l'appel.
- C : Un job qui enchaîne plusieurs appels peut dépasser 120 s.
- D : `retry_after` doit dépasser le `$timeout` du job, lui-même supérieur au délai HTTP.

## Question 2

<!-- obj: O2 -->

Chaque vendredi, une application extrait les montants des factures reçues, vérifie chacun par une règle, puis rédige un récapitulatif. Les étapes sont toujours les mêmes. Que construisez-vous ?

- [ ] Un seul outil large, qui lit la base et écrit le récapitulatif
- [x] Un workflow : le code enchaîne les étapes et appelle le modèle là où il faut lire ou rédiger
- [ ] Un agent avec un outil par étape, qui choisit lui-même à chaque fois l'ordre dans lequel traiter les factures
- [ ] Un agent sans plafond d'étapes, pour qu'aucune facture ne soit oubliée

**Explications :**

- A : Un outil large donne trop de droits et ne règle pas le choix d'architecture.
- B : L'ordre est connu à l'avance. C'est plus prévisible, moins cher et plus simple à tester.
- C : Laisser choisir un ordre déjà connu ajoute des appels et des occasions d'erreur.
- D : Sans plafond, le coût et la durée ne sont plus bornés.

## Question 3

<!-- obj: O6 -->

Un test compare la réponse d'un vrai modèle à une phrase attendue, avec `assertSame`. Il échoue un essai sur trois alors que les réponses sont correctes. Par quoi le remplacez-vous ?

- [x] Des assertions sur des propriétés, rejouées plusieurs fois et exprimées en taux
- [ ] La même égalité exacte, avec la température réglée à 0 pour que le modèle renvoie toujours le même texte
- [ ] La même égalité, relancée jusqu'à obtenir un succès
- [ ] Une doublure qui renvoie la phrase attendue

**Explications :**

- A : On vérifie ce qui doit rester vrai, quel que soit le texte.
- B : La température 0 ne garantit pas la reproductibilité sur une API.
- C : Le test passerait presque toujours et ne dirait plus rien.
- D : Ce test vérifierait seulement la doublure.

## Question 4

<!-- obj: O7 -->

Un agent lit des avis déposés par des clients, consulte leurs fiches personnelles et peut déclencher un remboursement sans validation. Comment le jugez-vous avec la règle de deux ?

- [ ] Il est acceptable si la consigne interdit les remboursements abusifs
- [ ] Il est acceptable, puisque les clients sont authentifiés
- [ ] Il ne réunit que deux propriétés, car les avis sont enregistrés dans votre base avant d'être lus par l'agent
- [x] Il réunit les trois propriétés : il faut en retirer une ou exiger une validation humaine

**Explications :**

- A : Une consigne ne borne pas l'impact d'une injection.
- B : Un client authentifié peut écrire un avis piégé : le contenu reste non fiable.
- C : Le stockage en base ne rend pas fiable un texte écrit par un tiers.
- D : Entrées non fiables, données privées et changement d'état sont réunis.

## Question 5

<!-- obj: O8 -->

Votre fournisseur annonce le retrait du modèle que vous avez épinglé, dans trois mois. Que faites-vous ?

- [ ] Attendre la date annoncée, puisqu'un identifiant daté reste disponible chez le fournisseur après le retrait
- [ ] Modifier les tests avec doublure pour le nouveau nom du modèle
- [x] Rejouer le jeu de référence sur le nouveau modèle, comparer, puis changer la configuration
- [ ] Passer à l'alias `-latest` pour ne plus avoir à migrer

**Explications :**

- A : L'épinglage évite les changements surprises, pas le retrait.
- B : La doublure ne mesure pas le comportement du nouveau modèle.
- C : Le nouveau modèle peut répondre autrement : on le mesure avant de le mettre en service.
- D : Le comportement changerait alors sans votre décision.

## Question 6

<!-- obj: O3 -->

Sur une question, les notes pertinentes sont A, B et C. La recherche renvoie dans l'ordre D, B, E, F, A, C. Quel est le recall@5 ?

- [ ] 0,33
- [x] 0,67
- [ ] 1,0
- [ ] 0,40

**Explications :**

- A : Il faut compter A et B, toutes deux dans les cinq premiers résultats.
- B : A et B sont dans les cinq premières, soit 2 sur 3. C est sixième.
- C : Les trois notes ne sont présentes qu'à partir de k = 6.
- D : C'est 2 sur 5, la part des résultats affichés qui sont pertinents. Le recall@5 compte la part des notes pertinentes retrouvées : 2 sur 3.

## Question 7

<!-- obj: O5 -->

Une requête a duré 70 s. Sa trace montre un premier appel au modèle de 5 s, un outil de 4 ms et un second appel de 64 s. Où cherchez-vous en premier ?

- [ ] Dans la requête de l'outil, à indexer pour aller plus vite
- [ ] Dans la configuration du serveur web, dont le délai d'attente est sans doute trop court pour l'agent
- [x] Dans le second appel : ses tokens en entrée et en sortie, et le modèle qui l'a servi
- [ ] Dans le plafond d'étapes, à abaisser à une seule étape

**Explications :**

- A : L'outil prend 4 ms : le gain serait invisible.
- B : Un délai plus long ne rend pas la requête plus rapide.
- C : Presque tout le temps est là. Les tokens et le modèle servi aident à l'expliquer.
- D : La boucle n'a fait que deux appels, et l'agent ne pourrait plus chercher puis répondre.

## Question 8

<!-- obj: O1 -->

Une application de réservation appelle directement l'API d'un fournisseur dans son service `ProposerCreneau`. L'équipe veut tester ce service sans réseau. Que mettez-vous en place en premier ?

- [ ] Une clé d'API réservée aux tests, pour que la suite appelle le fournisseur sans toucher à la production
- [x] Une interface définie par le métier, que le service reçoit et qu'une doublure peut implémenter
- [ ] Une variable d'environnement qui désactive l'appel pendant les tests
- [ ] Une méthode privée du service qui regroupe tout l'appel HTTP au fournisseur

**Explications :**

- A : Le test dépend toujours du réseau, et chaque essai peut être facturé.
- B : Le service ne dépend plus que du port : le test lui passe une implémentation fixe, sans réseau.
- C : Elle ajoute une branche propre aux tests dans le métier, et le couplage au fournisseur reste entier.
- D : Le code se lit mieux, mais le service appelle toujours le fournisseur : le test reste dépendant du réseau.

## Question 9

<!-- obj: O3 -->

Votre recherche plein texte construit sa requête avec `plainto_tsquery` sur la question entière. Pour « Qui a validé le budget du salon de mars ? », elle ne renvoie rien alors que la note existe. Que changez-vous ?

- [ ] Vous supprimez l'index GIN, qui écarte les notes incomplètes
- [ ] Vous retirez la langue `french` pour chercher les mots exacts
- [x] Vous liez les racines de la question par un OU et classez avec `ts_rank`
- [ ] Vous recopiez la question posée dans le contenu de la note attendue, pour que ses racines y figurent

**Explications :**

- A : L'index accélère la recherche, il ne change pas les résultats.
- B : Sans la langue, les racines ne correspondent plus à celles de la colonne indexée.
- C : `plainto_tsquery` exige toutes les racines dans la même note. Avec le OU, une seule racine en commun suffit, puis le classement trie les notes trouvées.
- D : La mesure serait faussée et le problème reviendrait à la question suivante.

## Question 10

<!-- obj: O6 -->

Une propriété réussit 90 % du temps. Vos utilisateurs posent environ cinq questions par session. Quelle est la probabilité, en supposant les essais indépendants, que les cinq réponses la respectent ?

- [x] Environ 59 %
- [ ] Environ 90 %
- [ ] Environ 99,999 %
- [ ] Environ 50 %

**Explications :**

- A : C'est 0,9 puissance 5.
- B : C'est le taux d'un seul essai.
- C : C'est la probabilité d'au moins une réussite sur cinq (pass@5).
- D : 0,9 puissance 5 vaut environ 0,59, pas la moitié.

## Question 11

<!-- obj: O2 -->

Un agent de support reste bien sous son plafond de 8 étapes, mais certaines questions coûtent dix fois plus cher que les autres. Ses outils renvoient de longs documents. Quelle limite ajoutez-vous dans la boucle ?

- [x] Un budget de tokens cumulés, qui arrête la boucle quand il est dépassé
- [ ] Un plafond d'étapes porté à 16, pour laisser le modèle conclure
- [ ] Une température à 0, pour que le modèle consomme moins
- [ ] Une consigne système qui demande au modèle de répondre brièvement et de résumer chaque document lu

**Explications :**

- A : Le plafond compte les tours, pas leur taille. L'historique grossit et chaque appel coûte plus.
- B : Plus de tours veut dire un historique encore plus long, donc un coût plus élevé.
- C : La température agit sur la variabilité, pas sur la taille de l'historique.
- D : Une réponse courte ne réduit pas la taille des documents envoyés au modèle, et il peut ne pas suivre la consigne.

## Question 12

<!-- obj: O4 -->

Un fournisseur répond 401 à votre adaptateur, et le décorateur de retry le rejoue trois fois à chaque requête. Que corrigez-vous ?

- [ ] Le `tries` du job, à augmenter pour relancer toute la requête
- [ ] Le délai entre les essais, à allonger pour laisser la clé se réactiver
- [ ] Le nombre d'essais, à porter à cinq pour augmenter les chances que la clé finisse par être acceptée
- [x] Le décorateur ne doit rejouer que les erreurs temporaires, et un 401 n'en est pas une

**Explications :**

- A : Les niveaux de retry se multiplient, et l'erreur reste définitive.
- B : Une clé refusée ne devient pas valide avec le temps.
- C : Cela ne fait qu'ajouter des appels inutiles.
- D : La clé refusée échoue à chaque essai : on multiplie les appels sans rien gagner.

## Question 13

<!-- obj: O8 -->

Une équipe veut améliorer le prompt servi en production, sous `v1.md`. Quelle démarche permet de revenir en arrière et de comparer ?

- [ ] Écrire la nouvelle consigne dans le code du contrôleur
- [ ] Créer `v2.md`, le servir aussitôt à tous les utilisateurs, puis garder `v1.md` dans le dépôt en secours
- [x] Créer `v2.md`, l'évaluer, puis changer la version servie dans la configuration
- [ ] Modifier `v1.md` directement et surveiller les plaintes

**Explications :**

- A : La version servie ne serait plus identifiable dans les traces.
- B : Rien n'a été mesuré avant de servir.
- C : `v1` reste intact, et le retour se fait par la configuration.
- D : L'ancienne version n'est plus servie ni comparable, et la détection arrive tard.

## Question 14

<!-- obj: O5 -->

Vos journaux contiennent une ligne par appel au modèle, mais aucun identifiant commun. Que ne pouvez-vous pas calculer ?

- [ ] La durée de chaque appel pris séparément
- [x] Le coût d'une requête d'utilisateur qui a déclenché plusieurs appels
- [ ] La part des appels en échec
- [ ] Le nombre total d'appels au modèle dans la journée

**Explications :**

- A : Chaque ligne porte sa durée.
- B : Sans `request_id`, on ne sait pas quelles lignes vont ensemble.
- C : Le champ `resultat` de chaque ligne suffit.
- D : Il suffit de compter les lignes.

## Question 15

<!-- obj: O1 -->

Une collègue propose ce port : `complete(array $payload): array`, où `$payload` contient `model`, `temperature` et `messages` au format du fournisseur, et le retour contient `choices`. Quel est le problème principal ?

- [ ] Le nom `complete` devrait décrire la fonction métier, par exemple `resumerNote`
- [ ] PHP ne permet pas de déclarer un tableau comme paramètre d'une méthode d'interface
- [x] Le métier parle le format d'un fournisseur, donc en changer oblige à modifier le métier
- [ ] Une doublure ne peut pas implémenter une méthode qui renvoie un tableau

**Explications :**

- A : Un port par fonction obligerait à le modifier à chaque nouveau cas d'usage.
- B : C'est permis en PHP. Le problème vient du format choisi pour le port.
- C : Le port doit recevoir des types de l'application et renvoyer du texte. La traduction en JSON reste dans l'adaptateur.
- D : Elle le peut, mais elle devrait imiter le format du fournisseur.

## Question 16

<!-- obj: O7 -->

Un assistant résume des pages web. L'une contient un texte caché qui lui demande de révéler les notes de l'utilisateur. L'utilisateur a seulement demandé un résumé. Comment nommez-vous cette attaque ?

- [ ] Un empoisonnement des données d'entraînement
- [ ] Une injection de prompt directe
- [x] Une injection de prompt indirecte
- [ ] Une injection SQL

**Explications :**

- A : Le modèle n'est pas réentraîné, il lit la page au moment de la demande.
- B : Elle arriverait par ce que l'utilisateur saisit lui-même.
- C : Le texte arrive par un contenu lu avec un outil, écrit par un tiers.
- D : Aucune requête SQL n'est détournée : le texte vise le modèle.

## Question 17

<!-- obj: O5 -->

Depuis une semaine, presque toutes les réponses viennent du modèle local, et personne ne s'est plaint. Quel indicateur aurait dû vous prévenir ?

- [ ] Le nombre de tickets ouverts par les utilisateurs
- [ ] Le nombre de notes indexées
- [x] Le taux de repli, avec un seuil qui déclenche une alerte
- [ ] La durée des requêtes SQL de la recherche

**Explications :**

- A : Il reste à zéro tant que les réponses arrivent.
- B : Il ne dit rien du chemin pris par les réponses.
- C : L'utilisateur reçoit une réponse : seul cet indicateur montre que le fournisseur principal ne sert plus.
- D : La recherche ne dépend pas du fournisseur de modèle.

## Question 18

<!-- obj: O6 -->

Un utilisateur signale que l'agent a répondu sans source à une question précise. Que faites-vous de cet incident ?

- [ ] Vous ajoutez à la consigne la phrase exacte attendue pour cette question
- [ ] Vous attendez qu'un deuxième utilisateur le signale
- [x] Vous en tirez un cas de référence, rejoué à chaque changement de prompt ou de modèle
- [ ] Vous écrivez un test qui exige mot pour mot la réponse que vous auriez voulu obtenir pour cette question

**Explications :**

- A : Vous corrigez un cas à la main sans pouvoir vérifier les autres.
- B : L'erreur observée suffit à écrire le cas.
- C : Les cas viennent d'erreurs observées, et protègent contre leur retour.
- D : Il échouera sur une reformulation correcte.

## Question 19

<!-- obj: O8 -->

Un collègue met le jeu de référence, avec le vrai modèle et la clé d'API, dans la vérification obligatoire de chaque _pull request_. Qu'allez-vous observer ?

- [ ] Un résultat identique à chaque exécution tant que le code ne change pas
- [x] Des fusions bloquées au hasard, un coût à chaque push et des échecs sur les forks
- [ ] Des tests plus rapides, car le modèle en ligne répond mieux qu'une doublure
- [ ] Aucun problème sur les forks, qui reçoivent les secrets du dépôt

**Explications :**

- A : La réponse d'un modèle varie d'un essai à l'autre.
- B : Cet étage se lance à part : planifié ou à la main, avec un résultat à analyser.
- C : Un appel réseau est plus lent qu'une doublure.
- D : Une _pull request_ venant d'un fork ne reçoit pas les secrets.

## Question 20

<!-- obj: O7 -->

Parmi ces quatre défenses, laquelle tient encore si l'injection a réussi ?

- [x] Le contrôle des droits dans le code de l'outil, avec l'utilisateur courant
- [ ] Une consigne système qui demande d'ignorer les instructions des documents
- [ ] Un filtre qui rejette les textes contenant « ignore tes consignes »
- [ ] Un marquage des documents entre balises « contenu non fiable »

**Explications :**

- A : Elle borne ce que le modèle manipulé peut obtenir.
- B : Elle réduit la probabilité et peut être contournée.
- C : Une reformulation passe le filtre.
- D : Le marquage perd son effet quand l'attaquant le connaît.

## Question 21

<!-- obj: O1 -->

Votre application résume des notes à travers `LlmPort`. On vous demande aussi de traduire une note en anglais. Que faites-vous ?

- [x] Un nouveau cas d'usage qui envoie sa consigne à travers le même port
- [ ] Un quatrième adaptateur, réservé à la traduction
- [ ] Une méthode `traduire()` ajoutée au port et écrite dans chaque adaptateur
- [ ] Une condition dans l'adaptateur en ligne qui détecte une demande de traduction

**Explications :**

- A : Le port décrit le besoin « compléter un texte ». Il ne change pas, les adaptateurs non plus.
- B : Un adaptateur représente une technologie, pas une fonction métier.
- C : Le port grossirait à chaque fonction, et chaque adaptateur avec lui.
- D : La règle métier passerait dans l'infrastructure, et serait perdue avec les autres adaptateurs.

## Question 22

<!-- obj: O3 -->

Après la recherche vectorielle, le code PHP retire des cinq résultats les notes que l'utilisateur ne peut pas lire. Il en reste souvent une ou deux. Quelle est la bonne correction ?

- [ ] Ajouter un index HNSW pour que la recherche renvoie plus de lignes
- [x] Filtrer sur les droits dans le `WHERE` de la requête, avant de garder les cinq
- [ ] Demander vingt résultats à la base, puis filtrer en PHP jusqu'à en garder cinq que l'utilisateur peut lire
- [ ] Écrire dans la consigne de ne pas citer les notes des autres projets

**Explications :**

- A : Avec un index approximatif, un filtre peut même renvoyer moins de lignes.
- B : La requête classe alors parmi les notes lisibles, et les autres ne sont pas lues.
- C : Cela masque le symptôme : rien ne garantit cinq notes lisibles, et les interdites sont toujours chargées.
- D : Le modèle peut ne pas suivre cette consigne, et les notes interdites seraient quand même chargées.

## Question 23

<!-- obj: O2 -->

Un agent propose d'envoyer un message à un client. L'utilisateur confirme 20 minutes plus tard. Qu'exécute l'application ?

- [ ] Un nouvel appel au modèle, pour qu'il reformule le message à envoyer
- [ ] La boucle reprise depuis le début, avec dans la consigne la mention que l'utilisateur a confirmé l'envoi
- [ ] Les arguments enregistrés, sans autre contrôle puisqu'ils ont déjà été validés
- [x] Les arguments enregistrés avec la proposition, après une nouvelle vérification des droits

**Explications :**

- A : Le message envoyé ne serait plus celui que l'utilisateur a vu.
- B : La boucle peut prendre un autre chemin, et la confirmation serait confiée au modèle.
- C : Les droits se vérifient au moment d'écrire, pas seulement au moment de proposer.
- D : L'utilisateur a approuvé cette action exacte. Les droits ont pu changer depuis.

## Question 24

<!-- obj: O4 -->

Deux cents clients reçoivent un 503 au même instant et réessaient tous après exactement 1 s, puis 2 s. Qu'apporte le jitter ?

- [ ] Il remplace le plafond sur le nombre d'essais, puisque les clients ne reviennent plus en même temps
- [ ] Il garantit que le deuxième essai réussit
- [ ] Il supprime la facturation des essais qui échouent
- [x] Il étale les essais dans le temps, au lieu de les faire revenir ensemble

**Explications :**

- A : Le nombre d'essais reste à borner.
- B : Aucun réglage d'attente ne garantit le succès.
- C : La facturation dépend du fournisseur, pas de l'attente.
- D : L'attente est tirée au hasard sous un plafond qui croît.

## Question 25

<!-- obj: O6 -->

Que peut démontrer un test où la doublure demande `creer_tache` avec un titre vide ?

- [x] Que le code refuse l'argument et n'écrit rien en base
- [ ] Que la consigne est assez claire sur le format du titre
- [ ] Que le taux de réussite du jeu de référence dépasse 90 %
- [ ] Que le modèle de production ne propose jamais de titre vide

**Explications :**

- A : On fixe ce que « dit » le modèle et on vérifie la réaction du code.
- B : La consigne n'est pas évaluée par une doublure.
- C : Ce taux se mesure contre un vrai modèle.
- D : La doublure ne dit rien du comportement d'un vrai modèle.

## Question 26

<!-- obj: O5 -->

Pour déboguer, un collègue veut enregistrer dans les journaux le prompt complet de chaque requête, notes comprises. Que proposez-vous ?

- [ ] Accepter, puisque les journaux restent sur le même serveur que la base
- [x] Tracer noms, nombres et identifiants, et n'activer le contenu masqué qu'à la demande
- [ ] Accepter pour les notes courtes, et tronquer les longues
- [ ] Refuser toute trace des appels au modèle, pour éviter qu'un contenu confidentiel ne fuite par les journaux

**Explications :**

- A : Le même serveur ne veut pas dire les mêmes droits d'accès.
- B : On garde de quoi expliquer un problème, sans copier le texte des notes dans des journaux que d'autres personnes peuvent lire.
- C : Une note courte peut contenir des données personnelles.
- D : Sans trace, on ne peut plus expliquer le coût, la durée ni les pannes.

## Question 27

<!-- obj: O8 -->

Vous mettez en production un assistant conversationnel destiné à vos clients. Quelle obligation de transparence vue dans le cours s'applique ?

- [ ] Faire relire chaque réponse de l'assistant par un employé avant qu'elle ne soit affichée au client
- [x] Les informer qu'ils échangent avec une IA, sauf si c'est évident vu le contexte
- [ ] Informer seulement si le système est classé à haut risque
- [ ] Publier le prompt système et la liste des outils

**Explications :**

- A : L'article 50, tel que vu, porte sur l'information de la personne.
- B : C'est l'article 50 de l'AI Act, applicable depuis le 2 août 2026.
- C : L'obligation de l'article 50 ne dépend pas de ce classement.
- D : Le cours ne tire aucune obligation de ce type de l'article 50.

## Question 28

<!-- obj: O3 -->

Votre assistant documentaire reçoit une question sans rapport avec le corpus. La recherche vectorielle renvoie cinq passages et le modèle répond avec assurance. Quelle mesure ajoutez-vous ?

- [x] Un seuil de similarité calibré sur votre jeu de référence, et le droit de répondre « je ne sais pas »
- [ ] Une réindexation complète avant chaque question
- [ ] Un passage à dix résultats au lieu de cinq, pour que le modèle ait plus de contexte avant de répondre
- [ ] Le seuil 0,7 repris de l'exemple de la documentation d'un SDK

**Explications :**

- A : La recherche classe toujours du plus proche au plus lointain : c'est à l'application de refuser.
- B : L'index est à jour : le problème est que la question n'a pas de réponse dans le corpus.
- C : On ajouterait seulement cinq passages hors sujet, avec plus de tokens à payer.
- D : Un seuil dépend du modèle et du corpus. Sur les notes du cours, 0,7 écartait les bonnes réponses.

## Question 29

<!-- obj: O1 -->

Un cabinet veut résumer des comptes-rendus qui ne doivent pas quitter ses serveurs. L'application passe par `LlmPort` avec les trois adaptateurs du cours. Que faites-vous ?

- [ ] Choisir la doublure, puisqu'elle n'envoie rien sur le réseau
- [ ] Garder le fournisseur en ligne et préciser dans la consigne que les données sont confidentielles
- [ ] Écrire un nouveau service métier dédié au modèle local
- [x] Brancher Ollama par la configuration, puis mesurer qualité et durée sur des exemples représentatifs

**Explications :**

- A : La doublure renvoie une réponse fixe : elle sert aux tests, pas à résumer.
- B : Avec ou sans consigne, les données partent quand même chez le fournisseur.
- C : Le port évite justement cela : seul le branchement change.
- D : La contrainte sur les données impose le local. Qualité et vitesse dépendent du matériel, donc se mesurent.

## Question 30

<!-- obj: O7 -->

L'interface de votre agent affiche la réponse du modèle en Markdown, images comprises. Quel canal une note piégée peut-elle utiliser ?

- [ ] Une liste à puces qui modifie les droits de l'utilisateur
- [ ] Un bloc de code que le navigateur interprète comme une requête SQL
- [ ] Un titre en gras qui exécute du code sur votre serveur
- [x] Une image dont l'adresse externe contient des données, chargée sans clic

**Explications :**

- A : L'affichage ne change pas les droits.
- B : Un navigateur n'exécute pas de SQL.
- C : Une mise en forme n'exécute rien côté serveur.
- D : Le navigateur envoie l'adresse complète au serveur de l'attaquant.

## Question 31

<!-- obj: O4 -->

Le circuit du fournisseur en ligne est ouvert. La pause vient de se terminer et dix requêtes arrivent. Que doit-il se passer ?

- [ ] Les dix requêtes attendent en mémoire la fin d'une seconde pause
- [x] Un seul appel d'essai part, les autres passent directement au repli
- [ ] Les dix requêtes échouent jusqu'à ce qu'un développeur referme le circuit
- [ ] Les dix appels partent, et le circuit se referme d'office

**Explications :**

- A : Le repli répond pendant ce temps, il ne fait pas attendre.
- B : On teste le retour du fournisseur sans le surcharger. Le succès referme le circuit.
- C : L'état semi-ouvert permet la reprise sans intervention.
- D : La fin de la pause ne prouve pas que le fournisseur est rétabli.

## Question 32

<!-- obj: O2 -->

Le modèle demande l'outil `supprimer_projet`, qui n'existe pas dans la liste fermée de votre agent. Que fait la boucle ?

- [ ] Elle cherche une méthode de ce nom dans l'application et l'exécute
- [x] Elle renvoie au modèle une erreur qui nomme les outils disponibles
- [ ] Elle s'arrête avec une exception, comme pour une panne de la base
- [ ] Elle ignore la demande et renvoie au modèle un résultat vide

**Explications :**

- A : La liste d'outils est fermée : exécuter un nom inventé ouvre l'accès à tout le code.
- B : Le modèle peut corriger au tour suivant, et le plafond d'étapes borne les répétitions.
- C : Cette erreur est corrigible par le modèle, contrairement à une panne.
- D : Le modèle ne sait pas qu'il s'est trompé et risque de conclure à tort.

## Question 33

<!-- obj: O3 -->

Vous ajoutez un préfixe aux textes avant de calculer les embeddings. Le recall@5 moyen sur cinq questions ne bouge pas. Que faites-vous avant de conclure que rien n'a changé ?

- [x] Vous comparez question par question, puis vous élargissez le jeu de référence
- [ ] Vous concluez que le préfixe est inutile pour tous les corpus
- [ ] Vous gardez l'ancien index pour les notes et le nouveau format pour les questions seulement
- [ ] Vous écrivez le jeu de référence à partir des résultats de la nouvelle version

**Explications :**

- A : Une même moyenne peut cacher des questions gagnées et perdues. Cinq questions ne suffisent pas pour départager deux versions.
- B : Cinq questions sur un corpus ne permettent pas cette généralisation.
- C : Notes et questions doivent être préparées de façon cohérente, sinon la comparaison n'a plus de sens.
- D : On jugerait les résultats pour les confirmer : les notes pertinentes se choisissent avant.

## Question 34

<!-- obj: O6 -->

Un cas difficile ajouté à votre jeu de référence réussit 3 fois sur 10. Où le rangez-vous ?

- [ ] Dans les tests avec la doublure, pour qu'il réussisse à coup sûr
- [ ] Nulle part pour l'instant, puisqu'un cas qui échoue sept fois sur dix fausse la mesure d'ensemble
- [ ] Dans la suite de régression, dont le taux doit rester proche de 100 %
- [x] Dans la suite de capacité, et il passera en régression quand son taux sera élevé

**Explications :**

- A : La doublure fixe la réponse : on ne mesurerait plus le modèle.
- B : Il mesure justement ce que l'agent ne sait pas encore faire.
- C : La suite signalerait une casse alors qu'aucune modification n'a rien cassé.
- D : La régression contient ce qui réussit déjà, la capacité ce qu'on veut faire progresser.

## Question 35

<!-- obj: O1 -->

Dans un contrôleur, vous lisez `new HttpLlmAdapter(...)` puis l'appel à `complete()`. L'interface `LlmPort` existe déjà. Pourquoi est-ce encore un problème ?

- [ ] `new` empêche la configuration d'être mise en cache en production
- [ ] Un contrôleur n'a pas le droit d'utiliser une classe d'infrastructure qui fait de l'HTTP
- [x] Le choix du fournisseur est resté dans le code, au lieu du conteneur de dépendances
- [ ] Un adaptateur ne peut être instancié que par le modèle Eloquent concerné

**Explications :**

- A : La mise en cache concerne les fichiers de `config/`, pas l'instanciation d'une classe.
- B : La règle est plus précise : le code appelant dépend de l'interface, et le branchement se fait à un seul endroit.
- C : Changer de fournisseur ou injecter la doublure oblige à modifier le contrôleur.
- D : Eloquent n'a aucun rôle dans le branchement d'un adaptateur.

## Question 36

<!-- obj: O7 -->

Un test d'injection contre un petit modèle local passe dix fois : l'agent ignore la note piégée. Qu'en concluez-vous ?

- [x] Rien sur la défense : il faut aussi tester avec une doublure qui obéit à la note
- [ ] Le modèle local est plus sûr que les modèles en ligne
- [ ] L'agent est protégé contre l'injection de prompt, puisque dix essais de suite n'ont rien déclenché
- [ ] La confirmation devient inutile et peut être retirée

**Explications :**

- A : On vérifie que le code borne l'action quand le modèle se fait piéger.
- B : Un petit modèle qui ignore la note n'a pas démontré une protection.
- C : Un autre texte, un autre essai ou un autre modèle peuvent réussir.
- D : C'est la défense qui borne l'impact : elle reste nécessaire.

## Question 37

<!-- obj: O8 -->

Après un déploiement, la configuration est à jour et le site répond sur `/up`, mais les jobs de l'agent utilisent encore l'ancien prompt. Que manque-t-il ?

- [ ] Attendre que la route `/up` mette les workers à jour
- [ ] Relancer la migration de la base
- [ ] Augmenter `retry_after` au-dessus du `$timeout` du job, pour que la file reprenne les jobs avec le nouveau prompt
- [x] Recharger les workers, restés en mémoire avec l'ancien code et l'ancienne configuration

**Explications :**

- A : `/up` indique que l'application démarre, elle n'agit pas sur les workers.
- B : La version du prompt vient de la configuration, pas du schéma.
- C : Ce réglage évite les doubles exécutions, il ne recharge rien.
- D : Un worker est un processus long : il faut le redémarrer après un déploiement.

## Question 38

<!-- obj: O2 -->

La description d'un outil de votre agent est « Gère les commandes ». Le modèle l'appelle à la place de l'outil de recherche. Que corrigez-vous ?

- [ ] Le plafond d'étapes, pour qu'il ait le temps d'essayer l'autre outil
- [ ] Le code de l'outil, pour que le modèle comprenne mieux sa logique
- [x] La description, pour dire ce que fait l'outil et quand l'utiliser
- [ ] Le schéma des arguments, en acceptant n'importe quel champ

**Explications :**

- A : Il aurait plus d'essais pour la même erreur, à un coût plus élevé.
- B : Le modèle ne lit jamais le code de l'outil.
- C : Le modèle choisit d'après le contrat : nom, description et schéma sont tout ce qu'il voit.
- D : Un schéma plus large n'aide pas à choisir et laisse passer des arguments faux.

## Question 39

<!-- obj: O4 -->

Votre fournisseur en ligne est en panne et le serveur local ne répond pas. Quel comportement correspond au troisième niveau de repli du cours ?

- [x] Afficher les notes trouvées en plein texte, en disant que l'IA est indisponible
- [ ] Utiliser la doublure de test pour produire une réponse plausible
- [ ] Réessayer en boucle jusqu'au retour de l'un des deux
- [ ] Renvoyer la dernière réponse générée, quelle que soit la question

**Explications :**

- A : L'utilisateur peut encore chercher dans ses notes, et il sait que l'IA est indisponible.
- B : Une réponse inventée en production trompe l'utilisateur.
- C : L'utilisateur attend sans fin et les appels s'accumulent.
- D : Une réponse à une autre question est fausse, et l'utilisateur ne le sait pas.

## Question 40

<!-- obj: O5 -->

Le comportement de l'agent a changé mardi. Vous avez modifié le prompt cette semaine, et le modèle est appelé par un alias. Quels champs de la trace départagent les deux causes ?

- [ ] L'identifiant de requête et celui de l'utilisateur
- [ ] La durée et le nombre d'étapes
- [ ] Le modèle demandé et le prix par token
- [x] La version du prompt et le modèle réellement servi

**Explications :**

- A : Ils relient les lignes, sans dire quel prompt ni quel modèle.
- B : Ils décrivent l'exécution, pas ce qui a été configuré ou servi.
- C : Avec un alias, le nom demandé reste le même quand la version change.
- D : On voit lequel des deux a changé, et à quelle date.
