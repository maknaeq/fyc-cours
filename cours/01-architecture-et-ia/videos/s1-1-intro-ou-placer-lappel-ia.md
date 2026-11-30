# Vidéo : Où placer un appel à une IA dans une appli en couches

- Durée cible : environ 2 min 45 (budget de 6 min dans `livrables/budget-video.md`, limite FYC : 8 min). Plus court que prévu : la vidéo pose la question, elle ne répond pas, la réponse est dans le support. On garde la marge ou on enrichit après avoir tourné.
- Intervenant : Quentin Bauduin, voix sur écran, pas de face caméra. Ton : celui d'une personne qui fait la démonstration en direct et dit ce qu'elle fait, avec « on » et « je » (compétence `script-video`, section « Parler comme on montre »).
- Format : screencast, police 18 pt au moins, thème contrasté, une seule fenêtre à la fois (deux fenêtres côte à côte quand le script le dit). Actions et incrustations entre crochets, elles ne se lisent pas.
- Mots : 361 (140 mots par minute). La voix couvre toute la démonstration et se tait seulement pour le pari (10 secondes).
- Place dans le parcours : S1.1, tout début du chapitre 01, avant le support écrit. L'apprenant vient du chapitre 00 : environnement installé, test de positionnement fait. Il connaît PHP et Laravel, il n'a encore rien lu sur les couches ni sur l'IA. La vidéo ne leur apprend rien de nouveau : elle lui fait sentir le problème sur du code réel, puis le fait parier (où ranger l'appel ?) avant de lire. La réponse est en section 1.3 du support, le TP S1.3 la lui fait écrire.
- Ce que le spectateur doit retenir : il existe plusieurs endroits possibles pour un appel à une IA, le plus court (le contrôleur) mélange ce qui change vite (fournisseur, modèle, consigne) avec ce qui doit durer (les règles du métier). Il repart avec sa propre réponse, notée, à confronter au support.
- Source : le contrôleur de départ du TP S1.3 ([xKaan/fyc-tp](https://github.com/xKaan/fyc-tp), branche `fyc-tp-s1`, `app/Http/Controllers/NoteController.php`, méthodes `summarize` et `suggestTags`). Tout ce que la voix dit du code est lisible à l'écran : adresse du fournisseur, clé lue dans `env()`, modèle et consigne écrits en dur, bloc d'appel recopié dans les deux méthodes, aucun traitement du cas où le fournisseur ne répond pas. Aucune affirmation chiffrée ni sourcée n'est faite dans la vidéo.

## Script

[Écran : l'application de notes dans le navigateur, une note ouverte, le bouton « Resumer avec l'IA » entouré]

Dans cette vidéo, on va regarder comment une application de notes appelle une IA, et où cet appel se trouve dans le code. On va ouvrir le contrôleur et repérer ce qui s'y mélange. Ensuite, c'est vous qui choisirez où ranger cet appel, avant de lire le support.

Alors, voilà l'application : une note, et un bouton pour la résumer. Votre responsable produit vous le demande, et le chemin le plus rapide, c'est d'écrire l'appel directement dans le contrôleur. C'est ce qu'a fait le stagiaire qui a écrit ce code, donc on va voir ce que ça donne.

[Écran : `NoteController.php`, méthode `summarize`, défilement lent. Surlignage au fil de la phrase : le choix du fournisseur, l'adresse, la clé, le modèle, la consigne, la lecture de la réponse]

Ici, dans la méthode summarize, on commence par lire une variable d'environnement qui dit quel fournisseur utiliser. Ensuite, selon sa valeur, on appelle soit l'API de Mistral en ligne, soit Ollama sur la machine. L'adresse est écrite en dur, la clé est lue avec env, et le modèle aussi est écrit en dur. La consigne l'est aussi : résume la note en trois phrases. Et pour lire la réponse, on va chercher le bon champ dans le JSON. Tout ça se trouve dans la même méthode que celle qui répond à la requête.

[Écran : la méthode `suggestTags`, le bloc d'appel entouré de la même couleur que celui de `summarize`]

Maintenant, on descend à la méthode suivante, suggestTags, qui propose des étiquettes. On retrouve le même bloc, recopié, avec une autre consigne. Et dans les deux méthodes, rien ne traite le cas où le fournisseur ne répond pas.

[Écran : trois cartes côte à côte : « Le contrôleur », « Le modèle Note », « Une classe à part ». Elles restent 10 secondes après la question]

Alors, la question. Si vous deviez ranger ce code autrement, où mettriez-vous l'appel à l'IA : dans le contrôleur, dans le modèle Note, ou ailleurs ? Mettez la vidéo en pause, et notez votre réponse, avec la raison. D'accord ?

[Écran : les trois cartes restent, sans surlignage : la réponse n'est pas donnée]

Je ne vous donne pas la réponse ici, parce que le support la construit et que le TP vous la fait écrire. Mais je peux vous donner de quoi juger la vôtre. Dans ce code, certaines choses changent vite : le fournisseur, le modèle, la consigne. D'autres doivent durer : les règles de votre métier, par exemple qu'une note a besoin d'un titre. Une bonne réponse garde les deux séparés.

[Écran : carton « Support, section 1.3 »]

Voilà pour le problème. Gardez votre réponse sous les yeux et ouvrez le support : vous la retrouverez à la section 1.3.

## Plan de montage

| Temps | Plan | Écran |
|-------|------|-------|
| 0:00 | Screencast | Application dans le navigateur (`http://localhost`), une note ouverte, bouton « Resumer avec l'IA » entouré |
| 0:42 | Screencast | `NoteController.php`, méthode `summarize`, défilement lent, surlignages au rythme de la phrase |
| 1:21 | Screencast | `suggestTags`, bloc d'appel entouré de la même couleur que celui de `summarize` |
| 1:38 | Incrustation | Trois cartes : le contrôleur, le modèle Note, une classe à part. 10 s de silence après « D'accord ? » |
| 2:05 | Incrustation | Les cartes restent, sans surlignage : la réponse n'est pas donnée |
| 2:35 | Carton | « Support, section 1.3 » |

## À faire au tournage

- Le code se lit dans l'éditeur : il n'y a pas d'appel à lancer. Seul le premier plan demande l'application lancée (`./vendor/bin/sail up -d`, page sur `http://localhost`) : le bouton « Resumer avec l'IA » y existe déjà, sans accent dans le dépôt.
- Ne pas montrer la réponse (une classe à part derrière une interface) : elle est donnée par le support. La vidéo ne la dit pas, ni à l'écran ni à la voix.
- La vidéo du TP S1.3 (« Un port, deux fournisseurs, une ligne de config ») montre la solution à partir du même contrôleur : ne pas la dévoiler ici.
- Le texte est écrit pour être dit **pendant** que le code défile : continuer à parler pendant les défilements plutôt que laisser le silence. Seule vraie pause : celle du pari.
- Relire à voix haute en chronométrant. Toute phrase où l'on bute est réécrite.

Sous-titres : vérifier les noms propres et le code lu à voix haute dans la transcription automatique.

Minutages calés sur 140 mots par minute et sur des temps d'écran estimés : à recaler sur la première prise.
