# Retry, coupe-circuit et repli : ce que les SDK font déjà

Encart de S3.2. Il compare ce que vous avez écrit dans la séquence avec trois outils. Les informations viennent de la documentation et du code de chaque outil, lus les 21 et 22 décembre 2026 : `laravel/ai` 1.7.0, Spring AI 2.1.1, Resilience4j 2.4.0. Rien n'a été exécuté.

| Outil | Ce qu'il fait | Ce qui reste à écrire |
|---|---|---|
| Laravel AI SDK | Bascule vers le fournisseur suivant d'une liste sur 429, surcharge ou crédits insuffisants ([Failover](https://laravel.com/docs/13.x/ai-sdk#failover)). Une seule nouvelle tentative avant de basculer, et seulement si `Retry-After` vaut 10 s au plus (code de `HandlesFailoverErrors`) | Backoff, jitter, coupe-circuit : rien dans le code lu. Aucun état gardé entre deux requêtes (déduit du code, non testé) |
| Spring AI | Ollama, Mistral, DeepSeek : 10 réessais, délai de 2 s multiplié par 5 jusqu'à 3 min ([Retry](https://docs.spring.io/spring-ai/reference/resilience/retry.html)). OpenAI, Anthropic : retry du SDK du fournisseur (3 et 2 par défaut) | Jitter non configuré. Erreurs 4xx, 429 comprise, non réessayées par défaut. Pas de coupe-circuit trouvé dans le dépôt |
| Resilience4j | Coupe-circuit à trois états, seuil de 50 % d'échecs, pause de 60 s par défaut | Aucun calcul avant 100 appels (`minimumNumberOfCalls`) : à régler pour un petit trafic. Pas de repli |

Les SDK des fournisseurs réessaient déjà : un retry de plus par-dessus multiplie les essais (S3.2, section 2.2). « Rien dans le code lu » veut dire que la recherche dans le code ou la documentation n'a rien trouvé, pas que la fonction n'existe nulle part.

## Sources

Consultées les 21 et 22 décembre 2026 : Laravel 13.x, _AI SDK_ (section _Failover_) ; code de `laravel/ai` 1.7.0 (`src/Gateway/Concerns/HandlesFailoverErrors.php`, identique à celui de la 1.6.0) ; Spring AI 2.1.1, page _Retry_ et code de `RetryUtils` ; Resilience4j, guide du _CircuitBreaker_.
