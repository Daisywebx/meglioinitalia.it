<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php';

$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$action = $Frm::fncVerify($_POST["action"] ?? null, "0");
$presetID = $Frm::fncVerify($_POST["presetID"] ?? null, "0");

switch ($action) {

    case "test":

        $arrObjPreset = array();

        $queryPreset = "SELECT p.PresetID, r.PresetID as PresetFiltroID, r.id_termine, r.termine, s.id_eccezione, s.eccezione, s.res_eccezione FROM seo_rimozioni as r LEFT JOIN seo_preset as p ON r.PresetID = p.FiltroPreset LEFT JOIN seo_sostituzioni as s ON s.PresetID = p.FiltroPreset WHERE p.PresetID = $presetID";

        echo $queryPreset;

        $res_queryPreset = $Db->php_Alder_getDbData($queryPreset);


        $data = json_encode($res_queryPreset);
        echo $data;

        break;

    case "getPreset":
        $arrObjPreset = array();
        $queryPreset = "SELECT * FROM seo_preset ORDER BY PresetNome";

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
            'Preset' => $arrObjPreset,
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

        $objectCriteri = (object) [
            'Criteri' => $arrObjCriteri,
        ];


        $data = json_encode($objectCriteri);
        echo $data;

        break;

    case "getTerminiEccezioni":
        $arrObjTermini = array();
        $arrObjEccezioni = array();

        $queryFiltroPresetID = "SELECT p1.FiltroPreset, p2.PresetNome FROM seo_preset as p1 LEFT OUTER JOIN seo_preset as p2 ON p1.FiltroPreset = p2.PresetID WHERE p1.PresetID = " . $presetID;
        $res_queryFiltroPresetID = $Db->php_Alder_getDbData($queryFiltroPresetID);


        if ($res_queryFiltroPresetID) {
            $filtroPresetID = intval($res_queryFiltroPresetID[0]["FiltroPreset"]);
            $filtroPresetNome = $res_queryFiltroPresetID[0]["PresetNome"];

            if ($filtroPresetID == 0) {

                $queryTermini = "SELECT * FROM seo_rimozioni WHERE PresetID = " . $presetID;
                $queryEccezioni = "SELECT * FROM seo_sostituzioni WHERE PresetID = " . $presetID;

                $res_queryTermini = $Db->php_Alder_getDbData($queryTermini);
                $res_queryEccezioni = $Db->php_Alder_getDbData($queryEccezioni);

                if ($res_queryTermini) {
                    // Creo l'oggetto per i preset
                    foreach ($res_queryTermini as $t) {
                        $objectTermini = (object) [
                            'id_termine' => $t["id_termine"],
                            'termine' => $t["termine"]
                        ];
                        array_push($arrObjTermini, $objectTermini);
                    }
                }

                if ($res_queryEccezioni) {
                    foreach ($res_queryEccezioni as $e) {
                        $objectEccezione = (object) [
                            'id_eccezione' => $e["id_eccezione"],
                            'eccezione' => $e["eccezione"],
                            'res_eccezione' => $e["res_eccezione"],
                        ];
                        array_push($arrObjEccezioni, $objectEccezione);
                    }
                }
            } else if ($filtroPresetID != 0) {
                $queryFiltroPreset = "SELECT p.PresetID, r.PresetID as PresetFiltroID, r.id_termine, r.termine, s.id_eccezione, s.eccezione, s.res_eccezione FROM seo_rimozioni as r LEFT JOIN seo_preset as p ON r.PresetID = p.FiltroPreset LEFT JOIN seo_sostituzioni as s ON s.PresetID = p.FiltroPreset WHERE p.PresetID = $presetID";

                $res_queryFiltroPreset = $Db->php_Alder_getDbData($queryFiltroPreset);

                $idTerminePrec = 0;
                $idSostPrec = 0;

                if ($res_queryFiltroPreset) {
                    // Creo l'oggetto per i preset
                    foreach ($res_queryFiltroPreset as $f) {
                        
                        if ($idTerminePrec != $f["id_termine"]) {
                            $objectTermini = (object) [
                                'id_termine' => $f["id_termine"],
                                'termine' => $f["termine"]
                            ];
                            array_push($arrObjTermini, $objectTermini);
                        }

                        if ($idSostPrec != $f["id_eccezione"]) {
                            $objectEccezione = (object) [
                                'id_eccezione' => $f["id_eccezione"],
                                'eccezione' => $f["eccezione"],
                                'res_eccezione' => $f["res_eccezione"],
                            ];
                            array_push($arrObjEccezioni, $objectEccezione);
                        }

                        $idTerminePrec = $f["id_termine"];
                        $idSostPrec = $f["id_eccezione"];
                    }
                }
            }
        }

        $objectTerminiEccezioni = (object) [
            'Termini' => $arrObjTermini,
            'Eccezioni' => $arrObjEccezioni,
            'FiltroPresetNome' => $filtroPresetNome,
            'FiltroPresetID' => $filtroPresetID
        ];

        $data = json_encode($objectTerminiEccezioni);
        echo $data;

        break;

    case "removePreset":
        $queryRemovePreset = "DELETE seo_preset, seo_criteri, seo_rimozioni, seo_sostituzioni FROM seo_preset LEFT JOIN seo_criteri ON seo_preset.PresetID = seo_criteri.PresetID LEFT JOIN seo_rimozioni ON seo_preset.PresetID = seo_rimozioni.PresetID LEFT JOIN seo_sostituzioni ON seo_preset.PresetID = seo_sostituzioni.PresetID WHERE seo_preset.PresetID = $presetID";

        $res = $Db->php_Alder_setDbData($queryRemovePreset);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;
}
