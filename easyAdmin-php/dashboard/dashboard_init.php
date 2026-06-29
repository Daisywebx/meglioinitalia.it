<?

use App\Core\Config\ConfigHandler;
use App\View\Components\BreadCrumbs;
use App\Core\Http\Cookie;

$Cookie = Cookie::getInstance();
$Cnf = ConfigHandler::getInstance();
$breadCrumbs = new BreadCrumbs(['Pannello di Controllo' => '/easyAdmin/index.asp']);

//// Questo file va incluso in tutti i file del Pannello di Controllo dopo init.php
if ($Cookie->get("tipo", 0) < 50) {
    header("location: /entra");
}

// Array dei moduli
$arrModuloNome = array(
    1 => "easyPAGES",
    2 => "easySTORE",
    3 => "easyPORTAL",
    4 => "easyGALLERY",
    5 => "easyUSERS",
    6 => "easyEVENTS",
    7 => "easyREPORTS",
    8 => "easyMAP",
    9 => "easyMagazine/Blog",
    10 => "easyCRM"
);

//var ambiente
$etiSupporto = "Supporto";
$etiPdc = "Pannello di controllo";
$modHome = "#";
$modTitolo = "Sezione";
$TitoloPagina = "TitoloPagina";
$pageMetaTitle = $Cnf->get('vCDSN') . " " . $etiPdc . ": " . $TitoloPagina;

//percorsi
$pathTemplate = $_SERVER['DOCUMENT_ROOT'] . "/easyAdmin-php/dashboard/";

//template
/* LAYOUT DASHBOARD */
// ''*** BOOTSTAP 5 GRID - non cancellare
// ''col- Phones (<576px)
// ''col-sm- iPad(≥576px)
// ''col-md- Desktop (≥768px)
// ''col-lg- (≥992px)
// ''col-xl- (≥1200px)
// ''col-xxl- (≥1400px)
$cnfAdminStileGriglia = "container-fluid";    // container container-fluid
$cssBodyClass = "d-flex flex-column h-100";
$cnfJsAdvFormLib = true;
