---
title: "Bibliographie"
subtitle: "Projet FYC 2026-2027"
---

<!--
Reprise de la bibliographie V1 (livrables/archives/2026-07-08-scenarisation-v1.pdf)
réorganisée selon les retours du mentor (retours-mentor/2026-07-08-seance-1.md) :
- catégories : ouvrages / publications scientifiques / documentation technique
- chaque entrée : auteur ou organisme, titre complet, date, version, URL, consulté le
- normes : ressources/normes-bibliographie.pdf

Chaque entrée a été vérifiée à la source le 8 septembre 2026. Les versions et
les référentiels ont été revérifiés le 24 novembre 2026 (audit B3, FYC-96) :
la date « consulté le » de chaque entrée dit laquelle des deux s'applique.
Les versions sont à revérifier avant chaque dépôt sur Teams.
[Sx.y] = séquence qui s'en sert, selon la trame V2 (00.3 = installation).
-->

# Ouvrages

- Nygard M. (2018), _Release It! Design and Deploy Production-Ready Software_,
  2e édition, Raleigh, Pragmatic Bookshelf. [S3.2]
  _Coupe-circuit, bulkhead, timeouts : les bases de la résilience._
- Huyen C. (2025), _AI Engineering: Building Applications with Foundation
  Models_, Sebastopol, O'Reilly Media ; chapitre 6 adapté en billet _Agents_,
  7 janvier 2025, https://huyenchip.com/2025/01/07/agents.html, billet consulté
  le 24 novembre 2026. [S2.2]
  _Erreurs composées : 95 % de réussite par étape donne environ 60 % sur dix
  étapes._

# Publications scientifiques

## Évaluation des LLM et des pipelines RAG

- Zheng L., Chiang W.-L., Sheng Y., Zhuang S., Wu Z., Zhuang Y., Lin Z., Li Z.,
  Li D., Xing E.P., Zhang H., Gonzalez J.E. et Stoica I. (2023), Judging
  LLM-as-a-judge with MT-Bench and Chatbot Arena, in A. Oh, T. Naumann,
  A. Globerson, K. Saenko, M. Hardt et S. Levine (coord.), _Advances in Neural
  Information Processing Systems 36 (NeurIPS 2023), Datasets and Benchmarks
  Track_, [lieu à compléter], Curran Associates, 46595-46623. [S4.1]
  _Protocole de référence pour faire juger les réponses d'un LLM par un autre
  LLM : accord avec le jugement humain, biais connus (position, verbosité,
  auto-préférence)._
- Es S., James J., Espinosa Anke L. et Schockaert S. (2024), RAGAs: automated
  evaluation of retrieval augmented generation, in N. Aletras et O. De Clercq
  (coord.), _Proceedings of the 18th Conference of the European Chapter of the
  Association for Computational Linguistics: System Demonstrations_, St. Julians
  (Malte), Association for Computational Linguistics, 150-158. [S2.3, S4.1]
  _Évalue un pipeline RAG (fidélité de la génération, pertinence de la
  récupération) sans jeu de réponses de référence._

## Le RAG comme pipeline de données

- Lewis P., Perez E., Piktus A., Petroni F., Karpukhin V., Goyal N.,
  Küttler H., Lewis M., Yih W., Rocktäschel T., Riedel S. et Kiela D. (2020),
  Retrieval-augmented generation for knowledge-intensive NLP tasks, in
  H. Larochelle, M. Ranzato, R. Hadsell, M.F. Balcan et H. Lin (coord.),
  _Advances in Neural Information Processing Systems 33 (NeurIPS 2020)_,
  [lieu à compléter], Curran Associates, 9459-9474. [S2.3]
  _Article fondateur du RAG : combine un modèle de récupération dense et un
  générateur pré-entraîné._
- Karpukhin V., Oguz B., Min S., Lewis P., Wu L., Edunov S., Chen D. et
  Yih W. (2020), Dense passage retrieval for open-domain question answering,
  in B. Webber, T. Cohn, Y. He et Y. Liu (coord.), _Proceedings of the 2020
  Conference on Empirical Methods in Natural Language Processing (EMNLP)_,
  en ligne, Association for Computational Linguistics, 6769-6781. [S2.3]
  _Fondement technique de la recherche par similarité sur des vecteurs denses,
  utilisée sur pgvector._
- Gao Y., Xiong Y., Gao X., Jia K., Pan J., Bi Y., Dai Y., Sun J., Wang M. et
  Wang H. (2023), Retrieval-augmented generation for large language models:
  a survey, papier de recherche, arXiv:2312.10997 (v5 du 27 mars 2024). [S2.3]
  _Panorama des architectures RAG et de leurs limites : qualité de la
  récupération, contenu non pertinent ou contradictoire, coût et latence._
- Liu N.F., Lin K., Hewitt J., Paranjape A., Bevilacqua M., Petroni F. et
  Liang P. (2024), Lost in the middle: how language models use long contexts,
  _Transactions of the Association for Computational Linguistics_, 12,
  157-173. [S2.3]
  _Plus de contexte n'est pas mieux : l'information placée au milieu d'un long
  contexte est moins bien exploitée._
- Cormack G.V., Clarke C.L.A. et Büttcher S. (2009), _Reciprocal Rank Fusion
  outperforms Condorcet and individual Rank Learning Methods_, SIGIR '09, ACM,
  https://cormack.uwaterloo.ca/cormacksigir09-rrf, consulté le 30 novembre 2026. [S2.3]
  _Fusion de deux classements par la somme de 1 / (k + rang) ; k = 60 proche de
  l'optimum, sans que le choix soit critique._

## Injections de prompt

- Perez F. et Ribeiro I. (2022), Ignore previous prompt: attack techniques for
  language models, papier présenté au ML Safety Workshop de NeurIPS 2022,
  arXiv:2211.09527. [S4.2]
  _Démonstration d'origine du détournement d'objectif et de la fuite de
  prompt par injection directe._
- Greshake K., Abdelnabi S., Mishra S., Endres C., Holz T. et Fritz M. (2023),
  Not what you've signed up for: compromising real-world LLM-integrated
  applications with indirect prompt injection, in [coordinateurs à compléter]
  (coord.), _Proceedings of the 16th ACM Workshop on Artificial Intelligence
  and Security (AISec '23)_, New York, ACM, 79-90,
  https://doi.org/10.1145/3605764.3623985. [S4.2]
  _Démonstration d'origine de l'injection indirecte via des documents
  récupérés. Atelier tenu à Copenhague ; lieu d'édition ACM : New York, d'après
  Crossref._
- Liu Y., Deng G., Li Y., Wang K., Wang Z., Wang X., Zhang T., Liu Y.,
  Wang H., Zheng Y., Zhang L.Y. et Liu Y. (2023), Prompt injection attack
  against LLM-integrated applications, papier de recherche, arXiv:2306.05499
  (v3 du 29 décembre 2025). [S4.2]
  _Étude empirique sur 36 applications réelles intégrant un LLM : 31 se sont
  révélées vulnérables à l'injection de prompt._
- Nasr M., Carlini N., Sitawarin C., Schulhoff S.V., Hayes J., Ilie M., Pluto J.,
  Song S., Chaudhari H., Shumailov I., Thakurta A., Xiao K.Y., Terzis A. et
  Tramèr F. (2025), The attacker moves second: stronger adaptive attacks bypass
  defenses against LLM jailbreaks and prompt injections, papier de recherche,
  arXiv:2510.09023 (soumis le 10 octobre 2025),
  https://arxiv.org/abs/2510.09023, consulté le 2 décembre 2026. [S4.2]
  _Douze défenses publiées évaluées contre des attaques adaptées à la défense.
  Les chiffres cités dans le support (proche de zéro en attaque fixe, plus de
  90 % en attaque adaptée pour la plupart) sont ceux que reprend la fiche OWASP
  LLM01:2026, pas relus dans l'article._

## Tests de systèmes probabilistes / non déterministes

- Zhang J.M., Harman M., Ma L. et Liu Y. (2022), Machine learning testing:
  survey, landscapes and horizons, _IEEE Transactions on Software
  Engineering_, 48, 1, 1-36. [S4.1]
  _Panorama des propriétés testées (correction, robustesse, équité) et des
  méthodes de test adaptées aux systèmes ML, dont le problème de l'oracle
  face à la non-déterminicité._
- Anthropic (2026), _Demystifying evals for AI agents_, billet en ligne
  (Anthropic Engineering), 9 janvier 2026,
  https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents,
  consulté le 15 décembre 2026. [S4.1]
  _pass@k et pass^k (exemple de 75 % par essai donnant environ 42 % sur
  3 essais), 20 à 50 tâches tirées d'échecs réels pour démarrer, évals de
  capacité contre évals de régression, juge à calibrer sur des humains._
- Husain H. (2024), _Your AI Product Needs Evals_, billet en ligne (hamel.dev),
  29 mars 2024, https://hamel.dev/blog/posts/evals/, consulté le
  15 décembre 2026. [S4.1]
  _Premier niveau d'évaluation : des tests unitaires à portée limitée, écrits à
  partir des échecs observés._
- Chen L., Zaharia M. et Zou J. (2023), How is ChatGPT's behavior changing over
  time?, papier de recherche, arXiv:2307.09009 (soumis le 18 juillet 2023,
  v3 du 31 octobre 2023), https://arxiv.org/abs/2307.09009, consulté le
  15 décembre 2026. [S4.1]
  _Deux versions de GPT-4 (mars et juin 2023) se comportent très
  différemment : 84 % contre 51 % sur l'identification des nombres premiers._
- Thoughtworks (2025), _LLM as a judge_, Technology Radar, novembre 2025
  (statut Assess), https://www.thoughtworks.com/radar/techniques/llm-as-a-judge,
  consulté le 15 décembre 2026. [S4.1]
  _Biais de position et de verbosité, faible robustesse, biais d'auto-préférence
  quand le juge sert à l'entraînement._
- Ribeiro M.T., Wu T., Guestrin C. et Singh S. (2020), Beyond accuracy:
  behavioral testing of NLP models with CheckList, in D. Jurafsky, J. Chai,
  N. Schluter et J. Tetreault (coord.), _Proceedings of the 58th Annual Meeting
  of the Association for Computational Linguistics_, en ligne, Association for
  Computational Linguistics, 4902-4912. [S4.1]
  _Méthode concrète pour construire un jeu de tests de référence organisé par
  comportement attendu plutôt que par exactitude stricte._

# Référentiels et standards

- OWASP GenAI Security Project (2026), _OWASP GenAI LLM Top 10 2026_, édition
  2026 (ressource datée du 3 août 2026),
  https://genai.owasp.org/resource/owasp-genai-llm-top-10-2026/, consulté le
  24 novembre 2026 (pages de chacun des dix risques consultées le 2 décembre
  2026). [S4.2]
  _Grille des dix risques de S4.2. L'injection de prompt est en première place
  dans toutes les éditions (2023, 2025, 2026)._
- OWASP GenAI Security Project (2026), _LLM03:2026 Excessive Agency_, édition
  2026, https://genai.owasp.org/llm2026/llm032026-excessive-agency/, consulté
  le 26 novembre 2026. [S2.1, S4.2]
  _Trois racines (fonctionnalités, permissions, autonomie) et neuf mesures,
  dont « complete mediation » ; base du point sécurité de S2.1._
- OWASP GenAI Security Project (2025), _LLM08:2025 Vector and Embedding
  Weaknesses_, OWASP Top 10 for LLM Applications 2025,
  https://genai.owasp.org/llmrisk/llm082025-vector-and-embedding-weaknesses/,
  consulté le 30 novembre 2026. [S2.3, S4.2]
  _Contrôles d'accès fins et partitionnement des données d'un index vectoriel,
  conflit entre sources, empoisonnement des données._
- Model Context Protocol (2026), _Specification, version 2026-07-28_,
  https://modelcontextprotocol.io/specification/2026-07-28, consulté le
  24 novembre 2026. [S2.1, S2.2]
  _Révision en vigueur à la date d'écriture ; le protocole change vite._
- OWASP GenAI Security Project (2026), _LLM01:2026 Prompt Injection_, édition
  2026, https://genai.owasp.org/llm2026/llm012026-prompt-injection/, consulté
  le 24 novembre 2026. [00.2, S1.2, S4.2, S4.3]
  _Fiche du risque n° 1 : pas de mécanisme de prévention fiable à ce jour,
  d'où la priorité aux mesures qui bornent l'impact._
- OWASP GenAI Security Project (2025), _OWASP Top 10 for Agentic Applications
  for 2026_, publié le 9 décembre 2025,
  https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/,
  consulté le 24 novembre 2026. [S4.2]
- OWASP GenAI Security Project (2026), _LLM10:2026 Improper Output Handling_,
  édition 2026, https://genai.owasp.org/llm2026/llm102026-improper-output-handling/,
  consulté le 2 décembre 2026. [S4.2]
  _Un affichage qui charge automatiquement les images Markdown citées par le
  modèle permet de faire sortir des données dans l'adresse ; désactiver ce rendu
  par défaut._
- Commission européenne (2026), _Transparency obligations under Article 50 of
  the AI Act_ (FAQ), mise à jour du 24 juillet 2026,
  https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act,
  consulté le 24 novembre 2026. [S5.1, S5.3]
  _Obligation d'informer l'utilisateur qu'il échange avec une IA, applicable
  depuis le 2 août 2026._
- OpenTelemetry (2026), _Semantic Conventions for Generative AI systems_,
  spécification en évolution continue, pas de numéro de version stable,
  https://github.com/open-telemetry/semantic-conventions-genai, consulté le
  8 septembre 2026 (spans _client inference_ et _execute tool_, métriques de
  tokens et attribut `gen_ai.prompt.version` relus le 22 décembre 2026). [S3.3]
  _Statut « Development » : noms d'attributs et de métriques encore mouvants
  (`gen_ai.provider.name`, `gen_ai.client.inference.usage.*`). Contenu des
  prompts en option (« Opt-In »)._

# Documentation technique

## Architecture logicielle

- Cockburn A. (2005), _Hexagonal Architecture_ (HaT Technical Report 2005.02),
  article en ligne, https://alistair.cockburn.us/hexagonal-architecture/,
  consulté le 8 septembre 2026. [S1.1]
- Fowler M. (2011), _CQRS_, article en ligne (martinfowler.com),
  https://martinfowler.com/bliki/CQRS.html, consulté le 8 septembre 2026.
  [S1.1]
- Fowler M. (2007), _Mocks Aren't Stubs_, article en ligne (martinfowler.com),
  2 janvier 2007, https://martinfowler.com/articles/mocksArentStubs.html,
  consulté le 26 novembre 2026. [S1.1]
  _Doublures de test : un spy est un stub qui enregistre aussi ce qu'il a reçu
  (question 3 du QCM du chapitre 01)._
- Martin R.C. (2014), _The single responsibility principle_, billet en ligne
  (The Clean Code Blog), 8 mai 2014,
  https://blog.cleancoder.com/uncle-bob/2014/05/08/SingleReponsibilityPrinciple.html,
  consulté le 24 novembre 2026. [S1.1]

## Agents, résilience et sécurité : billets de référence

- Schluntz E. et Zhang B. (2024), _Building effective agents_, billet en ligne
  (Anthropic Engineering), 19 décembre 2024, mis à jour depuis,
  https://www.anthropic.com/engineering/building-effective-agents, consulté le
  24 novembre 2026 (revu le 29 novembre 2026). [S2.1, S2.2, S5.3]
  _Distinction workflow / agent et patterns de base ; argument pour commencer
  sans framework._
- OpenAI (2025), _A practical guide to building agents_, guide en PDF (OpenAI),
  https://cdn.openai.com/business-guides-and-resources/a-practical-guide-to-building-agents.pdf,
  consulté le 20 décembre 2026. [S5.3]
  _Commencer par un agent unique, qu'on outille, et n'évoluer vers plusieurs
  agents que si nécessaire. Mois de publication non indiqué dans le document._
- Anthropic Engineering (2025), _How we built our multi-agent research system_,
  billet en ligne (Anthropic Engineering),
  https://www.anthropic.com/engineering/multi-agent-research-system, consulté le
  20 décembre 2026. [S5.3]
  _Un agent consomme environ 4 fois plus de tokens qu'un échange simple, un
  système à plusieurs agents environ 15 fois plus (chiffres d'Anthropic sur son
  système de recherche). Mois de publication à compléter._
- Debenedetti E., Shumailov I., Fan T., Hayes J., Carlini N., Fabian D., Kern C.,
  Shi C., Terzis A. et Tramèr F. (2025), _Defeating Prompt Injections by
  Design_, arXiv:2503.18813 (cs.CR), version 2 du 24 juin 2025,
  https://arxiv.org/abs/2503.18813, consulté le 20 décembre 2026. [S5.3]
  _CaMeL : 77 % des tâches résolues avec une sécurité prouvable, contre 84 %
  sans défense, sur AgentDojo._
- Aizawa K. (2025), _Writing effective tools for AI agents, with AI agents_,
  billet en ligne (Anthropic Engineering), 11 septembre 2025,
  https://www.anthropic.com/engineering/writing-tools-for-agents, consulté le
  24 novembre 2026. [S2.1, S2.4]
  _Conception d'un outil pour un agent : nom, description, nombre d'outils,
  réponses économes._
- Willison S. (2025), _The lethal trifecta for AI agents: private data,
  untrusted content, and external communication_, billet en ligne
  (simonwillison.net), 16 juin 2025,
  https://simonwillison.net/2025/jun/16/the-lethal-trifecta/, consulté le
  24 novembre 2026. [S2.1, S4.2]
  _Les trois ingrédients qui rendent un agent exploitable ; base de la règle de
  deux appliquée à NoteFlow en S4.2._
- Meta AI (2025), _Agents Rule of Two: A Practical Approach to AI Agent
  Security_, billet en ligne (ai.meta.com), 31 octobre 2025,
  https://ai.meta.com/blog/practical-ai-agent-security/, consulté le 2 décembre
  2026. [S4.2]
  _Un agent ne réunit pas plus de deux des trois propriétés : entrées non
  fiables, données sensibles, changement d'état ou communication externe. S'il
  les faut toutes, validation humaine au minimum._
- Willison S. (2023), _New prompt injection attack on ChatGPT web version.
  Markdown images can steal your chat data_, billet en ligne (simonwillison.net),
  14 avril 2023 (mise à jour : atténué par OpenAI en décembre 2023),
  https://simonwillison.net/2023/Apr/14/new-prompt-injection-attack-on-chatgpt-web-version-markdown-imag/,
  consulté le 2 décembre 2026. [S4.2]
  _Billet de lien vers l'article de Roman Samoilenko : exfiltration par image
  Markdown._
- MDN Web Docs (2026), _Content-Security-Policy: img-src directive_,
  https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy/img-src,
  consulté le 2 décembre 2026. [S4.2]
  _Limiter les sources d'images qu'un navigateur charge, y compris `'self'`._
- Willison S. (2025), _I think "agent" may finally have a widely enough agreed
  upon definition to be useful jargon now_, billet en ligne (simonwillison.net),
  18 septembre 2025, https://simonwillison.net/2025/Sep/18/agents/, consulté le
  24 novembre 2026. [S2.2]
  _Un agent fait tourner des outils dans une boucle pour atteindre un but ; la
  condition d'arrêt fait partie de la définition._
- Horthy D. (2025), _12-Factor Agents: Principles for building reliable LLM
  applications_, dépôt GitHub (HumanLayer), créé le 30 mars 2025, mis à jour
  depuis, https://github.com/humanlayer/12-factor-agents, consulté le
  24 novembre 2026. [S2.2]
  _Posséder son flux de contrôle, pause et reprise par API, état persisté ; la
  plupart des agents en production sont surtout du logiciel._
- Rajasekaran P., Dixon E., Ryan C. et Hadfield J. (2025), _Effective context
  engineering for AI agents_, billet en ligne (Anthropic Engineering),
  29 septembre 2025,
  https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents,
  consulté le 24 novembre 2026. [S2.2]
  _Définition de l'ingénierie du contexte ; la qualité baisse quand le contexte
  grossit._
- Böckeler B. (2026), _Harness engineering for coding agent users_, article en
  ligne (martinfowler.com), 2 avril 2026,
  https://martinfowler.com/articles/harness-engineering.html, consulté le
  24 novembre 2026. [S2.2]
  _« Agent = Model + Harness » ; second sens du mot harness (outillage d'un
  agent de code)._
- Jain N. (2026), _Are Harnesses Worth the Cost?_, article en ligne
  (martinfowler.com), 13 octobre 2026,
  https://martinfowler.com/articles/are-harnesses-worth-the-cost.html, consulté
  le 24 novembre 2026. [S2.2]
  _Un harness inutile pour un modèle de pointe peut être décisif pour un modèle
  économique._
- Richardson C. (s. d.), _Pattern: Saga_, article en ligne (microservices.io),
  https://microservices.io/patterns/data/saga.html, consulté le 24 novembre
  2026. [S2.2]
  _Transactions locales et transactions de compensation : annuler proprement
  une tâche en plusieurs étapes._
- He H. et Thinking Machines Lab (2025), _Defeating nondeterminism in LLM
  inference_, billet de recherche (Connectionism), septembre 2025,
  doi:10.64434/tml.20250910,
  https://thinkingmachines.ai/blog/defeating-nondeterminism-in-llm-inference/,
  consulté le 24 novembre 2026 (chiffres de S4.1 relus le 15 décembre 2026).
  [00.2, S1.2, S4.1]
  _Pourquoi température 0 ne garantit pas une réponse identique._
- Brooker M. (2019), _Timeouts, retries, and backoff with jitter_, Amazon
  Builders' Library, 5 décembre 2019,
  https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/,
  consulté le 24 novembre 2026 (relu le 21 décembre 2026). [S1.2, S3.1, S3.2]
  _Choix du timeout, retry à un seul niveau (243 fois la charge sur cinq couches),
  coupe-circuit difficile à tester, token bucket._
- Brooker M. (2015), _Exponential Backoff And Jitter_, AWS Architecture Blog,
  4 mars 2015,
  https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/,
  consulté le 21 décembre 2026. [S3.2]
  _Comparaison de Full Jitter, Equal Jitter et Decorrelated Jitter dans une
  simulation de clients en concurrence._
- Brooker M. (2022), _What is Backoff For?_, Marc's Blog, 11 août 2022,
  https://brooker.co.za/blog/2022/08/11/backoff.html, consulté le
  21 décembre 2026. [S3.2]
  _Le backoff aide contre un pic court ou des clients séquentiels, pas contre une
  surcharge longue._
- Forero Cuervo A. (2016), _Handling Overload_ (chapitre 21), et Ulrich M.
  (2016), _Addressing Cascading Failures_ (chapitre 22), dans Beyer B., Jones C.,
  Petoff J. et Murphy N. R. (dir.), _Site Reliability Engineering_, O'Reilly
  Media (édition en ligne, sre.google),
  https://sre.google/sre-book/handling-overload/ et
  https://sre.google/sre-book/addressing-cascading-failures/, consulté le
  21 décembre 2026. [S3.2]
  _Budget de retries (3 tentatives par requête, 10 % de retries par client),
  vérification du temps restant à chaque étape, mode dégradé rarement exercé._
- Fowler M. (2014), _CircuitBreaker_, article en ligne (martinfowler.com),
  6 mars 2014, https://martinfowler.com/bliki/CircuitBreaker.html, consulté le
  24 novembre 2026 (relu le 21 décembre 2026). [S3.2]
- Anthropic (2024), _Introducing Contextual Retrieval_, billet en ligne
  (Anthropic), 19 septembre 2024,
  https://www.anthropic.com/news/contextual-retrieval, consulté le 30 novembre 2026. [S2.3]
  _Ordre de grandeur sous lequel on peut mettre toute la base de connaissances
  dans le prompt : 200 000 tokens, environ 500 pages._
- Husain H. et Shankar S. (2025), _Q: How should I approach evaluating my RAG
  system?_, AI Evals FAQ, billet en ligne (hamel.dev), publié le 10 juin 2025,
  mis à jour le 1er septembre 2026,
  https://hamel.dev/blog/posts/evals-faq/how-should-i-approach-evaluating-my-rag-system.html,
  consulté le 30 novembre 2026. [S2.3, S4.1]
  _La récupération est un problème de recherche, évaluée par recall@k, precision@k
  et MRR ; définition du recall@k._

## Frameworks et SDK

- Laravel (2026), _Deployment_, documentation Laravel 13.x,
  https://laravel.com/docs/13.x/deployment, consulté le 26 décembre 2026. [S5.2]
- VMware / Broadcom (2026), _Spring AI Reference Documentation_, version 2.1.0
  (publiée le 20 novembre 2026), https://docs.spring.io/spring-ai/reference/,
  consulté le 24 novembre 2026 (pages _Tool Calling_ et _Tool Call Confirmation_
  consultées le 29 novembre 2026, page _PGvector_ le 30 novembre 2026 ; page
  _Retry_ et code de `RetryUtils` relus à la version 2.1.1, publiée le
  17 décembre 2026, le 21 décembre 2026 ; page _Observability_ relue à la même
  version le 22 décembre 2026 ; page _Evaluators_ le même jour).
  [S2.1, S2.2, S2.3, S3.2, S3.3, S4.1]
- Laravel LLC (2026), _Laravel AI SDK Documentation_ (package `laravel/ai`),
  version 1.4.2 (publiée le 24 novembre 2026 ; v1.0.0 le 23 septembre 2026,
  github.com/laravel/ai/releases), https://laravel.com/docs/ai-sdk, consulté
  le 24 novembre 2026 (sections _Tools_ et _Human Tool Approval_ consultées le
  29 novembre 2026, section _Similarity Search_ le 30 novembre 2026, section
  _Testing_ le 15 décembre 2026 ; section _Failover_ et code de
  `HandlesFailoverErrors` relus au tag v1.6.0, publié le 8 décembre 2026, le
  21 décembre 2026 ; section _Events_ et code de `src/Events/` relus au tag
  v1.7.0, publié le 21 décembre 2026, le 22 décembre 2026). [S2.1, S2.2, S2.3, S3.2, S3.3, S4.1]
- Laravel News (2026), _Laravel AI SDK Adds Human-in-the-Loop Tool Approval_,
  article en ligne, annonce faite à Laracon US 2026 (version 0.10.0 du 21 juillet
  2026),
  https://laravel-news.com/laravel-ai-sdk-adds-human-in-the-loop-tool-approval,
  consulté le 2 décembre 2026. [S4.2]
  _Contrat `Approvable` et trait `InteractsWithApprovals` : l'agent s'arrête
  avant l'outil, une personne approuve, refuse ou modifie les arguments._
- Laravel LLC (2026), _Query Builder_ (clauses de similarité vectorielle),
  Laravel 13.x, https://laravel.com/docs/13.x/queries#vector-similarity-clauses,
  consulté le 30 novembre 2026. [S2.3]
  _`whereVectorSimilarTo` : filtre par similarité cosinus et trie ; une chaîne
  passée à la place d'un vecteur est vectorisée par le Laravel AI SDK._
- Laravel LLC (2026), _Laravel 13 Documentation_, version 13.x (framework
  v13.44.1 au 24 novembre 2026), https://laravel.com/docs/13.x, consulté le
  24 novembre 2026 (pages citées dans les rubriques « Ressources » des chapitres
  00 et 01 consultées le 26 novembre 2026 ; page _Validation_ consultée le
  26 novembre 2026 ; pages citées en ligne dans les énoncés des TP S1.3 et S2.4
  consultées le 29 novembre 2026, page _Blade Templates_ le 2 décembre 2026,
  pages _HTTP Client_ (section _Retries_), _Queues_ et _Cache_ le 21 décembre
  2026, page _Context_ le 22 décembre 2026, page _Responses_
  (section _Streamed Responses_) et _Queues_ (section _Job Expirations and
  Timeouts_) le 25 décembre 2026). [00.1, 00.2, S1.1, S1.2, S1.3, S2.1, S2.3,
  S2.4, S3.1, S3.2, S3.3, S4.2, S5.2]
  _Documentation distincte de celle du Laravel AI SDK (`laravel.com/docs/ai-sdk`,
  package `laravel/ai` séparé)._
- NGINX (2026), _Module ngx_http_fastcgi_module_ (directive
  `fastcgi_read_timeout`, 60 s par défaut),
  https://nginx.org/en/docs/http/ngx_http_fastcgi_module.html, consulté le
  25 novembre 2026. [S1.2]
- Resilience4j (2026), _Resilience4j User Guide_, version 2.4.0 (publiée le
  14 mars 2026), https://resilience4j.readme.io/, consulté le 24 novembre 2026
  (page _CircuitBreaker_ relue le 21 décembre 2026). [S3.2]
  _États, seuil d'échecs (50 % par défaut), 100 appels minimum, pause de 60 s,
  seuil d'appels lents._
- The PHP Group (2026), _PHP Manual : set_time_limit_ (note sur
  `max_execution_time`), https://www.php.net/manual/en/function.set-time-limit.php,
  consulté le 24 novembre 2026. [00.2, S1.2]

## Pré-requis et prise en main

- The PHP Group (2026), _PHP Manual_ (pages sur les interfaces, les
  constructeurs, les énumérations et les propriétés en lecture seule),
  https://www.php.net/manual/fr/, consulté le 26 novembre 2026. [00.1, 00.2,
  S1.1]
- Mozilla (2026), _HTTP_, MDN Web Docs (codes de réponse, méthodes, en-tête
  `Authorization`), https://developer.mozilla.org/fr/docs/Web/HTTP, consulté le
  26 novembre 2026. [00.1, 00.2]
- Chacon S. et Straub B. (2014), _Pro Git_, 2e édition, Apress, version en
  ligne en français, https://git-scm.com/book/fr/v2, consulté le 26 novembre
  2026. [00.1, 00.2]
- VMware / Broadcom (2026), _Spring Framework Reference Documentation_
  (conteneur IoC et beans), version 7.0 (7.0.11 publiée le 19 novembre 2026),
  https://docs.spring.io/spring-framework/reference/, consulté le 26 novembre
  2026. [S1.1]
- Docker (2026), _Install Docker Desktop on Windows_, Docker Docs,
  https://docs.docker.com/desktop/setup/install/windows-install/, consulté le
  26 novembre 2026. [00.3]
  _Systèmes et éditions pris en charge, 8 Go de RAM, WSL 2, virtualisation._
- Microsoft (2026), _Install WSL_, Microsoft Learn,
  https://learn.microsoft.com/en-us/windows/wsl/install, consulté le 26 novembre
  2026. [00.3]
  _Commande `wsl --install` et version minimale de Windows._
- Laravel LLC (2026), _Laravel Sail_ et _Release Notes_, Laravel 13.x,
  https://laravel.com/docs/13.x/sail et https://laravel.com/docs/13.x/releases,
  consulté le 26 novembre 2026. [00.3]
  _Sail sous Windows via WSL 2 ; PHP 8.3 minimum pour Laravel 13._

## Fournisseurs de modèles

- Mistral AI (2026), _Models_ (tableau des modèles dépréciés et retirés),
  Mistral AI Documentation, https://docs.mistral.ai/getting-started/models/,
  consulté le 26 décembre 2026. [S5.1]
- Mistral AI (2026), _Models Overview_ et _Mistral Small 4_, Mistral AI
  Documentation, https://docs.mistral.ai/models et
  https://docs.mistral.ai/models/mistral-small-4-0-26-03, consulté le
  25 novembre 2026 et le 20 décembre 2026 (prix, relus le 21 décembre 2026). [S1.1, S1.3, S3.2, S5.3]
  _Identifiant daté `mistral-small-2603` et alias `mistral-small-latest` ;
  `mistral-small-2506` déprécié. Prix au 20/12/2026 : 0,15 $ par million de
  tokens en entrée, 0,60 $ en sortie._
- Mistral AI (2026), _Chat Completions_, Mistral AI API Reference,
  https://docs.mistral.ai/api/endpoint/chat, consulté le 26 novembre 2026
  (champs `model` et `usage` de la réponse relus dans la spécification OpenAPI,
  https://docs.mistral.ai/openapi.yaml, le 22 décembre 2026). [S1.3, S3.3]
  _Format de requête et de réponse que traduit l'adaptateur en ligne du TP ;
  la réponse porte `model` et `usage` (`prompt_tokens`, `completion_tokens`,
  `total_tokens`)._
- Mistral AI (2026), _Function Calling_, Mistral AI Documentation,
  https://docs.mistral.ai/inference/conversations/function-calling, consulté le
  25 novembre 2026. [S2.1, S2.4]
  _Format des appels d'outils : `tool_calls` avec identifiant, arguments en
  chaîne JSON, résultat renvoyé dans un message `tool` portant le
  `tool_call_id`. Mistral Small 4 (`mistral-small-latest`) figure parmi les
  modèles compatibles._
- Anthropic (2026), _How tool use works_, Claude Platform Docs,
  https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works,
  consulté le 26 novembre 2026. [S2.1]
  _Contrat d'outil, blocs `tool_use` et `tool_result` : « le modèle n'exécute
  rien lui-même »._
- Anthropic (2026), _Handling stop reasons_, Claude Platform Docs,
  https://platform.claude.com/docs/en/build-with-claude/handling-stop-reasons,
  consulté le 29 novembre 2026. [S2.2]
  _Valeurs de `stop_reason` (`tool_use`, `end_turn`, `max_tokens`, `refusal`…)
  sur lesquelles s'arrête la boucle._
- OpenAI (2026), _Function calling_, OpenAI API documentation,
  https://platform.openai.com/docs/guides/function-calling, consulté le
  24 novembre 2026. [S2.1]
  _Appel d'outil défini par un schéma JSON ; option `strict`._
- JSON Schema (2026), _JSON Schema reference_, json-schema.org,
  https://json-schema.org/understanding-json-schema, consulté le 26 novembre
  2026. [S2.1]
- Mistral AI (2026), _Embeddings_, Mistral AI API Reference,
  https://docs.mistral.ai/api/endpoint/embeddings, consulté le
  25 novembre 2026. [S2.4]
  _Point d'entrée `POST /v1/embeddings` au format OpenAI : vecteurs dans
  `data[].embedding` avec leur `index`, modèle d'exemple `mistral-embed`._
- Anthropic (2026), _Model IDs and versioning_ et _Model deprecations_, Claude
  Platform Docs,
  https://platform.claude.com/docs/en/about-claude/models/model-ids-and-versions
  et https://platform.claude.com/docs/en/about-claude/model-deprecations,
  consulté le 24 novembre 2026. [S1.2, S5.1]
  _Épinglage d'un identifiant de modèle et calendrier de retrait des modèles._
- Mistral AI (2026), _Why am I hitting API rate limits, and how do I increase
  them?_, Mistral Help Center,
  https://help.mistral.ai/en/articles/698531-why-am-i-hitting-api-rate-limits-and-how-do-i-increase-them,
  consulté le 26 novembre 2026. [00.3]
  _Mode gratuit par défaut, aux limites les plus basses, et paliers du mode
  payant._
- OpenAI (2026), _Rate limits_, OpenAI Platform Documentation,
  https://platform.openai.com/docs/guides/rate-limits, consulté le
  21 décembre 2026. [S3.2]
  _En-tête `Retry-After` (secondes minimum à attendre), 429 `slow_down`, 503
  `server_is_overloaded`, codes d'erreur de facturation (`insufficient_quota`,
  `billing_hard_limit_reached`) à ne pas réessayer ; exemples de retry à
  tentatives plafonnées._
- Anthropic (2026), _Errors_, Claude API Docs,
  https://docs.claude.com/en/api/errors, consulté le 21 décembre 2026. [S3.2]
  _429 de plafond de dépense sans `retry-after`, 529 de surcharge, erreur possible
  en plein flux après un statut 200, SDK qui réessaie 2 fois par défaut._
- Anthropic (2026), _Pricing_, Claude Platform Docs,
  https://platform.claude.com/docs/en/about-claude/pricing, consulté le
  22 décembre 2026. [S3.3]
  _Écriture de cache de 5 minutes à 1,25 fois le prix d'entrée, lecture de cache
  de 0,025 à 0,1 fois selon le modèle ; tokenizer des modèles Claude 4.7 et
  suivants qui produit environ 30 % de tokens de plus (chiffre d'éditeur)._

## Outils

- GitHub (2026), _Events that trigger workflows_, GitHub Actions Docs,
  https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows,
  consulté le 26 décembre 2026. [S5.2]
- GitHub (2026), _Secure use reference_, GitHub Actions Docs,
  https://docs.github.com/en/actions/reference/security/secure-use, consulté le
  26 décembre 2026. [S5.2]
- Ollama (2026), _Ollama Documentation_, version 0.40.18 (publiée le
  24 novembre 2026), https://docs.ollama.com/, consulté le 24 novembre 2026.
  [00.3, S1.3]
- Ollama (2026), _Tool calling_, Ollama Documentation, version 0.40.18,
  https://docs.ollama.com/capabilities/tool-calling, consulté le
  25 novembre 2026. [S2.1, S2.4]
  _Format local des appels d'outils (arguments en objet, pas d'identifiant
  d'appel) et du résultat renvoyé (`role: "tool"`, `tool_name`)._
- Ollama (2026), _Generate a chat message_ et _OpenAI compatibility_, Ollama
  Documentation, version 0.40.18, https://docs.ollama.com/api/chat et
  https://docs.ollama.com/api/openai-compatibility, consulté le 26 novembre
  2026 (réponse de `/v1/chat/completions` relevée avec Ollama 0.40.19 le
  22 décembre 2026). [S1.3, S3.3]
  _Endpoint `/api/chat` utilisé par l'adaptateur local, et compatibilité avec le
  format OpenAI (`/v1/chat/completions`) ; la réponse porte `model` et `usage`._
- Ollama (2026), _Context length_, Ollama Documentation,
  https://docs.ollama.com/context-length, consulté le 29 novembre 2026. [S2.4]
  _Taille de la fenêtre de contexte du modèle local et façon de la régler._
- Ollama (2026), _Embeddings_ et _Generate embeddings_, Ollama
  Documentation, https://docs.ollama.com/capabilities/embeddings et
  https://docs.ollama.com/api/embed, consulté le 25 novembre 2026 (relu le 30 novembre 2026). [S2.3, S2.4]
  _Point d'entrée `/api/embed` (`input` en liste, un vecteur par texte dans
  `embeddings`), modèle d'exemple `embeddinggemma`, même modèle à
  l'indexation et à la recherche._
- Google (2026), _EmbeddingGemma model card_, Google AI for Developers,
  https://ai.google.dev/gemma/docs/embeddinggemma/model_card, consulté le 30 novembre 2026.
  [S2.3]
  _Préfixes recommandés : `task: search result | query:` pour la question,
  `title: … | text:` pour le document._
- The PostgreSQL Global Development Group (2026), _PostgreSQL 18 Documentation,
  chapitre 12 « Full Text Search », sections 12.2 « Tables and Indexes » et 12.3
  « Controlling Text Search », et section 19.7.1 « Planner Method
  Configuration »_, https://www.postgresql.org/docs/18/textsearch-tables.html,
  https://www.postgresql.org/docs/18/textsearch-controls.html et
  https://www.postgresql.org/docs/18/runtime-config-query.html, consulté le
  30 novembre 2026 (section 19.7.1 le 2 décembre 2026). [S2.3]
  _Configuration par défaut du serveur, `websearch_to_tsquery` (texte non
  guillemeté lié par `&`), `ts_rank` (fréquence des lexèmes trouvés),
  `enable_seqscan` (décourage le parcours séquentiel sans l'interdire)._
- pgvector (2026), _pgvector: open-source vector similarity search for
  Postgres_, version 0.8.7 (publiée le 1er octobre 2026),
  https://github.com/pgvector/pgvector, consulté le 24 novembre 2026. [00.3,
  S2.3, S2.4]
- pgvector (2026), _pgvector/pgvector_ (image Docker officielle du projet),
  Docker Hub, tag `0.8.7-pg18` publié le 12 novembre 2026,
  https://hub.docker.com/r/pgvector/pgvector/tags, consulté le 26 novembre 2026.
  [00.3]
  _Tags disponibles, par version de pgvector et de PostgreSQL._
- Ollama (2026), _Windows_, _FAQ_ et _Context length_, Ollama Documentation,
  https://docs.ollama.com/windows, https://docs.ollama.com/faq et
  https://docs.ollama.com/context-length, consulté le 26 novembre 2026 (page
  _FAQ_ relue le 21 décembre 2026). [00.3, S3.2]
  _Pilote NVIDIA minimal, variables d'environnement sous Windows, déchargement
  après 5 minutes, contexte de 4 096 tokens (4 k sous 24 Go de VRAM) et
  `OLLAMA_CONTEXT_LENGTH` ; réponse 503 quand la file de requêtes est pleine._
- Ollama (2026), _List models_, _List running models_ et _Get version_, Ollama
  Documentation, https://docs.ollama.com/api/tags, https://docs.ollama.com/api/ps
  et https://docs.ollama.com/api-reference/get-version, consulté le 2 décembre 2026. [00.3]
  _Champs lus par le script de vérification : `models`, `size`, `size_vram`,
  `context_length`._
- Microsoft (2026), _about_Execution_Policies_, PowerShell Documentation,
  https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies,
  consulté le 2 décembre 2026 (page mise à jour le 31 août 2026). [00.3]
  _Stratégies d'exécution : `Restricted` par défaut sur Windows client quand rien
  n'est défini, `Bypass` limité à une session._
- Mistral AI (2026), _Models_, Mistral Documentation,
  https://docs.mistral.ai/api/endpoint/models, consulté le 2 décembre 2026. [00.3]
  _`GET /v1/models` avec un en-tête `Authorization: Bearer`, utilisé pour tester
  une clé._
- Ollama (2026), _llama3.2_, Ollama Library, https://ollama.com/library/llama3.2,
  consulté le 26 novembre 2026. [00.3]
  _Tailles des variantes 1b (1,3 Go) et 3b (2,0 Go), prise en charge des outils._
- Ollama (2026), _embeddinggemma_, Ollama Library,
  https://ollama.com/library/embeddinggemma, consulté le 30 novembre 2026.
  [00.3, S2.3]
  _Modèle d'embeddings de 300 millions de paramètres, 622 Mo, fenêtre de 2 000
  tokens, Ollama 0.11.10 ou plus récent._
