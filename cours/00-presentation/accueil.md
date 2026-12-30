# Bienvenue dans le cours

Ce cours vous apprend à intégrer un agent IA dans une application web Laravel
sans la rendre impossible à maintenir, à tester, à sécuriser et à exploiter.
Vous faites évoluer un même projet, NoteFlow, une application de notes avec un
agent, du chapitre 2 jusqu'à sa mise en ligne.

Un choix structure les TP : vous n'utilisez pas de SDK d'IA. Vous écrivez
chaque brique vous-même, puis vous la comparez à ce que font le Laravel AI SDK
et Spring AI.

## Ce que vous saurez faire

À la fin du cours, vous saurez :

1. isoler le fournisseur d'IA derrière un port et y brancher trois adaptateurs
   (en ligne, local, doublure de test) ;
2. concevoir la boucle d'un agent et justifier quand un simple workflow suffit ;
3. construire un pipeline de récupération (plein texte et vectoriel sur
   pgvector) et en mesurer la qualité ;
4. rendre l'appel à l'IA résilient (délais, idempotence, réessai borné,
   coupe-circuit, repli) ;
5. instrumenter l'agent : une trace et un coût par requête ;
6. tester l'agent avec une doublure, des assertions de propriétés et un jeu de
   référence ;
7. analyser ses risques (OWASP LLM 2026, règle de deux) et poser des défenses
   qui bornent l'impact ;
8. le mettre en production : CI à deux étages, déploiement du worker, alertes
   de dérive.

## Le plan

Quinze heures au total réparties en six chapitres.

- **Chapitre 0 (45 min)** : présentation, test de positionnement, installation.
- **Chapitre 1 (2 h 15)** : les bases de l'architecture web, et pourquoi l'IA les
  bouscule.
- **Chapitre 2 (3 h)** : un agent IA, ça se construit comme un composant.
- **Chapitre 3 (3 h)** : rendre son appli fiable et surveillable.
- **Chapitre 4 (3 h)** : bien tester, et se méfier des attaques.
- **Chapitre 5 (3 h)** : mettre en prod et conclure, avec le cas pratique et le
  test final.

## Avant de commencer

Il vous faut les pré-requis suivants : PHP orienté objet, bases de Laravel
(routes, contrôleurs, Eloquent, conteneur de services), HTTP et API REST, Git.
Avant d'aller plus loin, faites le test de positionnement. Il est fourni à
part, en deux documents : le test vierge, à remplir, puis son corrigé, qui
explique chaque réponse. Comptez une dizaine de minutes, le test n'est pas
noté, il est surtout là pour faire l'état des lieux. La rubrique « Ressources », en fin de chapitre, donne pour chaque
question une ressource de mise à niveau.

Ensuite, le guide d'installation vous fait mettre en place l'environnement.
Pour les TP, un modèle d'IA gratuit qui tourne sur votre machine suffit :
Llama, Qwen ou tout autre modèle que votre ordinateur peut faire tourner, lancé
avec Ollama. Vous pouvez aussi brancher une IA en ligne, comme Mistral, pour
comparer, mais ce n'est pas obligatoire. Un script vérifie que tout fonctionne :
c'est la condition d'entrée du chapitre 1.

## Comment suivre le cours

Chaque chapitre suit le même rythme : un support écrit et quelques vidéos courtes
(8 minutes au plus), un TP, puis des questions et un exercice.

- **Les mini-exercices.** Chaque section du support se termine par un
  mini-exercice. Répondez avant de lire la réponse, qui se trouve juste en
  dessous, afin d'aider à la compréhension.
- **Les TP.** Chaque TP a un énoncé, un dépôt de départ et un corrigé. Essayez
  avant d'ouvrir le corrigé. Les dépôts sont cités dans la fiche de chaque
  chapitre.
- **Le fil rouge.** NoteFlow apparaît au chapitre 2 et sert de base aux
  TP des chapitres suivants. La [fiche du fil rouge](../02-construire-un-agent/fil-rouge.md)
  présente le cas.
- **Les ressources.** Chaque fiche de chapitre a une rubrique « Ressources » :
  elle renvoie vers la documentation officielle des notions qu'on manipule sans
  les enseigner.
- **L'évaluation.** Des questions et au moins un exercice par chapitre, un
  [cas pratique](../05-mise-en-production/cas-pratique.md) et un
  [test final](../05-mise-en-production/test-final.md) d'environ 40 questions, avec
  les corrigés.
