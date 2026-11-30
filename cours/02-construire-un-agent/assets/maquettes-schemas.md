# Maquettes de schémas : chapitre 02

Brouillons Mermaid à redessiner par l'équipe (règle du `CLAUDE.md`, issue
FYC-60). Coller chaque bloc dans [mermaid.live](https://mermaid.live) pour le
voir, puis le refaire à la main dans l'outil de dessin du groupe en gardant
les mêmes boîtes, les mêmes flèches et les mêmes couleurs. Le fichier final va
dans `assets/`, et le commentaire `<!-- Schéma à construire… -->` de
`cours.md` est remplacé par l'image et sa légende :
`![Légende](assets/nom.png)`.

Les trois schémas finaux (`appel-d-outil.png`, `boucle-agent.png`,
`pipeline-rag.png`) sont dans ce dossier depuis le 30/11/2026 et insérés dans
`cours.md`. Ce fichier garde le code des maquettes pour les modifier.

Ce fichier est un document de travail. Il n'est pas exporté (le build ignore
`assets/`) et n'est pas livré sur Teams. C'est la seule source des trois
schémas : on le modifie ici, pas ailleurs.

Même code couleur qu'au chapitre 01 (valeurs reprises dans les blocs
`classDef`) :

| Couleur | Fond | Bordure | Pour quoi |
|---|---|---|---|
| gris | `#e5e7eb` | `#4b5563` | présentation : l'utilisateur, la page, la question |
| bleu | `#dbeafe` | `#1d4ed8` | application : la boucle, le code NoteFlow, les vérifications |
| orange | `#ffedd5` | `#c2410c` | infrastructure et services externes : le modèle, la base |
| vert | `#dcfce7` | `#15803d` | ce qui se passe bien : sortie `Answered`, résultat trouvé |
| rouge | `#fee2e2` | `#b91c1c` | les autres sorties et les erreurs |

## Schéma 1 : un appel d'outil (§1.2)

- **Fichier final :** `assets/appel-d-outil.png`
- **Où :** section 1.2, juste après la liste des cinq temps.
- **Légende :** « Un appel d'outil : le modèle demande, l'application vérifie
  et exécute. »
- **Message :** le modèle ne touche jamais à la base. Il ne fait que demander.
- **À vérifier au dessin :** les numéros 1 à 5 sont ceux de la liste du texte.
  Le temps 3 (vérifier, puis exécuter) reste entièrement du côté de
  l'application, sur fond bleu.

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant A as Application NoteFlow
    participant M as Modèle (IA)
    U->>A: Question
    A->>M: 1. Question + contrats des outils
    M-->>A: 2. Demande d'appel (nom + arguments)
    rect rgb(219, 234, 254)
        Note over A: 3. Vérifie (outil connu, arguments valides, droits), puis exécute
    end
    A->>M: 4. Résultat de l'outil
    M-->>A: 5. Réponse finale, ou nouvelle demande d'appel
    A-->>U: Réponse
```

## Schéma 2 : la boucle d'agent et ses arrêts (§2.2)

- **Fichier final :** `assets/boucle-agent.png`
- **Où :** section 2.2, juste après la liste des quatre raisons d'arrêt.
- **Légende :** « La boucle de l'agent NoteFlow et ses quatre sorties. »
- **Message :** la boucle ne s'arrête jamais par hasard. Chaque sortie a un
  nom, et c'est le code qui la choisit.
- **À vérifier au dessin :** les quatre sorties ont la forme arrondie, et
  leurs noms sont écrits comme dans le code (`StopReason.php`). Garder les
  mêmes couleurs que dans la vidéo S2.2
  (`videos/s2-2-boucle-agent-pas-a-pas.md`).

```mermaid
flowchart TD
    Q["Question de l'utilisateur"] --> H["Historique : consigne + question"]
    H --> C{"étape <= maxSteps ?"}
    C -- non --> SL(["StepLimit : plafond atteint"])
    C -- oui --> M["Un tour : le modèle reçoit l'historique et les contrats des outils"]
    M --> T{"Demande d'outil ?"}
    T -- "non, du texte" --> V{"Le code vérifie : cite des notes reçues ?"}
    V -- oui --> A(["Answered"])
    V -- non --> D(["DontKnow"])
    T -- oui --> K{"Outil connu et arguments valides ?"}
    K -- non --> E["Erreur renvoyée au modèle comme résultat"]
    K -- oui --> W{"Outil qui écrit ? (RequiresApproval)"}
    W -- oui --> P(["AwaitingApproval : action enregistrée, la boucle s'arrête"])
    W -- non --> X["Le code exécute avec les droits de l'utilisateur"]
    X --> R["Résultat ajouté à l'historique"]
    E --> R
    R --> C

    classDef pres fill:#e5e7eb,stroke:#4b5563,color:#000
    classDef app fill:#dbeafe,stroke:#1d4ed8,color:#000
    classDef infra fill:#ffedd5,stroke:#c2410c,color:#000
    classDef ok fill:#dcfce7,stroke:#15803d,color:#000
    classDef ko fill:#fee2e2,stroke:#b91c1c,color:#000
    class Q pres
    class H,C,T,V,K,W,X,R app
    class M infra
    class A ok
    class SL,D,P,E ko
```

## Schéma 3 : le pipeline de récupération (section 3, S2.3)

- **Fichier final :** `assets/pipeline-rag.png`
- **Où :** section 3.1, à la place du commentaire `<!-- Schéma à construire… -->`,
  juste après le paragraphe qui présente les deux phases. Il sert aussi de
  corrigé à l'exercice « Avant de continuer » de la section 3.9 (« Dessinez le
  pipeline en entier »).
- **Légende :** « Le pipeline de récupération : indexer, chercher, mesurer. »
- **Message :** la récupération est un pipeline de données. On indexe avec le
  même modèle d'embeddings que pour la recherche, les droits sont filtrés dans
  le `WHERE`, et on mesure les deux recherches avant d'optimiser.
- **À vérifier au dessin :** la structure suit le support S2.3 d'Erwin
  (FYC-54), sections 3.1 à 3.5 et 3.9, et non plus seulement la scénarisation.
  Les trois blocs sont ceux de la liste de 3.1 (indexer, chercher, mesurer) ; le
  plein texte est dessiné parce que 3.2 le construit et que 3.9 en fait le repli
  de la séance 3 ; chaque recherche a sa propre boîte « 5 notes » (le `LIMIT 5`), les droits
  du `WHERE` de 3.4 sont rappelés dans le titre du bloc 2, et chaque recherche
  est mesurée à part : le texte compare les
  deux, il ne les fusionne pas (la fusion n'est qu'un encart en 3.7). Valeurs à garder : 26 notes, `embeddinggemma`, 768
  dimensions (à ne pas écrire sur le schéma si Erwin change de modèle).
- **Disposition :** les trois blocs vont de gauche à droite, chacun se lit de
  haut en bas. Dessiné en 16 cm de large, le texte de ce rendu ferait environ
  6 pt : au dessin, garder les mêmes boîtes mais agrandir le texte (9 pt
  minimum) et le format.
- **Simplifications voulues :** pas de seuil de similarité (3.6), pas d'index
  HNSW ni de fusion de rangs (3.7). Si l'équipe veut les montrer, c'est un
  ajout, pas une correction.

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 20, "rankSpacing": 25, "padding": 6}}}%%
flowchart LR
    subgraph I["1. Indexer"]
        direction TB
        N["Note"] --> T["Colonne<br/>tsvector"]
        N --> E1["Modèle<br/>d'embeddings"] --> V[("Table<br/>pgvector")]
    end
    subgraph S["2. Chercher (droits dans le WHERE)"]
        direction TB
        Q["Question"] --> P["Plein texte"] --> R1["5 notes"]
        Q --> E2["Même modèle<br/>d'embeddings"] --> W["Recherche<br/>vectorielle"] --> R2["5 notes"]
    end
    subgraph M["3. Mesurer"]
        direction TB
        QR["Questions de<br/>référence"] --> RC["recall@5 de<br/>chaque recherche"]
    end
    I -->|"index"| S
    S -.->|"résultats"| M

    classDef pres fill:#e5e7eb,stroke:#4b5563,color:#000
    classDef app fill:#dbeafe,stroke:#1d4ed8,color:#000
    classDef infra fill:#ffedd5,stroke:#c2410c,color:#000
    classDef ok fill:#dcfce7,stroke:#15803d,color:#000
    class N,Q,QR pres
    class P,W,RC app
    class T,E1,E2,V infra
    class R1,R2 ok
    style I fill:#ffffff,stroke:#9ca3af,stroke-dasharray:4 3
    style S fill:#ffffff,stroke:#9ca3af,stroke-dasharray:4 3
    style M fill:#ffffff,stroke:#9ca3af,stroke-dasharray:4 3
```
