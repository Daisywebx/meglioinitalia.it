<?php

/**
 * Script per la pulizia automatica dei file obsoleti
 * Da configurare come operazione pianificata (Cron Job)
 */


// Visualizza errori solo per debug (disabilita in produzione)
error_reporting(E_ALL);
ini_set('display_errors', 1);

$_SERVER['DOCUMENT_ROOT'] = 'D:\home\istitutoidrografico.it\httpdocs';

require_once $_SERVER['DOCUMENT_ROOT'] . '\vendor\autoload.php'; // Classe per il logging

use App\Core\Testing\Logger;

$Logger = new Logger($_SERVER['DOCUMENT_ROOT'] . '/easyUp/logs/cronjobs/cleanups/');
// days indica il limite massimo di "anzianità" del file. Se l'ultima modifica al file è stata effettuata oltre quel limite, viene cancellato

// Regole per la pulizia
// name - nome 
$cleanUpPolicies = [
    [
        'name' => 'Log di sistema',
        'dir' => $_SERVER['DOCUMENT_ROOT'] . '/easyUp/logs/system/',
        'extensions' => '*',
        'days' => 30,
        'description' => 'Log di sistema'
    ],
    [
        'name' => 'Logs pulizia cartelle',
        'dir' => $_SERVER['DOCUMENT_ROOT'] . '/easyUp/logs/cronjobs/cleanups/',
        'extensions' => '*',
        'days' => 180,
        'description' => 'Log creati per tener traccia dei cronjob di pulizia delle cartelle.'
    ],
];

$Logger->info("--- Inizio Operazioni di Pulizia: " . date('Y-m-d H:i:s') . "---\n");

/* Pulizia delle cartelle */
foreach ($cleanUpPolicies as $p) {
    cleanDirectory($p, $Logger);
}

$Logger->info("--- Fine Operazioni di Pulizia ---");


function cleanDirectory($policy, Logger $Logger)
{
    $name = $policy['name'];
    $dir = $policy['dir'];
    $ext = $policy['extensions'];
    $days = $policy['days'];

    if (!is_dir($dir)) {
        $Logger->error("Nessuna cartella trovata per {$name} : {$dir}");
        return;
    }

    $threshold = time() - ($days * 24 * 60 * 60);
    $count = 0;

    // Supporta estensioni multiple se fornite come {jpg,png}
    $pattern = $dir . '*.' . $ext;
    $files = glob($pattern, GLOB_BRACE);

    foreach ($files as $file) {
        if (is_file($file)) {
            if (filemtime($file) < $threshold) {
                if (unlink($file)) {
                    $count++;
                }
            }
        }
    }

    $Logger->info("[OK] {$name}: rimossi {$count} file più vecchi di {$days} giorni.\n");
}
