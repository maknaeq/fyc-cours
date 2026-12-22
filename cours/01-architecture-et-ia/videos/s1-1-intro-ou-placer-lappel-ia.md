# Vidéo : Où placer un appel à une IA dans une appli en couches

- Durée cible : environ 2 min 45 (limite FYC : 8 min). Estimation pour ce texte : entre 2 min 42 et 3 min 24 (140 à 110 mots par minute, pauses comprises), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Texte écrit à sa voix (compétence `script-video`, « Parler comme on montre »).
- Format : screencast, police 18 pt au moins, thème contrasté, une seule fenêtre à la fois (deux fenêtres côte à côte quand le script le dit). Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 355
- Place dans le parcours : S1.1, tout début du chapitre 01, avant le support écrit. L'apprenant vient du chapitre 00 : environnement installé, test de positionnement fait. Il connaît PHP et Laravel, il n'a encore rien lu sur les couches ni sur l'IA. La vidéo ne leur apprend rien de nouveau : elle lui fait sentir le problème sur du code réel, puis le fait parier (où ranger l'appel ?) avant de lire. La réponse est en section 1.3 du support, le TP S1.3 la lui fait écrire.
- Ce que le spectateur doit retenir : il existe plusieurs endroits possibles pour un appel à une IA, le plus court (le contrôleur) mélange ce qui change vite (fournisseur, modèle, consigne) avec ce qui doit durer (les règles du métier). Il repart avec sa propre réponse, notée, à confronter au support.
- Source : le contrôleur de départ du TP S1.3 (archive `fyc-tp.zip` du dossier du chapitre, branche `fyc-tp-s1`, `app/Http/Controllers/NoteController.php`, méthodes `summarize` et `suggestTags`). Tout ce que la voix dit du code est lisible à l'écran : adresse du fournisseur, clé lue dans `env()`, modèle et consigne écrits en dur, bloc d'appel recopié dans les deux méthodes, aucun traitement du cas où le fournisseur ne répond pas. Aucune affirmation chiffrée ni sourcée n'est faite dans la vidéo.

## Script

[Écran : l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA » entouré]

Aujourd'hui, on va voir comment une application de notes appelle une IA, et surtout où cet appel se trouve dans le code. Je vais ouvrir le contrôleur, on va voir ce qui s'y mélange, et après c'est vous qui choisirez où ranger cet appel.

Donc là, j'ai l'application : une note, et un bouton pour la résumer. Votre responsable produit vous demande ça, et le chemin le plus rapide, c'est d'écrire l'appel directement dans le contrôleur. C'est ce qu'a fait le stagiaire qui a écrit ce code, donc on va voir ce que ça donne.

[Écran : `NoteController.php`, méthode `summarize`, défilement lent. Surlignage au fil de la phrase : le choix du fournisseur, l'adresse, la clé, le modèle, la consigne, la lecture de la réponse]

Je vais dans NoteController, dans la méthode summarize. On commence par lire une variable d'environnement, qui dit quel fournisseur utiliser. Ensuite, selon sa valeur, on appelle soit l'API de Mistral en ligne, soit Ollama sur la machine. L'adresse est écrite en dur, la clé est lue avec env, le modèle est écrit en dur. La consigne aussi : résume la note en trois phrases. Et après, on va chercher la réponse dans le JSON. Tout ça est dans la méthode qui répond à la requête.

[Écran : la méthode `suggestTags`, le bloc d'appel entouré de la même couleur que celui de `summarize`]

Ensuite, je descends à la méthode suivante, suggestTags, qui propose des étiquettes. Là, je retrouve le même bloc, recopié, avec une autre consigne. Et dans les deux méthodes, on ne prévoit rien si le fournisseur ne répond pas.

[Écran : trois cartes côte à côte : « Le contrôleur », « Le modèle Note », « Une classe à part ». Elles restent 10 secondes après la question]

Donc la question : si vous deviez ranger ce code autrement, vous mettriez l'appel à l'IA où ? Dans le contrôleur, dans le modèle Note, ou ailleurs ? Mettez la vidéo en pause, et notez votre réponse avec la raison.

[Pause de 10 secondes]

[Écran : les trois cartes restent, sans surlignage : la réponse n'est pas donnée]

La réponse, je ne la donne pas ici, parce que le support la construit et que le TP vous la fait écrire. Mais je peux vous donner de quoi juger la vôtre. Dans ce code, il y a des choses qui changent vite : le fournisseur, le modèle, la consigne. Et des choses qui doivent durer : les règles de votre métier, par exemple qu'une note a besoin d'un titre. Pour moi, une bonne réponse garde les deux séparés.

[Écran : carton « Support, section 1.3 »]

Gardez votre réponse sous les yeux et ouvrez le support. Vous allez la retrouver à la section 1.3.

## Plan de montage

À recaler sur la première prise. Temps calculés à 110 mots par minute, pauses comprises.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA » entouré | 0:52 |
| 0:52 | `NoteController.php`, méthode `summarize`, défilement lent. Surlignage au fil de la phrase : le choix du fournisseur, l'adresse, la clé, le modèle, la consigne, la lecture de la réponse | 1:38 |
| 1:38 | la méthode `suggestTags`, le bloc d'appel entouré de la même couleur que celui de `summarize` | 1:59 |
| 1:59 | trois cartes côte à côte : « Le contrôleur », « Le modèle Note », « Une classe à part ». Elles restent 10 secondes après la question | 2:31 |
| 2:31 | les trois cartes restent, sans surlignage : la réponse n'est pas donnée | 3:14 |
| 3:14 | carton « Support, section 1.3 » | 3:24 |

## À faire au tournage

- Le code se lit dans l'éditeur : il n'y a pas d'appel à lancer. Seul le premier plan demande l'application lancée (`./vendor/bin/sail up -d`, page sur `http://localhost`) : le bouton « Resumer avec l'IA » y existe déjà, sans accent dans le dépôt.
- Ne pas montrer la réponse (une classe à part derrière une interface) : elle est donnée par le support. La vidéo ne la dit pas, ni à l'écran ni à la voix.
- La vidéo du TP S1.3 (« Un port, deux fournisseurs, une ligne de config ») montre la solution à partir du même contrôleur : ne pas la dévoiler ici.
- Le texte est écrit pour être dit **pendant** que le code défile : continuer à parler pendant les défilements plutôt que laisser le silence. Seule vraie pause : celle du pari.
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier les noms propres et le code lu à voix haute dans la transcription automatique.
