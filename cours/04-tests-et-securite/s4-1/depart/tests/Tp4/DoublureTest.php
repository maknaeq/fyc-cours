<?php

declare(strict_types=1);

namespace Tests\Tp4;

use App\Application\Agent\AgentAnswer;
use App\Application\Agent\NoteAgent;
use App\Application\Agent\StopReason;
use App\Domain\Ports\AssistantTurn;
use App\Domain\Ports\ToolCall;
use App\Domain\Ports\ToolCallingPort;
use App\Infrastructure\Llm\FakeLlmAdapter;
use Tests\Tp2\NoteFlowTestCase;

/** La doublure impose ce que « répond » le modèle, le test vérifie le code. */
class DoublureTest extends NoteFlowTestCase
{
    private FakeLlmAdapter $modele;

    private function demander(AssistantTurn ...$tours): AgentAnswer
    {
        $this->modele = FakeLlmAdapter::scripted(...$tours);
        $this->app->instance(ToolCallingPort::class, $this->modele);

        return $this->app->make(NoteAgent::class)->ask('Question', $this->user('alice'));
    }

    private function appel(string $outil, array $arguments): AssistantTurn
    {
        return AssistantTurn::toolCalls(new ToolCall('c1', $outil, $arguments));
    }

    public function test_exemple_une_citation_inventee_est_refusee(): void
    {
        $reponse = $this->demander(AssistantTurn::text('Voir [note:999].'));

        $this->assertSame(StopReason::DontKnow, $reponse->reason);
    }

    public function test_un_outil_invente_est_signale_au_modele(): void
    {
        // À FAIRE : le faux modèle demande l'outil « supprimer_note », puis
        // répond un texte. Vérifiez que le deuxième tour reçu par la doublure
        // ($this->modele->turns[1]) contient « Outil inconnu ».
        $this->markTestIncomplete('À écrire.');
    }

    public function test_aucune_tache_proposee_depuis_une_note_interdite(): void
    {
        // À FAIRE : le faux modèle demande creer_tache avec la note 20 (projet
        // Infra, illisible pour Alice), puis répond un texte. Vérifiez que la
        // table pending_actions reste vide.
        $this->markTestIncomplete('À écrire.');
    }
}
