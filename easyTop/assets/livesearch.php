<?php
/*

Modifiche:

Ultima modifica: 26/07/2024
Effettuata da: Davide

*/

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . 'dbConn.php';

$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$presetID = $_POST["presetID"] ?? 0;
$cerca = $_POST['searchItem'] ?? "";
$lang = $_POST["lang"] ?? 1;
$action = $_POST["action"] ?? "";
$qty = $_POST["qty"] ?? "";

$len = 0;

if (isset($_POST["length"]))
    $len = intval($_POST["length"]) ?? "";


$filtro = '';
$filtroLang = 0;
$arrObjLiveList = array();
$data = "";

switch ($action) {

    case "getPreset":
        if (isset($lang)) {
            $filtro .= ' OR PresetLang = ' . $lang . ') ';
            $filtroLang += 1;
        }

        if ($presetID != "0" && $presetID != "" && isset($presetID)) {
            $filtro .= ' AND PresetID = ' . $presetID . ' ';
        }

        if ($cerca != "") {
            $filtro .= ' AND PresetNome LIKE "%' . $cerca . '%" ';
        }

        $parentesiLang = ($filtroLang > 0) ? '(' : '';

        $query = 'SELECT DISTINCT PresetNome, PresetID FROM `seo_preset`  WHERE ' . $parentesiLang . 'PresetLang = 0 ' . $filtro  . 'ORDER BY PresetNome ASC';
        /* $query = "SELECT DISTINCT dominioid, dominionome FROM 5m_domini WHERE (dominionome LIKE '%" . $cerca . "%' OR dominioid LIKE '%" . $cerca . "%') AND attivo = 1"; */

        $result = $Db->php_Alder_getDbData($query);

        if ($result) {
            foreach ($result as $r) {
                $objectLiveList = (object) [
                    'PresetID' => $r["PresetID"],
                    'PresetNome' => $r["PresetNome"],
                ];
                array_push($arrObjLiveList, $objectLiveList);
            }
        }


        $objLiveList = (object) [
            'List' => $arrObjLiveList,
        ];


        $data = json_encode($objLiveList);

        break;

    case "getCriteri":

        $strIncipit = "";
        $strCriteri = "";


        /* ----------- Ottengo l'incipit ----------- */
        if ($len > 100) {
            // Controllo se esiste un incipit associato a un determinato preset
            $filtroIncipit = ' WHERE PresetID = ' . $presetID;

            if (isset($lang) && $lang > 0)
                $filtroIncipit .= ' AND (IncipitLang=' . $lang . ' OR IncipitLang=0)';

            $queryIncipit = 'SELECT IncipitTesto FROM seo_incipit' . $filtroIncipit .  ' ORDER BY RAND() LIMIT 1';

            $resultIncipit = $Db->php_Alder_getDbData($queryIncipit);

            // e non esiste alcun incipit associato ad un preset, prendo gli incipit d default
            if (!$resultIncipit) {
                $filtroIncipit = ' WHERE PresetID = 0';

                if (isset($lang) && $lang > 0)
                    $filtroIncipit .= ' AND (IncipitLang=' . $lang . ' OR IncipitLang=0)';

                $queryIncipit = 'SELECT IncipitTesto FROM seo_incipit' . $filtroIncipit .  ' ORDER BY RAND() LIMIT 1';

                $resultIncipit = $Db->php_Alder_getDbData($queryIncipit);
                $strIncipit = $resultIncipit[0]["IncipitTesto"] . " | ";
            }
        }
        /* ----------- Ottengo i criteri ----------- */

        $queryCriteri = 'SELECT CriterioNome FROM seo_criteri as t1 JOIN seo_preset AS t2 ON t1.PresetID = t2.PresetID WHERE t2.PresetLang = ' . $lang . ' AND t1.PresetID = ' . $presetID . ' ORDER BY RAND() LIMIT ' . $qty;

        $resultCriteri = $Db->php_Alder_getDbData($queryCriteri);

        if ($resultCriteri) {
            foreach ($resultCriteri as $key => $r) {
                $strCriteri .= ucfirst($r["CriterioNome"]) . (($key == sizeof($resultCriteri) - 1) ? "" : " | ");
            }
        }

        // Stringa composta da incipit + stringhe title o description
        $data = $strIncipit . $strCriteri;

        break;
}

echo $data;
