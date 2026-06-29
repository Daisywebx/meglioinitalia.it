<?php

require_once $_SERVER["DOCUMENT_ROOT"] . '\easyAdmin-php\init.php';

use App\Core\Db\DatabaseManager;
use Magazzino\GestioneGiacenze;
use App\Core\Http\Request;

$backPage = '/easyAdmin-php/admin/magazzino/gestione-giacenze';

$Db = DatabaseManager::getInstance();
$GestioneGiacenze = new GestioneGiacenze($Db);

$prodid = Request::post("prodid"); // Singolo ProdottoID per eliminazione oppure aggiornamento di ProdGiacenzaMag in catprodotti

$qtaGiacenzaUpd = (int) Request::post("qtaGiacenzaUpd", 0);
$qtaRiservaUpd = (int) Request::post("qtaRiservaUpd", 0);
$qtaScortaMinUpd = (int) Request::post("qtaScortaMinUpd", 0);

if ($GestioneGiacenze->updateProdotto(
    prodId: $prodid,
    giacenza: $qtaGiacenzaUpd,
    scorta: $qtaScortaMinUpd,
    riserva: $qtaRiservaUpd
) == true) {
    $_SESSION['update_giacenza_mag']['success'] = "Aggiornamento avvenuto correttamente";
} else $_SESSION['update_giacenza_mag']['error'] = "Errore durante l'aggiornamento";

header("location:" . $backPage);
