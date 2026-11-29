# 02 : Un agent IA, ça se construit comme un composant

- Durée apprenant : 3h
- Séquences (trame V2, `livrables/scenarisation.md`) :
  - S2.1 Le contrat d'outil (40 min) : squelette du contrat et adaptateur de tool calling dans [xKaan/fyc-tp](https://github.com/xKaan/fyc-tp/tree/fyc-tp-s2) (branche `fyc-tp-s2`), encart [`extraits-sdk-outils.md`](https://github.com/xKaan/fyc-tp/blob/fyc-tp-s2/extraits-sdk-outils.md) (le même outil avec le Laravel AI SDK et Spring AI)
  - S2.2 Workflow ou agent ? La boucle et ses arrêts (30 min)
  - S2.3 Récupérer l'information, et le mesurer (45 min)
  - S2.4 TP : l'agent NoteFlow (65 min) : énoncé `TP-S2-enonce.md` sur [xKaan/fyc-tp](https://github.com/xKaan/fyc-tp/tree/fyc-tp-s2), branche `fyc-tp-s2` (dépôt de départ NoteFlow, 26 notes, squelette de l'agent, tests), modèles `journal-comportements.md` et `cas-de-reference.md` ; corrigé « état fin S2 » sur la branche [`fyc-tp-s2-correction`](https://github.com/xKaan/fyc-tp/tree/fyc-tp-s2-correction) (`TP-S2-corrige.md`, recherche par similarité sur pgvector, 5 cas de référence remplis)
- Objectifs pédagogiques :
  - Concevoir la boucle d'un agent (contrat d'outils, conditions d'arrêt, budget, validation humaine) et justifier quand un workflow suffit (O2)
  - Construire un pipeline de récupération (plein texte et vectoriel sur pgvector) et en mesurer la qualité par le recall@5 (O3)
- Vidéos : la boucle d'agent dessinée pas à pas (S2.2, 6 min, sujet complexe n° 1), pgvector et la mesure du recall (S2.3, 6 min)
- Exercices : classer une liste d'outils (S2.1), étude de cas en trois étapes (S2.2), calcul du recall@5 (S2.3), QCM du chapitre
- Auteurs : Timothé Geoffroy (S2.1, S2.2), Erwin Gossin (S2.3), Kaan Topkaya (S2.4)

## Ressources

<!-- À remplir : une ligne par notion extérieure manipulée dans le chapitre (tableau Notion / Ressource officielle / À consulter si…, format dans charte/guide-de-style.md). -->

<!-- Suivi interne, non exporté : FYC-6 (chapitre), séquences FYC-99 (S2.1), FYC-104 (S2.2), FYC-105 (S2.3), FYC-106 (S2.4) -->
