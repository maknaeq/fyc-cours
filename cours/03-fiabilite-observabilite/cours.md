# Chapitre 03 : Rendre son appli fiable et surveillable

> Durée estimée : _X min_ · Objectifs : _..._

<!-- S3.1 : Délais, files et idempotence (section 1, FYC-107). À écrire. -->

## 2. Retry, coupe-circuit et repli

Le fournisseur en ligne répond 429 à une requête sur trois, et l'agent de NoteFlow affiche une erreur à chaque fois. Rejouer l'appel règle une partie des cas. Mal réglé, le retry envoie plus de requêtes à un fournisseur déjà saturé, et chaque appel perdu peut être facturé. Cette séquence donne les règles pour rejouer un appel (2.1 et 2.2), arrêter d'appeler un fournisseur en panne (2.3) et passer à une autre source (2.4). Chaque mécanisme est un **décorateur** : une classe qui implémente le même port que l'adaptateur et l'enveloppe, sans toucher au cœur métier. Les délais emboîtés et la clé d'idempotence sont vus en S3.1.

### 2.1 Quelles erreurs réessayer

Un **retry** rejoue le même appel après un échec. Il n'a de sens que si l'erreur est temporaire : la même requête, envoyée plus tard, peut réussir. Le tableau classe les erreurs que l'adaptateur en ligne et Ollama peuvent renvoyer.

| Erreur | Réessayer ? | Pourquoi |
|---|---|---|
| Connexion impossible, timeout | Oui | Temporaire. L'appel a pu aboutir chez le fournisseur et être facturé sans que vous ayez la réponse. |
| 429 avec `Retry-After` | Oui, après ce délai | Limite de débit. L'en-tête `Retry-After` donne le nombre de secondes minimum à attendre ([Rate limits, OpenAI](https://platform.openai.com/docs/guides/rate-limits)). |
| 429 pour plafond de dépense ou crédits épuisés | Non | Chez Anthropic, il n'a pas de `retry-after` et dure jusqu'à la reprise de l'accès ([Errors, Anthropic](https://docs.claude.com/en/api/errors)). OpenAI renvoie aussi 429 pour la facturation : on lit le code d'erreur. |
| 503, modèle surchargé | Oui, avec un délai | OpenAI : modèle surchargé. Ollama : file de requêtes pleine ([FAQ, Ollama](https://docs.ollama.com/faq)). |
| 400, 401, 422 | Non | Requête invalide ou clé refusée : elle échoue de la même façon à chaque essai. |

Pour décider sans connaître le fournisseur, le décorateur lit le code HTTP et le `Retry-After` portés par `LlmCallFailed`, l'exception du port (S1.3). L'adaptateur les y met, et marque non réessayable le 429 de plafond de dépense, qu'il reconnaît au code d'erreur de son fournisseur.

`Http::retry(3, 100)`, dans le client HTTP de Laravel, rejoue la requête dès qu'une erreur client ou serveur survient, 401 comprise ([HTTP Client, Laravel 13.x](https://laravel.com/docs/13.x/http-client#retries)). Si vous l'utilisez, limitez les cas rejoués avec le troisième argument.

On rejoue un seul tour du modèle, c'est-à-dire un appel à `next()`. Les outils s'exécutent après, dans la boucle de l'agent, hors du retry : le décorateur ne rejoue donc jamais `creer_tache`. Seul un job relancé en entier peut la rejouer, et la clé d'idempotence de S3.1 évite alors un doublon.

### 2.2 Délai croissant, plafonné, avec jitter

Rejouer tout de suite un appel qui vient d'échouer surcharge un service déjà en difficulté. On attend entre deux essais, et plus longtemps à chaque essai : c'est le **backoff exponentiel**. Si tous les clients attendent la même durée, ils reviennent en même temps. On ajoute donc du **jitter**, une part d'aléatoire : la durée est tirée au hasard entre 0 et un plafond qui double à chaque essai. AWS appelle cette variante « Full Jitter ». Dans sa simulation, elle fait moins de travail que le backoff sans jitter et que « Equal Jitter », qui garde une partie du délai fixe ([Brooker, 2015](https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/)).

```php
function attente(int $essai, ?int $retryAfter = null): int
{
    $plafond = min(8000, 500 * 2 ** $essai);   // millisecondes

    // Retry-After est un minimum : on n'attend jamais moins.
    return max(random_int(0, $plafond), ($retryAfter ?? 0) * 1000);
}
```

Avec 500 ms de base et 8 s de plafond, l'attente après chaque échec est tirée dans ces bornes :

| Après l'échec n° | 1 | 2 | 3 | 4 et suivants |
|---|---|---|---|---|
| Attente tirée entre | 0 et 1 s | 0 et 2 s | 0 et 4 s | 0 et 8 s |

Exécutée sous PHP 8.5, la fonction reste dans ces bornes sur 20 000 tirages par essai, et `attente(1, 3)` renvoie 3 000 ms.

Le backoff protège contre un pic court. Contre une surcharge longue, il ne réduit pas le travail total : il le repousse ([Brooker, 2022](https://brooker.co.za/blog/2022/08/11/backoff.html)). Trois bornes complètent donc le délai :

- Un nombre d'essais limité : 3 dans le TP. Google borne aussi chaque requête à 3 tentatives ([SRE book, chapitre 21](https://sre.google/sre-book/handling-overload/)).
- Une durée totale limitée. OpenAI recommande de limiter le nombre de tentatives et le temps écoulé.
- Un seul niveau de retry dans la pile. AWS calcule qu'avec cinq couches qui réessaient chacune trois fois, la base de données reçoit 243 fois la charge ([Brooker, 2019](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/)). Dans NoteFlow, le décorateur fait 3 essais. Si le job a aussi `tries` à 3, une requête en panne part 9 fois chez le fournisseur. Laravel ne tente un job qu'une fois par défaut ([Queues, Laravel 13.x](https://laravel.com/docs/13.x/queues#max-job-attempts-and-timeout)) : laissez-le ainsi, le décorateur est le seul niveau qui réessaie les erreurs du fournisseur.

### 2.3 Coupe-circuit à état partagé

Pendant une panne de plusieurs minutes, chaque requête fait ses 3 essais sur un fournisseur qui ne répond pas. L'utilisateur attend pour rien, et le fournisseur reçoit des appels qui échouent. Un **coupe-circuit** (*circuit breaker*) arrête d'appeler le fournisseur après un nombre d'échecs. Il a trois états ([Fowler, 2014](https://martinfowler.com/bliki/CircuitBreaker.html) ; [Resilience4j](https://resilience4j.readme.io/docs/circuitbreaker)) :

- **fermé** : les appels passent et les échecs sont comptés ;
- **ouvert** : les appels échouent tout de suite, sans toucher au fournisseur, jusqu'à la fin d'une pause ;
- **demi-ouvert** : à la fin de la pause, un seul appel d'essai passe. S'il réussit, le circuit se ferme. S'il échoue, il s'ouvre pour une nouvelle pause.

![Les trois états d'un coupe-circuit et ce qui fait passer de l'un à l'autre.](assets/coupe-circuit.png){width=13cm}

Les requêtes d'un site Laravel sont servies par plusieurs processus : serveur web, workers de file. Un compteur gardé en mémoire dans chacun ne verrait jamais le seuil. L'état va donc dans le cache de Laravel, partagé par tous les processus : cache `database` (le cache par défaut), Redis ou fichiers, mais pas le cache `array`, réservé aux tests. `Cache::add` est atomique : un seul processus obtient l'appel d'essai ([Cache, Laravel 13.x](https://laravel.com/docs/13.x/cache#store-if-not-present)).

Extrait abrégé de `CoupeCircuit` :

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

Résultat avec un seuil de 3 échecs et une pause de 1 s. L'essai a tourné avec un cache en mémoire qui reproduit les méthodes de la façade `Cache`, pas encore avec le cache de Laravel :

- après 2 échecs, `autorise()` renvoie `true` ; après le 3e, `false` ;
- la pause écoulée, le premier appel est autorisé et le deuxième ne l'est pas ;
- si l'essai échoue, `autorise()` renvoie de nouveau `false` ; après une autre pause, un essai qui réussit referme le circuit.

Un échec compte quand l'appel échoue après ses retries : une requête perdue est un échec. Resilience4j compte aussi comme échec un appel plus lent qu'un seuil (`slowCallDurationThreshold`), ce qui convient à un modèle dont la latence varie beaucoup.

AWS décrit le coupe-circuit comme un comportement difficile à tester, qui peut rallonger la reprise ([Brooker, 2019](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/)) : tant que la pause dure, un fournisseur revenu n'est pas appelé. Gardez une pause courte et testez le circuit avec une panne simulée (TP S3.4).

### 2.4 Repli à trois niveaux

Quand le coupe-circuit est ouvert ou que les essais sont épuisés, l'utilisateur doit quand même obtenir quelque chose. Le **repli** (*fallback*) passe à une autre source, de la moins dégradée à la plus dégradée.

| Niveau | Source | Ce que l'utilisateur obtient | Limite |
|---|---|---|---|
| 1 | IA en ligne (adaptateur HTTP) | Une réponse rédigée, avec citations | Limites de débit, panne, plafond de dépense |
| 2 | IA locale (Ollama) | Une réponse rédigée par le modèle local, à valider sur vos cas de référence (S2.4) | Répond 503 si sa file est pleine ; dépend de la machine |
| 3 | Mode sans IA | Les notes trouvées par la recherche plein texte (S2.3), sans synthèse, avec un message qui dit que l'IA est indisponible | Pas de réponse rédigée |

![Chemin d'une requête : IA en ligne, puis IA locale, puis recherche plein texte. Chaque niveau a son retry et son coupe-circuit.](assets/repli.png){width=100%}

Les niveaux 1 et 2 sont assemblés par un troisième décorateur, `RepliLlm`, monté dans `AgentServiceProvider`, là où le port est lié à un adaptateur (S1.3). Le niveau 3 n'est pas un modèle : quand `RepliLlm` lève `LlmCallFailed`, le contrôleur de l'agent, qui n'affiche aujourd'hui qu'un message d'erreur, appelle la recherche plein texte à la place.

`RepliLlm` boucle sur ses niveaux. Pour chacun : si son circuit est ouvert, il passe au suivant ; sinon il appelle le port (un `RetryLlm`), signale le succès ou l'échec au circuit, et rend la réponse ou passe au suivant. Quand tous ont échoué, il relance la dernière exception.

Résultat quand l'IA en ligne répond 503 à chaque appel, avec un seuil de 3 échecs (même cache en mémoire que ci-dessus, attentes simulées) :

- requêtes 1 à 3 : réponse du modèle local, et 3 appels à l'IA en ligne pour chacune, soit 9 au total ;
- requêtes 4 et 5 : réponse du modèle local, 0 appel à l'IA en ligne, puisque son circuit est ouvert ;
- si le modèle local est aussi en panne : `LlmCallFailed`, après 3 appels à chaque niveau.

Trois points demandent de l'attention :

- Le temps d'une requête s'additionne. Avec un timeout de 30 s par appel, trois essais en ligne attendent plus de 90 s avant de passer au modèle local. Google conseille de vérifier le temps restant avant chaque étape ([SRE book, chapitre 22](https://sre.google/sre-book/addressing-cascading-failures/)) : fixez un temps total pour la requête.
- Chaque niveau est essayé une fois par requête, et seul son `RetryLlm` réessaie. Si `RepliLlm` repassait sur la liste, une panne totale ne s'arrêterait jamais.
- Un mode dégradé sert rarement, on le connaît donc mal : le SRE book conseille de l'exercer régulièrement. Le TP S3.4 coupe le réseau vers l'IA en ligne pour observer la bascule.

**Mini-exercice (2 min).** L'IA en ligne est en panne et Ollama n'est pas lancé. Que voit l'utilisateur ?

> **Réponse.** Le niveau 3. Les deux niveaux échouent, et le contrôleur affiche les notes trouvées par la recherche plein texte, sans synthèse, avec un message qui dit que l'IA est indisponible.

### 2.5 Estimer le coût d'un retry

Un appel qui a dépassé son timeout a pu être traité et facturé. Le coût moyen d'une requête augmente avec la part d'appels perdus, et son pire cas avec le nombre d'essais. Remplissez la grille avec les valeurs de votre agent. La colonne « Exemple » donne des valeurs d'exemple pour NoteFlow, pas des mesures.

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

Le prix est celui de Mistral Small 4, lu sur la [page du modèle](https://docs.mistral.ai/models/mistral-small-4-0-26-03) le 21 décembre 2026. Le calcul compte chaque appel perdu comme facturé en entier. Si votre fournisseur ne facture pas les appels refusés (429, 503), seuls les timeouts entrent dans p : vérifiez-le dans ses conditions. Avec ce prix, un retry coûte une fraction de centime. Le coût devient visible avec un modèle plus cher, plus d'appels par requête ou des retries qui s'empilent (2.2).

**Mini-exercice (5 min).** Le job a `tries` à 3 au-dessus d'un décorateur à 3 essais, donc e = 9. Avec les valeurs de l'exemple, calculez le coût moyen et le pire cas par requête.

> **Réponse.** Coût moyen : 4 × 0,00069 × (1 + 0,3 + … + 0,3^8^) = 0,0039 $, presque le même qu'avec e = 3. Pire cas : 4 × 9 × 0,00069 = 0,0248 $, trois fois celui de 0,0083 $. L'empilement change peu le coût moyen. Il triple le pire cas et le nombre d'appels envoyés au fournisseur.

### 2.6 Ce que les SDK font déjà

Après avoir écrit retry, coupe-circuit et repli, comparez avec les outils qui en fournissent une partie. Versions lues le 21 décembre 2026 : `laravel/ai` 1.6.0, Spring AI 2.1.1, Resilience4j 2.4.0.

| Outil | Ce qu'il fait | Ce qui reste à votre charge |
|---|---|---|
| Laravel AI SDK | Bascule vers le fournisseur suivant d'une liste sur 429, surcharge ou crédits insuffisants ([Failover](https://laravel.com/docs/13.x/ai-sdk#failover)). Une seule nouvelle tentative avant de basculer, et seulement si `Retry-After` vaut 10 s au plus (code de `HandlesFailoverErrors`) | Backoff, jitter, coupe-circuit : rien dans le code lu. Aucun état gardé entre deux requêtes (déduit du code, non testé) |
| Spring AI | Ollama, Mistral, DeepSeek : 10 réessais, délai de 2 s multiplié par 5 jusqu'à 3 min ([Retry](https://docs.spring.io/spring-ai/reference/resilience/retry.html)). OpenAI, Anthropic : retry du SDK du fournisseur (3 et 2 par défaut) | Jitter non configuré. Erreurs 4xx, 429 comprise, non réessayées par défaut. Pas de coupe-circuit trouvé dans le dépôt |
| Resilience4j | Coupe-circuit à trois états, seuil de 50 % d'échecs, pause de 60 s par défaut | Aucun calcul avant 100 appels (`minimumNumberOfCalls`) : à régler pour un petit trafic. Pas de repli |

Les SDK des fournisseurs réessaient déjà : un retry de plus par-dessus multiplie les essais (2.2). Notez, pour chaque ligne, ce que l'outil vous évite d'écrire et ce qui reste à votre charge.

### 2.7 Ce qu'il faut retenir de S3.2

- Réessayez seulement les erreurs temporaires (réseau, 429 avec `Retry-After`, 503), avec un délai aléatoire croissant et plafonné, un nombre d'essais borné et un seul niveau de retry.
- Gardez l'état du coupe-circuit dans un cache partagé : tous les processus arrêtent alors d'appeler un fournisseur en panne.
- Prévoyez trois niveaux de repli, dont un mode sans IA qui rend un vrai service, et vérifiez-les avec une panne simulée.

Vous écrivez ensuite ces trois décorateurs contre une doublure qui renvoie 429 et 503. S3.3 ajoute les traces qui montrent combien de requêtes passent par le repli, et le TP S3.4 les branche sur l'agent et coupe le réseau vers l'IA en ligne pour observer la bascule.

<!-- S3.3 : Observer l'agent (section 3, FYC-109). À écrire. -->
