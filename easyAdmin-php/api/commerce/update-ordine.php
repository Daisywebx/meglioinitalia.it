<?php

require_once $_SERVER["DOCUMENT_ROOT"] . '/easyAdmin-php/api/config.php';

use App\Core\Db\DatabaseManager;
use App\Commerce\CalcoliCommerce;
use App\Commerce\Ordine;
use App\Commerce\GestioneProdotti;

$Db = DatabaseManager::getInstance();

$json = file_get_contents('php://input'); // Recupera il contenuto JSON grezzo
$data = json_decode($json, true); // Decodifica in un array associativo

$ordineId = $data['ordineid'];
$action = $data['action'];

$Ordine = new Ordine($Db); // Classe per la gestione degli ordini
$GestioneProdotti = new GestioneProdotti($Db); // Classe per la gestione degli ordini

$Ordine->load($ordineId);

switch ($action):

    case 'update-comordinerighe':

        $prodottoId = $data['prodid'];

        if ($Ordine->updateRiga($GestioneProdotti, $prodottoId, $data) === true) {
            $Api->sendResponse(200, "Riga aggiornata correttamente");
        } else {
            $Api->sendResponse(400, "Errore durante la richiesta");
        }
        break;

    case 'update-comordine':

        /* $Ordine->update($GestioneProdotti, $data); */

        break;

    default:
        break;

endswitch;
