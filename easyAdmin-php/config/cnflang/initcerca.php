<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';

use App\Core\Db\DatabaseManager;

$Db = DatabaseManager::getInstance();

$currPage = 1;
$cerca = "";
$moduloid = 1;
$lang = 1;
$filterCerca = "";
$filterModulolang = "";
$arrValori = array();
$arrValoriCerca = array();
$arrValoriModulolang = array();


if (isset($_POST["boolFiltro"])) {
    $boolFiltro = json_decode($_POST["boolFiltro"]); // Distinguo tra inizializzazione e filtro ricerca
} else {
    $boolFiltro = false;
}
$arrObjLiveList = array();


if (isset($_POST['cercatermine']) && $_POST['cercatermine'] != "") $cerca = $_POST['cercatermine'];
if (isset($_POST['pg']) && $_POST['pg'] != "") $currPage = $_POST['pg'];
if (isset($_POST['moduloid']) && $_POST['moduloid'] != "") $moduloid = intval($_POST['moduloid']);
if (isset($_POST['lang']) && $_POST['lang'] != "") $lang = intval($_POST['lang']);


// ------------------------------
if ($cerca != "") {
    $arrValoriCerca["chiave"] = $cerca;
    $arrValoriCerca["valore"] = $cerca;
}
if ($lang != 0)
    $arrValoriModulolang["lang"] = $lang;

if ($moduloid != 0)
    $arrValoriModulolang["moduloid"] = $moduloid;


if (sizeof($arrValoriCerca) > 0) {
    $filterCerca = "(";

    $index = 0;

    foreach ($arrValoriCerca as $key => $valore) {
        $filterCerca .= "`$key` LIKE '%" . $valore . "%'";
        if ($index < sizeof($arrValoriCerca) - 1) {
            $filterCerca .= " OR ";
        }

        $index++;
    }

    $filterCerca .= ")";
}


if (sizeof($arrValoriModulolang) > 0) {
    if (sizeof($arrValoriCerca) > 0)
        $filterModulolang .= " AND (";
    else $filterModulolang .= " (";

    $index = 0;

    foreach ($arrValoriModulolang as $key => $valore) {

        $filterModulolang .= "`$key` = $valore";
        if ($index < sizeof($arrValoriModulolang) - 1) {
            $filterModulolang .= " AND ";
        }

        $index++;
    }

    $filterModulolang .= ")";
}


if (sizeof($arrValoriCerca) > 0 || sizeof($arrValoriModulolang) > 0) {
    //$filter = " WHERE " . $filter . $filterCerca . $filterModulolang . "";
    $filter = " WHERE " . $filterCerca . $filterModulolang . "";
}


// ------------------------------
// Per paginazione
$queryTotale = "SELECT COUNT(id) as totale FROM cnflang $filter";
// $queryTotale .= $filter;
$totale = $Db->get($queryTotale)[0]['totale'];
$limit = 300;
$limit = (($totale < $limit) ? $totale : $limit); // Limite di elementi visualizzabili per pagina

if (isset($currPage) && $currPage > 0) {
    $limit_text = (($currPage - 1) * $limit) . "," . $limit;
} else {
    $limit_text = $limit;
}
$num_pagine = ceil($totale / $limit); //arrotonda


$queryRes = "SELECT `id`, `chiave`, `valore`, `moduloid`, `lang` FROM cnflang ORDER BY chiave, lang ASC LIMIT $limit_text";


if ($boolFiltro == true) {

    $queryRes = "SELECT `id`, `chiave`, `valore`, `moduloid`, `lang` FROM cnflang $filter ORDER BY chiave, lang ASC LIMIT $limit_text";
}

//echo $queryRes;


$result = $Db->get($queryRes);

if ($result) {
    foreach ($result as $item) {
        $objectLiveList = (object) [
            'id' => $item['id'],
            'chiave' => $item['chiave'],
            'valore' => $item['valore'],
            'moduloid' => $item['moduloid'],
            'lang' => $item['lang'],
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
