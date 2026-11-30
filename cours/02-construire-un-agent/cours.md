# Chapitre 02 : Un agent IA, ça se construit comme un composant

> Durée estimée : 3 h (dont 65 min de TP) · Objectifs : concevoir la boucle d'un agent (contrat d'outils, conditions d'arrêt, budget, validation humaine) et justifier quand un workflow suffit, puis construire un pipeline de récupération sur pgvector et en mesurer la qualité par le recall@5.

Ce support couvre les séquences S2.1 à S2.3. Les mini-exercices sont à faire
avant de lire la réponse. Le TP de la séquence S2.4 a son propre énoncé, dans
le dépôt [xKaan/fyc-tp](https://github.com/xKaan/fyc-tp) (branche `fyc-tp-s2`).
Le cas qui sert de fil rouge, NoteFlow, est présenté dans `fil-rouge.md`.

## 1. Le contrat d'outil

### 1.1 Une réponse formatée pour le code

Un utilisateur écrit à NoteFlow : « Rappelle-moi de relancer le client pilote
avant vendredi. » L'application veut extraire les informations importantes
comme la tâche, avec un titre et une date butoire. Le modèle répond : « Bien
sûr ! Je vous propose de créer la tâche "relancer le client pilote" pour
vendredi. » Un humain comprend. Votre code doit extraire les informations clés
comme le titre et la date, qui seront formulées autrement lors du prochain
appel.

Plutôt que de deviner, on donne au modèle un **schéma JSON** : la description
de la forme attendue, avec les champs, leurs types et ceux qui sont
obligatoires (voir la
[référence JSON Schema](https://json-schema.org/understanding-json-schema)). Le
modèle répond alors dans cette forme, c'est une **sortie structurée**, prête à
être ingérée.

```json
{
  "type": "object",
  "properties": {
    "titre": { "type": "string" },
    "echeance": { "type": "string", "description": "Date au format AAAA-MM-JJ" }
  },
  "required": ["titre"]
}
```

La réponse devient `{"titre": "Relancer le client pilote", "echeance":
"2026-12-04"}`, que le code décode champ par champ.

Le schéma garantit la forme, pas le contenu. Certains fournisseurs imposent le
schéma (OpenAI a un mode `strict`, voir
[Function calling](https://platform.openai.com/docs/guides/function-calling)),
d'autres le traitent comme une consigne que le modèle suit en général. Dans les
deux cas, `{"titre": "", "echeance": "2026-02-30"}` est conforme : le titre est
bien une chaîne et le 30 février a bien la forme d'une date. Vérifier que le
titre n'est pas vide et que la date existe, c'est le rôle du code, comme pour
les données d'un formulaire.

Une réponse en texte libre qu'on découpe avec une expression régulière
fonctionne en démonstration, mais elle casse dès que le modèle change sa
formulation. Il vaut mieux demander une structure, puis la valider.

### 1.2 Le principe du tool calling

Pour éviter les doublons, l'agent de NoteFlow doit pouvoir lire les tâches
ouvertes. Or un modèle ne peut pas accéder à la base de données, il génère
seulement du texte. C'est donc le code de l'application qui fait le lien, et
qui est responsable de ce qui s'exécute.

Un **outil** est une fonction de l'application que l'on décrit au modèle avec un
**contrat** : un nom, une description qui indique quand l'utiliser, et le
schéma JSON de ses arguments. Le modèle ne voit que ce contrat, jamais le code
de la fonction ni les données qu'elle manipule. Ce mécanisme s'appelle le
**tool calling** (ou *function calling*). La documentation d'Anthropic le dit
ainsi : « The model never runs anything on its own »
([How tool use works](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works)),
et celle de Spring AI parle d'une « critical security consideration »
([Tool Calling](https://docs.spring.io/spring-ai/reference/api/tools.html)).

Un appel d'outil se déroule en cinq temps :

1. L'application envoie la question de l'utilisateur et les contrats des outils.
2. Le modèle répond par une **demande d'appel** (un nom d'outil et des
   arguments) au lieu d'un texte.
3. L'application vérifie la demande : l'outil existe, les arguments sont
   valides, l'utilisateur a le droit. Si c'est le cas, elle exécute l'outil.
4. Elle renvoie le résultat au modèle.
5. Le modèle rédige sa réponse, ou demande un autre outil (c'est la boucle de
   S2.2).

<!-- Schéma à construire par l'équipe (FYC-60) : assets/appel-d-outil.png, code Mermaid dans assets/maquettes-schemas.md (schéma 1) -->

Les sections 1.3 à 1.5 reprennent ces temps un par un, avec un outil réel du
TP.

**Mini-exercice (2 min).** Sur les cinq temps, lesquels sont faits par le
modèle et lesquels par le code de NoteFlow ?

> **Réponse.** Le modèle intervient aux temps 2 et 5. Les temps 1, 3 et 4 sont
> faits par le code de NoteFlow : il envoie, vérifie et exécute, puis renvoie le
> résultat. Le modèle ne touche jamais à la base de données.

### 1.3 Décrire l'outil au modèle

C'est le temps 1. Prenons l'outil `lister_taches_ouvertes`, fourni dans le dépôt
du TP (`app/Application/Agent/Tools/ListerTachesOuvertes.php`, branche
`fyc-tp-s2`). Voici son contrat, tel que le modèle le reçoit :

```php
public function definition(): ToolDefinition
{
    return new ToolDefinition(
        name: 'lister_taches_ouvertes',
        description: 'Liste les tâches encore ouvertes, pour vérifier qu\'une tâche n\'existe pas déjà. '
            .'Ne renvoie que les tâches des projets de l\'utilisateur.',
        parameters: [
            'type' => 'object',
            'properties' => ['projet' => ['type' => 'string', 'description' => 'Nom exact du projet. Facultatif.']],
            'additionalProperties' => false,
        ],
    );
}
```

Le contrat est la seule information dont dispose le modèle pour choisir un
outil. Un nom clair et une description précise sur le moment où l'utiliser
améliorent donc ses choix (voir
[Writing effective tools for AI agents](https://www.anthropic.com/engineering/writing-tools-for-agents)).
Les paramètres sont décrits avec un schéma JSON, comme en 1.1 : ici un seul,
`projet`, qui est facultatif.

### 1.4 La demande d'appel du modèle

C'est le temps 2. Pour la question « A-t-on déjà une tâche pour le client
pilote ? », le modèle ne répond pas par du texte mais par une demande d'appel.
En voici le contenu (valeurs d'exemple) :

```text
lister_taches_ouvertes {"projet": "Produit"}
```

Chaque fournisseur formate cette demande à sa façon, ainsi que le résultat qu'on
lui renvoie ensuite :

| Fournisseur | Demande d'appel | Résultat renvoyé |
|---|---|---|
| [Mistral](https://docs.mistral.ai/inference/conversations/function-calling) | `tool_calls` avec identifiant, arguments en chaîne JSON | message `tool` avec `tool_call_id` |
| [Ollama](https://docs.ollama.com/capabilities/tool-calling) | `tool_calls`, arguments en objet, sans identifiant | message `role: "tool"` avec `tool_name` |
| [Anthropic](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works) | bloc `tool_use` avec identifiant, arguments en objet | bloc `tool_result` |

L'adaptateur de la séance 1 traduit ces formats en un type neutre, `ToolCall`.
Le cœur de l'application ne connaît que celui-ci, ce qui permet de changer de
fournisseur sans modifier l'agent.

### 1.5 Vérifier la demande et exécuter l'outil

Ce sont les temps 3 et 4, entièrement faits par le code. Il cherche d'abord
l'outil demandé dans une liste fermée, l'exécute, puis prépare le message de
retour pour le modèle :

```php
$tool = $toolbox->find($call->name);   // null si le modèle a inventé un nom

if ($tool === null) {
    $result = ToolResult::error('Outil inconnu. Disponibles : '.implode(', ', $toolbox->names()));
} else {
    try {
        $result = $tool->run($call->arguments, $user);
    } catch (InvalidToolArguments $e) {
        $result = ToolResult::error($e->getMessage());   // le modèle peut corriger
    }
}
$messages[] = Message::toolResult($call, $result->toJson());
```

Voici le code de `run()` pour notre outil, abrégé (la
[validation de Laravel](https://laravel.com/docs/13.x/validation) est
documentée à part) :

```php
public function run(array $arguments, User $user): ToolResult
{
    // 1. Valider les arguments, même si le schéma les décrit
    $validator = Validator::make($arguments, ['projet' => ['nullable', 'string', 'max:100']]);
    if ($validator->fails()) {
        throw InvalidToolArguments::fromValidator($validator);
    }

    // 2. Appliquer les droits dans la requête : seulement les projets de l'utilisateur
    $taches = Task::query()
        ->where('status', Task::OPEN)
        ->whereIn('project_id', $user->readableProjectIds())
        ->limit(20)->get();

    // 3. Renvoyer un résultat court : ce dont le modèle a besoin, rien de plus
    return ToolResult::ok(['taches' => $taches->map(fn (Task $t): array => [
        'id' => $t->id, 'titre' => $t->title, 'echeance' => $t->due_on?->format('Y-m-d'),
    ])->all()]);
}
```

`$user` vient de l'appelant, pas des arguments : le modèle ne choisit pas pour
quel utilisateur il travaille.

Pour notre exemple, le résultat renvoyé au modèle est (valeurs d'exemple) :

```text
{"taches": [{"id": 7, "titre": "Relancer le client pilote", "echeance": "2026-12-04"}]}
```

Une erreur (outil inconnu, arguments invalides) ne plante pas l'agent : elle est
renvoyée au modèle comme un résultat, et il corrige son appel au tour suivant.
Avec ce résultat, le modèle rédige sa réponse : c'est le temps 5.

**Mini-exercice (3 min).** Dans le TP, vous écrirez `chercher_notes` sur ce
modèle. Faut-il y mettre l'utilisateur courant comme argument du contrat ?

> **Réponse.** Non. Un argument est rempli par le modèle : c'est une proposition,
> donc il n'est pas fiable. L'identité de l'utilisateur vient du code, en
> paramètre de `run()`, et le filtre par droits se fait dans la requête.

### 1.6 Limiter les droits d'un outil

Un collègue propose d'ajouter l'outil `executer_sql(requete)` à l'agent de
NoteFlow, « pour qu'il réponde à toutes les questions ». Un seul outil
suffirait, sans limite à gérer. C'est pratique, mais c'est ce qu'il faut éviter.

Chaque outil donne au modèle un accès à votre code. Si le modèle produit un
appel inattendu, parce qu'il se trompe ou parce qu'un texte qu'il a lu l'a
manipulé, l'appel s'exécute avec tous les droits de l'outil. OWASP nomme ce
risque *Excessive Agency* et le classe 3e de son Top 10 des applications LLM
2026 ([LLM03:2026](https://genai.owasp.org/llm2026/llm032026-excessive-agency/)).
Il en distingue trois causes : trop de fonctionnalités, trop de permissions,
trop d'autonomie. On en tire quatre règles à appliquer dès le premier outil.

- Peu d'outils, et des outils étroits : `chercher_notes` plutôt que
  `executer_sql`. OWASP déconseille les outils ouverts, comme « lancer une
  commande » ou « lire n'importe quelle URL ».
- Les droits de l'utilisateur courant appliqués dans la requête, comme le fait
  `lister_taches_ouvertes` avec `readableProjectIds()`, pour que l'agent ne
  voie que ce que l'utilisateur voit.
- Une vérification dans le code à chaque appel (outil connu, arguments
  validés). L'autorisation est décidée par la logique de l'application, jamais
  par le modèle (OWASP parle de *complete mediation*).
- L'accord de l'utilisateur pour toute action qui écrit, sur l'action exacte et
  pas sur un résumé. C'est le rôle de `creer_tache` dans le TP (S2.2).

On rencontre parfois la solution inverse : écrire dans le prompt « ne lis jamais
les notes du projet Infra ». Une consigne ne bloque rien : le modèle peut
l'ignorer ou être manipulé pour la contourner. Si ces notes ne doivent pas
sortir, la requête ne doit pas les renvoyer.

Cela ne règle pas tout. Aucune défense connue ne rend un modèle insensible à
l'injection de prompt : OWASP écrit qu'il n'existe pas de prévention fiable
([LLM01:2026](https://genai.owasp.org/llm2026/llm012026-prompt-injection/)). On
limite donc ce qu'un modèle manipulé pourrait faire, et la séance 4 y revient.

**Mini-exercice (3 min).** On vous propose `lire_url(url)` pour que l'agent
ouvre les liens collés dans les notes. Qu'en pensez-vous ?

> **Réponse.** Une URL quelconque, c'est un outil ouvert que rien ne limite, et
> NoteFlow n'en a pas besoin pour son cas métier : c'est trop de fonctionnalités,
> au sens d'OWASP. On ne l'expose pas. Si le besoin devient réel, on propose un
> outil plus étroit, par exemple limité à une liste de domaines.

### 1.7 Le même outil avec un SDK

Dans les sections 1.3 à 1.5, le contrat, la validation et le traitement de la
demande sont écrits à la main. Un SDK écrit une partie de ce code à votre place.
Avec le [Laravel AI SDK](https://laravel.com/docs/ai-sdk) (`laravel/ai`), un
outil est une classe avec une description, un schéma et une méthode `handle()`.
Avec [Spring AI](https://docs.spring.io/spring-ai/reference/api/tools.html),
c'est une méthode annotée `@Tool`, et `@ToolParam` décrit chaque paramètre.

Dans les deux cas, le SDK envoie les contrats au modèle, reconnaît la demande,
appelle l'outil et renvoie le résultat. Si la validation échoue, le SDK Laravel
renvoie les messages d'erreur au modèle pour qu'il corrige son appel, comme notre
`InvalidToolArguments`. Spring AI transmet l'identité de l'utilisateur à l'outil
par un `ToolContext`, sans passer par le modèle, comme le paramètre `$user` de
`run()`. Mais aucun des deux n'applique les droits à votre place : le filtre
reste dans la requête de l'outil, comme en 1.6.

Le même outil écrit trois fois (sans SDK, avec le Laravel AI SDK, avec Spring
AI), puis l'outil qui demande une confirmation avant d'écrire, sont dans
l'encart
[extraits-sdk-outils.md](https://github.com/xKaan/fyc-tp/blob/fyc-tp-s2/extraits-sdk-outils.md)
du dépôt du TP (5 min de lecture).

Anthropic recommande de commencer par l'API directe, car les frameworks
masquent les consignes et les réponses échangées, ce qui conduit souvent à de
fausses hypothèses sur leur fonctionnement
([Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)).
C'est pour cette raison que le TP se fait sans SDK, et que la comparaison vient
ensuite.

### 1.8 Le protocole MCP (pour aller plus loin)

Le **Model Context Protocol** (MCP) est un protocole ouvert qui permet à une
application d'exposer ses outils à d'autres, sans réécrire le contrat pour
chaque agent. Le modèle fait toujours du tool calling comme ci-dessus : MCP
standardise la découverte et le transport des outils. Spring AI traite un outil
distant comme un outil local, et le Laravel AI SDK fait de même avec le paquet
`laravel/mcp`. Un outil MCP reste un accès à du code : les règles de 1.6
s'appliquent aussi aux outils que vous n'avez pas écrits. Le protocole évolue
vite (révision [2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28)
à la date d'écriture), il faut donc vérifier la version avant de suivre un
tutoriel. Ce point n'est ni manipulé en TP ni évalué.

### 1.9 Ce qu'il faut retenir de S2.1

- Une sortie structurée fixe la forme de la réponse, le code vérifie le contenu.
- Le modèle demande un appel d'outil. C'est le code qui valide les arguments,
  applique les droits de l'utilisateur, puis exécute.
- Un outil étroit, aux droits de l'utilisateur, vaut mieux qu'un outil large
  protégé par une consigne.

Un seul aller-retour ne fait pas encore un agent. En S2.2, le code rappelle le
modèle tant qu'il demande des outils, et il faut décider quand l'arrêter.

## 2. Workflow ou agent ? La boucle et ses arrêts

### 2.1 Ce qui est décidé côté code vs ce qui est décidé côté modèle

Chaque soir, NoteFlow relit les comptes-rendus de réunion du jour. Il faut y
trouver les actions décidées, vérifier qu'elles n'ont pas déjà une tâche, et
proposer celles qui manquent. On peut donner les outils de S2.1 au modèle et le
laisser se débrouiller. On peut aussi écrire ces trois étapes dans le code, et
n'appeler le modèle que pour la première. Laquelle de ces deux solutions choisir
?

Anthropic sépare deux types de systèmes ([Building effective
agents](https://www.anthropic.com/engineering/building-effective-agents)). Dans
un **workflow**, l'ordre des étapes est écrit dans le code, et le modèle n'est
appelé qu'aux endroits prévus (« through predefined code paths »). Dans un
**agent**, c'est le modèle qui choisit ses étapes et les outils qu'il appelle.
Pour savoir dans quel cas on se trouve, il suffit de regarder qui choisit
l'étape suivante.

Anthropic conseille de partir de la solution la plus simple, et de ne la
compliquer que si le résultat s'améliore vraiment, mesure à l'appui. Dans
beaucoup de cas, un seul appel au modèle, bien préparé, fait l'affaire. Quand ça
ne suffit pas, l'article décrit cinq façons d'organiser un workflow, que l'on
peut combiner :

| Pattern | Ce qui est fixé dans le code | Exemple dans NoteFlow |
|---|---|---|
| Enchaînement (*prompt chaining*) | l'ordre des étapes, avec une vérification par le code entre deux | extraire les actions d'un compte-rendu, vérifier les dates, puis rédiger les titres |
| Aiguillage (*routing*) | les branches possibles | classer une demande (recherche, tâche, hors sujet) et l'envoyer au bon traitement |
| Parallélisation | le découpage en sous-tâches indépendantes, ou un vote entre plusieurs réponses | résumer dix notes en même temps |
| Orchestrateur et exécutants | seulement le cadre : un modèle découpe la tâche, d'autres appels traitent chaque morceau | une synthèse de projet découpée par thème |
| Évaluateur et optimiseur | le nombre de tours | `etoffer_note` : un appel propose un texte, un second le critique, deux tours au plus |

Le traitement du soir correspond au premier cas, l'enchaînement, puisqu'on
connaît l'ordre des étapes à l'avance. La question « Qui s'occupe de l'export
PDF, et est-ce qu'on a une tâche pour ça ? » est différente. On ne sait pas
combien de recherches il faudra faire, ni s'il faudra aller voir les tâches.
Dans ce cas, un agent est utile. Dex Horthy, qui a étudié des agents en
production, remarque que la plupart « weren't that agentic at all ». Il s'agit
surtout de code classique, avec quelques boucles courtes confiées au modèle
([12-Factor Agents](https://github.com/humanlayer/12-factor-agents)).

Il arrive souvent qu'on écrive un agent alors que trois appels fixes auraient
suffi, parce que c'est plus vite fait. Mais chaque étape laissée au modèle est
une étape où il peut se tromper, qui coûte un appel, et qu'il faudra tester.
Mieux vaut commencer par un workflow, et ne passer à un agent que si l'on
n'arrive pas à écrire l'ordre des étapes à l'avance.

**Mini-exercice (2 min).** Workflow ou agent ? (a) Traduire chaque note en
anglais avant un export. (b) Répondre à une question libre sur les décisions
d'un projet.

> **Réponse.** (a) Un workflow. Un appel par note suffit, et les étapes sont
> toujours les mêmes. (b) Un agent, parce que le nombre de recherches et leur
> ordre dépendent de ce qu'on trouve en chemin. L'exercice 2 (étude de cas)
> revient sur ce choix.

### 2.2 La boucle de l'agent et quand elle s'arrête

Pour la question sur l'export PDF, le modèle demande d'abord `chercher_notes` et
reçoit deux notes. Il demande ensuite `lister_taches_ouvertes`, puis il répond.
Le code de S2.1 ne gère qu'un seul aller-retour. Combien de fois faut-il
rappeler le modèle, et qui décide que c'est terminé ?

Simon Willison propose une définition de l'agent que la plupart des gens du
métier acceptent aujourd'hui : un modèle qui appelle des outils en boucle pour
atteindre un but. Il précise que cette boucle doit avoir une condition d'arrêt
([I think "agent" may finally have a widely enough agreed upon
definition](https://simonwillison.net/2025/Sep/18/agents/)). À chaque tour, le
code envoie tout l'historique au modèle. Le modèle répond soit par des demandes
d'appel, soit par du texte, et le fournisseur indique pourquoi il s'est arrêté.
Chez Anthropic, ce champ s'appelle `stop_reason`. Il vaut `tool_use` quand le
modèle demande un outil et `end_turn` quand il a fini, et il existe d'autres
valeurs comme `max_tokens` ou `refusal` ([Handling stop
reasons](https://platform.claude.com/docs/en/build-with-claude/handling-stop-reasons)).
Tant que le modèle demande des outils, la boucle continue.

La raison donnée par le fournisseur ne suffit pas, alors le code ajoute les
siennes. Dans le TP, l'énumération `StopReason` en prévoit quatre :

- `Answered`, quand le modèle a répondu en citant des notes qu'il a bien
  reçues ;
- `DontKnow`, quand aucune note ne permet de répondre ;
- `AwaitingApproval`, quand le modèle propose une écriture (on le voit en 2.4) ;
- `StepLimit`, quand le plafond d'étapes est atteint.

La boucle ne s'arrête jamais sans indiquer l'une de ces raisons.

<!-- Schéma à construire par l'équipe (FYC-60) : assets/boucle-agent.png, code Mermaid dans assets/maquettes-schemas.md (schéma 2) -->

Voici à quoi ressemble la boucle, en version simplifiée. La confirmation est
traitée en 2.4, et vous écrirez le reste à l'étape 5 du TP S2.4.

```php
$messages = [Message::system($consigne), Message::user($question)];

for ($step = 1; $step <= $this->maxSteps; $step++) {
    // 1. Un tour : le modèle reçoit tout l'historique et les contrats des outils
    $turn = $this->llm->next($messages, $this->tools->definitions());

    // 2. Pas de demande d'outil : le modèle a fini, le code vérifie sa réponse
    if (! $turn->hasToolCalls()) {
        return $this->verifier($turn->text, $sources, $step);   // Answered ou DontKnow
    }

    // 3. Sinon, on garde la demande dans l'historique et on traite chaque appel (S2.1)
    $messages[] = Message::assistantToolCalls($turn);
    foreach ($turn->toolCalls as $call) {
        $messages[] = Message::toolResult($call, $this->traiter($call, $user));
    }
}

// 4. Plafond atteint sans réponse : la raison est connue elle aussi
return AgentAnswer::stepLimitReached($this->maxSteps);
```

Sur la question de l'export PDF, voici ce que montre le journal (valeurs
d'exemple) :

```text
étape 1   modèle → chercher_notes {"question": "export PDF responsable"}
étape 2   modèle → lister_taches_ouvertes {"projet": "Produit"}
étape 3   modèle → texte qui cite [note:18]          → Answered, 3 étapes
```

Il faut fixer un plafond, pour plusieurs raisons. Chip Huyen montre que si
chaque étape réussit 95 % du temps, une suite de dix étapes ne réussit plus
qu'environ 60 % du temps
([Agents](https://huyenchip.com/2025/01/07/agents.html)). Il arrive aussi qu'un
modèle relance la même recherche plusieurs fois de suite. Et chaque tour prend
du temps et consomme des tokens (S1.2). Le **plafond d'étapes** limite donc le
nombre d'appels au modèle. Dans le TP, il s'appelle `maxSteps` et se règle avec
`NOTEFLOW_AGENT_MAX_STEPS`.

Le plafond d'étapes ne suffit pas à limiter le coût. L'historique s'allonge à
chaque tour, si bien que le sixième appel coûte plus cher que le premier. On
ajoute donc un **budget de tokens**. Le fournisseur indique avec chaque réponse
le nombre de tokens consommés, le code en fait la somme et arrête la boucle
quand le seuil est dépassé. Les SDK prévoient la même chose, avec `#[MaxSteps]`
dans le Laravel AI SDK, et dans Spring AI une limite du nombre d'appels
d'outils, active par défaut ([Tool
Calling](https://docs.spring.io/spring-ai/reference/api/tools.html)).

On trouve souvent des boucles `while (true)` qui s'arrêtent quand le modèle dit
avoir fini. Dans ce cas, c'est le modèle qui décide seul du coût et du temps de
réponse, et s'il se répète, la boucle ne s'arrête jamais. Il vaut mieux une
boucle `for` avec un nombre de tours maximum, où chaque sortie indique sa
raison.

**Mini-exercice (3 min).** Le plafond est à 5. Le journal montre trois appels à
`chercher_notes` avec la même question, puis `StepLimit`. Faut-il monter le
plafond à 20 ?

> **Réponse.** Non, le modèle tourne en rond. Avec 20 étapes, il tournerait
> plus longtemps et coûterait plus cher. Il faut plutôt regarder ce que
> l'outil lui renvoie (un résultat vide sans explication, par exemple) ou ce
> que dit la consigne. Le plafond est là pour protéger l'application, on ne le
> monte pas pour que l'agent finisse par répondre.

### 2.3 Quand un outil renvoie une erreur

Le modèle demande `creer_tache` avec l'échéance « vendredi prochain ». La
validation refuse la demande, parce que le format attendu est `AAAA-MM-JJ`.
Est-ce qu'il faut arrêter l'agent avec une exception ?

Tout dépend de l'erreur. Si le modèle peut la corriger (outil inconnu, argument
invalide, recherche sans résultat), on la lui renvoie comme résultat d'outil, et
il corrige au tour suivant. C'est ce que fait le code de la section 1.5. Si le
modèle ne peut rien y faire, par exemple quand le fournisseur ou la base de
données ne répond plus, la boucle s'arrête avec une exception et l'application
la traite comme une panne. La séance 3 y revient avec les délais et les
nouvelles tentatives. MCP fait la même différence, puisqu'une erreur pendant
l'exécution d'un outil y est renvoyée au modèle avec `isError: true`
([spécification](https://modelcontextprotocol.io/specification/2026-07-28)).

Le message d'erreur est destiné au modèle. Il doit donc lui dire quoi corriger :

```text
{"erreur": "echeance : format attendu AAAA-MM-JJ, reçu \"vendredi prochain\""}
```

Certains renvoient simplement « Erreur », d'autres la trace complète de
l'exception. Avec le premier message, le modèle ne sait pas quoi corriger. Avec
le second, il voit des chemins de fichiers et des requêtes SQL qu'il n'a pas
besoin de connaître. Le bon message tient en une phrase, avec le nom de
l'argument et le format attendu. Si le modèle se trompe plusieurs fois de suite,
le plafond d'étapes finit par arrêter la boucle sur `StepLimit`.

**Mini-exercice (2 min).** La base de données ne répond plus pendant
`chercher_notes`. Faut-il renvoyer l'erreur au modèle ?

> **Réponse.** Non. Il ne peut rien corriger, et il risquerait de répondre
> sans source. La boucle s'arrête avec une exception, et l'application affiche
> un message d'erreur.

### 2.4 Attendre la confirmation de l'utilisateur

Le modèle propose `creer_tache` avec le titre « Relancer le client pilote » et
l'échéance du 04/12/2026. On a vu en 1.6 qu'une écriture demande l'accord de
l'utilisateur sur l'action exacte. Seulement, la boucle tourne pendant une
requête HTTP, et l'utilisateur cliquera peut-être dans dix minutes, ou pas du
tout. Comment faire pour attendre son clic ?

Le code n'attend pas, il arrête la boucle avec la raison `AwaitingApproval`.
Juste avant, il vérifie les arguments et les droits, puis il enregistre l'action
en base dans une `PendingAction` (l'utilisateur, l'outil, les arguments exacts
et le statut « en attente »), et il affiche sa description. Quand l'utilisateur
clique sur « Confirmer », une nouvelle requête part. Elle exécute les arguments
enregistrés sans redemander quoi que ce soit au modèle, et elle revérifie les
droits de l'utilisateur à ce moment-là. 12-Factor Agents en fait l'un de ses
principes (le facteur 6) : on doit pouvoir mettre un agent en pause et le
relancer avec une API simple.

```text
requête 1   POST /agent                  boucle → creer_tache proposé → AwaitingApproval
            PendingAction #31, en attente : « Créer la tâche "Relancer le client pilote" pour le 04/12/2026 »
requête 2   POST /actions/31/confirmer   droits revérifiés → tâche créée → #31 approuvée
```

La confirmation ne peut s'exécuter qu'une fois. Le statut passe de « en attente
» à « approuvée » en une seule requête SQL, si bien qu'un double clic ne crée
pas deux tâches. Les SDK font la même pause. Avec le Laravel AI SDK, l'outil
implémente `Approvable`, et avec Spring AI, on ajoute l'attribut
`requiresConfirmation` à `@Tool`.

Une erreur fréquente consiste à laisser le modèle gérer la confirmation. La
consigne lui dit « demande avant de créer une tâche », et il écrit « Je crée la
tâche ? ». Pourtant, rien ne l'empêche d'appeler l'outil quand même, ou de
décrire une action différente de celle qu'il exécute. C'est au code de s'en
charger. L'outil implémente `RequiresApproval`, et la boucle ne l'exécute jamais
directement.

**Mini-exercice (3 min).** Entre la proposition et le clic, l'utilisateur a été
retiré du projet. Que doit faire la confirmation ?

> **Réponse.** Elle doit refuser. Les droits se vérifient au moment où l'on
> écrit en base, pas au moment où le modèle a fait sa proposition. C'est pour
> ça que `ConfirmPendingAction` rappelle l'outil avec l'utilisateur courant,
> au lieu de se fier à la vérification faite pendant la boucle.

### 2.5 Harness et ingénierie du contexte : ce que veulent dire ces mots

Dans la documentation sur les agents, deux mots reviennent très souvent,
*harness* et *context engineering*. Vous avez déjà fait les deux dans ce
chapitre, sans les nommer.

Le **harness** (« harnais » en français) désigne tout le code autour du modèle :
la boucle, l'exécution des outils, le plafond, la vérification des citations et
la pause avant une écriture. Birgitta Böckeler le résume par la formule « Agent
= Model + Harness » ([Harness engineering for coding agent
users](https://martinfowler.com/articles/harness-engineering.html)). Le mot a
aussi un autre sens, qu'on ne traite pas dans ce cours. Il désigne alors
l'outillage qu'on met en place autour d'un agent qui écrit du code (consignes,
tests, linters).

Un harness sert à compenser les faiblesses d'un modèle, et ces faiblesses
varient d'un modèle à l'autre. Nimisha Jain a mesuré qu'un harness à base de
tests n'apportait rien à un modèle de pointe, alors qu'il faisait passer un
modèle bon marché de 3 réussites sur 10 à 10 sur 10 ([Are Harnesses Worth the
Cost?](https://martinfowler.com/articles/are-harnesses-worth-the-cost.html)). Si
vous changez de modèle, par exemple pour passer au modèle local de S1.3, il faut
donc retester votre harness.

L'**ingénierie du contexte** consiste à choisir ce qu'on envoie au modèle à
chaque tour, c'est-à-dire la consigne, les contrats des outils, l'historique et
les résultats. La place est limitée, et les réponses se dégradent quand le
contexte devient trop gros. Anthropic recommande d'envoyer « the smallest
possible set of high-signal tokens », autrement dit le moins de texte possible,
mais du texte utile ([Effective context engineering for AI
agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)).
Vous l'avez déjà fait en gardant peu d'outils (1.6) et en limitant la taille des
résultats (`limit(20)` en 1.5). Avec Ollama, la fenêtre est de 4 096 tokens par
défaut (chapitre 00). Si l'historique dépasse cette taille, il est tronqué, et
l'agent peut perdre la question de départ.

**Mini-exercice (2 min).** `->limit(20)` dans `lister_taches_ouvertes`, c'est du
harness ou de l'ingénierie du contexte ?

> **Réponse.** Les deux. La ligne fait partie du harness, puisqu'elle est dans
> le code de l'outil, et elle décide aussi de ce qui entre dans le contexte du
> modèle.

### 2.6 Machine à états, saga et streaming (pour aller plus loin)

Les raisons d'arrêt et l'action en attente forment ensemble une **machine à
états** : appel au modèle, appel d'outil, attente de confirmation, terminé,
échoué. Si on enregistre l'état en base, comme on le fait déjà avec
`PendingAction`, on peut reprendre un agent après un redémarrage du serveur
(facteurs 5 et 6 de [12-Factor
Agents](https://github.com/humanlayer/12-factor-agents)).

Prenons une tâche qui écrit en plusieurs étapes : créer la tâche, prévenir la
personne assignée, puis mettre à jour la note. Si la troisième étape échoue, il
faut annuler les deux premières. On utilise pour cela le pattern de la **saga**,
une suite de transactions locales où chaque transaction a une transaction de
compensation qui l'annule ([Pattern:
Saga](https://microservices.io/patterns/data/saga.html)). Cette compensation est
écrite dans le code, ce n'est pas au modèle de la décider.

Le *streaming* consiste à afficher la réponse au fur et à mesure qu'elle est
générée, ce qui donne l'impression d'attendre moins longtemps. On le compare en
S3.1 à la réponse synchrone et à la file d'attente. Ces trois notions ne sont ni
manipulées en TP, ni évaluées.

### 2.7 Ce qu'il faut retenir de S2.2

- Commencez par un workflow, et passez à un agent seulement si vous ne pouvez
  pas écrire l'ordre des étapes à l'avance.
- C'est le code qui limite la boucle (plafond d'étapes, budget de tokens), et
  chaque sortie indique sa raison.
- Une erreur que le modèle peut corriger lui est renvoyée. Une écriture arrête
  la boucle jusqu'à ce que l'utilisateur confirme l'action exacte.

**Avant de continuer (5 min).** Dessinez la boucle de l'agent NoteFlow sur une
feuille, avec un tour, ses deux issues possibles (demande d'outil ou texte) et
les quatre sorties de `StopReason`. Ce dessin vous servira à l'étape 5 du TP
S2.4.

L'agent sait maintenant quand s'arrêter, mais il doit encore trouver les bonnes
notes. C'est le rôle de l'outil `chercher_notes`, que vous construirez en S2.3.

<!-- Sections à venir : 3. Récupérer l'information, et le mesurer (S2.3, Erwin). -->
