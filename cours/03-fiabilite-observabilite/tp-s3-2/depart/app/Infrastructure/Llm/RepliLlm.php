<?php

declare(strict_types=1);

namespace App\Infrastructure\Llm;

use App\Domain\Ports\AssistantTurn;
use App\Domain\Ports\LlmCallFailed;
use App\Domain\Ports\ToolCallingPort;

/**
 * Décorateur : essaie les niveaux dans l'ordre (en ligne, puis local). Le
 * troisième niveau, sans IA, est dans le contrôleur.
 */
final class RepliLlm implements ToolCallingPort
{
    /** @param  list<array{ToolCallingPort, CoupeCircuit}>  $niveaux */
    public function __construct(private readonly array $niveaux) {}

    public function next(array $messages, array $tools): AssistantTurn
    {
        // À FAIRE (étape 3) : pour chaque niveau dont le circuit autorise
        // l'appel, essayer, puis signaler succes() ou echec() au circuit. Si
        // tous échouent, relancer la dernière exception. Si aucun n'a été
        // appelé, lancer LlmCallFailed::unreachable('repli').
        throw new \LogicException('RepliLlm::next() reste à écrire.');
    }
}
