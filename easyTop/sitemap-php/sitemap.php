<?php

/* 

Ultima modifica 08/08/2024
Effettuata da: Davide

*/

$_SERVER['DOCUMENT_ROOT'] = 'D:\home\meglioinitalia.it\httpdocs';

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
//require_once $pathSysfile . "dashboard/dashboard_init.php";


define('SERVER_PATH', $_SERVER['DOCUMENT_ROOT'] . '\Pagine\\');


require_once $pathSysfile . 'dbConn.php';


$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);
$langsel = (isset($_GET["lang"]) && $_GET["lang"]) ? intval($_GET["lang"]) : $langPred;
$langstr = $l[$langsel];
$nomefile = "";

$categoriaCODNavPred = "001";
$domain = $CDSN;
$protocol = ($modHttps == 'True') ? 'https://www.' : 'http://www.';

$arrValoriItem = array(); // Valori tabella 5m_fatture
$arrItemId = array();
$arrUrlSet = array();
$arrValoriItemXml = array();

$query = "";

$joinSQL = "Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID";
$joinSQL = "(" . $joinSQL . ") LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID";
$joinSQL = " FROM Settore RIGHT JOIN (" . $joinSQL . ") ON Settore.SettoreID = Categoria.SettoreID";


// Pages
$query = "SELECT Pages.PageID, PageCod, Titolo_" . $langstr . ", URLRewrite_" . $langstr . ", DataMod, DataPubblicazione";


/* if ($langstr != $langPred)
    $query = $query . " , Titolo" . $langstrPred . ", URLRewrite" . $langstrPred; */

$query = $query . $joinSQL;
$query = $query . " WHERE Pages.ModuloID=1 AND LinkAlternativo='' AND visibile='1' AND Riservato='0' AND CategoriaCOD<>'" . $categoriaCODNavPred . "' AND SettoreVisibilita='1' AND CatVisibilita='1' AND Lang_" . $langstr . "='1' AND (DateDiff(Curdate(), Pages.DataMod)<3 OR DateDiff(Curdate(), Pages.DataPubblicazione)<3)";
$query = $query . " ORDER BY Pages.PageCod";


$res_query = $Db->php_Alder_getDbData($query);


if ($res_query && count($res_query) > 0) {
    foreach ($res_query as $row) {
        $arrValoriItem[$row["PageID"]] = $row;
        array_push($arrItemId, $row["PageID"]);
    }
}

$typeAttribute = "news"; // Da cambiare a seconda del tipo di pagina
$typeAttributeUrl = "http://www.google.com/schemas/sitemap-news/0.9"; // 


// Creazione contenuto file xml

$doc = new DOMDocument();

$xmlData =
    "<?xml version='1.0' encoding='UTF-8'?>
    <urlset xmlns='http://www.sitemaps.org/schemas/sitemap/0.9' xmlns:news='" . $typeAttributeUrl . "'>
    ";

foreach ($arrItemId as $fId) {

    // Loop per la pulizia di tutti i valori dell'array $arrValoriItem
    foreach ($arrValoriItem[$fId] as $key => $val) {
        $arrValoriItem[$fId][$key] = $Frm->php_Alder_MLGCleanXML($val);
    }

    $url = $Layout->creaLinkPages($arrValoriItem[$fId]['PageID'], $langstr, $arrValoriItem[$fId]['URLRewrite_' . $langstr]);
    echo $url . "<br>";
    //$url = $protocol . $CDSN . "/" . $strLang . "/" . "pages-" . $arrValoriItem[$fId]['PageID'] . "/" .  $arrValoriItem[$fId]['URLRewrite_' . $langstr];

    $name = "Turtle's AI";

    $dataPubblicazione = "";
    if ($arrValoriItem[$fId]["DataPubblicazione"] && $arrValoriItem[$fId]["DataPubblicazione"] != "")
        $dataPubblicazione = date_format(date_create($arrValoriItem[$fId]["DataPubblicazione"]), "Y-m-d"); // Formattare
    else if ($arrValoriItem[$fId]["DataMod"] && $arrValoriItem[$fId]["DataMod"] != "")
        $dataPubblicazione = date_format(date_create($arrValoriItem[$fId]["DataMod"]), "Y-m-d"); // Formattare


    $xmlData .=
        "<url>
            <loc>" . $url . "</loc>
            <news:news>
                <news:publication>
                    <news:name>" . $name . "</news:name>
                    <news:language>" . $strLang . "</news:language>
                </news:publication>
                <news:publication_date>$dataPubblicazione</news:publication_date>
                <news:title>" . $arrValoriItem[$fId]['Titolo_' . $langstr] . "</news:title>
            </news:news>
        </url>
        ";
}

$xmlData .= "</urlset>";


if ($langsel == $langPred)
    $nomeFile = 'sitemap_news.xml';
else if ($langsel != $langPred)
    $nomeFile = 'sitemap_news_' . $langstr . '.xml';


if (!file_exists(SERVER_PATH . $nomeFile)) {
    // Creo un file editabile con il flagx x+
    if (!fopen(SERVER_PATH . $nomeFile, "x+")) {
        die("Errore durante la creazione del file");
    } else {
        if (!file_put_contents(SERVER_PATH . $nomeFile, $xmlData)) {
            die("Errore durante la scrittura su file");
        }
    }
} else {
    if (!file_put_contents(SERVER_PATH . $nomeFile, $xmlData)) {
        die("Errore durante la scrittura su file");
    }
}

return http_response_code(200);
