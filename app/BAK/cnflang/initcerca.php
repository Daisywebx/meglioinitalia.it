<?php

require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php');
require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\dbConn.php');

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Utility", "AldClDb");

$db = new AldClDb($conn);

$boolFiltro = json_decode($_POST["boolFiltro"]); // Distinguo tra inizializzazione e filtro ricerca
$arrObjLiveList = array();

// Per paginazione
$queryTotale = "SELECT COUNT(*) as totale FROM cnflang";

$currPage = 1;
$cerca = "";
$moduloID = 0;
$Lang = 0;

if (isset($_POST['searchTerm']) && $_POST['searchTerm'] != "") $cerca = $_POST['searchTerm'];
if (isset($_POST['pag']) && $_POST['pag'] != "") $currPage = $_POST['pag'];
if (isset($_POST['moduloid']) && $_POST['moduloid'] != "") $moduloID = intval($_POST['moduloid']);
if (isset($_POST['lang']) && $_POST['lang'] != "") $Lang = intval($_POST['lang']);


// ------------------------------
$arrValori = array();
$arrValoriCerca = array();
$arrValoriModuloLang = array();

if ($cerca != "") {
    $arrValoriCerca["chiave"] = $cerca;
    $arrValoriCerca["valore"] = $cerca;
}
if ($Lang != 0)
    $arrValoriModuloLang["Lang"] = $Lang;

if ($moduloID != 0)
    $arrValoriModuloLang["moduloID"] = $moduloID;


$filterCerca = "";
$filterModuloLang = "";

if (sizeof($arrValoriCerca) > 0) {
    $filterCerca = "(";

    foreach ($arrValoriCerca as $key => $valore) {
        $filterCerca .= "`$key` LIKE '%" . $valore . "%'";
        if ($index < sizeof($arrValoriCerca) - 1) {
            $filterCerca .= " OR ";
        }

        $index++;
    }

    $filterCerca .= ")";
}


if (sizeof($arrValoriModuloLang) > 0) {
    if (sizeof($arrValoriCerca) > 0)
        $filterModuloLang .= " AND (";
    else $filterModuloLang .= " (";

    $index = 0;

    foreach ($arrValoriModuloLang as $key => $valore) {

        $filterModuloLang .= "`$key` = $valore";
        if ($index < sizeof($arrValoriModuloLang) - 1) {
            $filterModuloLang .= " AND ";
        }

        $index++;
    }

    $filterModuloLang .= ")";
}


if (sizeof($arrValoriCerca) > 0 || sizeof($arrValoriModuloLang) > 0) {
    $filter = " WHERE " . $filter . $filterCerca . $filterModuloLang . "";

    $queryTotale .= $filter;
}


// ------------------------------

$totale = $db->php_Alder_getDbData($queryTotale)[0]['totale'];

$limit = 10;

$limit = (($totale < $limit) ? $totale : $limit); // Limite di elementi visualizzabili per pagina

if (isset($currPage) && $currPage > 0) {
    $limit_text = (($currPage - 1) * $limit) . "," . $limit;
} else {
    $limit_text = $limit;
}
$num_pagine = ceil($totale / $limit); //arrotonda


$queryRes = "SELECT * FROM cnflang ORDER BY chiave, Lang ASC LIMIT $limit_text";


if ($boolFiltro == true) {
    $queryRes = "SELECT * FROM cnflang $filter ORDER BY chiave, Lang ASC LIMIT $limit_text";
}

//echo $queryRes;

$result = $db->php_Alder_getDbData($queryRes);

if ($result) {
    foreach ($result as $item) {
        $objectLiveList = (object) [
            'ID' => $item['ID'],
            'chiave' => $item['chiave'],
            'valore' => $item['valore'],
            'moduloID' => $item['moduloID'],
            'Lang' => $item['Lang'],
            'numPagine' => $num_pagine
        ];
        array_push($arrObjLiveList, $objectLiveList);
    }
}

$objLiveList = (object) [
    'Lista' => $arrObjLiveList,
];


$data = json_encode($objLiveList);

echo $data;
