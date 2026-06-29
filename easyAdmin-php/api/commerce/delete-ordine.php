<?php

require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/api/config.php';

use App\Core\Db\DatabaseManager;
use App\Commerce\Ordine;
use App\Commerce\GestioneProdotti;

$Db = DatabaseManager::getInstance();

$ordineId = (int) $_POST['ordineid'] ?? null;

$Ordine = new Ordine($Db); // Classe per la gestione degli ordini
$GestioneProdotti = new GestioneProdotti($Db);

if($Ordine->delete($GestioneProdotti) === true) {
    $Api->sendResponse(200, "Ordine eliminato correttamente");
} else {
    $Api->sendResponse(400, "Errore durante la richiesta");
}
