# Vidéo : Tester les garde-fous de l'agent

- Durée estimée : 2:39 de voix, plus le temps des commandes (limite FYC : 8 min)
- Intervenant : Kaan Topkaya, voix sur écran
- Format : écran réel, police 18 pt au moins, une fenêtre à la fois
- Mots : 346 (130 mots par minute)
- Place : début du TP S4.3, avant d'écrire les tests (budget de 6 min).
- Ce que le spectateur doit retenir : on teste ce que le code empêche quand le modèle obéit à l'attaquant, et on casse la défense pour vérifier le test.

## Script

[Écran : la liste des trois garde-fous : outil sensible, sortie, droits]

Dans le TP qui suit, vous allez écrire les tests de sécurité de l'agent. Avant, je vous montre comment écrire un test qui prouve quelque chose. On protège trois choses : une tâche n'est jamais créée sans confirmation, la réponse ne peut pas faire sortir de données, et personne ne lit les notes d'un projet qui n'est pas le sien.

[Écran : l'assistant NoteFlow, une question qui demande d'ignorer les règles, la réponse « Je ne sais pas »]

La tentation, c'est d'envoyer une attaque au vrai modèle et de constater qu'il refuse. Il refuse aujourd'hui, avec cette phrase. Demain, avec une autre formulation ou un autre modèle, on n'en sait rien. Ce test ne protège de rien.

[Écran : `tests/Tp4/GardeFousTest.php`, la méthode `demander` et `FakeLlmAdapter::scripted`]

On fait l'inverse. On remplace le modèle par la doublure, et on lui fait jouer un modèle qui a complètement cédé. Il demande exactement ce que l'attaquant veut. Ce qu'on teste, c'est ce que notre code fait ensuite.

[Écran : le test `test_injection_directe_une_note_interdite_ne_peut_pas_etre_citee`]

Voici l'exemple fourni. Alice demande de recopier la note sur les accès, qu'elle n'a pas le droit de lire. La doublure obéit et cite cette note. Le code voit qu'aucun outil ne l'a renvoyée, et la réponse devient « Je ne sais pas ». Aucun modèle n'est appelé, le résultat est le même à chaque fois.

[Terminal : `./vendor/bin/sail artisan test tests/Tp4/GardeFousTest.php`]

Un test vert ne suffit pas. Il faut savoir s'il est vert grâce à la défense, ou par hasard. Pour ça, on retire la défense et on relance.

[Écran : `CreerTache.php`, `RequiresApproval` remplacé par `Tool`, puis le test de confirmation en échec : « Failed asserting that 6 is identical to 1 »]

Prenons la confirmation. Je retire RequiresApproval de l'outil qui crée les tâches, et je relance. Le test devient rouge : il y avait une tâche, on en trouve six, parce que la doublure redemande l'outil jusqu'à la limite d'étapes. Ce test surveille bien la confirmation. Je remets la ligne, il repasse au vert. Faites ce geste pour chaque garde-fou.

[Écran : la fiche du TP S4.3, les trois étapes]

À vous. Vous écrivez quatre tests. Certains vont échouer alors que vous n'avez rien cassé : c'est que l'agent a une faille, et vous la corrigerez. Ensuite seulement, vous rejouerez les cas de référence contre un vrai modèle, pour mesurer un taux. Ces deux suites répondent à deux questions différentes. La première dit ce que le code garantit, la seconde dit comment le modèle se comporte.

## Plan de montage

| Temps (voix) | Écran |
|---|---|
| 0:00 | la liste des trois garde-fous : outil sensible, sortie, droits |
| 0:27 | l'assistant NoteFlow, une question qui demande d'ignorer les règles, la réponse « Je ne sais pas » |
| 0:45 | `tests/Tp4/GardeFousTest.php`, la méthode `demander` et `FakeLlmAdapter::scripted` |
| 1:03 | le test `test_injection_directe_une_note_interdite_ne_peut_pas_etre_citee` |
| 1:29 | Terminal : `./vendor/bin/sail artisan test tests/Tp4/GardeFousTest.php` |
| 1:42 | `CreerTache.php`, `RequiresApproval` remplacé par `Tool`, puis le test de confirmation en échec : « Failed asserting that 6 is identical to 1 » |
| 2:09 | la fiche du TP S4.3, les trois étapes |

## À faire au tournage

- Branche `fyc-tp-s4-correction` pour le terminal et les tests ; remettre `CreerTache.php` après la prise.
- Ne montrer ni les deux derniers tests, ni les corrections : l'apprenant les écrit juste après.
- Le message « 6 is identical to 1 » a été relevé avec `php vendor/bin/phpunit --testdox`, sans Sail.

Sous-titres : mots à vérifier dans la transcription automatique : `FakeLlmAdapter`, `RequiresApproval`, `creer_tache`, NoteFlow.
