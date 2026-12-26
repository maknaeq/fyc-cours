<?php

declare(strict_types=1);

namespace App\Infrastructure\Llm;

use Illuminate\Support\Facades\Cache;

/**
 * Coupe-circuit à état partagé : l'état est dans le cache, donc le même pour
 * le serveur web et les workers de file.
 */
final class CoupeCircuit
{
    public function __construct(private string $nom, private int $seuil = 5, private int $pause = 30) {}

    public function autorise(): bool
    {
        // À FAIRE (étape 2) : vrai si le circuit est fermé. Si la pause est
        // finie, vrai pour un seul appel d'essai (Cache::add est atomique).
        throw new \LogicException('CoupeCircuit::autorise() reste à écrire.');
    }

    public function succes(): void
    {
        // À FAIRE (étape 2) : refermer le circuit.
        throw new \LogicException('CoupeCircuit::succes() reste à écrire.');
    }

    public function echec(): void
    {
        // À FAIRE (étape 2) : compter l'échec sur 60 s. Ouvrir le circuit
        // pendant $this->pause secondes au seuil, ou si l'appel d'essai échoue.
        // L'heure courante se lit avec time().
        throw new \LogicException('CoupeCircuit::echec() reste à écrire.');
    }
}
