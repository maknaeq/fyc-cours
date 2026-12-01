<?php

declare(strict_types=1);

/**
 * Les questions de référence de S2.3 : fourni, rien à écrire.
 *
 * Usage : php questions.php   (écrit le fichier questions.sql à côté du script)
 *
 * Chaque question est vectorisée avec le même modèle que les notes, puis rangée
 * dans une table `questions` avec la liste des notes qui y répondent. Le jeu a
 * été écrit à la main, en lisant les notes, avant de lancer la moindre
 * recherche. La sixième question n'a aucune note pertinente : elle sert à
 * observer ce que renvoie chaque recherche quand la réponse n'existe pas.
 */

const MODELE = 'embeddinggemma';

/** [numéro, question, identifiants des notes pertinentes] */
const QUESTIONS = [
    [1, "Qu'a-t-on décidé pour la base de données ?", [8]],
    [2, "Que faire quand quelqu'un supprime une note par erreur ?", [22, 16]],
    [3, 'Quand a-t-on le droit de mettre en production ?', [9, 23]],
    [4, "Comment demander l'accès aux données de production ?", [24, 1]],
    [5, 'Pourquoi les utilisateurs ne trouvent-ils pas leurs notes ?', [6, 10]],
    [6, "Quelle est la capitale de l'Australie ?", []],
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

$instructions = [
    'CREATE TABLE questions ('
    .' id integer PRIMARY KEY, texte text NOT NULL, pertinentes integer[] NOT NULL, embedding vector(768) NOT NULL);',
];

foreach (QUESTIONS as $rang => [$numero, $texte, $pertinentes]) {
    $instructions[] = sprintf(
        "INSERT INTO questions (id, texte, pertinentes, embedding) VALUES (%d, '%s', '{%s}', '%s');",
        $numero,
        str_replace("'", "''", $texte),
        implode(',', $pertinentes),
        json_encode($donnees['embeddings'][$rang]),
    );
}

file_put_contents(__DIR__.'/questions.sql', implode("\n", $instructions)."\n");

echo count(QUESTIONS)." questions écrites dans questions.sql\n";
