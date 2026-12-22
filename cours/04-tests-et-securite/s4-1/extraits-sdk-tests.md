# Tester un agent : ce que les SDK fournissent

`laravel/ai` et Spring AI, comparés à votre doublure `FakeLlmAdapter`. Les
extraits n'ont pas été exécutés.

## Laravel AI SDK

`fake()` impose les réponses d'un agent, `preventStrayPrompts()` fait échouer le
test si un appel n'a pas de réponse prévue, et `assertPrompted()` vérifie ce qui
a été envoyé ([Testing](https://laravel.com/docs/13.x/ai-sdk#testing)).
`NoteAssistant` est un nom d'exemple.

```php
NoteAssistant::fake(['PostgreSQL a été retenu [note:8].'])->preventStrayPrompts();

$reponse = (new NoteAssistant)->prompt("Qu'a-t-on décidé pour la base de données ?");

NoteAssistant::assertPrompted(fn (AgentPrompt $prompt) => $prompt->contains('base de données'));
```

## Spring AI

`ChatModel` est une interface : on la remplace par un objet simulé, ici avec
Mockito.

```java
ChatModel faux = mock(ChatModel.class);
when(faux.call(any(Prompt.class))).thenReturn(new ChatResponse(
        List.of(new Generation(new AssistantMessage("PostgreSQL a été retenu [note:8].")))));
```

Pour juger la réponse d'un vrai modèle, Spring AI fournit l'interface
`Evaluator`, avec `RelevancyEvaluator` et `FactCheckingEvaluator`
([Evaluators](https://docs.spring.io/spring-ai/reference/api/testing.html)). Ces
deux classes interrogent un modèle qui répond oui ou non : ce sont des IA-juges
(support, section 1.5), avec leurs biais.

## Côte à côte

| Besoin | Votre code | Laravel AI SDK | Spring AI |
|---|---|---|---|
| Imposer une réponse | `FakeLlmAdapter::scripted()` | `Agent::fake()` | `ChatModel` simulé |
| Vérifier ce qui est envoyé | `$faux->turns` | `assertPrompted()` | vérification Mockito |
| Refuser un appel non prévu | à écrire | `preventStrayPrompts()` | à écrire |
| Vérifier une citation reçue | `NoteAgent` | à écrire | à écrire |
| Juger sans règle exacte | non | non traité ici | `Evaluator` |

## Sources

Consultées le 22 décembre 2026 : Laravel 13.x, _AI SDK_ (section _Testing_) ;
Spring AI, _Evaluators_.
