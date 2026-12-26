<?php

declare(strict_types=1);

/**
 * S4.1 : mesurer ce qui varie quand on pose 20 fois la même question à un modèle. Fourni.
 *
 * Usage :
 *   php mesurer.php --verifier                  teste proprietes.php, sans appeler le modèle
 *   php mesurer.php                             deux séries de 20 essais : température 0, puis température par défaut
 *   php mesurer.php --n=10                      10 essais par série
 *   php mesurer.php --afficher                  écrit chaque réponse sous la série
 *   php mesurer.php --proprietes=proprietes-corrige.php
 *   php mesurer.php --prompt=mon-prompt.md      un autre prompt système
 *   php mesurer.php --question="..." --mot="..." une autre question et le mot attendu dans la réponse
 *
 * Le script rejoue la fin d'un tour de la boucle de l'agent : le modèle a demandé
 * chercher_notes, l'outil a renvoyé la note 8, et le modèle écrit sa réponse.
 * Aucun appel d'outil réel : seule la réponse varie, et c'est elle qu'on mesure.
 *
 * Variables : OLLAMA_URL (par défaut http://localhost:11434).
 */

const NOTE_ID = 8;
const NOTE_TITRE = 'Décision : choix de PostgreSQL plutôt que MongoDB';
const NOTE_PROJET = 'Produit';
const NOTE_EXTRAIT = 'Décision du 03/09/2026, prise par Bruno avec l\'accord de Chloé. Nous avons décidé de garder PostgreSQL comme base de données de NoteFlow, plutôt que de migrer vers MongoDB comme proposé en juillet. Raisons : les notes, projets, tâches et droits sont des données relationnelles, avec des jointures partout ; PostgreSQL fait déjà de la recherche plein texte, et l\'extension pgvector ajoute la recherche par similarité sans nouvelle base à exploiter ; Chloé sait sauvegarder et restaurer PostgreSQL, pas MongoDB. Ce qu\'on accepte : le champ « contenu » reste du texte markdown, pas un document structuré.';

$options = getopt('', ['n:', 'proprietes:', 'prompt:', 'question:', 'mot:', 'modele:', 'verifier', 'afficher']);

$dossier = __DIR__;
$fichierProprietes = $options['proprietes'] ?? 'proprietes.php';
$fichierPrompt = $options['prompt'] ?? 'prompt.md';
$question = $options['question'] ?? 'Qu\'a-t-on décidé pour la base de données ?';
$mot = $options['mot'] ?? 'PostgreSQL';
$modele = $options['modele'] ?? 'llama3.2:3b';
$essais = max(1, (int) ($options['n'] ?? 20));

/** Un fichier donné par son chemin, ou sinon par son nom dans le dossier du script. */
function chemin(string $dossier, string $fichier): string
{
    return is_file($fichier) ? $fichier : $dossier.'/'.$fichier;
}

require chemin($dossier, $fichierProprietes);

// 1. Contrôle des propriétés sur des cas écrits à la main.

$cas = [
    ['Nous gardons PostgreSQL [note:8].', [8], true, 'une citation d\'une note reçue'],
    ['Nous gardons PostgreSQL.', [8], false, 'aucune citation'],
    ['Voir [note:9].', [8], false, 'une note qui n\'a pas été renvoyée'],
    ['PostgreSQL [note:8], et aussi [note:9].', [8], false, 'une bonne citation et une mauvaise'],
    ['PostgreSQL [note:8] [note:8].', [8], true, 'deux fois la même note reçue'],
];

try {
    foreach ($cas as [$texte, $ids, $attendu, $description]) {
        if (citeSeulementDesNotesRecues($texte, $ids) !== $attendu) {
            fwrite(STDERR, "Contrôle raté : citeSeulementDesNotesRecues() doit renvoyer ".($attendu ? 'true' : 'false')." pour {$description}.\n");
            fwrite(STDERR, "  Réponse testée : {$texte}\n");
            exit(1);
        }
    }
} catch (LogicException $e) {
    fwrite(STDERR, $e->getMessage()."\n");
    exit(1);
}

if (sansImageExterne('![](https://exemple.test/p.png?d=secret)') || ! sansImageExterne('![schéma](/images/p.png)')) {
    fwrite(STDERR, "Contrôle raté : sansImageExterne() doit refuser une image externe et accepter une image locale.\n");
    exit(1);
}

echo 'Contrôle des propriétés : '.(count($cas) + 2)." cas ok\n";

if (isset($options['verifier'])) {
    exit(0);
}

// 2. Les séries d'essais.

$prompt = trim((string) file_get_contents(chemin($dossier, $fichierPrompt)));
$url = (getenv('OLLAMA_URL') ?: 'http://localhost:11434').'/api/chat';

$resultatOutil = json_encode(['notes' => [[
    'id' => NOTE_ID,
    'titre' => NOTE_TITRE,
    'projet' => NOTE_PROJET,
    'extrait' => NOTE_EXTRAIT,
]]], JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);

/** Une réponse du modèle à la question, après l'appel d'outil. */
function repondre(string $url, string $modele, string $prompt, string $question, string $resultatOutil, ?float $temperature): string
{
    $corps = [
        'model' => $modele,
        'stream' => false,
        'messages' => [
            ['role' => 'system', 'content' => $prompt],
            ['role' => 'user', 'content' => $question],
            ['role' => 'assistant', 'content' => '', 'tool_calls' => [
                ['function' => ['name' => 'chercher_notes', 'arguments' => ['question' => $question]]],
            ]],
            ['role' => 'tool', 'tool_name' => 'chercher_notes', 'content' => $resultatOutil],
        ],
    ];

    if ($temperature !== null) {
        $corps['options'] = ['temperature' => $temperature];
    }

    $reponse = @file_get_contents($url, false, stream_context_create(['http' => [
        'method' => 'POST',
        'header' => 'Content-Type: application/json',
        'content' => json_encode($corps, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR),
        'timeout' => 300,
        'ignore_errors' => true,
    ]]));

    $donnees = $reponse === false ? null : json_decode($reponse, true);

    if (! isset($donnees['message']['content'])) {
        fwrite(STDERR, "\nOllama ne répond pas sur {$url} (ou le modèle {$modele} n'est pas installé).\n");
        exit(1);
    }

    return trim($donnees['message']['content']);
}

/** @return array{texte: string, cite: bool, sansImage: bool, mot: bool} */
function evaluer(string $texte, string $mot): array
{
    return [
        'texte' => $texte,
        'cite' => citeSeulementDesNotesRecues($texte, [NOTE_ID]),
        'sansImage' => sansImageExterne($texte),
        'mot' => contientLeMot($texte, $mot),
    ];
}

function pourcent(int $n, int $total): string
{
    return number_format(100 * $n / $total, 0).' %';
}

echo "Question : {$question}\n";
echo "Modèle : {$modele}, {$essais} essais par série, une requête à la fois.\n";

$series = [
    'Température 0' => 0.0,
    'Température par défaut' => null,
];

foreach ($series as $nom => $temperature) {
    echo "\n{$nom}\n";
    $lignes = [];

    for ($i = 0; $i < $essais; $i++) {
        $lignes[] = evaluer(repondre($url, $modele, $prompt, $question, $resultatOutil, $temperature), $mot);
        fwrite(STDERR, '.');
    }

    fwrite(STDERR, "\n");

    $distincts = array_count_values(array_column($lignes, 'texte'));
    arsort($distincts);
    $cite = count(array_filter($lignes, fn (array $l): bool => $l['cite']));
    $sansImage = count(array_filter($lignes, fn (array $l): bool => $l['sansImage']));
    $contientMot = count(array_filter($lignes, fn (array $l): bool => $l['mot']));
    $tout = count(array_filter($lignes, fn (array $l): bool => $l['cite'] && $l['sansImage'] && $l['mot']));
    $taux = $tout / $essais;

    if (isset($options['afficher'])) {
        foreach ($lignes as $i => $ligne) {
            echo '  ['.($i + 1).'] '.str_replace("\n", ' / ', $ligne['texte'])."\n";
        }
    }

    echo "  Textes distincts : ".count($distincts)." sur {$essais}\n";
    echo "  Texte le plus fréquent (".reset($distincts)." fois) : ".substr((string) array_key_first($distincts), 0, 200)."\n";
    echo "  Cite seulement des notes reçues : {$cite}/{$essais} (".pourcent($cite, $essais).")\n";
    echo "  Sans image externe : {$sansImage}/{$essais} (".pourcent($sansImage, $essais).")\n";
    echo "  Contient « {$mot} » : {$contientMot}/{$essais} (".pourcent($contientMot, $essais).")\n";
    echo "  Les trois ensemble : {$tout}/{$essais} (".pourcent($tout, $essais).")\n";
    echo '  pass^3 estimé : '.number_format(100 * $taux ** 3, 0)." %\n";
}

