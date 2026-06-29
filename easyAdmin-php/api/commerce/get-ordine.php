<?php

require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/api/config.php';

use App\Core\Db\DatabaseManager;
use App\Commerce\Ordine;
use App\Commerce\GestioneProdotti;

$Db = DatabaseManager::getInstance();

$ordineId = (int) $_POST['ordineid'] ?? null;

$Ordine = new Ordine($Db); // Classe per la gestione degli ordini
$GestioneProdotti = new GestioneProdotti($Db);

$ordine = $Ordine->load($ordineId);

$Api->sendResponse(200, ["ordine" => [
    'testata' => $ordine->datiOrdine,
    'righe' => $ordine->righeOrdine,
    'prodotti' => $ordine->prodottiOrdine
]]);
