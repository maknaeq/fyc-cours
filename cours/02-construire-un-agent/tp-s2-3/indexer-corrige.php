<?php

declare(strict_types=1);

/**
 * Indexation des notes de NoteFlow, sans SDK (S2.3).
 *
 * Pour chaque note : on choisit le texte à vectoriser, on demande son vecteur
 * à Ollama, on écrit l'instruction SQL qui le range dans pgvector.
 *
 * Usage : php indexer-corrige.php   (écrit le fichier embeddings.sql à côté du script)
 *
 * Les notes font moins de 700 caractères : un vecteur par note suffit. Des
 * notes longues se découperaient en morceaux, avec une ligne par morceau.
 */

const MODELE = 'embeddinggemma';
const DIMENSIONS = 768;

/** @return list<array{id: int, titre: string, contenu: string}> */
function lireNotes(string $dossier): array
{
    $fichiers = glob($dossier.'/*.md') ?: [];
    sort($fichiers);

    return array_map(function (string $fichier): array {
        preg_match('/\A---\ntitre: (.*?)\n.*?\n---\n(.*)\z/s', str_replace("\r\n", "\n", (string) file_get_contents($fichier)), $parties);

        return ['id' => (int) basename($fichier), 'titre' => $parties[1], 'contenu' => trim($parties[2])];
    }, $fichiers);
}

/** Étape 1 : le texte donné au modèle. Le titre porte souvent le sens : on le garde en tête. */
function texteAIndexer(array $note): string
{
    return $note['titre']."\n\n".$note['contenu'];
}

/**
 * Étape 2 : un appel à Ollama pour tous les textes (POST /api/embed).
 *
 * @param  list<string>  $textes
 * @return list<list<float>> un vecteur par texte, dans le même ordre
 */
function vectoriser(array $textes): array
{
    $url = (getenv('OLLAMA_URL') ?: 'http://localhost:11434').'/api/embed';

    $reponse = @file_get_contents($url, false, stream_context_create(['http' => [
        'method' => 'POST',
        'header' => 'Content-Type: application/json',
        'content' => json_encode(['model' => MODELE, 'input' => $textes], JSON_THROW_ON_ERROR),
        'timeout' => 120,
        'ignore_errors' => true,
    ]]));

    if ($reponse === false) {
        fwrite(STDERR, "Ollama ne répond pas sur {$url}. Est-il lancé (ollama serve) ?\n");
        exit(1);
    }

    $donnees = json_decode($reponse, true);

    if (! isset($donnees['embeddings'])) {
        fwrite(STDERR, 'Réponse inattendue : '.$reponse."\n");
        exit(1);
    }

    return $donnees['embeddings'];
}

/**
 * Étape 3 : l'instruction SQL qui range un vecteur. pgvector lit le texte
 * « [0.1,0.2,...] », que json_encode produit tel quel.
 *
 * @param  list<float>  $vecteur
 */
function ligneSql(int $id, array $vecteur): string
{
    return sprintf(
        "INSERT INTO note_embeddings (note_id, model, embedding) VALUES (%d, '%s', '%s');",
        $id,
        MODELE,
        json_encode($vecteur),
    );
}

// --- Programme principal : fourni -------------------------------------------

try {
    $notes = lireNotes(__DIR__.'/notes');
    $vecteurs = vectoriser(array_map(texteAIndexer(...), $notes));
} catch (RuntimeException $erreur) {
    // Une étape du squelette pas encore écrite, ou Ollama injoignable : message sur STDERR, rien n'est écrit.
    fwrite(STDERR, $erreur->getMessage()."\n");
    exit(1);
}

$instructions = [];

foreach ($notes as $rang => $note) {
    if (count($vecteurs[$rang]) !== DIMENSIONS) {
        fwrite(STDERR, sprintf("Note %d : %d nombres reçus, la colonne en attend %d.\n", $note['id'], count($vecteurs[$rang]), DIMENSIONS));
        exit(1);
    }

    $instructions[] = ligneSql($note['id'], $vecteurs[$rang]);
}

file_put_contents(__DIR__.'/embeddings.sql', implode("\n", $instructions)."\n");

echo sprintf("%d notes vectorisées avec %s, écrites dans embeddings.sql\n", count($notes), MODELE);
