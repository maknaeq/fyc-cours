# Vidéo : La boucle d'agent dessinée pas à pas

- Durée cible : environ 5 min 30 (budget de 6 min dans `livrables/scenarisation.md`, limite FYC : 8 min). Sujet complexe n° 1 du cours.
- Intervenant : Timothé Geoffroy, voix sur un dessin fait en direct (tablette ou tableau blanc filmé de face), pas de face caméra. Ton : celui d'un collègue qui explique au tableau, posé, sans effet de présentation.
- Format : un plan de l'application au début, puis le dessin qui se construit au rythme de la voix. Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 549 (140 mots par minute). La voix tient en 3 min 55, le reste est le temps de dessin et un silence de trois secondes.
- Place dans le parcours : tout début de S2.2, avant le support écrit. L'apprenant sort de S2.1 : il sait ce qu'est un appel d'outil (le modèle demande, le code vérifie et exécute), sur un seul aller-retour. La vidéo lui montre ce qui se passe quand on rappelle le modèle plusieurs fois, et pourquoi la boucle doit avoir des sorties. Le support (sections 2.2 à 2.4) reprend chaque point par écrit, le TP S2.4 lui fait écrire la boucle.
- Ce que le spectateur doit retenir : une boucle d'agent ne s'arrête jamais par hasard. Elle sort sur une raison connue (répondu, ne sait pas, plafond atteint, attente de l'utilisateur), et c'est le code qui la choisit.
- Source : le squelette du TP S2.4 ([xKaan/fyc-tp](https://github.com/xKaan/fyc-tp), branche `fyc-tp-s2`), `app/Application/Agent/StopReason.php` pour les quatre raisons et `NoteAgent.php` pour le plafond d'étapes. Les noms dits à voix haute sont ceux du code. Aucun chiffre ni affirmation sourcée en dehors du code n'est donné dans la vidéo.

## Script

[Écran : la page de l'assistant NoteFlow dans le navigateur. On tape la question « Qui s'occupe de l'export PDF, et est-ce qu'on a une tâche pour ça ? », la réponse s'affiche avec sa note en source]

Vous posez cette question à l'assistant de NoteFlow. Quelques secondes plus tard, il vous répond, avec la bonne note en source. Entre les deux, le modèle a été appelé trois fois. On va dessiner ce qui s'est passé, tour par tour.

[Dessin : page vide. Un rectangle à gauche « Code NoteFlow », un rectangle à droite « Modèle »]

À gauche, il y a votre code. À droite, le modèle. Le modèle ne voit ni la base ni les notes. Il ne reçoit que ce que votre code lui envoie.

[Dessin : flèche du code vers le modèle, étiquette « consigne + question + contrats des outils »]

Au premier tour, le code lui envoie la consigne, la question, et la description des outils qu'il a le droit de demander.

[Dessin : flèche du modèle vers le code, étiquette « chercher_notes "export PDF" »]

Le modèle ne répond pas avec du texte. Il demande un outil, chercher_notes, avec la recherche « export PDF ». Il demande, il n'exécute rien. C'est votre code qui vérifie que l'outil existe et que les arguments tiennent la route, puis qui fait la recherche avec les droits de l'utilisateur.

[Dessin : petit encadré « vérifie et exécute » côté code, puis flèche du code vers le modèle « 2 notes trouvées »]

Le résultat repart vers le modèle, et c'est là que la boucle commence. Le code rappelle le modèle avec tout l'historique : la question, sa demande, et les deux notes.

[Dessin : la flèche se referme en boucle. Un compteur « tour 2 » apparaît au-dessus]

Au deuxième tour, le modèle demande lister_taches_ouvertes, pour voir si une tâche existe déjà. Même chemin. Le code vérifie, exécute, et renvoie le résultat.

[Dessin : compteur « tour 3 ». Flèche du modèle vers le code avec un texte court qui se termine par « [note:18] »]

Au troisième tour, le modèle répond enfin par du texte, et il cite la note 18. On pourrait s'arrêter là. Le code fait quand même une dernière vérification. Il regarde si la note 18 fait bien partie de ce que les outils ont renvoyé pendant cette conversation. C'est le cas, donc la boucle s'arrête, et elle note pourquoi : Answered, l'agent a répondu.

[Dessin : la boucle complète reste à l'écran trois secondes, sans voix]

Voilà la boucle. Un tour, c'est un appel au modèle. Tant qu'il demande des outils, on continue. Quand il répond, on vérifie et on sort.

[Dessin : on efface la réponse du tour 3. À la place, le modèle redemande chercher_notes « export PDF », et encore au tour 4]

Maintenant, imaginez que ça se passe moins bien. Au troisième tour, le modèle relance exactement la même recherche. Au quatrième aussi. Rien dans ce qu'on vient de dessiner ne l'arrête. Si on le laisse faire, il tourne jusqu'à ce que quelqu'un coupe, et chaque tour se paie en temps et en tokens.

[Dessin : une barre en travers de la boucle, étiquette « plafond : 5 tours », avec une sortie vers « StepLimit »]

C'est donc le code qui fixe un plafond, cinq tours par exemple. Au cinquième, on sort, et on note la raison : StepLimit, le plafond est atteint. L'utilisateur voit un message clair, et vous retrouvez dans le journal l'endroit où ça a coincé.

[Dessin : une deuxième sortie part de l'encadré de vérification, vers « DontKnow »]

Il y a une autre sortie, du côté de la vérification. Si le modèle répond sans citer de note, ou s'il cite une note qu'il n'a jamais reçue, on ne le croit pas sur parole. L'assistant dit alors qu'il ne sait pas. La raison s'appelle DontKnow.

[Dessin : retour au tour 2. Cette fois, le modèle demande creer_tache « Relancer le client pilote ». Une sortie vers « AwaitingApproval », à côté un petit écran avec un bouton « Confirmer »]

La dernière sortie arrive quand le modèle veut écrire. Disons qu'il demande creer_tache. Le code ne l'exécute pas. Il enregistre l'action exacte, il arrête la boucle sur AwaitingApproval, et il montre un bouton à l'utilisateur. La tâche ne sera créée qu'après son clic, par une autre requête, avec ses droits vérifiés une nouvelle fois.

[Écran : la boucle avec ses quatre sorties, chacune d'une couleur et avec son nom : Answered, DontKnow, StepLimit, AwaitingApproval]

Les quatre sorties sont à l'écran. Quand vous écrirez votre boucle au TP, il n'y aura pas d'autre façon d'en sortir. Aucune n'arrive par hasard, et à chaque fois, c'est votre code qui décide, pas le modèle.

[Écran : carton « Support S2.2, section 2.1 »]

Avant d'écrire votre propre boucle, ouvrez le support. Il commence par une question qu'on a laissée de côté ici, celle de savoir si vous avez vraiment besoin d'un agent.

## Plan de montage

| Temps | Plan | Écran |
|-------|------|-------|
| 0:00 | Screencast | Assistant NoteFlow dans le navigateur, question tapée, réponse avec sa source |
| 0:20 | Dessin | Page vide, les deux rectangles « Code NoteFlow » et « Modèle » |
| 0:35 | Dessin | Tour 1 : flèche vers le modèle, demande `chercher_notes`, encadré « vérifie et exécute », résultat renvoyé |
| 1:20 | Dessin | La flèche se referme, tour 2 avec `lister_taches_ouvertes` |
| 1:45 | Dessin | Tour 3 : texte qui cite `[note:18]`, vérification, sortie « Answered » |
| 2:15 | Dessin | Silence de trois secondes sur la boucle complète |
| 2:35 | Dessin | Réponse effacée, même recherche relancée aux tours 3 et 4 |
| 3:00 | Dessin | Barre du plafond, sortie « StepLimit » |
| 3:30 | Dessin | Sortie « DontKnow » depuis la vérification |
| 3:55 | Dessin | Retour au tour 2, `creer_tache`, sortie « AwaitingApproval » et bouton « Confirmer » |
| 4:35 | Incrustation | Les quatre sorties en couleur, avec leur nom |
| 5:00 | Carton | « Support S2.2, section 2.1 » |

## À faire au tournage

- Le premier plan demande un agent qui fonctionne : prendre la branche corrigée du TP (`fyc-tp-s2-correction`), avec l'application lancée et les notes indexées. Remplacer `[note:18]` dans le dessin par l'identifiant de la note réellement citée.
- Ne pas montrer le code de `NoteAgent::ask()` : c'est l'étape 5 du TP S2.4. Le dessin suffit, et les noms des quatre raisons viennent de `StopReason.php`, qui est déjà dans le squelette.
- Préparer le dessin au crayon léger avant la prise, puis le repasser en direct au rythme de la voix. Garder les mêmes couleurs pour les sorties que dans le schéma `assets/boucle-agent.png` (FYC-60) quand il sera prêt.
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier dans la transcription automatique les noms d'outils (`chercher_notes`, `lister_taches_ouvertes`, `creer_tache`) et les quatre raisons d'arrêt (Answered, DontKnow, StepLimit, AwaitingApproval), à écrire telles qu'elles sont dans le code.

Minutages calés sur 140 mots par minute et sur des temps de dessin estimés : à recaler sur la première prise.
