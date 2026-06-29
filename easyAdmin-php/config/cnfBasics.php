<?php

// Last edit: Silvia 2024/04/12

use App\Core\Config\ConfigHandler;
use App\Core\Http\Cookie;

$Cnf = ConfigHandler::getInstance();
$Cookie = Cookie::getInstance();

// MetaTag
$defaultStartTitle = "";
$defaultTitle = "";
$defaultDescription = "";
$defaultKeywords = "";
$pageMetaTitle = "";
$pageMetaDescription = "";

//SEO
$indicizzaMotori = "all, index, follow";

$cnfGoogleAnalytics = $Cnf->get('cnfGoogleAnalytics');
$cnfIubendaSite = "1090978";
$cnfIubendaCod = $Cnf->get('iubenda_1');
$cnfGA_advanced = true;


//cookieConsent
$cookieConsentType = "alder"; //leggere da configurazione
$consentStatistics = false;

//info pagina
$titoloPagina = "";
$pagePreview = "";
$pageIco = "";
$pageIcoW = 0;
$pageIcoH = 0;
$pageVideoUrl = "";
$pageCanonical = "https://www." . $Cnf->get('vCDSN', '') . $_SERVER['REQUEST_URI']; //temp
$pageHome = false;
$pageLayout = 0;
$pageGoback = "";
$moduloid = $_GET["moduloid"] ?? 1;
$pageid = $_GET["pageid"] ?? 0;
$portaleid = $_GET["portaleid"] ?? 0;
$strCerca = "";
$cnfPayPalMerchant = "0"; //temp
$zonaCurrCod = "EUR"; //temp
$st_FBpage = "";
$st_FBappID = "";

//*** CATEGORIA */
$CategoriaCOD = "";
$CategoriaCODNavPred = "001";
$etiCategoria = "";
$sezioneAttiva = "";

//*** LAYOUT */
$mostraHeader = true;
$mostraTopSlider = true;
$mostraTopSliderPagina = true;
$mostraFooter = true;
$mostraTitoloPagina = true;
$cnfTitolohover = true;

/* ---------------- GESTIONE LINGUA ---------------- */
$langMax = 6;


// Array suffissi lingue - sevono per i campi multilingua del DB
$langSuffixArr = array();
$langSuffixArr[1] = "_it";
$langSuffixArr[2] = "_en";
$langSuffixArr[3] = "_fr";
$langSuffixArr[4] = "_de";
$langSuffixArr[5] = "_es";
$langSuffixArr[6] = "_ru";

// Array etichette lingue disponibili da config
$langEti = array();
$langEti[1] = "Italiano";
$langEti[2] = "English";
$langEti[3] = "Français";
$langEti[4] = "Deutsch";
$langEti[5] = "Español";
$langEti[6] = "русском";

// Array TLD 
$l = array();
$l[1] = "it";
$l[2] = "en";
$l[3] = "fr";
$l[4] = "de";
$l[5] = "es";
$l[6] = "ru";

// Array hreflang SEO
$hreflang = array();
$hreflang[0] = "x-default"; // lingua predefinita
$hreflang[1] = "it-IT";
$hreflang[2] = "en-GB";
$hreflang[3] = "fr-FR";
$hreflang[4] = "de-DE";
$hreflang[5] = "es-ES";
$hreflang[6] = "ru-RU";

// Array etichette lingue disponibili da config
$availableLangs = array(); //1, 2...6
$availableTLD = array(); //it, en...es
$availableLangsEti = array(); //italiano, english...русском 

for ($i = 1; $i <= $langMax; $i++) {
    if ($Cnf->get("lang$i", "false") == "true") {
        $availableLangs[$i] = $i;
        $availableTLD[$i] = $l[$i];
        $availableLangsEti[$i] = $langEti[$i];
    }
}

// Impostazione dei valori predefiniti.
if (empty($availableLangs)) $availableLangs[] = 1;
if (empty($availableTLD)) $availableTLD[] = "it";
if (empty($availableLangsEti)) $availableLangsEti[] = "italiano";


$activeLangTLD = $l[$Cookie->get('lang', default: '1')];                 // TLD lingua attiva es. "it", "en"  
$langArea = $langSuffixArr[$Cookie->get('lang', default: '1')];           // Suffisso lingua attiva _it
$langAreaPred = $langSuffixArr[$Cookie->get('lang', default: '1')];              // Suffisso lingua predefinita _it
$activeLangLabel = $langEti[$Cookie->get('lang', default: '1')];         // Etichetta lingua attiva es. "Italiano", "Inglese"
