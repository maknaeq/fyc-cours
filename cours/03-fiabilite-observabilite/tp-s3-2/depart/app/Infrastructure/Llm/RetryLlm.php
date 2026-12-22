<?php

declare(strict_types=1);

namespace App\Infrastructure\Llm;

use App\Domain\Ports\AssistantTurn;
use App\Domain\Ports\LlmCallFailed;
use App\Domain\Ports\ToolCallingPort;
use Illuminate\Support\Sleep;

/**
 * Décorateur : rejoue un appel au modèle quand l'erreur est temporaire.
 * Il ne rejoue jamais les outils : ils s'exécutent plus loin, dans la boucle.
 */
final class RetryLlm implements ToolCallingPort
{
    /** Au-delà, on n'attend pas : le repli répond plus vite. */
    private const ATTENTE_MAX_SECONDES = 10;

    public function __construct(
        private readonly ToolCallingPort $suivant,
        private readonly int $essais = 3,
    ) {}

    public function next(array $messages, array $tools): AssistantTurn
    {
        // À FAIRE (étape 1) : appeler $this->suivant->next() au plus
        // $this->essais fois. Relancer l'exception sans attendre si elle n'est
        // pas réessayable, si c'était le dernier essai, ou si Retry-After
        // dépasse ATTENTE_MAX_SECONDES. Sinon attendre avec
        // Sleep::for($millisecondes)->milliseconds().
        throw new \LogicException('RetryLlm::next() reste à écrire.');
    }

    /** Durée en millisecondes avant l'essai suivant. */
    private function attente(int $essai, ?int $retryAfter = null): int
    {
        // À FAIRE (étape 1) : un tirage entre 0 et un plafond qui double
        // (base 500 ms, maximum 8 s), jamais sous Retry-After.
        throw new \LogicException('RetryLlm::attente() reste à écrire.');
    }
}
