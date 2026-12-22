# Observer l'agent : sans SDK, avec le Laravel AI SDK, avec Spring AI

Encart de S3.3. Il montre le même journal écrit de trois façons. Les extraits PHP ont tourné avec le `Log`, le `Context` et les événements de Laravel 13.48, sur des événements créés à la main : ce n'est pas une application complète. Les extraits Spring AI viennent de la documentation et ne sont pas exécutés. Versions lues le 22 décembre 2026 : `laravel/ai` 1.7.0, Spring AI 2.1.1.

## 1. Ce qu'on journalise

![Une requête, une ligne de journal par étape, toutes avec le même request_id.](../assets/trace-requete.png)

Chaque étape de l'agent écrit une ligne : un appel au modèle, un outil, une bascule vers un autre fournisseur. Les lignes d'une même requête portent le même `request_id`. En les regroupant, on retrouve le coût, la durée et les échecs de la requête.

## 2. Sans SDK

Le contexte de Laravel ajoute ses données à chaque ligne de journal écrite pendant la requête, et il les transmet aux jobs qu'elle envoie dans la file ([Context](https://laravel.com/docs/13.x/context)). Un middleware y met l'identifiant :

```php
Context::add('request_id', (string) Str::uuid());
```

`TracedLlm` est un décorateur, comme `RetryLlm` en S3.2. On le place contre l'adaptateur : il écrit une ligne par appel HTTP, retries compris.

![TracedLlm se place entre RetryLlm et l'adaptateur, dans chaque niveau.](../assets/decorateurs-journal.png)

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

        try {
            $tour = $this->suivant->next($messages, $tools);
        } catch (LlmCallFailed $e) {
            $this->ecrire('warning', $debut, ['resultat' => 'echec', 'erreur' => $e->getMessage()]);

            throw $e;
        }

        $this->ecrire('info', $debut, [
            'resultat' => 'ok',
            'modele_servi' => $tour->model,
            'tokens_entree' => $tour->usage->inputTokens,
            'tokens_sortie' => $tour->usage->outputTokens,
            'cout_usd' => $this->cout($tour->usage),
        ]);

        return $tour;
    }

    private function ecrire(string $gravite, int $debut, array $champs): void
    {
        Log::$gravite('llm.appel', [
            'fournisseur' => $this->fournisseur,
            'modele_demande' => $this->modeleDemande,
            'prompt' => $this->prompt->name.'@'.$this->prompt->version,
            ...$champs,
            'duree_ms' => (int) ((hrtime(true) - $debut) / 1_000_000),
        ]);
    }
}
```

`cout()` multiplie les tokens par les prix de `config('ia.prix.<fournisseur>')`, en dollars par million de tokens.

Le dépôt du TP ne suffit pas encore : `AssistantTurn` ne contient ni les tokens ni le modèle servi. L'adaptateur doit les lire dans la réponse du fournisseur (`model` et `usage`, présents chez Mistral et chez Ollama) et les ajouter à `AssistantTurn`. Les outils se journalisent dans la boucle de l'agent, autour de `$tool->run()`, avec le nom et la durée, sans les arguments ni le résultat.

Essai sur deux requêtes. Dans `r1`, trois tours de boucle réussissent. Dans `r2`, l'IA en ligne répond 503 deux fois, puis l'IA locale répond. Les six lignes, regroupées par `request_id` :

| Requête | Appels | Échecs | Tokens | Coût | Fournisseurs |
|---|---|---|---|---|---|
| r1 | 3 | 0 | 7 710 | 0,001386 $ | en ligne |
| r2 | 3 | 2 | 2 100 | 0 $ | en ligne, puis local |

## 3. Avec le Laravel AI SDK

Pendant qu'un agent travaille, le SDK lance des événements Laravel : `StepCompleted` à chaque appel au modèle, `ToolInvoked` à chaque outil, `AgentFailedOver` à chaque bascule vers un autre fournisseur ([Events](https://laravel.com/docs/13.x/ai-sdk#events)). On les écoute, par exemple dans `AppServiceProvider::boot()` :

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
    ]);
});
```

`AgentFailedOver` s'écoute de la même façon. Avec un événement d'exemple (3 000 tokens en entrée, 400 en sortie, demandé à `mistral-small-latest`, servi par `mistral-small-2603`), le premier écouteur écrit :

```json
{"message":"llm.appel","invocation":"inv-1","fournisseur":"mistral","modele_demande":"mistral-small-latest","modele_servi":"mistral-small-2603","tokens_entree":3000,"tokens_entree_cache":null,"tokens_sortie":400,"duree_ms":812}
```

`tokens_entree_cache` vaut `null` et non `0` : le SDK met `null` quand le fournisseur ne dit rien du cache. Dans un calcul de coût, ce n'est pas un zéro.

Dans le code de la 1.7.0, on ne trouve ni prix, ni version de prompt, ni span OpenTelemetry. `invocationId` identifie un appel d'agent, pas votre requête HTTP : ajoutez `request_id` au contexte, comme en partie 2. Les événements contiennent aussi les arguments et le résultat des outils et le texte du modèle. Ne les écrivez dans le journal que si vous l'avez décidé.

## 4. Avec Spring AI

Spring AI crée une observation Micrometer pour chaque opération. Spring Boot en fait une métrique de durée et, si le tracing est activé, un span ([Observability](https://docs.spring.io/spring-ai/reference/observability/index.html)). Il faut les dépendances `spring-boot-starter-actuator`, `micrometer-registry-prometheus` et `spring-boot-starter-opentelemetry`. Par défaut, Spring Boot ne garde que 10 % des traces :

```properties
management.tracing.sampling.probability=1.0
```

| Opération | Observation | Clés utiles |
|---|---|---|
| Appel au modèle | `gen_ai.client.operation` | `gen_ai.request.model`, `gen_ai.response.model`, `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens` |
| Outil | `spring.ai.tool` | `spring.ai.tool.definition.name` |
| Recherche vectorielle | `db.vector.client.operation` | réponse de la recherche, si activé |
| `ChatClient` | `spring.ai.chat.client`, un `spring.ai.advisor` par conseiller | `spring.ai.chat.client.conversation.id` |

Les appels au modèle incrémentent aussi la métrique `gen_ai.client.token.usage`. Les prompts, les réponses et les arguments des outils ne sont pas enregistrés par défaut. Chacun a sa propriété, à `false` : `spring.ai.chat.observations.log-prompt`, `spring.ai.chat.observations.log-completion`, `spring.ai.tools.observations.include-content`.

La documentation de la 2.1.1 ne montre ni prix, ni version de prompt, ni bascule entre fournisseurs. Pour le coût, partez de la métrique de tokens et non des traces : à 10 %, neuf traces sur dix ne sont pas gardées.

## 5. Les mêmes champs côte à côte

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

Spring AI nomme le fournisseur `gen_ai.system` et sa métrique de tokens `gen_ai.client.token.usage`. Le registre OpenTelemetry actuel dit `gen_ai.provider.name` et `gen_ai.client.inference.usage.input_tokens`. Ces conventions sont au statut « Development » et ont déjà changé : vérifiez la version avant de bâtir un tableau de bord sur un nom.

## À retenir

- Un SDK fournit la durée, les tokens, le modèle servi et les outils. Le coût, la version du prompt et l'identifiant de requête restent à écrire.
- Événements et observations peuvent contenir le texte des prompts et des outils. Les journaliser est une décision.
- Gardez les mêmes noms de champs dans les trois cas, pour que vos requêtes de diagnostic survivent à un changement d'outil.

## Sources

Consultées le 22 décembre 2026 : Laravel 13.x (_AI SDK_, _Context_) ; code de `laravel/ai` 1.7.0 (`src/Events/`, `src/Gateway/RunContext.php`, `src/Responses/Data/TextUsage.php`) ; Spring AI 2.1.1 (_Observability_) ; OpenTelemetry (2026), _Semantic Conventions for Generative AI_ ; spécification OpenAPI de l'API Mistral (`model` et `usage` de la réponse de `chat/completions`) ; réponse de `/v1/chat/completions` d'Ollama 0.40.19, relevée en local le 22 décembre 2026.
