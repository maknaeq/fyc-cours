# Vidéo : Le timeout réel d'un appel d'IA dans un contrôleur

- Durée cible : environ 3 min (limite FYC : 8 min). Estimation pour ce texte : entre 2 min 51 et 3 min 35 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : screencast terminal, police 18 pt au moins, thème contrasté, une seule fenêtre à la fois. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 384
- Place dans le parcours : section 2.1 du chapitre 01 (S1.2, étude de cas). L'apprenant a déjà lu « Lundi, 9 h » et « Lundi, 9 h 01 » : il connaît l'explication par écrit (le texte renvoie à cette vidéo juste après). La vidéo la lui fait **voir** et lui laisse **parier** avant. Il a fini S1.1, il connaît PHP et Laravel, il n'a encore rien vu sur l'IA.
- Ce que le spectateur doit retenir : le délai qui coupe un appel d'IA lent n'est pas celui qu'on attend (PHP), et un utilisateur parti ne libère pas le processus. Le tableau des trois délais est dans le support (2.1) et dans le README de `etude/`.
- Source : dépôt de l'étude de cas (archive `fyc-tp.zip` du dossier du chapitre, dossier `etude/`, branche `fyc-etude-s1-2`, scénarios 2 et 3). Les affirmations (PHP ne compte pas l'attente réseau, délai de 30 s du client HTTP de Laravel, 60 s de nginx) sont sourcées dans la section 2.1 et dans `livrables/bibliographie.md`. La facturation d'un appel abandonné n'est volontairement pas dite dans la vidéo : le support l'explique avec la prudence qu'il faut.

## Script

[Écran : l'application de notes, puis le terminal dans `etude/`]

Vous venez de lire ce qui se passe quand le fournisseur d'IA ralentit. Là, on va le reproduire, parce que le voir arriver, c'est beaucoup plus parlant.

[Écran : arborescence de `etude/`, puis `LLM_DELAI=90 docker compose -f etude/compose.yaml up -d faux-llm`]

Donc je suis dans le dossier etude. Dedans, on a l'appli de notes, nginx devant, PHP derrière avec huit processus, et un petit service qui joue le rôle du fournisseur d'IA. Son seul travail, c'est de répondre lentement. Je le règle sur quatre-vingt-dix secondes. Donc quand un utilisateur clique sur « Résumer », sa réponse va mettre une minute et demie à arriver.

[Écran : incrustation « PHP : 30 s. Serveur web : 60 s. Fournisseur : 90 s. »]

Sur ce projet, PHP est réglé à trente secondes, et nginx à soixante. Avant que je lance, mettez la vidéo en pause et notez qui, selon vous, va couper l'appel.

[Pause de 6 secondes]

[Terminal : `etude/charge.sh 1`, chrono, attente accélérée]

Je lance un clic. Et au bout de trente secondes, on a une erreur 500. Le réflexe, c'est de se dire que c'est PHP, puisqu'il est réglé à trente secondes. C'est aussi ce que j'aurais dit. On va vérifier dans le journal de PHP.

[Terminal : `docker compose -f etude/compose.yaml logs php | grep "cURL error"`]

Là, je vois cURL error 28, operation timed out, après trente secondes. Donc ce n'est pas PHP, c'est le client HTTP de Laravel qui a abandonné. Il a un délai de trente secondes par défaut, et personne ne l'a choisi. Notre contrôleur n'en fixe aucun, donc il récupère celui du framework. Franchement, c'est le genre de réglage qu'on ne va jamais regarder.

[Terminal : `NGINX_DELAI=20 ...`, puis `etude/charge.sh 1`]

Ensuite, je mets devant un serveur plus pressé. Je règle nginx sur vingt secondes et je relance le même clic. Cette fois, on a une erreur 504 au bout de vingt secondes. C'est nginx qui répond à l'utilisateur, et l'utilisateur, lui, il est parti.

[Terminal : `curl -s localhost:8080/fpm-status | grep "^active processes"` → `active processes: 2`]

Mais côté serveur, ce n'est pas fini. Je regarde l'état de PHP quatre secondes après : on a deux processus actifs. Le premier, c'est celui qui affiche cette page d'état. Le deuxième, c'est notre clic. Il attend toujours la réponse du fournisseur, alors que plus personne ne l'écoute. Et il ne sera libéré qu'à trente secondes, quand le client HTTP abandonnera à son tour.

[Écran : tableau des trois délais]

Donc on a trois délais, posés par trois couches différentes, et aucun n'a été choisi pour cet appel. Comment les régler correctement, on le verra en séance 3. En attendant, le dossier est dans le dépôt du chapitre : lancez le deuxième scénario vous-même, et notez d'abord qui va couper.

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | l'application de notes, puis le terminal dans `etude/` | 0:15 |
| 0:15 | arborescence de `etude/`, puis `LLM_DELAI=90 docker compose -f etude/compose.yaml up -d faux-llm` | 0:49 |
| 0:49 | incrustation « PHP : 30 s. Serveur web : 60 s. Fournisseur : 90 s. » | 1:11 |
| 1:11 | Terminal : `etude/charge.sh 1`, chrono, attente accélérée | 1:35 |
| 1:35 | Terminal : `docker compose -f etude/compose.yaml logs php \| grep "cURL error"` | 2:09 |
| 2:09 | Terminal : `NGINX_DELAI=20 ...`, puis `etude/charge.sh 1` | 2:33 |
| 2:33 | Terminal : `curl -s localhost:8080/fpm-status \| grep "^active processes"` → `active processes: 2` | 3:08 |
| 3:08 | tableau des trois délais | 3:35 |

## À faire au tournage

- Prérequis : Docker, dépôt du TP (archive `fyc-tp.zip` du dossier du chapitre) sur la branche `fyc-etude-s1-2`, application démarrée (`docker compose -f etude/compose.yaml up -d --build`, puis la migration indiquée dans le README de `etude/`). Le script suppose le faux fournisseur réglé à 90 s avant la prise (première commande à l'écran).
- Le script n'a pas été tourné : les sorties citées (500 à 30 s, `cURL error 28`, 504 à 20 s, deux processus actifs 4 s après) viennent du README de `etude/`, à confirmer sur la première prise. Si une valeur diffère, corriger le script, pas la prise.
- Le texte est écrit pour être dit **pendant** que les commandes tournent : pendant les attentes accélérées, continuer à parler (« alors, on attend… ») plutôt que laisser le silence. Seule vraie pause : celle du pari.
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite. Si la prise dépasse 3 min, couper la phrase sur « une minute et demie » et la phrase de récapitulatif avant les explications.
- Sous-titres : vérifier « nginx », « PHP », « Laravel », « cURL » et « fpm-status » dans la transcription automatique.
