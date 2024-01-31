<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';
require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\dbConn.php';

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Utility", "AldClCookie");

$key = 'user'; // Chiave di riferimento per il cookie

// Inizializzazione classi
$Cookie = new AldClCookie();

$domain = $cnfGeneral['vCDSN'];
$modHttps = $cnfGeneral['ModHttpsAttivo'];
$protocol = ($modHttps == 'True') ? 'https://www.' : 'http://www.';

$backPage = $_GET['bp'];
//$backPage = $protocol . $domain .  parse_url($_SERVER['REQUEST_URI'], PHP_URL_HOST) . $backPage;

// Inizializzazione lingua
$langPred = $cnfLangGeneral['LangPred'];
$selLanguage = (isset($_GET['lang'])) ? $_GET['lang'] : $langPred; // Lingua presa dalla lista


$tipoUtente = $Cookie->php_Alder_getCookieValue($key, "tipo");


$expires = 6 * 30 * 24 * 3600; // 6 mesi

if (!isset($_COOKIE[$key]) || $tipoUtente == 0) {

    $arrValuesCookie = array();

    // Valori del cookie riferiti alla $key
    $arrValuesCookie[$key]['nick'] = "null";
    $arrValuesCookie[$key]['img'] = "null";
    $arrValuesCookie[$key]['ID'] = "0";
    $arrValuesCookie[$key]['tipo'] = "0";
    $arrValuesCookie[$key]['cod'] = "null";
    $arrValuesCookie[$key]['lang'] = $selLanguage; // Temporaneo
    $arrValuesCookie[$key]['pdc'] = '0'; // Temporaneo

    // Da documentazione: Once the cookies have been set, they can be accessed on the next page load with the $_COOKIE array. La pagina DEVE essere ricaricata per ottenere i nuovi valori
    $Cookie->php_Alder_setNewCookie($arrValuesCookie, time() + $expires);
} else {
    // Aggiornare il cookie

    $newValuesArr = array();

    $newValuesArr['lang'] = $selLanguage;

    $Cookie->php_Alder_updateCookie($key, $newValuesArr, time() + $expires);
}

header("Location: $backPage");
