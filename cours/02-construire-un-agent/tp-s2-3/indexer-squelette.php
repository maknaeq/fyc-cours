<?php

declare(strict_types=1);

/**
 * Indexation des notes de NoteFlow, sans SDK (S2.3).
 *
 * Pour chaque note : on choisit le texte à vectoriser, on demande son vecteur
 * à Ollama, on écrit l'instruction SQL qui le range dans pgvector.
 *
 * Usage : php indexer-squelette.php   (écrit le fichier embeddings.sql à côté du script)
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

// --- À écrire : trois étapes -------------------------------------------------

/**
 * Étape 1 : le texte donné au modèle pour une note.
 *
 * Question à vous poser : que vectorise-t-on, le contenu seul, ou autre chose ?
 * Le titre d'une note de décision contient souvent l'essentiel.
 *
 * @param  array{id: int, titre: string, contenu: string}  $note
 */
function texteAIndexer(array $note): string
{
    // TODO 1
    throw new RuntimeException('Étape 1 à écrire.');
}

/**
 * Étape 2 : demander les vecteurs à Ollama, en un seul appel.
 *
 * - URL : getenv('OLLAMA_URL') ou http://localhost:11434, puis /api/embed
 * - Corps JSON : {"model": MODELE, "input": [ ...les textes... ]}
 * - La réponse contient `embeddings` : une liste de 768 nombres par texte,
 *   dans le même ordre que `input`.
 * - Si Ollama ne répond pas, affichez un message utile sur STDERR et sortez.
 *
 * Indice : file_get_contents() avec stream_context_create(['http' => [...]])
 * suffit, sans bibliothèque.
 *
 * @param  list<string>  $textes
 * @return list<list<float>>
 */
function vectoriser(array $textes): array
{
    // TODO 2
    throw new RuntimeException('Étape 2 à écrire.');
}

/**
 * Étape 3 : l'instruction SQL qui range le vecteur d'une note dans
 * note_embeddings (note_id, model, embedding).
 *
 * pgvector lit un vecteur écrit « [0.1,0.2,0.3] » entre apostrophes.
 *
 * @param  list<float>  $vecteur
 */
function ligneSql(int $id, array $vecteur): string
{
    // TODO 3
    throw new RuntimeException('Étape 3 à écrire.');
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
