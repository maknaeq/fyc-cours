# Vidéo : NoteFlow, ce que vous allez construire dans les TP

- Durée estimée : environ 5 min 00, dont 3 min 38 de voix et 1 min 22 de montage sans voix (ticket : 4 min, limite FYC : 8 min)
- Intervenant : Timothé Geoffroy, voix seule
- Format : capture d'écran
- Mots : 689
- Place dans le parcours : S2.4, avant le TP
- Issue : FYC-139
- À retenir : ce qu'on construit et dans quel ordre
- Sources : README et énoncé S2.4 du dépôt du TP, fiches des TP

## Avant d'enregistrer

- Faire l'installation une première fois hors caméra, pour que les téléchargements soient déjà faits.
- Faire un essai des quatre questions. Un petit modèle se trompe parfois : refaire la prise si la réponse ne montre pas ce qui est dit.

## Script

[Écran : Page de connexion http://localhost/connexion]

Dans cette vidéo, je vous montre NoteFlow, l'application que vous allez construire dans les TP. On va la lancer, l'essayer, puis je vous dis ce que vous ferez à chaque TP.

[Écran : Page des notes, on fait défiler la liste lentement]

NoteFlow, c'est une application de notes pour une petite équipe produit. On y trouve des comptes-rendus de réunion, des décisions, des spécifications et des bugs. Il y a 26 notes, et avec le temps plus personne ne sait où est quoi.

[Écran : Ouvrir la note « Décision : choix de PostgreSQL plutôt que MongoDB »]

Voici par exemple la note sur le choix de la base de données. Gardez-la en tête, on va la demander à l'assistant tout à l'heure.

**[MONTAGE SEUL, sans voix, environ 6 s : défilement de la note]**

[Écran : L'explorateur de fichiers : l'archive fyc-tp.zip, puis son dossier décompressé]

Pour l'installer, il vous faut Docker et Ollama, comme dans le chapitre 0. Récupérez l'archive fyc-tp.zip dans le dossier du chapitre et décompressez-la. Sous Windows, lancez les commandes dans WSL.

[Écran : Terminal : cd fyc-tp, git switch fyc-tp-s2-correction, cp .env.example .env]

Entrez dans le dossier. Chaque séance a sa branche. Ici je prends la correction de la séance 2, pour vous montrer l'agent terminé. Puis je copie le fichier d'exemple de configuration.

[Écran : Terminal : la commande docker run … composer install, copiée depuis le README]

Vous n'avez pas besoin d'installer PHP. Cette commande, qui est dans le README, installe les dépendances dans un conteneur, génère la clé et crée les tables.

**[MONTAGE SEUL, sans voix, environ 10 s : installation en accéléré]**

[Écran : Terminal : ./vendor/bin/sail up -d puis ./vendor/bin/sail artisan migrate:fresh --seed]

Ensuite on démarre l'application et on charge les données : six personnes, trois projets, les 26 notes et une tâche déjà ouverte.

**[MONTAGE SEUL, sans voix, environ 8 s : démarrage et seed en accéléré]**

[Écran : Terminal : la commande curl du README qui chauffe llama3.2:3b]

Avant d'essayer l'assistant, envoyez un premier message au modèle. Ollama le charge en mémoire à ce moment-là, et ça peut prendre plusieurs dizaines de secondes. Sans ça, votre première question risque de finir en erreur.

[Écran : Page de connexion : les six personnes et leurs projets]

On revient dans le navigateur. La connexion est une connexion de démonstration, sans mot de passe. Chaque personne a ses projets. Alice voit Produit et Équipe, mais pas Infra.

[Écran : Cliquer sur Alice, puis « Assistant ». Taper « Qu'a-t-on décidé pour la base de données ? » et valider]

Je me connecte en Alice et j'ouvre l'assistant. Je lui demande ce qu'on a décidé pour la base de données.

**[MONTAGE SEUL, sans voix, environ 10 s : attente de la réponse, accélérée si elle est longue]**

[Écran : La réponse, les sources, puis la ligne « Arrêt » et le nombre d'étapes]

Sous la réponse, on a les sources, avec un lien vers chaque note citée. En dessous, on voit pourquoi l'agent s'est arrêté et en combien d'étapes. Ça vous servira pour comprendre ce qu'il a fait.

[Écran : Clic sur la source]

Je peux ouvrir la note et vérifier que la réponse dit bien la même chose.

**[MONTAGE SEUL, sans voix, environ 5 s : lecture de la note]**

[Écran : Taper « Crée une tâche pour la grille tarifaire du client pilote. »]

Maintenant je lui demande de créer une tâche.

**[MONTAGE SEUL, sans voix, environ 8 s : attente de la réponse]**

[Écran : Le bloc jaune « L'assistant propose », boutons Confirmer et Annuler]

L'assistant ne la crée pas tout seul. Il affiche ce qu'il veut faire, et rien n'est écrit tant que je n'ai pas confirmé. Je lis la proposition, et je clique sur Confirmer.

**[MONTAGE SEUL, sans voix, environ 4 s : clic sur Confirmer, message affiché]**

[Écran : Toujours Alice : « Comment obtenir un accès à la base de données de production ? »]

Dernier essai, les droits. Je demande, toujours en Alice, comment obtenir un accès à la base de production.

**[MONTAGE SEUL, sans voix, environ 8 s : réponse pour Alice]**

[Écran : Bouton « Changer », se connecter en Chloé, poser la même question]

Puis je pose la même question en Chloé, qui a accès au projet Infra. L'assistant cherche seulement dans les notes que la personne connectée a le droit de lire, donc Alice et Chloé n'ont pas accès aux mêmes.

**[MONTAGE SEUL, sans voix, environ 8 s : réponse pour Chloé]**

[Écran : Éditeur : ouvrir app/Application/Agent/NoteAgent.php, puis le dossier Tools]

Côté code, la boucle est dans NoteAgent, et les outils sont dans le dossier Tools. Dans le TP, ce sont ces fichiers que vous allez remplir.

[Écran : Terminal : git switch fyc-tp-s2, puis ./vendor/bin/sail artisan migrate:fresh --seed et ./vendor/bin/sail artisan test]

Si je passe sur la branche de départ et que je lance les tests, une partie est rouge. Ces tests décrivent ce que vous devez écrire. Vous avancez étape par étape, et le TP est terminé quand tout est vert.

**[MONTAGE SEUL, sans voix, environ 10 s : tests qui défilent, arrêt sur le total 60 verts et 31 rouges]**

[Écran : Carton : « Séances 1 et 2 » avec S1.3, S2.3, S2.4]

Voici maintenant le parcours. Au TP 1.3, vous partez de l'application de notes simple et vous isolez l'IA derrière un port, avec trois adaptateurs. Au TP 2.3, vous indexez les notes et vous comparez la recherche par mots et par le sens. Au TP 2.4, vous écrivez l'agent que vous venez de voir.

[Écran : Carton : « Séance 3 » avec S3.1, S3.2, S3.4]

En séance 3, vous rendez l'agent fiable. Au TP 3.1, il passe dans un job sans créer de doublon. Au TP 3.2, il réessaie, coupe quand le fournisseur est en panne, et continue sans IA. Au TP 3.4, vous ajoutez un journal et vous simulez une panne.

[Écran : Carton : « Séance 4 » avec S4.1, S4.2, S4.3]

En séance 4, vous le testez. Au TP 4.1, vous posez 20 fois la même question au modèle. Au TP 4.2, vous ajoutez une note piégée et vous regardez ce que fait l'agent. Au TP 4.3, vous écrivez la suite de tests.

[Écran : Carton : « Séance 5 » avec S5.2]

Et en séance 5, vous mettez en place la CI et le déploiement.

[Écran : Page de l'assistant]

Si vous prenez du retard, des branches de correction existent pour repartir d'un état qui marche. Vous pouvez lancer le TP 1.3.

**[MONTAGE SEUL, sans voix, environ 5 s : carton de fin : « TP S1.3 »]**

Sous-titres : vérifier « NoteFlow », « Ollama », « README », « NoteAgent » et « seed ».
