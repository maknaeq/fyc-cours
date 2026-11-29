# Maquettes de schémas : chapitre 02

Brouillons Mermaid à redessiner par l'équipe (règle du `CLAUDE.md`, issue
FYC-60). Coller le contenu de chaque fichier `.mmd` dans
[mermaid.live](https://mermaid.live) pour le voir, puis le refaire dans
l'outil de dessin du groupe. Le fichier final va dans `assets/`, et le
commentaire `<!-- Schéma à construire… -->` de `cours.md` est remplacé par
l'image et sa légende : `![Légende](assets/nom.png)`.

Ce fichier est un document de travail. Il n'est pas exporté (le build ignore
`assets/`) et n'est pas livré sur Teams.

Même code couleur qu'au chapitre 01 :

- gris : présentation (l'utilisateur, la page) ;
- bleu : application (la boucle, le code NoteFlow) ;
- orange : infrastructure et services externes (le modèle, la base) ;
- vert : ce qui se passe bien (sortie `Answered`, note trouvée) ;
- rouge : les autres sorties et les erreurs.

## Schéma 1 : un appel d'outil (§1.2)

- **Fichier de structure :** `appel-d-outil.mmd`
- **Fichier final :** `appel-d-outil.png`
- **Où :** section 1.2, juste après la liste des cinq temps.
- **Message :** le modèle demande, le code vérifie et exécute. Le modèle ne
  touche jamais à la base.
- **À vérifier au dessin :** les numéros 1 à 5 doivent être ceux de la liste
  du texte. Le temps 3 (vérifier puis exécuter) est le seul qui reste du côté
  de l'application sans flèche vers le modèle.

## Schéma 2 : la boucle d'agent et ses arrêts (§2.2)

- **Fichier de structure :** `boucle-agent.mmd`
- **Fichier final :** `boucle-agent.png`
- **Où :** section 2.2, juste après la liste des quatre raisons d'arrêt.
- **Message :** la boucle ne s'arrête jamais par hasard. Chaque sortie a un
  nom, et c'est le code qui la choisit.
- **À vérifier au dessin :** les quatre sorties (`Answered`, `DontKnow`,
  `StepLimit`, `AwaitingApproval`) ont chacune leur couleur, la même que dans
  la vidéo S2.2 (`videos/s2-2-boucle-agent-pas-a-pas.md`). Les noms sont
  écrits comme dans le code.

## Schéma 3 : le pipeline de récupération (§3, S2.3)

- **Fichier de structure :** `pipeline-rag.mmd`
- **Fichier final :** `pipeline-rag.png`
- **Où :** dans le support S2.3, à l'endroit choisi par Erwin (FYC-54). La
  scénarisation prévoit que l'apprenant « dessine le pipeline en entier » :
  le schéma sert de corrigé à ce dessin.
- **Message :** la récupération est un pipeline de données. On indexe avec
  le même modèle d'embeddings que pour la recherche, les droits sont filtrés
  dans le `WHERE`, et on mesure avant d'optimiser.
- **À vérifier au dessin :** la structure est construite d'après
  `livrables/scenarisation.md`, pas d'après le support, qui n'est pas encore
  écrit. Elle est à valider avec Erwin : ordre des deux recherches, nombre
  de résultats, place de la mesure.
