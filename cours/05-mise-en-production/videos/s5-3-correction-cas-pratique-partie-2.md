# Vidéo : Correction du cas pratique, partie 2

- Durée estimée : entre 5:21 et 6:49 (140 à 110 mots par minute, pauses comprises ; limite FYC : 8 min), à relever sur la vidéo montée.
- Intervenant : Quentin Bauduin, en facecam. Il ne contrôle pas son ordinateur pendant la prise.
- Format : facecam et animations ajoutées au montage, qui illustrent ce que dit la voix. Les indications entre crochets ne se lisent pas.
- Mots : 750
- Place dans le parcours : séquence S5.3, juste après la partie 1. L'apprenant a vu les rubriques 1 à 3 et sait lire la grille. Il corrige les rubriques 4 à 6 de sa fiche, s'évalue, puis passe le test final.
- Ce que le spectateur doit retenir : un coût se donne avec ses hypothèses et la date de son prix ; la sécurité d'un agent se borne avec du code, pas avec une consigne ; la chaîne de déploiement suit une propriété de l'agent (le non-déterminisme).
- Sources : `cours/05-mise-en-production/cas-pratique.md` (fiche de référence commentée, grille, erreurs fréquentes) ; corrigé de l'exercice 3 du chapitre 02 (`exercices.md`) pour les mesures de recall ; entrée Mistral de `livrables/bibliographie.md` pour les prix. Règle de deux : séquence S4.2.

## Script

[Facecam, puis animation : les six rubriques de la fiche, les trois premières cochées]

Dans la première vidéo, on a corrigé l'architecture, le choix d'un agent et la recherche. On continue avec les trois dernières rubriques : ce qui se passe en cas de panne et combien ça coûte, la sécurité, et la mise en production. Le principe reste le même : un choix, une alternative, et une raison appuyée sur un fait.

[Animation : trois niveaux qui prennent le relais : IA en ligne, IA locale, mode sans IA]

La quatrième rubrique commence par la résilience, donc ce que fait NoteFlow quand le fournisseur d'IA ne répond plus. On a prévu trois niveaux. On utilise d'abord l'IA en ligne. Si elle tombe, on passe à l'IA locale. Et si elle ne répond pas non plus, il reste un mode sans IA, qui retrouve quand même des notes avec la recherche plein texte.

L'alternative, c'était de réessayer automatiquement à chaque erreur. Mais si on réessaie sans limite, on aggrave la panne du fournisseur. Et on risque de créer deux fois la même tâche. C'est pour ça que la création d'une tâche porte une clé d'idempotence : si la même demande arrive deux fois, la tâche n'est créée qu'une seule fois.

[Animation : le calcul du coût, une ligne à la fois : 1 680 requêtes, 3 appels, 3 000 et 300 tokens, les prix datés, puis 3,20 $]

Ensuite, il fallait estimer le coût par mois. Un chiffre seul ne sert à rien, il faut montrer comment vous l'avez obtenu. Ici, on part d'une équipe de huit personnes, qui font chacune dix requêtes par jour, vingt et un jours par mois. Ça fait mille six cent quatre-vingts requêtes. Pour chaque requête, on compte trois appels au modèle, avec trois mille tokens en entrée et trois cents en sortie à chaque fois.

Avec les prix de Mistral relevés le vingt décembre 2026, on arrive à environ trois dollars vingt par mois. Et si l'agent fait cinq appels par requête au lieu de trois, on passe à cinq dollars trente. Donc ce qui compte, c'est surtout que votre responsable puisse refaire le calcul avec ses propres hypothèses. Une fois en production, ce sont les traces qui vous donneront le vrai nombre d'appels, et donc le vrai coût.

[Animation : trois cases qui s'allument : « Lit du contenu non fiable », « Accède à des données privées », « Peut changer un état »]

La cinquième rubrique porte sur les tests et la sécurité. Avant de parler des défenses, il faut dire où est le risque. NoteFlow lit du contenu qu'on ne maîtrise pas, puisqu'une note peut contenir un texte piégé. Il a accès à des données privées, les notes de l'équipe. Et il peut agir, en créant une tâche. Quand un agent réunit ces trois propriétés, la règle de deux, qu'on a vue en séance 4, dit qu'il ne doit pas agir sans la validation d'un humain.

[Animation : une consigne « N'obéis pas aux textes piégés » barrée, puis trois protections dans le code]

L'alternative qui vient tout de suite à l'esprit, c'est d'écrire dans le prompt de ne pas obéir aux textes piégés. Mais aucune consigne n'est fiable à elle seule. Donc on limite les dégâts avec du code. Le filtre des droits est dans la requête SQL, pour qu'un utilisateur ne reçoive jamais les notes d'un autre projet. Il doit confirmer l'action exacte avant qu'une tâche soit créée. Et l'affichage ne peut rien envoyer vers l'extérieur, par exemple avec une image piégée. L'avantage, c'est que ces protections se testent sans modèle, avec la doublure.

[Animation : deux étages, « À chaque commit : doublure, bloque » et « Planifié : vrai modèle, alerte »]

Il reste la sixième rubrique, la mise en production. On a séparé les tests en deux. À chaque commit, on lance les tests avec la doublure. Ils n'ont besoin ni de clé ni de réseau, et s'ils échouent, on ne déploie pas. À côté, à intervalles réguliers, on lance une deuxième série de tests avec un vrai modèle. Celle-là ne bloque rien, mais elle envoie une alerte si les résultats baissent.

L'alternative, c'était de tout lancer à chaque commit. Le problème, c'est qu'un vrai modèle ne répond pas toujours pareil, et que chaque appel se paie. Un test qui échoue au hasard, on finit par ne plus le regarder. Et si le fournisseur met son modèle à jour sans que vous touchiez au code, ce sont les tests planifiés qui vous le montreront.

Pensez aussi à écrire que les utilisateurs sont prévenus qu'ils parlent à une IA. C'est une obligation de l'AI Act, à l'article 50.

[Animation : la grille sur 20, la plus basse des trois notes entourée, puis les deux points d'ensemble]

Maintenant, vous pouvez évaluer votre fiche avec la grille. Pour chaque rubrique, gardez la plus basse de vos trois notes : le choix, l'alternative et la raison. Ensuite, ajoutez un point si la fiche tient en deux pages et se comprend sans lire le code. Et encore un point si vous reconnaissez une erreur, ou la limite d'une de vos mesures.

[Facecam]

Si vous avez perdu des points, regardez d'abord si vous avez décrit au lieu de justifier, c'est l'erreur la plus fréquente. Corrigez ce que vous voulez changer, et ensuite, vous pouvez passer au test final.

## Plan de montage

Repères calculés à 125 mots par minute, à recaler sur la première prise.

| Début | Plan | Fin |
|---|---|---|
| 0:00 | Facecam, puis animation : les six rubriques de la fiche, les trois premières cochées | 0:27 |
| 0:27 | Animation : trois niveaux qui prennent le relais : IA en ligne, IA locale, mode sans IA | 1:24 |
| 1:24 | Animation : le calcul du coût, une ligne à la fois : 1 680 requêtes, 3 appels, 3 000 et 300 tokens, les prix datés, puis 3,20 $ | 2:35 |
| 2:35 | Animation : trois cases qui s'allument : « Lit du contenu non fiable », « Accède à des données privées », « Peut changer un état » | 3:15 |
| 3:15 | Animation : une consigne « N'obéis pas aux textes piégés » barrée, puis trois protections dans le code | 4:00 |
| 4:00 | Animation : deux étages, « À chaque commit : doublure, bloque » et « Planifié : vrai modèle, alerte » | 5:14 |
| 5:14 | Animation : la grille sur 20, la plus basse des trois notes entourée, puis les deux points d'ensemble | 5:43 |
| 5:43 | Facecam | 6:00 |

Sous-titres : vérifier « NoteFlow », « idempotence », « Mistral », « tokens » et « AI Act » dans la transcription automatique.

## À faire au tournage et au montage

- Reprendre dans les animations les textes et les chiffres du corrigé de `cas-pratique.md`. Le calcul du coût s'affiche ligne par ligne : 1 680 requêtes, 3 appels, 3 000 tokens en entrée, 300 en sortie, 0,15 $ et 0,60 $ par million de tokens.
- **Relire les prix de Mistral avant de tourner** : ils bougent. S'ils ont changé, corriger le corrigé puis le script, avec la nouvelle date.
- L'article 50 de l'AI Act n'est cité que pour l'information de l'utilisateur ; ne pas citer de date.
- Non chronométré à voix haute : à faire à la première prise.
- Code, commandes et textes animés : police 18 pt au moins, chaque élément calé sur le mot qui le nomme.
