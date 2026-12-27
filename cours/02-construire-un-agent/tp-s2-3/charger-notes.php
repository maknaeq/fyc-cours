<?php

declare(strict_types=1);

/**
 * Charge les 26 notes de notes/ dans la table `notes` : fourni, rien à écrire.
 *
 * Usage : php charger-notes.php   (écrit le fichier notes.sql à côté du script)
 *
 * Chaque fichier commence par un en-tête (titre, projet, auteur, tags) entre
 * deux lignes « --- », puis le contenu en Markdown. L'identifiant d'une note est
 * le numéro qui préfixe le nom du fichier : 08-decision-postgresql.md donne
 * la note 8. Les questions de référence s'y réfèrent.
 */

/** @return list<array{id: int, titre: string, projet: string, tags: string, contenu: string}> */
function lireNotes(string $dossier): array
{
    $fichiers = glob($dossier.'/*.md') ?: [];
    sort($fichiers);

    return array_map(function (string $fichier): array {
        if (! preg_match('/\A---\n(.*?)\n---\n(.*)\z/s', str_replace("\r\n", "\n", (string) file_get_contents($fichier)), $parties)) {
            fwrite(STDERR, "En-tête manquant dans {$fichier}\n");
            exit(1);
        }

        $entete = [];

        foreach (explode("\n", $parties[1]) as $ligne) {
            [$cle, $valeur] = array_map('trim', explode(':', $ligne, 2));
            $entete[$cle] = $valeur;
        }

        return [
            'id' => (int) basename($fichier),
            'titre' => $entete['titre'],
            'projet' => $entete['projet'],
            'tags' => $entete['tags'] ?? '',
            'contenu' => trim($parties[2]),
        ];
    }, $fichiers);
}

/** Un texte entre apostrophes SQL : on double les apostrophes. */
function litteral(string $texte): string
{
    return "'".str_replace("'", "''", $texte)."'";
}

$instructions = [];

foreach (lireNotes(__DIR__.'/notes') as $note) {
    $instructions[] = sprintf(
        "INSERT INTO notes (id, title, content, tags, project_id) VALUES (%d, %s, %s, %s, (SELECT id FROM projects WHERE name = %s));",
        $note['id'],
        litteral($note['titre']),
        litteral($note['contenu']),
        litteral($note['tags']),
        litteral($note['projet']),
    );
}

file_put_contents(__DIR__.'/notes.sql', implode("\n", $instructions)."\n");

echo count($instructions)." notes écrites dans notes.sql\n";
