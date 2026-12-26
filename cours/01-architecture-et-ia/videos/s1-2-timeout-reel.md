# Vidéo : Le timeout réel d'un appel d'IA dans un contrôleur

- Durée estimée : entre 4:58 et 6:17 (140 à 110 mots par minute, pauses comprises, attentes accélérées en plus ; limite FYC : 8 min), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran.
- Format : écran réel. Quentin contrôle son ordinateur et lance les commandes pendant la prise. Les indications entre crochets ne se lisent pas.
- Mots : 681
- Place dans le parcours : section 2.1 du chapitre 01 (S1.2, étude de cas). L'apprenant a déjà lu « Lundi, 9 h » et « Lundi, 9 h 01 » : il connaît l'explication par écrit (le texte renvoie à cette vidéo juste après). La vidéo la lui fait **voir** et lui laisse **parier** avant. Il a fini S1.1, il connaît PHP et Laravel, il n'a encore rien vu sur l'IA.
- Ce que le spectateur doit retenir : le délai qui coupe un appel d'IA lent n'est pas celui qu'on attend (PHP), et un utilisateur parti ne libère pas le processus. Le tableau des trois délais est dans le support (2.1) et dans le README de `etude/`.
- Source : dépôt de l'étude de cas (archive `fyc-tp.zip` du dossier du chapitre, dossier `etude/`, branche `fyc-etude-s1-2`, scénarios 2 et 3). Les affirmations (PHP ne compte pas l'attente réseau, délai de 30 s du client HTTP de Laravel, 60 s de nginx) sont sourcées dans la section 2.1 et dans `livrables/bibliographie.md`. La facturation d'un appel abandonné n'est volontairement pas dite dans la vidéo : le support l'explique avec la prudence qu'il faut.

## Script

[Écran : l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA »]

Vous venez de lire ce qui se passe quand le fournisseur d'IA se met à ralentir. Dans cette vidéo, on va reproduire la panne en local, sur l'application de notes, pour répondre à une question précise : quand l'IA met trop de temps à répondre, qui coupe la requête, et au bout de combien de temps ?

[Écran : le dossier `etude/` dans le dépôt du TP, puis `etude/compose.yaml`, les trois services surlignés un par un]

Dans le dépôt du TP, il y a un dossier etude, avec tout ce qu'il faut pour faire ce test. C'est une petite version de ce qu'on aurait en production, avec trois services dans Docker. Le premier, c'est nginx, le serveur web, qui reçoit les requêtes. Derrière, il y a PHP, qui fait tourner l'application. Et le troisième remplace Mistral : c'est un faux fournisseur d'IA, dont on peut choisir le temps de réponse. Comme ça, on provoque la panne quand on veut, sans clé et sans rien payer.

[Terminal : `LLM_DELAI=90 docker compose -f etude/compose.yaml up -d faux-llm`]

Je commence par régler ce faux fournisseur pour qu'il mette quatre-vingt-dix secondes à répondre.

[Écran : incrustation « PHP : 30 s. nginx : 60 s. Fournisseur : 90 s. »]

En face, on connaît déjà deux limites. PHP a un temps d'exécution maximum de trente secondes, et nginx attend la réponse de PHP pendant soixante secondes. Donc la requête sera coupée avant que l'IA réponde. Avant que je lance le test, mettez en pause et notez qui va couper, selon vous.

[Pause de 6 secondes]

[Terminal : `etude/charge.sh 1`, chrono à l'écran, attente accélérée]

Pour simuler un utilisateur, j'utilise un petit script qui crée une note, puis qui clique sur le bouton pour la résumer. Je le lance, et au bout de trente secondes, on reçoit une erreur 500. Le premier réflexe, c'est de se dire que c'est PHP, puisque sa limite est justement de trente secondes. Pour en être sûr, on va regarder les logs.

[Terminal : `docker compose -f etude/compose.yaml logs php | grep "cURL error"`]

Dans les logs de PHP, je vois cURL error 28, operation timed out, après trente secondes. Cette erreur vient du client HTTP de Laravel, celui qui envoie la requête à l'IA. Donc c'est lui qui a abandonné, et pas la limite de PHP.

La limite de PHP ne compte que le temps passé à exécuter du code. Pendant qu'il attend une réponse du réseau, son compteur n'avance pas. Le client HTTP de Laravel, lui, a son propre délai, qui est aussi de trente secondes par défaut. Notre contrôleur n'en précise aucun, donc c'est celui-là qui s'applique. Franchement, c'est le genre de réglage qu'on ne va jamais regarder.

[Terminal : `NGINX_DELAI=20 docker compose -f etude/compose.yaml up -d nginx`, puis `etude/charge.sh 1`, attente accélérée]

Dans ce premier test, c'est l'application qui a coupé. Mais en production, le serveur web ou le proxy placé devant peut avoir un délai plus court. Donc on va voir ce qui change quand c'est lui qui coupe en premier. Je règle nginx sur vingt secondes, je laisse l'IA à quatre-vingt-dix, et je relance le même test.

Cette fois, on a une erreur 504 au bout de vingt secondes. C'est nginx qui l'a envoyée, parce qu'il en a eu assez d'attendre PHP. L'utilisateur voit une page d'erreur, et on pourrait croire que la requête est terminée.

[Terminal : `curl -s http://localhost:8080/fpm-status | grep "^active processes"`, lancé 24 s après le clic → `active processes: 2`]

Pour le vérifier, je regarde combien de processus PHP travaillent encore, quatre secondes après l'erreur. Il y en a deux. Le premier, c'est normal, c'est celui qui répond à la commande que je viens de lancer. Le deuxième, c'est celui de notre clic. Il attend toujours la réponse de l'IA, alors que l'utilisateur a déjà reçu son erreur. Et il reste occupé jusqu'à trente secondes, quand le client HTTP de Laravel abandonne à son tour.

C'est un vrai problème, parce que notre serveur n'a que huit processus. Si les utilisateurs voient une erreur et recliquent, chaque clic en occupe un de plus. Et quand les huit sont pris, plus personne ne peut ouvrir le site.

[Écran : tableau des trois délais : PHP, client HTTP de Laravel, serveur web]

Donc on a trois délais, dans trois couches différentes : celui de PHP, celui du client HTTP et celui du serveur web. Et aucun n'a été choisi pour un appel à une IA. On verra comment les régler correctement en séance 3.

[Écran : le README de `etude/`, « Scénario 1 »]

En attendant, vous pouvez refaire ces tests chez vous, toutes les commandes sont dans le README du dossier etude. Il y a aussi un scénario que je ne vous ai pas montré, avec dix utilisateurs qui cliquent en même temps. Lancez-le, et regardez combien de temps met la page d'accueil à s'ouvrir.

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Écran : l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA » | 0:26 |
| 0:26 | Écran : le dossier `etude/` dans le dépôt du TP, puis `etude/compose.yaml`, les trois services surlignés un par un | 1:09 |
| 1:09 | Terminal : `LLM_DELAI=90 docker compose -f etude/compose.yaml up -d faux-llm` | 1:15 |
| 1:15 | Écran : incrustation « PHP : 30 s. nginx : 60 s. Fournisseur : 90 s. » | 1:46 |
| 1:46 | Terminal : `etude/charge.sh 1`, chrono à l'écran, attente accélérée | 2:16 |
| 2:16 | Terminal : `docker compose -f etude/compose.yaml logs php \| grep "cURL error"` | 3:07 |
| 3:07 | Terminal : `NGINX_DELAI=20 docker compose -f etude/compose.yaml up -d nginx`, puis `etude/charge.sh 1`, attente accélérée | 3:53 |
| 3:53 | Terminal : `curl -s http://localhost:8080/fpm-status \| grep "^active processes"`, lancé 24 s après le clic → `active processes: 2` | 4:48 |
| 4:48 | Écran : tableau des trois délais : PHP, client HTTP de Laravel, serveur web | 5:08 |
| 5:08 | Écran : le README de `etude/`, « Scénario 1 » | 5:33 |

Sous-titres : vérifier « nginx », « PHP », « Laravel », « cURL » et « Mistral » dans la transcription automatique.

## À faire au tournage

- Prérequis : Docker, dépôt du TP (archive `fyc-tp.zip` du dossier du chapitre) sur la branche `fyc-etude-s1-2`, application démarrée (`docker compose -f etude/compose.yaml up -d --build`, puis la migration indiquée dans le README de `etude/`).
- Police 18 pt au moins, thème contrasté, une seule fenêtre à la fois.
- Deuxième test : lancer `etude/charge.sh 1` dans un terminal et la commande `fpm-status` dans un autre, 24 secondes après le clic. Après 30 secondes, le processus est libéré et le résultat n'est plus le bon.
- Les sorties citées (500 à 30 s, `cURL error 28`, 504 à 20 s, deux processus actifs 4 s après) viennent du README de `etude/`, à confirmer avant la prise. Si une valeur diffère, corriger le script, pas la prise.
- Accélérer les attentes au montage.
- Non chronométré à voix haute : à faire à la première prise.
