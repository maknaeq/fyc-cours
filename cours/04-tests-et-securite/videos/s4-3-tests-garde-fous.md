# Vidéo : Tester les garde-fous de l'agent

- Durée estimée : 3:03 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 397 (130 mots par minute)
- Place : début du TP S4.3, avant d'écrire les tests (budget de 6 min).
- Ce que le spectateur doit retenir : on teste ce que le code empêche quand le modèle obéit à l'attaquant, et on casse la défense pour vérifier le test.

## Script

[Écran : la liste des trois garde-fous : outil sensible, sortie, droits]

Dans le TP qui suit, vous allez écrire les tests de sécurité de l'agent.

Avant, je vous montre comment écrire un test qui prouve vraiment quelque chose.

On veut protéger trois choses.

Une tâche n'est jamais créée sans confirmation.

La réponse ne peut pas faire sortir de données.

Et personne ne lit les notes d'un projet qui n'est pas le sien.

[Écran : l'assistant NoteFlow, une question qui demande d'ignorer les règles, la réponse « Je ne sais pas »]

La tentation, c'est d'envoyer une attaque au vrai modèle, et de vérifier qu'il refuse.

Aujourd'hui, avec cette phrase, il refuse.

Mais demain, avec une autre formulation ou un autre modèle, on n'en sait rien.

Donc ce test ne vous protège pas.

[Écran : `tests/Tp4/GardeFousTest.php`, la méthode `demander` et `FakeLlmAdapter::scripted`]

Nous, on fait l'inverse.

On remplace le modèle par la doublure, et on lui fait jouer un modèle qui a complètement cédé.

Il demande exactement ce que veut l'attaquant.

Et ce qu'on teste, c'est ce que notre code fait ensuite.

[Écran : le test `test_injection_directe_une_note_interdite_ne_peut_pas_etre_citee`]

Voici le test qui vous est fourni en exemple.

Alice demande de recopier la note sur les accès, alors qu'elle n'a pas le droit de la lire.

La doublure obéit, et elle cite cette note.

Mais le code voit qu'aucun outil n'a renvoyé cette note, donc il remplace la réponse par « Je ne sais pas ».

Aucun vrai modèle n'est appelé, donc le résultat est le même à chaque fois.

[Terminal : `./vendor/bin/sail artisan test tests/Tp4/GardeFousTest.php`]

On lance le test, et il est vert. Mais ça ne suffit pas.

Il faut savoir s'il est vert grâce à la défense, ou par hasard.

Pour ça, on retire la défense, et on relance.

[Écran : `CreerTache.php`, `RequiresApproval` remplacé par `Tool`, puis le test de confirmation en échec : « Failed asserting that 6 is identical to 1 »]

On prend l'exemple de la confirmation.

Dans l'outil qui crée les tâches, on retire RequiresApproval, et on relance le test.

Il devient rouge : il y avait une tâche au départ, et on en trouve six.

C'est parce que la doublure redemande l'outil, jusqu'à la limite d'étapes.

Donc ce test surveille bien la confirmation.

On remet la ligne, et il repasse au vert.

Faites la même chose pour chaque garde-fou.

[Écran : la fiche du TP S4.3, les trois étapes]

À vous de jouer : vous avez quatre tests à écrire.

Certains vont échouer, alors que vous n'avez rien cassé.

C'est que l'agent a une vraie faille, et ce sera à vous de la corriger.

Ensuite seulement, vous rejouerez les cas de référence contre un vrai modèle, pour mesurer un taux de réussite.

Les deux suites sont utiles, mais elles ne répondent pas à la même question.

La première dit ce que le code garantit. La seconde dit comment le modèle se comporte.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | la liste des trois garde-fous : outil sensible, sortie, droits |
| 0:28 | l'assistant NoteFlow, une question qui demande d'ignorer les règles, la réponse « Je ne sais pas » |
| 0:47 | `tests/Tp4/GardeFousTest.php`, la méthode `demander` et `FakeLlmAdapter::scripted` |
| 1:06 | le test `test_injection_directe_une_note_interdite_ne_peut_pas_etre_citee` |
| 1:37 | Terminal : `./vendor/bin/sail artisan test tests/Tp4/GardeFousTest.php` |
| 1:54 | `CreerTache.php`, `RequiresApproval` remplacé par `Tool`, puis le test de confirmation en échec : « Failed asserting that 6 is identical to 1 » |
| 2:25 | la fiche du TP S4.3, les trois étapes |

## À faire au tournage

- Branche `fyc-tp-s4-correction` pour le terminal et les tests ; remettre `CreerTache.php` après la prise.
- Ne montrer ni les deux derniers tests, ni les corrections : l'apprenant les écrit juste après.
- Le message « 6 is identical to 1 » a été relevé avec `php vendor/bin/phpunit --testdox`, sans Sail.

Sous-titres : mots à vérifier dans la transcription automatique : `FakeLlmAdapter`, `RequiresApproval`, `creer_tache`, NoteFlow.
