<?php

declare(strict_types=1);

namespace App\Jobs;

use App\Application\Agent\NoteAgent;
use App\Models\User;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Cache;

/**
 * L'agent exécuté par un worker. La clé d'idempotence est créée une fois, à la
 * demande, et voyage avec le job : tous les rejeux portent la même.
 */
final class RunNoteAgent implements ShouldQueue
{
    use Queueable;

    /** Une seule tentative : le retry de l'appel au modèle est plus bas (S3.2). */
    public int $tries = 1;

    /** Délai HTTP < ce délai < retry_after de la file. */
    public int $timeout = 150;

    public function __construct(
        public readonly string $question,
        public readonly int $userId,
        public readonly string $idempotencyKey,
    ) {}

    public function handle(NoteAgent $agent): void
    {
        // À FAIRE (étape 1) : si la demande a déjà un résultat en cache sous
        // "agent:{clé}", s'arrêter. Sinon appeler $agent->ask() avec
        // l'utilisateur et la clé, puis mettre ['raison' => ..., 'texte' => ...]
        // en cache pour un jour.
        throw new \LogicException('RunNoteAgent::handle() reste à écrire.');
    }
}
