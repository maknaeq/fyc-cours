# 04 : Bien tester, et se méfier des attaques

- Durée apprenant : 3h
- Séquences (trame V2, `livrables/scenarisation.md`) :
  - S4.1 Tester un système non déterministe (45 min) : mesure dans [`tp-s4-1/`](tp-s4-1/README.md), doublure et jeu de référence dans [`s4-1/`](s4-1/README.md)
  - S4.2 Risques et sécurité d'un agent (55 min) : TP dans [`tp-s4-2/`](tp-s4-2/README.md)
  - S4.3 TP : la suite de tests de l'agent (80 min), fiche dans [`s4-3/`](s4-3/README.md)
- Note : l'ancienne séquence « Comparer les approches » (S4.3 en V1) est intégrée à la fiche d'architecture du chapitre 05
- Objectifs pédagogiques :
  - Tester l'agent avec une doublure, des assertions de propriétés et un jeu de référence, en exprimant le résultat en taux sur N essais (O6)
  - Analyser les risques de l'agent (OWASP LLM 2026, règle de deux) et mettre en place des défenses qui bornent l'impact, testées de façon déterministe (O7)
- Vidéos : injection indirecte en direct sur l'index (S4.2, 6 min, sujet complexe n° 2), tests de garde-fous (S4.3, 6 min)
- Exercices : écrire des assertions et un cas de référence (S4.1), classer des défenses (bornent l'impact ou réduisent la probabilité, S4.2) ; QCM du chapitre (10 questions sur S4.1 et S4.2, celles de S4.3 viendront avec le TP)
- Auteurs : Timothé Geoffroy (S4.1, S4.2), Kaan Topkaya (S4.3)

## Ressources

<!-- À remplir : une ligne par notion extérieure manipulée dans le chapitre (tableau Notion / Ressource officielle / À consulter si…, format dans charte/guide-de-style.md). -->

<!-- Suivi interne, non exporté : FYC-8 (chapitre), séquences FYC-111 (S4.1), FYC-112 (S4.2), FYC-113 (S4.3) ; FYC-77 annulée -->
