# Chapitre 03 : Rendre son appli fiable et surveillable

> Durée estimée : _X min_ · Objectifs : _..._

<!-- S3.1 : Délais, files et idempotence (section 1, FYC-107). À écrire. -->

## 2. Retry, coupe-circuit et repli

Le fournisseur en ligne répond 429 à une requête sur trois, et l'agent de NoteFlow affiche une erreur à chaque fois. Rejouer l'appel règle une partie des cas. Mal réglé, le retry envoie plus de requêtes à un fournisseur déjà saturé, et chaque appel perdu peut être facturé. Retry, coupe-circuit et repli sont chacun un **décorateur** : une classe qui implémente le même port que l'adaptateur et l'enveloppe, sans toucher au cœur métier. Les délais emboîtés et l'idempotence sont vus en S3.1.

![Les décorateurs entre la boucle de l'agent et les adaptateurs.](assets/decorateurs.png){width=100%}

### 2.1 Quelles erreurs réessayer

Un **retry** rejoue le même appel après un échec. Il n'a de sens que si l'erreur est temporaire.

| Erreur | Réessayer ? | Pourquoi |
|---|---|---|
| Connexion impossible, timeout | Oui | Temporaire. L'appel a pu aboutir chez le fournisseur et être facturé sans que vous ayez la réponse. |
| 429 avec `Retry-After` | Oui, après ce délai | Limite de débit. `Retry-After` donne le nombre de secondes minimum à attendre ([Rate limits, OpenAI](https://platform.openai.com/docs/guides/rate-limits)). |
| 429 pour plafond de dépense ou crédits épuisés | Non | Chez Anthropic, il n'a pas de `retry-after` et dure jusqu'à la reprise de l'accès ([Errors, Anthropic](https://docs.claude.com/en/api/errors)). OpenAI renvoie aussi 429 pour la facturation : on lit le code d'erreur. |
| 503, modèle surchargé | Oui, avec un délai | OpenAI : modèle surchargé. Ollama : file de requêtes pleine ([FAQ, Ollama](https://docs.ollama.com/faq)). |
| 400, 401, 422 | Non | Requête invalide ou clé refusée : elle échoue de la même façon à chaque essai. |

Le décorateur décide d'après le code HTTP et le `Retry-After` portés par `LlmCallFailed`, l'exception du port (S1.3). L'adaptateur les y met, et marque non réessayable le 429 de plafond de dépense. À noter : `Http::retry(3, 100)` de Laravel rejoue toute erreur client ou serveur, 401 comprise ([HTTP Client](https://laravel.com/docs/13.x/http-client#retries)). Limitez les cas avec son troisième argument.

Le décorateur rejoue un seul appel à `next()`. Les outils s'exécutent plus loin, dans la boucle : il ne rejoue donc jamais `creer_tache`. Seul un job relancé en entier peut le faire, et la clé d'idempotence de S3.1 évite alors un doublon.

### 2.2 Délai croissant avec jitter

On attend entre deux essais, et plus longtemps à chaque fois : c'est le **backoff exponentiel**. Si tous les clients attendent la même durée, ils reviennent en même temps. Le **jitter** ajoute du hasard : l'attente est tirée entre 0 et un plafond qui double à chaque essai. AWS appelle cette variante « Full Jitter ». Dans sa simulation, elle fait moins de travail que le backoff sans jitter et que « Equal Jitter », qui garde une partie du délai fixe ([Brooker, 2015](https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/)).

```php
function attente(int $essai, ?int $retryAfter = null): int
{
    $plafond = min(8000, 500 * 2 ** $essai);   // millisecondes

    // Retry-After est un minimum : on n'attend jamais moins.
    return max(random_int(0, $plafond), ($retryAfter ?? 0) * 1000);
}
```

Avec 500 ms de base et 8 s de plafond, l'attente est tirée entre 0 et 1 s après le premier échec, 0 et 2 s après le deuxième, 0 et 4 s après le troisième, 0 et 8 s ensuite. `attente(1, 3)` renvoie 3 000 ms : le `Retry-After` l'emporte.

Le backoff aide contre un pic court. Contre une surcharge longue, il repousse le travail sans le réduire ([Brooker, 2022](https://brooker.co.za/blog/2022/08/11/backoff.html)). Trois limites s'ajoutent :

- 3 essais au plus, comme dans le TP. Google limite aussi chaque requête à 3 tentatives ([SRE book, chapitre 21](https://sre.google/sre-book/handling-overload/)).
- Une durée totale acceptable pour l'utilisateur : timeout de chaque appel × nombre d'essais, plus les attentes.
- Un seul niveau de retry. Avec cinq couches qui réessaient trois fois, la base de données reçoit 243 fois la charge ([Brooker, 2019](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/)). Ici, si le job a `tries` à 3 au-dessus du décorateur à 3 essais, une requête en panne part 9 fois chez le fournisseur. Laravel ne tente un job qu'une fois par défaut ([Queues](https://laravel.com/docs/13.x/queues#max-job-attempts-and-timeout)) : laissez-le ainsi.

### 2.3 Coupe-circuit à état partagé

Pendant une panne, chaque requête fait ses 3 essais sur un fournisseur qui ne répond pas, et l'utilisateur attend pour rien. Un **coupe-circuit** (*circuit breaker*) arrête d'appeler le fournisseur après un nombre d'échecs. Il a trois états ([Fowler, 2014](https://martinfowler.com/bliki/CircuitBreaker.html) ; [Resilience4j](https://resilience4j.readme.io/docs/circuitbreaker)).

![Les trois états d'un coupe-circuit et ce qui fait passer de l'un à l'autre.](assets/coupe-circuit.png){width=100%}

Plusieurs processus servent les requêtes (serveur web, workers de file) : un compteur en mémoire dans chacun ne verrait jamais le seuil. L'état va donc dans le cache de Laravel (`database`, Redis ou fichiers, pas `array`, réservé aux tests). `Cache::add` est atomique : un seul processus obtient l'appel d'essai ([Cache](https://laravel.com/docs/13.x/cache#store-if-not-present)).

```php
final class CoupeCircuit
{
    public function __construct(private string $nom, private int $seuil = 5, private int $pause = 30) {}

    public function autorise(): bool
    {
        $jusqua = Cache::get("circuit:{$this->nom}:jusqua");

        // Fermé, ou pause finie : un seul appel d'essai (add est atomique).
        return $jusqua === null
            || (time() >= $jusqua && Cache::add("circuit:{$this->nom}:essai", true, $this->pause));
    }

    public function succes(): void
    {
        Cache::forget("circuit:{$this->nom}:echecs");
        Cache::forget("circuit:{$this->nom}:jusqua");
    }

    public function echec(): void
    {
        $etaitUnEssai = Cache::pull("circuit:{$this->nom}:essai") !== null;
        Cache::add("circuit:{$this->nom}:echecs", 0, 60);

        if ($etaitUnEssai || Cache::increment("circuit:{$this->nom}:echecs") >= $this->seuil) {
            Cache::put("circuit:{$this->nom}:jusqua", time() + $this->pause);
        }
    }
}
```

Avec un seuil de 3 échecs et une pause de 1 s, `autorise()` renvoie `true` après 2 échecs et `false` après le 3e. La pause écoulée, le premier appel passe et le deuxième est refusé. Si l'essai échoue, le circuit se rouvre ; s'il réussit, il se ferme.

AWS note que le coupe-circuit est difficile à tester et peut rallonger la reprise ([Brooker, 2019](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/)). Gardez une pause courte et testez avec une panne simulée (TP S3.4).

### 2.4 Repli à trois niveaux

Quand le circuit est ouvert ou que les essais sont épuisés, le **repli** (*fallback*) passe à une autre source, de la moins dégradée à la plus dégradée.

| Niveau | Source | Ce que l'utilisateur obtient | Limite |
|---|---|---|---|
| 1 | IA en ligne | Une réponse rédigée, avec citations | Limites de débit, panne, plafond de dépense |
| 2 | IA locale (Ollama) | Une réponse du modèle local, à valider sur vos cas de référence (S2.4) | 503 si sa file est pleine ; dépend de la machine |
| 3 | Mode sans IA | Les notes trouvées par la recherche plein texte (S2.3), sans synthèse, avec un message qui dit que l'IA est indisponible | Pas de réponse rédigée |

![Chemin d'une requête : IA en ligne, puis IA locale, puis recherche plein texte.](assets/repli.png){width=100%}

`RepliLlm` essaie les niveaux 1 et 2 dans l'ordre. Il saute un niveau dont le circuit est ouvert, sinon appelle le port (un `RetryLlm`) et signale le résultat au circuit. Quand tous ont échoué, il relance la dernière exception. Il est monté dans `AgentServiceProvider`, là où le port est lié à un adaptateur (S1.3). Le niveau 3 n'est pas un modèle : sur `LlmCallFailed`, le contrôleur de l'agent, qui n'affiche aujourd'hui qu'un message d'erreur, appelle la recherche plein texte.

Si l'IA en ligne répond 503 à chaque appel, avec un seuil de 3 échecs, les requêtes 1 à 3 reçoivent la réponse du modèle local après 3 appels en ligne chacune (9 au total). Les requêtes 4 et 5 la reçoivent sans aucun appel en ligne : le circuit est ouvert.

Le temps d'une requête s'additionne : avec un timeout de 30 s par appel, trois essais en ligne attendent plus de 90 s avant de passer au modèle local. Fixez un temps total pour la requête ([SRE book, chapitre 22](https://sre.google/sre-book/addressing-cascading-failures/)). Un mode dégradé sert rarement, donc on le connaît mal : le SRE book conseille de l'exercer régulièrement, ce que fait le TP S3.4 en coupant le réseau vers l'IA en ligne.

**Mini-exercice (2 min).** L'IA en ligne est en panne et Ollama n'est pas lancé. Que voit l'utilisateur ?

> **Réponse.** Le niveau 3. Les deux niveaux échouent, et le contrôleur affiche les notes trouvées par la recherche plein texte, sans synthèse, avec un message qui dit que l'IA est indisponible.

### 2.5 Estimer le coût d'un retry

Un appel qui a dépassé son timeout a pu être traité et facturé. Remplissez la grille avec les valeurs de votre agent. Les valeurs de la colonne « Exemple » sont des hypothèses pour NoteFlow, pas des mesures.

| Ligne | Exemple | Votre agent |
|---|---|---|
| Tokens par appel (entrée / sortie) | 3 000 / 400 | |
| Prix par million de tokens (entrée / sortie) | 0,15 $ / 0,60 $ | |
| Coût d'un appel, C | 0,00069 $ | |
| Appels au modèle par requête, n | 4 | |
| Essais maximum par appel, e | 3 | |
| Part des appels perdus et facturés, p | 0,3 | |
| Coût sans panne : n × C | 0,00276 $ | |
| Coût moyen avec retry : n × C × (1 + p + … + p^e−1^) | 0,0038 $ | |
| Pire cas : n × e × C | 0,0083 $ | |

Le prix est celui de Mistral Small 4, lu sur la [page du modèle](https://docs.mistral.ai/models/mistral-small-4-0-26-03) le 21 décembre 2026. Le calcul compte chaque appel perdu comme facturé en entier. Si votre fournisseur ne facture pas les appels refusés (429, 503), seuls les timeouts entrent dans p. S3.3 passe ensuite de la requête au mois.

**Mini-exercice (5 min).** Le job a `tries` à 3 au-dessus d'un décorateur à 3 essais, donc e = 9. Avec les valeurs de l'exemple, calculez le coût moyen et le pire cas par requête.

> **Réponse.** Coût moyen : 4 × 0,00069 × (1 + 0,3 + … + 0,3^8^) = 0,0039 $, presque le même qu'avec e = 3. Pire cas : 4 × 9 × 0,00069 = 0,0248 $, trois fois celui de 0,0083 $. L'empilement change peu le coût moyen. Il triple le pire cas et le nombre d'appels envoyés au fournisseur.

### 2.6 Ce que les SDK font déjà

Laravel AI SDK, Spring AI et Resilience4j fournissent une partie de ces mécanismes. Le tableau de ce qu'ils font et de ce qui reste à écrire est dans `s3-2/extraits-sdk-resilience.md`. Les SDK des fournisseurs réessaient déjà : un retry de plus par-dessus multiplie les essais (2.2).

### 2.7 Ce qu'il faut retenir de S3.2

- Réessayez seulement les erreurs temporaires (réseau, 429 avec `Retry-After`, 503), avec un délai aléatoire croissant et plafonné, un nombre d'essais borné et un seul niveau de retry.
- Gardez l'état du coupe-circuit dans un cache partagé : tous les processus arrêtent alors d'appeler un fournisseur en panne.
- Prévoyez trois niveaux de repli, dont un mode sans IA qui rend un vrai service, et vérifiez-les avec une panne simulée.

Vous écrivez ces trois décorateurs contre une doublure qui renvoie 429 et 503 ([TP S3.2](tp-s3-2/README.md)). S3.3 ajoute le journal qui montre combien de requêtes passent par le repli, et le TP S3.4 les branche sur l'agent.

<!-- S3.3 : Observer l'agent (section 3, FYC-109). À écrire. -->

## 4. TP : instrumenter et couper le réseau

La [fiche du TP S3.4](tp-s3-4/README.md) reprend le job de S3.1
([TP S3.1](tp-s3-1/README.md)) et les décorateurs de S3.2 sur votre agent.
