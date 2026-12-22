# Estimer le coût mensuel de son agent

Grille de S3.3. Elle prolonge celle de S3.2 (section 2.5) : du coût d'une requête, on passe au coût d'un mois, puis à un budget avec une alerte. Les chiffres de la colonne « Exemple » sont des valeurs d'exemple pour NoteFlow, pas des mesures. Les calculs ont été refaits en code.

![Du coût d'un appel au budget du mois, avec les valeurs de l'exemple.](../assets/cout-token-budget.png)

Le coût d'un appel se calcule par catégorie de tokens, pas sur le total. Le Laravel AI SDK le précise : lecture de cache, écriture de cache et entrée non cachée ne sont pas facturées au même tarif ([AI SDK](https://laravel.com/docs/13.x/ai-sdk)). Chez Anthropic, une écriture de cache de 5 minutes coûte 1,25 fois le prix d'entrée, et une lecture de 0,025 à 0,1 fois selon le modèle ([Pricing](https://platform.claude.com/docs/en/about-claude/pricing)). Sans cache, ces deux lignes valent 0.

| Ligne | Exemple | Votre agent |
|---|---|---|
| Personnes qui utilisent l'agent | 10 | |
| Questions par personne et par jour ouvré | 5 | |
| Jours ouvrés par mois | 20 | |
| Requêtes par mois, N | 1 000 | |
| Appels au modèle par requête, n | 4 | |
| Tokens par appel, en moyenne : entrée / sortie | 3 000 / 400 | |
| Tokens lus dans le cache, écrits dans le cache | 0 / 0 | |
| Prix par million de tokens : entrée / sortie | 0,15 $ / 0,60 $ | |
| Coût d'un appel, C | 0,00069 $ | |
| Essais maximum par appel, e | 3 | |
| Part des appels perdus et facturés, p | 0,3 | |
| Coût d'une requête sans panne : n × C | 0,00276 $ | |
| Coût moyen d'une requête avec retry : n × C × (1 + p + … + p^e−1^) | 0,0038 $ | |
| Coût d'une requête dans le pire cas : n × e × C | 0,0083 $ | |
| Coût du mois : sans panne / moyen / pire cas | 2,76 $ / 3,84 $ / 8,28 $ | |
| Budget mensuel | 10 $ | |
| Seuil d'alerte (80 % du budget) | 8 $ | |
| Requêtes par mois au-delà desquelles le budget est dépassé (cas moyen) | environ 2 600 | |

Le prix est celui de Mistral Small 4, lu sur la [page du modèle](https://docs.mistral.ai/models/mistral-small-4-0-26-03) le 22 décembre 2026. Un chiffre d'éditeur est un ordre de grandeur : relisez la page avant de vous en servir.

## Le contexte grossit à chaque appel

![Les tokens d'entrée augmentent à chaque tour de la boucle (valeurs d'exemple).](../assets/contexte-grossit.png)

À chaque tour de la boucle, l'agent renvoie tout l'historique au modèle. Les derniers appels coûtent donc le plus. Dans cet exemple, trois appels envoient 7 200 tokens en entrée et reçoivent 510 en sortie, pour 0,001386 $. La grille, avec 3 000 et 400 tokens par appel, donnerait 0,00207 $, soit 49 % de plus : la moyenne était trop haute. Elle peut aussi être trop basse. Seules les traces de l'encart `extraits-sdk-observabilite.md` le disent.

Quand une requête coûte plus que prévu, regardez dans cet ordre : le nombre d'étapes, la taille du contexte à chaque étape, les retries empilés (S3.2), le modèle servi.

## Deux pièges

- Mesurer les tokens avec un autre modèle que celui qu'on utilisera. Anthropic indique que ses modèles Claude 4.7 et suivants produisent environ 30 % de tokens de plus pour le même texte, à cause d'un autre tokenizer. Mesurez sur le modèle choisi, avec les tokens que le fournisseur renvoie.
- Oublier ce qui n'est pas un token du modèle : les embeddings de chaque question, si vous en faites, et le matériel ou l'électricité d'un modèle local.

**Mini-exercice (5 min).** L'équipe passe de 10 à 25 personnes, avec les mêmes usages et le budget de 10 $. Le budget est-il tenu ? À partir de combien de personnes l'alerte à 80 % se déclenche-t-elle ?

> **Réponse.** Avec 25 personnes : 25 × 5 × 20 = 2 500 requêtes par mois. Coût moyen : 2 500 × 0,0038364 = 9,59 $. Le budget est tenu en moyenne, mais l'alerte à 8 $ est dépassée : elle se déclenche à environ 2 085 requêtes par mois, soit environ 21 personnes. Dans le pire cas (e = 3), 2 500 requêtes coûtent 20,70 $ : le budget est dépassé. Seules les traces de S3.3 disent dans quel cas on est.

## Sources

Consultées le 22 décembre 2026 : Laravel 13.x, _AI SDK_ ; Anthropic, _Pricing_ ; Mistral, page du modèle Mistral Small 4 ; grille de la section 2.5 du chapitre 03 (S3.2).
