<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';

use App\Core\Config\ConfigHandler;
use App\Core\Http\Request;
use App\Core\Db\DatabaseManager;

$Db = DatabaseManager::getInstance(); // Default = principale
$Cnf = ConfigHandler::getInstance();

$fileTbl = Request::get('f', "cnfLang"); // cnfSito, cnfLayout, cnfLang
$langSel = Request::get('l', 1);
$backPage = Request::get('back', '');

if ($fileTbl == "cnfLang") {
    $fileNome = $fileTbl . $langSel . ".php";
} else {
    $fileNome = $fileTbl . ".php";
}

if ($Cnf->fetchConfValues($Db, $fileTbl, $langSel) === true) {
    echo "<p>Aggiornamento del file <strong>$fileNome</strong> eseguito</p>";
    if (isset($backPage) && $backPage != "") $backPage = $backPage . "?res=1";
} else {
    echo "<p>Siamo spiacenti: si è generato un errore nella creazione del file: $fileNome</p>";
    if (isset($backPage) && $backPage != "") $backPage = $backPage . "?res=0";
}

// require_once PATH_SYS_FILE . "dashboard/dashboard_init.php"; // Inizializzo la dashboard dopo aver inizializzato il file di configurazione (evito problemi di etichette non trovate)

if (isset($backPage) && $backPage != "") header("location: $backPage");
