<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php'; 

$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$terminiEccezioni = json_decode($Frm::fncVerify($_POST["terminiEccezioni"] ?? null, "0"));
$presetID = $Frm::fncVerify($_POST["presetID"] ?? null, "");
//-------------------------------------TERMINI-------------------------------------------------

// Aggiunta termini nuovi
$jsonTermini = $terminiEccezioni[0];
$termini = json_decode($jsonTermini->arrayTermini);

$values = "";

foreach ($termini as $index => $obj) {
    //echo "scossaa?";
    if (whiteSpacesEmptyFilter($obj->termine)) {
        //echo "va beeene";
        $values = $values . "('', '" . $obj->termine . "', $presetID)";
        if ($index < sizeof($termini) - 1) $values .= ", ";
    } //else echo "zzzzzzz";
}

if ($values) {
    $query =
        "INSERT INTO seo_rimozioni (id_termine, termine, PresetID)" .
        " VALUES " . $values .
        " ON DUPLICATE KEY UPDATE termine = VALUES(termine)";

    $res = $Db->php_Alder_setDbData($query);

    if ($res == "true") {
    } else die("false");
}


//-------------------------------------ECCEZIONI-------------------------------------------------

// Aggiornamento eccezioni esistenti
$jsonEccezioni = $terminiEccezioni[1];
$eccezioniArr = json_decode($jsonEccezioni->arrayEccezioni); // Array nuove eccezioni
$values = "";


foreach ($eccezioniArr as $index => $obj) {
    if (whiteSpacesEmptyFilter($obj->eccezione) && whiteSpacesEmptyFilter($obj->eccezioneRes)) {
        $values = $values . "('', '" . $obj->eccezione . "', '" . $obj->eccezioneRes . "', $presetID)";
        if ($index < sizeof($eccezioniArr) - 1) $values .= ", ";
    }
}


if ($values) {
    $query =
        "INSERT INTO seo_sostituzioni (id_eccezione, eccezione, res_eccezione, PresetID)" .
        " VALUES " . $values .
        " ON DUPLICATE KEY UPDATE eccezione = VALUES (eccezione), res_eccezione = VALUES (res_eccezione)";

    $res = $Db->php_Alder_setDbData($query);

    if ($res == "true") {
    } else die("false");
}


//-------------------------------------ELIMINAZIONE TERMINI-------------------------------------------------

$jsonDelTermini = $terminiEccezioni[2];
$terminiDel = json_decode($jsonDelTermini->arrayTerminiDel);

$values = "";
foreach ($terminiDel as $index => $obj) {
    if ($obj) {
        $values .=  $obj;
        if ($index < sizeof($terminiDel) - 1) $values .= ", ";
    }
}

if ($values) {
    $query =
        "DELETE FROM seo_rimozioni WHERE id_termine IN (" . $values . ")";

    $res = $Db->php_Alder_setDbData($query);

    if ($res == "true") {
    } else die("false");
}


//-------------------------------------ELIMINAZIONE ECCEZIONI-------------------------------------------------

$jsonDelEccezioni = $terminiEccezioni[3];
$eccezioniDel = json_decode($jsonDelEccezioni->arrayEccezioniDel);


$values = "";
foreach ($eccezioniDel as $index => $obj) {
    if ($obj) {
        $values .=  $obj;
        if ($index < sizeof($eccezioniDel) - 1) $values .= ", ";
    }
}

if ($values) {
    $query =
        "DELETE FROM seo_sostituzioni WHERE id_eccezione IN (" . $values . ")";
    $res = $Db->php_Alder_setDbData($query);

    if ($res == "true") {
    } else die("false");
}

echo "true";



function whiteSpacesEmptyFilter($str)
{
    //echo $str;
    if (!trim($str ?? '')) {
        return false;
    } else {
        return true;
    };
}
