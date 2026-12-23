# Vidéo : Où placer un appel à une IA dans une appli en couches

- Durée estimée : entre 3:34 et 4:29 (140 à 110 mots par minute, pauses comprises ; limite FYC : 8 min), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, en facecam. Il ne contrôle pas son ordinateur pendant la prise.
- Format : facecam et animations ajoutées au montage, qui illustrent ce que dit la voix. Les indications entre crochets ne se lisent pas.
- Mots : 475
- Place dans le parcours : S1.1, tout début du chapitre 01, avant le support écrit. L'apprenant vient du chapitre 00 : environnement installé, test de positionnement fait. Il connaît PHP et Laravel, il n'a encore rien lu sur les couches ni sur l'IA. La vidéo ne leur apprend rien de nouveau : elle lui fait sentir le problème sur du code réel, puis le fait parier (où ranger l'appel ?) avant de lire. La réponse est en section 1.3 du support, le TP S1.3 la lui fait écrire.
- Ce que le spectateur doit retenir : il existe plusieurs endroits possibles pour un appel à une IA, le plus court (le contrôleur) mélange ce qui change vite (fournisseur, modèle, consigne) avec ce qui doit durer (les règles du métier). Il repart avec sa propre réponse, notée, à confronter au support.
- Source : le contrôleur de départ du TP S1.3 (archive `fyc-tp.zip` du dossier du chapitre, branche `fyc-tp-s1`, `app/Http/Controllers/NoteController.php`, méthodes `summarize` et `suggestTags`). Tout ce que la voix dit du code est lisible à l'écran : adresse du fournisseur, clé lue dans `env()`, modèle et consigne écrits en dur, bloc d'appel recopié dans les deux méthodes, aucun traitement du cas où le fournisseur ne répond pas. Aucune affirmation chiffrée ni sourcée n'est faite dans la vidéo.

## Script

[Facecam, puis animation : le titre de la séance 1]

Dans cette première séance, on va parler d'architecture, c'est-à-dire de la façon de ranger le code dans une application web. Et pour commencer, je vous propose de partir d'un cas concret : une application de notes qui utilise une IA. Je vais vous montrer un premier code, on va voir ce qu'il mélange, et ensuite ce sera à vous de choisir où ranger l'appel à l'IA.

[Animation : l'application de notes, une note ouverte, un clic sur le bouton « Resumer avec l'IA »]

Imaginez que vous travaillez sur une application de prise de notes en Laravel. On vous demande d'ajouter un bouton qui résume une note avec une IA. Le plus rapide, c'est d'écrire l'appel à l'IA directement dans le contrôleur, puisque c'est lui qui reçoit la requête quand l'utilisateur clique. C'est ce qu'a fait le stagiaire qui a écrit l'application que vous allez reprendre dans le TP de cette séance.

[Animation, code : `NoteController.php`, la méthode `summarize`. Surlignage au fil de la phrase : le choix du fournisseur, l'adresse, le modèle, la consigne, la lecture de la réponse, l'enregistrement]

Dans son contrôleur, c'est la méthode summarize qui fait le résumé. Elle commence par lire une variable d'environnement, pour savoir quel fournisseur d'IA utiliser. Selon sa valeur, elle appelle soit Mistral, en ligne, soit Ollama, sur la machine.

L'adresse du fournisseur et le nom du modèle sont écrits en dur dans le code. La consigne envoyée à l'IA aussi : résumer la note en trois phrases maximum. Ensuite, la méthode va chercher le texte du résumé dans la réponse, et il n'est pas rangé au même endroit chez Mistral et chez Ollama. Après, elle enregistre le résumé, et elle renvoie l'utilisateur sur sa note. Donc une seule méthode s'occupe de tout.

[Animation, code : la méthode `suggestTags` apparaît à côté, le bloc d'appel entouré de la même couleur dans les deux méthodes]

Dans le même contrôleur, il y a aussi une méthode suggestTags, qui demande à l'IA de proposer des étiquettes pour la note. Elle contient le même bloc de code, recopié, avec une autre consigne. Donc le jour où vous changez de modèle, il faut penser à modifier les deux méthodes. Et si le fournisseur ne répond pas, rien n'est prévu, ni dans l'une ni dans l'autre.

[Facecam, puis animation : trois cartes côte à côte : « Le contrôleur », « Le modèle Note », « Une classe à part »]

Ce code fonctionne, mais il va vite devenir pénible à faire évoluer. Donc maintenant, c'est à vous : si vous deviez le réorganiser, où est-ce que vous mettriez l'appel à l'IA ? Vous pouvez le laisser dans le contrôleur, le mettre dans le modèle Note, ou créer une classe à part. Mettez la vidéo en pause, et notez votre réponse avec la raison.

[Pause de 10 secondes, les trois cartes restent à l'écran]

[Animation : deux colonnes, « Change souvent » (fournisseur, modèle, consigne) et « Doit durer » (règles du métier)]

Je ne vous donne pas la réponse tout de suite, parce qu'on va la construire ensemble dans la suite de la séance. Mais je peux vous donner un moyen de juger la vôtre. Dans ce code, certaines parties vont changer souvent : le fournisseur, le modèle, la consigne. D'autres doivent durer : les règles de votre métier, par exemple le fait qu'une note doit avoir un titre. Pour moi, une bonne réponse, c'est celle qui permet de changer les premières sans toucher aux secondes.

[Facecam, puis carton « Support, section 1.3 »]

Gardez votre réponse à côté de vous et commencez le support écrit. On y revient à la section 1.3, et vous pourrez comparer.

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Facecam, puis animation : le titre de la séance 1 | 0:31 |
| 0:31 | Animation : l'application de notes, une note ouverte, un clic sur le bouton « Resumer avec l'IA » | 1:04 |
| 1:04 | Animation, code : `NoteController.php`, la méthode `summarize`. Surlignage au fil de la phrase : le choix du fournisseur, l'adresse, le modèle, la consigne, la lecture de la réponse, l'enregistrement | 1:57 |
| 1:57 | Animation, code : la méthode `suggestTags` apparaît à côté, le bloc d'appel entouré de la même couleur dans les deux méthodes | 2:28 |
| 2:28 | Facecam, puis animation : trois cartes côte à côte : « Le contrôleur », « Le modèle Note », « Une classe à part » | 3:08 |
| 3:08 | Animation : deux colonnes, « Change souvent » (fournisseur, modèle, consigne) et « Doit durer » (règles du métier) | 3:47 |
| 3:47 | Facecam, puis carton « Support, section 1.3 » | 3:58 |

Sous-titres : vérifier « NoteController », « summarize », « suggestTags », « Mistral » et « Ollama » dans la transcription automatique.

## À faire au tournage et au montage

- Reprendre dans les animations le vrai code du contrôleur de départ (branche `fyc-tp-s1`), sans le corriger. Le bouton « Resumer avec l'IA » n'a pas d'accent dans le dépôt.
- Ne pas montrer la réponse (une classe à part derrière une interface) : le support la donne. Aucune des trois cartes n'est surlignée.
- La vidéo du TP S1.3 (« Un port, deux fournisseurs, une ligne de config ») montre la solution à partir du même contrôleur : ne pas la dévoiler ici.
- Code, commandes et textes animés : police 18 pt au moins, chaque élément calé sur le mot qui le nomme.
