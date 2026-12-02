<?php

declare(strict_types=1);

/**
 * Les trois questions de la vidéo S2.3, hors exercice 3 : à lancer avant de tourner.
 *
 * Usage : php questions-video.php   (écrit le fichier questions-video.sql à côté du script)
 *
 * Même principe que questions.php du TP : chaque question est vectorisée avec
 * le modèle des notes, puis rangée dans la table `questions` (numéros 7 à 9,
 * les numéros 1 à 6 sont ceux de l'exercice) avec les notes qui y répondent.
 * Les notes attendues ont été écrites en lisant les notes, avant de lancer la
 * moindre recherche sur ces questions.
 */

const MODELE = 'embeddinggemma';

/** [numéro, question, identifiants des notes pertinentes] */
const QUESTIONS = [
    [7, "Pourquoi l'export PDF est-il reporté ?", [11, 18]],
    [8, 'Comment éviter les doublons quand le client renvoie une note ?', [19, 17]],
    [9, 'Peut-on lire une note sans avoir de compte ?', [13, 25]],
];

$url = (getenv('OLLAMA_URL') ?: 'http://localhost:11434').'/api/embed';

$reponse = @file_get_contents($url, false, stream_context_create(['http' => [
    'method' => 'POST',
    'header' => 'Content-Type: application/json',
    'content' => json_encode(['model' => MODELE, 'input' => array_column(QUESTIONS, 1)], JSON_THROW_ON_ERROR),
    'timeout' => 60,
    'ignore_errors' => true,
]]));

$donnees = $reponse === false ? null : json_decode($reponse, true);

if (! isset($donnees['embeddings']) || count($donnees['embeddings']) !== count(QUESTIONS)) {
    fwrite(STDERR, "Ollama ne répond pas sur {$url} (ou le modèle n'est pas installé).\n");
    exit(1);
}

$instructions = ['DELETE FROM questions WHERE id >= 7;'];

foreach (QUESTIONS as $rang => [$numero, $texte, $pertinentes]) {
    $instructions[] = sprintf(
        "INSERT INTO questions (id, texte, pertinentes, embedding) VALUES (%d, '%s', '{%s}', '%s');",
        $numero,
        str_replace("'", "''", $texte),
        implode(',', $pertinentes),
        json_encode($donnees['embeddings'][$rang]),
    );
}

file_put_contents(__DIR__.'/questions-video.sql', implode("\n", $instructions)."\n");

echo count(QUESTIONS)." questions écrites dans questions-video.sql\n";
