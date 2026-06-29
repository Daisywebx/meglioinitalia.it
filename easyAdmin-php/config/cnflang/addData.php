<?php

require_once($_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php');
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Config\ConfigHandler;
use App\Core\Db\DatabaseManager;
use App\Core\Http\Request;

$Db = DatabaseManager::getInstance();
$Cnf = ConfigHandler::getInstance();

if (isset($_POST['submit'])) {

    $chiave = Request::post('chiave');
    $valore = Request::post('valore');
    $moduloSel = Request::post('moduloid') ?? 1;
    $lang = Request::post('lang', $Cnf->get('LangPred', '1'));

    if ($chiave !== "" && $valore !== "") {

        $sql = "REPLACE INTO cnflang (`chiave`, `valore`, `moduloID`, `Lang`)
                VALUES (:chiave, :valore, :moduloid, :lang)";

        $rowsAffected = $Db->execute($sql, [
            ':chiave'   => $chiave,
            ':valore'   => $valore,
            ':moduloid' => $moduloSel,
            ':lang'     => $lang
        ]);

        if ($rowsAffected > 0) {
            if ($Cnf->fetchConfValues($Db, "cnfLang", $lang)) {
                header("location: /easyAdmin-php/config/cnflang/index.php");
                exit;
            } else {
                echo "Errore - termine non aggiunto";
            }
        } else {
            echo "Si è verificato un errore.";
        }

    } else {
        echo "E' necessario compilare tutti i campi obbligatori";
    }
}
