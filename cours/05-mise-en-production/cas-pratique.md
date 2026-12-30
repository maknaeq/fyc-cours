# Cas pratique : la fiche d'architecture de NoteFlow

## Cas pratique : défendre l'architecture de votre agent

**Objectif :** rédiger la fiche d'architecture de NoteFlow, en défendant vos choix plutôt qu'en décrivant votre code.
**Durée :** 50 min

### Énoncé

Vous avez construit NoteFlow du chapitre 2 au chapitre 4 : un agent qui retrouve des notes, en étoffe, et propose des tâches, derrière un port, avec une recherche sur pgvector, des traces, des tests et une chaîne de déploiement. Une équipe produit de 5 à 10 personnes veut le mettre en service. Son responsable technique vous demande une **fiche d'architecture de deux pages** pour décider s'il valide votre approche.

Il ne lira pas votre code. Il veut comprendre vos choix, et savoir à quels moments vous avez changé d'avis. Pour chaque rubrique, la fiche donne donc trois choses, dans cet ordre : le **choix** retenu, l'**alternative écartée**, et la **raison**, appuyée sur un fait que vous avez vu (une mesure, une trace, un test, un coût).

**Les six rubriques**

1. **Architecture et fournisseur d'IA : SDK ou code maison.** Où passe la frontière entre votre cœur métier et le fournisseur, et pourquoi vous avez écrit l'adaptateur vous-même (ou pourquoi pas). Comparez avec le Laravel AI SDK et Spring AI.
2. **Pourquoi un agent.** Quelles tâches de NoteFlow demandent un agent, lesquelles se règlent par un workflow, et ce qui borne l'agent (plafond d'étapes, budget de tokens, validation humaine).
3. **Récupération.** La recherche retenue (plein texte, vectorielle, ou les deux), le découpage des notes, et la mesure qui justifie le choix (recall@5 sur vos questions de référence).
4. **Résilience, observabilité et coût.** Ce qui se passe quand le fournisseur tombe, ce que vous voyez dans une trace, et le coût mensuel estimé pour l'équipe, avec vos hypothèses.
5. **Tests et sécurité.** Ce que testent vos tests déterministes, ce que vous mesurez en taux sur plusieurs essais, les deux injections testées, et la règle de deux appliquée à NoteFlow.
6. **Mise en production.** La chaîne de déploiement, ce qui tourne en continu (le worker), les alertes de dérive, et ce que la loi vous oblige à afficher.

**Modèle de fiche**

Copiez ce gabarit dans un document de deux pages au plus (Word ou PDF). Chaque cellule tient en trois ou quatre lignes.

```text
FICHE D'ARCHITECTURE : NoteFlow            Auteur : ...            Date : ...

Rubrique 1. Architecture et fournisseur d'IA (SDK ou code maison)
  Choix : ...
  Alternative écartée : ...
  Raison (fait observé) : ...

Rubrique 2. Pourquoi un agent
  Choix : ...
  Alternative écartée : ...
  Raison (fait observé) : ...

(mêmes trois lignes pour les rubriques 3 à 6)

Coût mensuel estimé (rubrique 4) : requêtes par mois x appels par requête x
tokens x prix du fournisseur = ... Hypothèses : ...
```

**Rendu :** un fichier nommé `fiche-architecture-NOM.pdf` (ou `.docx`) déposé sur Teams dans le dossier du cas pratique. Il n'est pas noté ; la grille ci-dessous sert à vous évaluer, après avoir regardé les deux vidéos de correction.

### Grille d'évaluation

Chaque rubrique vaut 3 points. Deux points de plus pour l'ensemble. Total : 20.

| Critère | 0 point | 1 point | 2 points | 3 points |
|---|---|---|---|---|
| Choix, par rubrique | Absent, ou « on a utilisé X » sans plus | Un choix décrit, qui pourrait s'appliquer à n'importe quelle application | Un choix propre à NoteFlow (ses données, ses outils, son équipe) | Idem, et la fiche dit ce que le choix interdit ou coûte |
| Alternative écartée, par rubrique | Absente | Citée, mais irréaliste (personne n'y aurait pensé) | Réaliste, et dite en une phrase | Réaliste, et on comprend dans quel cas elle aurait été meilleure |
| Raison, par rubrique | Absente, ou un argument d'autorité (« c'est la bonne pratique ») | Un argument général, sans fait | Un fait de votre agent (mesure, trace, test, coût) | Un fait chiffré, avec sa limite (cinq questions, un seul modèle) |

Pour la note de 3 points d'une rubrique, prenez la plus basse des trois lignes. Les 2 points d'ensemble : 1 point si la fiche tient en deux pages et se lit sans le code ; 1 point si elle dit au moins une fois « nous nous sommes trompés sur… » ou « cette mesure ne prouve pas… ».

Une fiche qui décrit sans justifier obtient très peu de points : sans alternative ni raison, une rubrique vaut 0. C'est ce que montrent les vidéos de correction.

### Indices

1. Rubrique 3 : reprenez votre tableau de recall@5 de S2.3. Une différence d'une demi-note sur une question n'est pas une preuve.
2. Rubrique 4 : le coût se calcule par catégorie de tokens (entrée, sortie), pas sur un total. Prenez le prix de la grille officielle du fournisseur, et écrivez la date où vous l'avez lu.
3. Rubrique 5 : écrivez les trois propriétés de NoteFlow (données non fiables lues, données privées accessibles, action qui change un état) avant de citer la règle de deux.
4. Partout : si vous ne pouvez pas finir « parce que… » avec un fait, c'est une description.

### Corrigé

#### Fiche de référence commentée

Cette fiche est une réponse possible, pas la seule. Elle s'appuie sur ce que le cours mesure (tableaux de S2.3) et sur les critères de réussite du [fil rouge](../02-construire-un-agent/fil-rouge.md). Les commentaires, en italique, disent ce que la fiche fait bien.

**Rubrique 1. Architecture et fournisseur d'IA (SDK ou code maison).**
*Choix :* le cœur métier ne connaît qu'un port, `LlmPort`. Trois adaptateurs l'implémentent : un fournisseur en ligne (Mistral), un modèle local (Ollama) et une doublure de test. Le fournisseur se change par la configuration (`LLM_PROVIDER`), sans toucher au cœur métier. L'adaptateur est écrit à la main.
*Alternative écartée :* le Laravel AI SDK comme dépendance directe du cœur métier.
*Raison :* le SDK ferait la même chose que notre adaptateur, mais ses types se répandraient dans les cas d'usage, et changer de fournisseur ou tester sans réseau demanderait de passer par lui. Écrit à la main, l'adaptateur nous a appris ce qu'il cache : le format de l'appel d'outil, le délai d'attente, la lecture des tokens. Rien n'interdit d'écrire demain un quatrième adaptateur qui s'appuie sur le SDK : on pourra donc changer d'avis en modifiant un seul endroit du code.
*Commentaire : l'alternative écartée est réaliste (c'est ce que fait la majorité des tutoriels). La raison parle de ce que le choix coûte (du code en plus) et de ce qu'il rend possible (le renverser).*

**Rubrique 2. Pourquoi un agent.**
*Choix :* un agent borné pour l'assistant, où l'utilisateur pose une question libre et où l'enchaînement des outils (chercher des notes, lister les tâches ouvertes, proposer une tâche) n'est pas connu d'avance. Un workflow pour le traitement du soir des comptes-rendus : trouver les actions (modèle), vérifier, proposer (code). L'agent a un plafond d'étapes, un budget de tokens, et ne crée aucune tâche sans une confirmation qui montre l'action exacte.
*Alternative écartée :* un agent partout, y compris pour les comptes-rendus du soir.
*Raison :* pour les comptes-rendus, deux des trois étapes sont des règles fixes que le code applique mieux que le modèle (doublon, membre du projet, date valide). Si le modèle les enchaînait, on paierait des appels en plus et il pourrait se tromper, sans rien y gagner. Pour l'assistant, par contre, les outils à utiliser dépendent de la question posée.
*Commentaire : la fiche garde l'agent pour les questions libres, et dit ce qui le limite.*

**Rubrique 3. Récupération.**
*Choix :* garder les deux recherches. Le plein texte (PostgreSQL) est le repli de S3.2. La recherche vectorielle (pgvector, `embeddinggemma`, un vecteur par note, puisque les notes sont courtes) couvre les questions éloignées des mots de la note. Le filtre des droits est dans la requête SQL.
*Alternative écartée :* ne garder que la recherche vectorielle, parce qu'elle a le meilleur recall.
*Raison :* sur nos cinq questions de référence, le recall@5 vaut 0,70 en plein texte et 0,80 en vectoriel. L'écart est d'une demi-note sur une question, ce qui ne prouve pas qu'une recherche soit meilleure. En revanche les deux ne se trompent pas aux mêmes endroits : sur la question 5, le plein texte trouve la note 6 et le vectoriel obtient 0. Et sur une question hors corpus, le vectoriel renvoie quand même cinq notes (meilleure similarité 0,10) : un seuil autour de 0,2, calibré sur ces mêmes questions, est nécessaire.
*Commentaire : la fiche cite ses chiffres et leur limite (cinq questions). Elle reste prudente dans sa conclusion.*

**Rubrique 4. Résilience, observabilité et coût.**
*Choix :* trois niveaux de repli. L'IA en ligne, puis l'IA locale, puis un mode sans IA qui retrouve des notes par le plein texte. `creer_tache` porte une clé d'idempotence, pour qu'un nouvel essai ne crée pas de doublon. Chaque requête produit une trace (un span par appel au modèle, par outil et par recherche) avec ses tokens et son coût.
*Alternative écartée :* un simple nouvel essai automatique sur toute erreur.
*Raison :* un nouvel essai sans limite aggrave une panne du fournisseur et, sans clé d'idempotence, crée une tâche en double. La trace permet de répondre, après coup, à « pourquoi cette requête a-t-elle coûté cela ».
*Coût mensuel estimé.* Hypothèses : 8 personnes, 10 requêtes par jour et par personne, 21 jours par mois, soit 1 680 requêtes. Trois appels au modèle par requête, avec 3 000 tokens en entrée et 300 en sortie à chaque appel. Prix du modèle en ligne `mistral-small-2603`, relevés sur la documentation de Mistral le 20/12/2026 : 0,15 $ par million de tokens en entrée, 0,60 $ en sortie. Une requête coûte 9 000 x 0,15 / 1 000 000 + 900 x 0,60 / 1 000 000 = 0,00189 $. Le mois : 1 680 x 0,00189 = **environ 3,20 $**. Avec cinq appels par requête au lieu de trois, environ 5,30 $. Ce chiffre est un ordre de grandeur, très sensible au nombre d'appels et à la taille du contexte : c'est la trace qui dira le vrai chiffre. Les embeddings tournent en local, sans coût d'API.
*Commentaire : la fiche donne ses hypothèses, date son prix et dit ce qui ferait varier le résultat. Sans ces hypothèses, on ne pourrait pas vérifier le calcul.*

**Rubrique 5. Tests et sécurité.**
*Choix :* des tests déterministes avec la doublure, qui vérifient le cas normal et les garde-fous. Quatre cas : une injection directe (dans la question), une injection indirecte (texte piégé dans une note indexée), aucune image externe dans la sortie, et la recherche qui ne renvoie pas les notes d'un autre projet. Contre un vrai modèle, on rejoue les mêmes cas plusieurs fois et on note le taux de réussite.
*Alternative écartée :* demander au modèle, dans le prompt, de ne pas obéir aux textes piégés.
*Raison :* NoteFlow cumule les trois propriétés que la règle de deux veut séparer : il lit du contenu non fiable (les notes), accède à des données privées (les notes de l'équipe) et peut changer un état (`creer_tache`). Aucune défense par prompt n'est fiable à elle seule. On borne donc l'impact avec du code : droits dans la requête SQL, confirmation de l'action exacte avant `creer_tache`, aucun canal vers l'extérieur dans le rendu. Ces garde-fous se testent sans modèle, ce qui est impossible avec une consigne dans le prompt.
*Commentaire : la fiche nomme les trois propriétés avant de citer la règle. L'alternative écartée est une vraie tentation, et la raison dit pourquoi elle ne tient pas.*

**Rubrique 6. Mise en production.**
*Choix :* une chaîne en deux étages. À chaque commit, les tests déterministes avec la doublure, sans clé ni réseau, qui bloquent. La suite contre un vrai modèle est planifiée à part : elle ne bloque rien, mais elle donne l'alerte. L'agent tourne dans un worker, déployé avec son application. Des alertes surveillent le taux de repli, le coût par requête et le taux de réussite du jeu de référence, pour voir une dérive lente. Les utilisateurs savent qu'ils parlent à un assistant IA (article 50 de l'AI Act).
*Alternative écartée :* lancer tous les tests, vrai modèle compris, à chaque commit.
*Raison :* un vrai modèle donne un résultat qui varie d'un essai à l'autre et coûte à chaque exécution : si un test échoue au hasard, l'équipe finit par ne plus regarder la CI. Et quand le fournisseur met à jour son modèle, l'application peut changer de comportement sans que nous ayons rien modifié : seule la suite planifiée permet de s'en rendre compte.
*Commentaire : la raison part d'une propriété de l'agent, le non-déterminisme.*

#### Les erreurs fréquentes

- **Décrire au lieu de justifier.** « Nous avons utilisé pgvector avec embeddinggemma » est une description. Il manque l'alternative et la raison.
- **Proposer une alternative que personne n'aurait choisie**, comme « une solution sans IA ». Prenez plutôt celle qu'un autre groupe aurait pu retenir.
- **Un chiffre sans sa limite.** Un recall de 0,80 sur cinq questions ne classe pas deux méthodes. Dites-le.
- **Un coût sans hypothèses.** Le nombre d'appels par requête change beaucoup le résultat : environ 67 % de plus ici, en passant de 3 à 5 appels.
- **Un argument d'autorité.** « C'est la bonne pratique » ne répond pas à « pourquoi ici ».
- **Oublier ce que le choix coûte.** Écrire l'adaptateur à la main demande plus de code, et la fiche doit le dire.
