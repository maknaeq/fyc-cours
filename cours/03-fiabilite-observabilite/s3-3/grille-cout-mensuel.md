# Estimer le coût mensuel de son agent

Grille de la séquence S3.3 (5 min, plus l'exercice). Elle prolonge la grille de S3.2 (section 2.5 du chapitre) : on passe du coût d'une requête au coût d'un mois, puis à un budget et une alerte. Les chiffres de la colonne « Exemple » sont des **valeurs d'exemple pour NoteFlow, pas des mesures**. Les calculs ont été refaits en code.

## 1. Le calcul

Le coût d'un appel dépend du nombre de tokens de chaque catégorie, pas du total. Le Laravel AI SDK le dit : lectures de cache, écritures de cache et entrée non cachée sont facturées à des tarifs différents, il faut les valoriser séparément ([AI SDK, Laravel 13.x](https://laravel.com/docs/13.x/ai-sdk)). Chez Anthropic, par exemple, une écriture de cache de 5 minutes coûte 1,25 fois le prix d'entrée de base, et une lecture de cache de 0,025 à 0,1 fois selon le modèle ([Pricing, Anthropic](https://platform.claude.com/docs/en/about-claude/pricing)).

- **Un appel** : C = (E × p_e + L × p_l + W × p_w + S × p_s) / 1 000 000, avec E les tokens d'entrée non cachés, L les tokens lus depuis le cache, W les tokens écrits dans le cache, S les tokens de sortie (raisonnement compris), et p les prix par million de tokens. Si votre fournisseur ne propose pas de cache, L = W = 0.
- **Une requête** : n × C × (1 + p + … + p^e−1^), comme en S3.2 (n appels, e essais au plus, p la part d'appels perdus).
- **Un mois** : N requêtes × le coût d'une requête.
- **Un budget** : B / (coût d'une requête) donne le nombre de requêtes par mois à partir duquel on le dépasse.

## 2. La grille

| Ligne | Exemple | Votre agent |
|---|---|---|
| Personnes qui utilisent l'agent | 10 | |
| Questions par personne et par jour ouvré | 5 | |
| Jours ouvrés par mois | 20 | |
| Requêtes par mois, N | 1 000 | |
| Appels au modèle par requête, n | 4 | |
| Tokens par appel, en moyenne : entrée non cachée / sortie | 3 000 / 400 | |
| Tokens d'entrée lus depuis le cache, écrits dans le cache | 0 / 0 (cache non utilisé) | |
| Prix par million de tokens : entrée / sortie | 0,15 $ / 0,60 $ | |
| Coût d'un appel, C | 0,00069 $ | |
| Essais maximum par appel, e | 3 | |
| Part des appels perdus et facturés, p | 0,3 | |
| Coût d'une requête sans panne : n × C | 0,00276 $ | |
| Coût moyen d'une requête avec retry | 0,0038 $ | |
| Coût d'une requête dans le pire cas : n × e × C | 0,0083 $ | |
| Coût du mois, sans panne | 2,76 $ | |
| Coût du mois, moyen | 3,84 $ | |
| Coût du mois, pire cas | 8,28 $ | |
| Budget mensuel, B | 10 $ | |
| Seuil d'alerte (80 % du budget) | 8 $ | |
| Requêtes par mois au-delà desquelles le budget est dépassé | environ 2 600 | |

Le prix est celui de Mistral Small 4, lu sur la [page du modèle](https://docs.mistral.ai/models/mistral-small-4-0-26-03) le 22 décembre 2026. Un chiffre d'éditeur est un ordre de grandeur : relisez la page avant de vous en servir.

## 3. Lire le coût dans les traces

Le « 3 000 tokens en entrée par appel » de la grille est une moyenne, et elle cache un fait : à chaque tour de la boucle, l'agent renvoie tout l'historique au modèle, donc le contexte grossit. Les derniers appels sont les plus chers. Les traces de l'encart `extraits-sdk-observabilite.md` en donnent un exemple (valeurs d'exemple, trois tours de boucle de la requête `r1`) :

| Appel | Tokens d'entrée | Tokens de sortie | Coût |
|---|---|---|---|
| 1 | 1 800 | 60 | 0,000306 $ |
| 2 | 2 400 | 50 | 0,00039 $ |
| 3 | 3 000 | 400 | 0,00069 $ |
| Total | 7 200 | 510 | 0,001386 $ |

Avec la grille, trois appels à 3 000 et 400 tokens donneraient 0,00207 $, soit 49 % de plus que le total des traces. Dans cet exemple, la moyenne de la grille était trop haute. Elle peut aussi être trop basse : seules les traces, avec le nombre d'étapes et les tokens de chaque appel, le disent. Quand une requête coûte beaucoup plus que prévu, cherchez dans cet ordre : le nombre d'étapes, la taille du contexte à chaque étape, les retries empilés (S3.2), le modèle servi.

## 4. Trois pièges

- **Mesurer les tokens avec un autre modèle que celui qu'on utilisera.** Anthropic indique que ses modèles Claude 4.7 et suivants produisent environ 30 % de tokens de plus pour le même texte que les précédents, à cause d'un autre tokenizer. Estimez sur le modèle choisi, avec les tokens que le fournisseur rapporte dans sa réponse.
- **Oublier ce qui n'est pas un token du modèle.** Les embeddings de chaque question, si vous en faites, et le matériel ou l'électricité d'un modèle local ne sont pas dans la grille.
- **Prendre la moyenne pour le pire cas.** Un plafond doit tenir dans le pire cas, une alerte se règle sur le coût moyen.

**Mini-exercice (5 min).** L'équipe passe de 10 à 25 personnes, avec les mêmes usages et le budget de 10 $. Le budget est-il tenu ? À partir de combien de personnes l'alerte à 80 % se déclenche-t-elle ?

> **Réponse.** Avec 25 personnes, N = 25 × 5 × 20 = 2 500 requêtes par mois. Coût moyen : 2 500 × 0,0038364 = 9,59 $. Le budget est tenu en moyenne, mais l'alerte à 8 $ est dépassée : elle se déclenche à environ 2 085 requêtes par mois, soit environ 21 personnes. Dans le pire cas (e = 3), 2 500 requêtes coûtent 20,70 $ : le budget est dépassé. Seule une surveillance des échecs, donc des traces de S3.3, dit dans quel cas on est.

## Sources

Consultées le 22 décembre 2026 : Laravel 13.x, _AI SDK_ (section _Usage_) ; Anthropic, _Pricing_ ; Mistral, page du modèle Mistral Small 4 ; la grille de la section 2.5 du chapitre 03 (S3.2).
