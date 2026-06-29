<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php';

$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$action = (empty($_POST['action'])) ? "0" : $_POST['action'];
$presetID = (empty($_POST['presetID'])) ? "0" : $_POST['presetID'];
$selectedPages = (empty($_POST["selectedPages"])) ? "0" : $_POST['selectedPages'];
$arrTitleDescr = (empty($_POST["arrTitleDescr"])) ? "0" : json_decode($_POST["arrTitleDescr"]);

switch ($action) {

    case "getPreset":
        $arrObjPreset = array();
        $queryPreset = "SELECT * FROM seo_preset";
        $res_queryPreset = $Db->php_Alder_getDbData($queryPreset);

        if ($res_queryPreset) {
            foreach ($res_queryPreset as $p) {
                $objectPreset = (object) [
                    'id_preset' => $p["PresetID"],
                    'nome_preset' => $p["PresetNome"],
                ];
                array_push($arrObjPreset, $objectPreset);
            }
        }

        $objectPreset = (object) [
            'Preset' => $arrObjPreset
        ];

        $data = json_encode($objectPreset);
        echo $data;

        break;


    case "getCriteri":
        $arrObjCriteri = array();
        $queryCriteri = "SELECT * FROM seo_criteri WHERE PresetID = " . $presetID . " ORDER BY CriterioNome ASC";
        $res_queryCriteri = $Db->php_Alder_getDbData($queryCriteri);

        if ($res_queryCriteri) {
            // Creo l'oggetto per i preset e i relativi criteri
            foreach ($res_queryCriteri as $c) {
                $objectCriterio = (object) [
                    'id_criterio' => $c["CriterioID"],
                    'criterio' => $c["CriterioNome"],
                    'id_preset' => $c["PresetID"]
                ];
                array_push($arrObjCriteri, $objectCriterio);
            }
            //var_dump($arrObjCriteri);
        }

        $arrObjIncipit = array();
        $queryIncipit = "SELECT * FROM seo_incipit WHERE PresetID = $presetID";
        $res_queryIncipit = $Db->php_Alder_getDbData($queryIncipit);

        if ($res_queryIncipit) {
            foreach ($res_queryIncipit as $i) {
                $objectIncipit = (object) [
                    'id_incipit' => $i["IncipitID"],
                    'incipit' => $i["IncipitTesto"],
                ];
                array_push($arrObjIncipit, $objectIncipit);
            }
        }

        $objectCriteriIncipit = (object) [
            'Criteri' => $arrObjCriteri,
            'Incipit' => $arrObjIncipit
        ];

        $data = json_encode($objectCriteriIncipit);
        echo $data;

        break;

    case "getEmptyCriteri":
        $arrObjEmptyCriteri = array();
        $queryEmptyCriteri = "SELECT * FROM pages WHERE (Keywords_it IS NULL AND MetaDescr_it IS NULL) OR (Keywords_it = '' AND MetaDescr_it = '')";
        $res_queryEmptyCriteri = $Db->php_Alder_getDbData($queryEmptyCriteri);

        if ($res_queryEmptyCriteri) {
            foreach ($res_queryEmptyCriteri as $c) {
                $objectEmptyCriteri = (object) [
                    'pageID' => $c["PageID"],
                    'titolo_it' => $c["Titolo_it"],
                ];
                array_push($arrObjEmptyCriteri, $objectEmptyCriteri);
            }
        }

        $objectEmptyCriteri = (object) [
            'emptyCriteri' => $arrObjEmptyCriteri,
        ];

        $data = json_encode($objectEmptyCriteri);
        echo $data;

        break;

    case "saveData":
        // Insert multiplo, meglio dell'update per tempistiche d'esecuzione: meno query da eseguire che accumulandosi aumenterebbero il ritardo
        $sql = "INSERT INTO pages (PageID, Keywords_it, MetaDescr_it) VALUES ";

        foreach ($selectedPages as $k => $pageid) {

            $sql .= '(' . $pageid . ', "' . $arrTitleDescr[$k]->title . '","' . $arrTitleDescr[$k]->description . '")';

            $sql .= ($k < sizeof($arrTitleDescr) - 1) ? ", " : "";
        }

        $sql .= " ON DUPLICATE KEY UPDATE Keywords_it = VALUES (Keywords_it), MetaDescr_it = VALUES (MetaDescr_it)";

        $res = $Db->php_Alder_setDbData($sql);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;

    case "emptyDb":

        $sql = "UPDATE pages SET Keywords_it = NULL, MetaDescr_it = NULL WHERE Keywords_it IS NOT NULL OR MetaDescr_it IS NOT NULL;";

        $res = $Db->php_Alder_setDbData($sql);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;
}
