<?

use App\Core\Config\ConfigHandler;

$Cnf = ConfigHandler::getInstance();

//// Questo file va incluso in tutti i file del Pannello di Controllo dopo init.php
if($utenteTipo < 50){
    header("location: /entra");
    die();
}
//var ambiente
$etiSupporto = "Supporto";
$etiPdc = "Pannello di controllo";
$modHome = "#";
$modTitolo = "Sezione";
$TitoloPagina = "TitoloPagina";
$pageMetaTitle = $Cnf->get('vCDSN') . " ". $etiPdc .": ". $TitoloPagina;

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
$cnfAdminStileGriglia = "container-fluid";	// container container-fluid
$cssBodyClass = "d-flex flex-column h-100";
$cnfJsAdvFormLib = true;

$moduloid = 100;        //predefinito x dashboard