<?php

declare(strict_types=1);

/**
 * Vectorise une question avec le même modèle que les notes : fourni.
 *
 * Usage : php vecteur-question.php "Qu'a-t-on décidé pour la base de données ?"
 * Affiche le vecteur au format de pgvector : [0.01,-0.05,...]
 */

const MODELE = 'embeddinggemma';

$question = $argv[1] ?? null;

if ($question === null) {
    fwrite(STDERR, "Usage : php vecteur-question.php \"votre question\"\n");
    exit(1);
}

$url = (getenv('OLLAMA_URL') ?: 'http://localhost:11434').'/api/embed';

$reponse = @file_get_contents($url, false, stream_context_create(['http' => [
    'method' => 'POST',
    'header' => 'Content-Type: application/json',
    'content' => json_encode(['model' => MODELE, 'input' => [$question]], JSON_THROW_ON_ERROR),
    'timeout' => 60,
    'ignore_errors' => true,
]]));

$donnees = $reponse === false ? null : json_decode($reponse, true);

if (! isset($donnees['embeddings'][0])) {
    fwrite(STDERR, "Ollama ne répond pas sur {$url} (ou le modèle n'est pas installé).\n");
    exit(1);
}

echo json_encode($donnees['embeddings'][0]);
