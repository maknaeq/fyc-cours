# Maquettes de schémas : chapitre 02

Brouillons Mermaid à redessiner par l'équipe (règle du `CLAUDE.md`, issue
FYC-60). Coller chaque bloc dans [mermaid.live](https://mermaid.live) pour le
voir, puis le refaire à la main dans l'outil de dessin du groupe en gardant
les mêmes boîtes, les mêmes flèches et les mêmes couleurs. Le fichier final va
dans `assets/`, et le commentaire `<!-- Schéma à construire… -->` de
`cours.md` est remplacé par l'image et sa légende :
`![Légende](assets/nom.png)`.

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

## Schéma 3 : le pipeline de récupération (§3, S2.3)

- **Fichier final :** `assets/pipeline-rag.png`
- **Où :** dans le support S2.3, à l'endroit choisi par Erwin (FYC-54). La
  scénarisation prévoit que l'apprenant « dessine le pipeline en entier » :
  le schéma sert de corrigé à ce dessin.
- **Légende :** « Le pipeline de récupération : indexer, chercher, mesurer. »
- **Message :** la récupération est un pipeline de données. On indexe avec le
  même modèle d'embeddings que pour la recherche, les droits sont filtrés dans
  le `WHERE`, et on mesure avant d'optimiser.
- **À vérifier au dessin :** la structure est construite d'après
  `livrables/scenarisation.md`, pas d'après le support, qui n'est pas encore
  écrit. Elle est à valider avec Erwin (ordre des deux recherches, nombre de
  résultats, place de la mesure) avant de dessiner.

```mermaid
flowchart LR
    subgraph Indexation["Indexation (une fois par note, à l'enregistrement)"]
        direction TB
        N["26 notes du fil rouge"] --> E1["Modèle d'embeddings"]
        E1 --> DB[("PostgreSQL + pgvector : texte, projet, vecteur")]
    end

    subgraph Recherche["Recherche (à chaque appel de chercher_notes)"]
        direction TB
        Q["Question de l'utilisateur"] --> E2["Même modèle d'embeddings"]
        E2 --> S["Requête SQL : WHERE projet lisible par l'utilisateur, ORDER BY vecteur <=> question, LIMIT 5"]
        Q --> L["Recherche plein texte PostgreSQL (premier essai, et repli en séance 3)"]
    end

    DB --> S
    DB --> L
    S --> R["5 notes, avec leur identifiant"]
    L --> R
    R --> M["Résultat de chercher_notes, renvoyé au modèle"]

    subgraph Mesure["Mesure"]
        direction TB
        QR["5 questions de référence et leurs notes attendues"] --> RC["recall@5 : part des notes attendues présentes dans les 5 résultats"]
    end

    R -.-> RC

    classDef pres fill:#e5e7eb,stroke:#4b5563,color:#000
    classDef app fill:#dbeafe,stroke:#1d4ed8,color:#000
    classDef infra fill:#ffedd5,stroke:#c2410c,color:#000
    classDef ok fill:#dcfce7,stroke:#15803d,color:#000
    class N,Q pres
    class S,M,QR,RC app
    class E1,E2,DB,L infra
    class R ok
```
