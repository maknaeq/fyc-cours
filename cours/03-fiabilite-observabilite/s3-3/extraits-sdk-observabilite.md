# Observer l'agent, avec et sans SDK

Encart de la séquence S3.3 (5 min de lecture). Vous savez ce qu'une trace doit contenir. Voici comment l'écrire vous-même, puis ce que le Laravel AI SDK et Spring AI en font. Le but n'est pas de choisir : c'est de repérer ce que l'outil journalise à votre place, et ce qui reste à votre charge.

Ce qui a été exécuté :

- Le décorateur (partie 1) et les écouteurs (partie 2) ont tourné avec le `Log`, le `Context` et le gestionnaire d'événements de Laravel 13.48, et avec les vrais événements de `laravel/ai`. Les événements ont été créés à la main, avec des valeurs d'exemple : ce n'est pas une application complète.
- Les extraits Spring AI sont adaptés de la documentation et **ne sont pas exécutés**.
- `TracedLlm`, `TokenUsage` et les noms de champs du journal (`request_id`, `tokens_entree`) sont les nôtres, pas ceux d'un SDK.

Versions lues le 22 décembre 2026 : `laravel/ai` 1.7.0, Spring AI 2.1.1.

## 1. Notre version, sans SDK

Une ligne de journal par appel au modèle et par outil, reliées par un identifiant de requête.

**L'identifiant.** Le contexte de Laravel est ajouté à chaque ligne de journal écrite pendant la requête, et transmis aux jobs qu'elle envoie dans la file ([Context, Laravel 13.x](https://laravel.com/docs/13.x/context)). Un middleware suffit :

```php
Context::add('request_id', (string) Str::uuid());
```

**Le décorateur.** `TracedLlm` enveloppe l'adaptateur, comme `RetryLlm` en S3.2. Placé au plus près de l'adaptateur, il écrit une ligne par appel HTTP, retries compris : un 503 puis un succès donnent deux lignes.

```php
final class TracedLlm implements ToolCallingPort
{
    public function __construct(
        private ToolCallingPort $suivant,
        private Prompt $prompt,
        private string $fournisseur,      // « en-ligne » ou « local »
        private string $modeleDemande,
    ) {}

    public function next(array $messages, array $tools): AssistantTurn
    {
        $debut = hrtime(true);
        $champs = [
            'fournisseur' => $this->fournisseur,
            'modele_demande' => $this->modeleDemande,
            'prompt' => $this->prompt->name.'@'.$this->prompt->version,
        ];

        try {
            $tour = $this->suivant->next($messages, $tools);
        } catch (LlmCallFailed $e) {
            Log::warning('llm.appel', $champs + [
                'resultat' => 'echec',
                'erreur' => $e->getMessage(),
                'duree_ms' => $this->dureeMs($debut),
            ]);

            throw $e;
        }

        Log::info('llm.appel', $champs + [
            'resultat' => 'ok',
            'modele_servi' => $tour->model,
            'tokens_entree' => $tour->usage->inputTokens,
            'tokens_sortie' => $tour->usage->outputTokens,
            'cout_usd' => $this->cout($tour->usage),
            'duree_ms' => $this->dureeMs($debut),
        ]);

        return $tour;
    }
}
```

`cout()` multiplie les tokens par les prix de `config('ia.prix.<fournisseur>')` (dollars par million de tokens, 0 pour le modèle local).

Deux choses manquent dans le dépôt du TP. `AssistantTurn` ne porte ni les tokens ni le modèle servi : l'adaptateur doit les lire dans la réponse (`model`, `usage.prompt_tokens`, `usage.completion_tokens`, présents chez Mistral et chez Ollama) et les exposer. Les outils, eux, se journalisent dans la boucle de l'agent, autour de `$tool->run()` : une ligne `outil.appel` avec le nom et la durée, sans les arguments ni le résultat.

Essai sur deux requêtes. Dans `r1`, trois tours de boucle réussissent. Dans `r2`, l'IA en ligne répond 503 deux fois, puis l'IA locale répond. En regroupant les six lignes par `request_id` :

| Requête | Appels | Échecs | Tokens | Coût | Fournisseurs |
|---|---|---|---|---|---|
| r1 | 3 | 0 | 7 710 | 0,001386 $ | en ligne |
| r2 | 3 | 2 | 2 100 | 0 $ | en ligne puis local |

## 2. Avec Laravel 13 et le Laravel AI SDK

Pendant qu'un agent travaille, le SDK lance des événements Laravel : `StepCompleted` (un appel au modèle), `ToolInvoked` (un outil), `AgentFailedOver` (bascule vers le fournisseur suivant), et `StepFailed` et `ToolFailed` en cas d'échec ([Events](https://laravel.com/docs/13.x/ai-sdk#events)). Il suffit de les écouter, par exemple dans `AppServiceProvider::boot()` :

```php
Event::listen(StepCompleted::class, function (StepCompleted $e): void {
    $u = $e->response->usage;

    Log::info('llm.appel', [
        'invocation' => $e->invocationId,
        'fournisseur' => $e->provider->name(),
        'modele_demande' => $e->model,
        'modele_servi' => $e->response->meta->model,
        'tokens_entree' => $u->inputTokens,
        'tokens_entree_cache' => $u->cacheReadInputTokens,
        'tokens_sortie' => $u->outputTokens,
        'duree_ms' => (int) round($e->time),
    ]);
});

Event::listen(ToolInvoked::class, function (ToolInvoked $e): void {
    Log::info('outil.appel', [
        'invocation' => $e->invocationId,
        'outil' => ToolNameResolver::resolve($e->tool),
        'duree_ms' => (int) round($e->time),
        // $e->arguments et $e->result contiennent le contenu : on ne les journalise pas.
    ]);
});

Event::listen(AgentFailedOver::class, function (AgentFailedOver $e): void {
    Log::warning('llm.repli', [
        'invocation' => $e->invocationId,
        'fournisseur_en_panne' => $e->provider->name(),
        'erreur' => $e->exception::class,
    ]);
});
```

Avec un événement d'exemple (3 000 tokens en entrée, 400 en sortie, demandé à `mistral-small-latest`, servi par `mistral-small-2603`), le premier écouteur écrit :

```json
{"message":"llm.appel","invocation":"inv-1","fournisseur":"mistral","modele_demande":"mistral-small-latest","modele_servi":"mistral-small-2603","tokens_entree":3000,"tokens_entree_cache":null,"tokens_sortie":400,"duree_ms":812}
```

`tokens_entree_cache` vaut `null`, pas `0` : le SDK met `null` quand le fournisseur ne dit rien du cache. Ne le comptez pas comme zéro dans un calcul de coût.

**Fait par le SDK** : durée de chaque appel et de chaque outil, tokens par catégorie (entrée, sortie, lecture et écriture de cache, raisonnement), modèle demandé et modèle servi, bascule de fournisseur.

**À votre charge**, d'après le code de la 1.7.0 :

- Le coût : le code ne contient aucun prix.
- La version du prompt : aucune notion de version dans le code.
- L'identifiant de requête : `invocationId` est celui d'un appel d'agent, pas celui de votre requête HTTP. Ajoutez `request_id` au contexte, comme en partie 1.
- Un export de traces : le code ne crée pas de span OpenTelemetry. Ce sont des événements, à vous de les écrire quelque part.
- Le contenu : `ToolInvoked` porte les arguments et le résultat de l'outil, `StepCompleted` le texte du modèle. Les journaliser est une décision.

## 3. Avec Spring AI

Spring AI crée une observation Micrometer pour chaque opération. Spring Boot en fait une métrique de durée et, si le tracing est activé, un span ([Observability, Spring AI](https://docs.spring.io/spring-ai/reference/observability/index.html)). Il faut ajouter `spring-boot-starter-actuator`, `micrometer-registry-prometheus` et `spring-boot-starter-opentelemetry`. Spring Boot ne garde que 10 % des traces par défaut :

```properties
management.tracing.sampling.probability=1.0
```

| Opération | Observation | Clés utiles |
|---|---|---|
| Appel au modèle | `gen_ai.client.operation` | `gen_ai.request.model`, `gen_ai.response.model`, `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens`, tokens de cache |
| Outil | `spring.ai.tool` | `spring.ai.tool.definition.name` |
| Recherche vectorielle | `db.vector.client.operation` | réponse de la recherche, si activé |
| `ChatClient` | `spring.ai.chat.client`, un `spring.ai.advisor` par conseiller | `spring.ai.chat.client.conversation.id` |

Les appels au modèle incrémentent aussi la métrique `gen_ai.client.token.usage`. Les prompts, les réponses et les arguments des outils ne sont **pas enregistrés par défaut**. Chaque activation est une propriété, à `false` par défaut : `spring.ai.chat.observations.log-prompt`, `spring.ai.chat.observations.log-completion`, `spring.ai.tools.observations.include-content`. La documentation avertit du risque d'exposer des données sensibles.

**Fait par Spring AI** : une observation par appel au modèle, par outil et par recherche vectorielle, emboîtées dans une même trace, avec modèle demandé et servi, tokens et durée.

**À votre charge**, d'après la documentation de la 2.1.1, qui ne montre aucun mécanisme pour :

- Le coût : aucune clé de prix ni de coût. Les tokens sont comptés, la facture est à calculer. À 10 % d'échantillonnage, calculez-la sur la métrique de tokens plutôt que sur les traces.
- La version du prompt : aucune clé dédiée.
- La bascule entre fournisseurs : rien à observer, la page n'en décrit pas.

## 4. Les mêmes champs, côte à côte

| Champ | Notre journal | Laravel AI SDK 1.7.0 | Spring AI 2.1.1 | OpenTelemetry GenAI |
|---|---|---|---|---|
| Modèle demandé | `modele_demande` | `StepCompleted::$model` | `gen_ai.request.model` | `gen_ai.request.model` |
| Modèle servi | `modele_servi` | `$response->meta->model` | `gen_ai.response.model` | `gen_ai.response.model` |
| Tokens d'entrée | `tokens_entree` | `usage->inputTokens` | `gen_ai.usage.input_tokens` | `gen_ai.usage.input_tokens` |
| Tokens de sortie | `tokens_sortie` | `usage->outputTokens` | `gen_ai.usage.output_tokens` | `gen_ai.usage.output_tokens` |
| Lecture de cache | à ajouter | `usage->cacheReadInputTokens` | `gen_ai.usage.cache_read.input_tokens` | `gen_ai.usage.cache_read.input_tokens` |
| Durée | `duree_ms` | `$time` (ms) | durée de l'observation | durée du span |
| Outil | `outil.appel` | `ToolInvoked` | `spring.ai.tool` | span `execute_tool {gen_ai.tool.name}` |
| Bascule | notre repli (S3.2) | `AgentFailedOver` | non décrite | pas de convention trouvée |
| Version du prompt | `prompt` (`nom@version`) | absente | absente | `gen_ai.prompt.version` |
| Coût | `cout_usd` | absent | absent | absent |

Pour le vocabulaire, Spring AI nomme le fournisseur `gen_ai.system` et sa métrique `gen_ai.client.token.usage`. Le registre OpenTelemetry GenAI actuel dit `gen_ai.provider.name` et `gen_ai.client.inference.usage.input_tokens`. Ces conventions sont au statut « Development » et ont déjà changé : vérifiez la version avant de bâtir un tableau de bord sur un nom.

## À retenir

- Un SDK fournit la plomberie : durée, tokens, modèle servi, outils. Le coût, la version du prompt et l'identifiant de requête restent à vous.
- Événements et observations portent du contenu. Journaliser un prompt ou le résultat d'un outil est une décision, avec masquage et durée de conservation.
- Gardez les mêmes noms de champs partout : le jour où vous changez d'outil, vos requêtes de diagnostic doivent continuer à marcher.

## Sources

Consultées le 22 décembre 2026 : Laravel 13.x (_AI SDK_, _Context_) ; code de `laravel/ai` 1.7.0 (`src/Events/`, `src/Gateway/RunContext.php`, `src/Responses/Data/TextUsage.php`) ; Spring AI 2.1.1 (_Observability_) ; OpenTelemetry (2026), _Semantic Conventions for Generative AI_ ; spécification OpenAPI de l'API Mistral (`model` et `usage` de la réponse de `chat/completions`) ; réponse de `/v1/chat/completions` d'Ollama 0.40.19, relevée en local le 22 décembre 2026.
