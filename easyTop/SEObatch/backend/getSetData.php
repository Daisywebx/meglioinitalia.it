<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php';

$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$action = $Frm::fncVerify($_POST["action"] ?? null, "0");
$recursiveType = intval($Frm::fncVerify($_POST["recursiveType"] ?? null, ""));
$pageType = $Frm::fncVerify($_POST["pageType"] ?? null, "");
$presetID = $Frm::fncVerify($_POST["presetID"] ?? null, "0");
$categoriaCOD = $Frm::fncVerify($_POST["categoriaCOD"] ?? null, "");
$selectedSchede = $Frm::fncVerify($_POST["selectedSchede"] ?? null, []);
$selectedTbl = $Frm::fncVerify($_POST["selectedTbl"] ?? null, "");
$arrTitleDescr = (isset($_POST["arrTitleDescr"])) ? json_decode($_POST["arrTitleDescr"]) : [];


switch ($action) {

    case "getPreset":
        $arrObjPreset = array();
        $queryPreset = "SELECT * FROM seo_preset ORDER BY PresetNome ASC";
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

    case "getCategorie":
        $arrObjCategorie = array();
        $tbl = "";

        if ($recursiveType == 1) $tbl = "pages";
        if ($recursiveType == 2) $tbl = "catschede";
        if ($recursiveType == 3) $tbl = "portale";

        if ($pageType == "img") {
            //$filter = ($categoriaCOD != 0) ? "AND cat.CategoriaCOD = '$categoriaCOD' " : "";

            if ($recursiveType == 1) {
                $subqueryCount = "SELECT COUNT(*) FROM fotoextra AS f LEFT JOIN $tbl AS t ON f.PageID = t.PageID WHERE t.CategoriaID = cat.CategoriaID AND f.PageID > 0";
            }
            if ($recursiveType == 2) {
                $subqueryCount = "SELECT COUNT(*) FROM fotoextra AS f LEFT JOIN $tbl as t ON f.SchedaID = t.SchedaID WHERE t.CategoriaID = cat.CategoriaID AND f.SchedaID > 0 ";
            }
            if ($recursiveType == 3) {
                $subqueryCount = "SELECT COUNT(*) FROM fotoextra AS f LEFT JOIN $tbl as t ON f.PortaleID = t.PortaleID WHERE t.CategoriaID = cat.CategoriaID AND f.PortaleID > 0 ";
            }
        } else {
            $subqueryCount = "SELECT COUNT(*) FROM $tbl AS t WHERE t.CategoriaID = cat.CategoriaID ";
        }

        /* $queryCategorie = "SELECT s.SettoreNome_it, s.SettoreID, cat.CatNome_it, cat.CategoriaCOD, (SELECT COUNT(cs.*) FROM catschede AS cs,  ) AS numSchede FROM categoria AS cat LEFT JOIN settore AS s ON cat.settoreID = s.SettoreID WHERE s.ModuloID = $recursiveType AND cat.CategoriaID IN (SELECT cs.CategoriaID FROM catschede AS cs)"; */

        $queryCategorie = "SELECT DISTINCT s.SettoreNome_it, s.SettoreID, cat.CatNome_it, cat.CategoriaCOD, ($subqueryCount) as numEl FROM categoria AS cat LEFT JOIN settore AS s ON cat.settoreID = s.SettoreID WHERE s.ModuloID = $recursiveType AND cat.CategoriaID IN (SELECT t.CategoriaID FROM $tbl AS t)";

        //echo $queryCategorie;

        $res_queryCategorie = $Db->php_Alder_getDbData($queryCategorie);

        if ($res_queryCategorie) {
            foreach ($res_queryCategorie as $c) {

                $objectCategoria = (object) [
                    'nome_settore' => $c["SettoreNome_it"],
                    'settoreID' => $c["SettoreID"],
                    'nome_categoria' => $c["CatNome_it"],
                    'categoriaCOD' => $c["CategoriaCOD"],
                    'numEl' => $c["numEl"]
                ];
                array_push($arrObjCategorie, $objectCategoria);
            }
        }

        $objectCategoria = (object) [
            'Categorie' => $arrObjCategorie
        ];

        $data = json_encode($objectCategoria);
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
        $queryIncipit = "SELECT * FROM seo_incipit WHERE PresetID = 0"; // Premdo gli incipit di default, in alternatia posso prendere quelli con PresetID = $presetID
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

    case "getAllCriteri":

        $arrObjAllCriteri = array();
        $filter = ($categoriaCOD != 0) ? "WHERE cat.CategoriaCOD = '$categoriaCOD' " : "";

        if ($recursiveType == 1) {
            $queryCriteri = "SELECT DISTINCT(p.PageID), CONCAT_WS(' - ', lp.RegioneNome, p.Titolo_it) AS titolo, p.Keywords_it, p.MetaDescr_it FROM pages AS p LEFT JOIN categoria AS cat ON p.CategoriaID = cat.CategoriaID LEFT JOIN listprovince AS lp ON p.Num1 = lp.RegioneID " . $filter . "ORDER BY titolo";

            $res_queryCriteri = $Db->php_Alder_getDbData($queryCriteri);
            if ($res_queryCriteri) {
                foreach ($res_queryCriteri as $c) {
                    $objectAllCriteri = (object) [
                        'ID' => $c["PageID"],
                        'titolo' => $c["titolo"],
                        'isEmpty' => (($c["Keywords_it"] == "" && $c["MetaDescr_it"] == "") || ($c["Keywords_it"] == null && $c["MetaDescr_it"] == null)) ? true : false
                    ];
                    array_push($arrObjAllCriteri, $objectAllCriteri);
                }
            }
        } else if ($recursiveType == 2) {
            $queryCriteri = "SELECT cs.SchedaID, cs.SchNome_it, cs.SchKeywords_it, cs.SchMetaDescr_it FROM catschede AS cs LEFT JOIN categoria AS cat ON cs.CategoriaID = cat.CategoriaID " . $filter . "ORDER BY cs.SchNome_it";

            $res_queryCriteri = $Db->php_Alder_getDbData($queryCriteri);

            if ($res_queryCriteri) {
                foreach ($res_queryCriteri as $c) {
                    $objectAllCriteri = (object) [
                        'ID' => $c["SchedaID"],
                        'titolo' => $c["SchNome_it"], // Non ho un titolo, aggiungere campo in DB
                        'isEmpty' => (($c["SchKeywords_it"] == "" && $c["SchMetaDescr_it"] == "") || ($c["SchKeywords_it"] == null && $c["SchMetaDescr_it"] == null)) ? true : false
                    ];
                    array_push($arrObjAllCriteri, $objectAllCriteri);
                }
            }
        } else if ($recursiveType == 3) {
            $queryCriteri = "SELECT po.PortaleID, po.PoAzienda, po.Keywords_it, po.MetaDescr_it FROM portale AS po LEFT JOIN categoria AS cat ON po.CategoriaID = cat.CategoriaID " . $filter . "ORDER BY po.PoAzienda";

            $res_queryCriteri = $Db->php_Alder_getDbData($queryCriteri);

            if ($res_queryCriteri) {
                foreach ($res_queryCriteri as $c) {
                    $objectAllCriteri = (object) [
                        'ID' => $c["PortaleID"],
                        'titolo' => $c["PoAzienda"], // Non ho un titolo, aggiungere campo in DB
                        'isEmpty' => (($c["Keywords_it"] == "" && $c["MetaDescr_it"] == "") || ($c["Keywords_it"] == null && $c["MetaDescr_it"] == null)) ? true : false
                    ];
                    array_push($arrObjAllCriteri, $objectAllCriteri);
                }
            }
        }



        $objectAllCriteri = (object) [
            'Criteri' => $arrObjAllCriteri,
        ];

        $data = json_encode($objectAllCriteri);
        echo $data;

        break;

    case "getCriteriImg":
        $arrObjAllCriteri = array();
        $filter = ($categoriaCOD != 0) ? "AND cat.CategoriaCOD = '$categoriaCOD' " : "";

        if ($recursiveType == 1) {

            $queryImg = "SELECT DISTINCT p.PageID, CONCAT_WS(' - ', lp.RegioneNome, p.Titolo_it) AS titolo, f.FotoSEO_it, f.FotoM, FotoExtraID FROM fotoextra AS f LEFT JOIN pages as p ON f.PageID = p.PageID LEFT JOIN categoria AS cat ON p.CategoriaID = cat.CategoriaID LEFT JOIN listprovince AS lp ON p.Num1 = lp.RegioneID WHERE f.PageID > 0 " . $filter . "ORDER BY titolo";

            //echo $queryImg;

            $res_queryImg = $Db->php_Alder_getDbData($queryImg);

            if ($res_queryImg) {
                foreach ($res_queryImg as $c) {
                    $path = ($c["FotoM"] == "") ? 'Nofoto.jpg' : 'image/thumb/' . $c["FotoM"];

                    $objectAllCriteri = (object) [
                        'ID' => $c["FotoExtraID"],
                        'SchedaID' => $c["PageID"],
                        'titolo' => $c["titolo"], // Non ho un titolo, aggiungere campo in DB
                        'pathFoto' => "/easyUp/$path",
                        'isEmpty' => (($c["FotoSEO_it"] == "" && $c["FotoSEO_it"] == "") || ($c["FotoSEO_it"] == null && $c["FotoSEO_it"] == null)) ? true : false
                    ];
                    array_push($arrObjAllCriteri, $objectAllCriteri);
                }
            }
        }

        if ($recursiveType == 2) {

            $queryImg = "SELECT DISTINCT cs.SchedaID, cs.SchNome_it, f.FotoSEO_it, f.FotoM, FotoExtraID FROM fotoextra AS f LEFT JOIN catschede as cs ON f.SchedaID = cs.SchedaID LEFT JOIN categoria AS cat ON cs.CategoriaID = cat.CategoriaID WHERE f.SchedaID > 0 " . $filter . "ORDER BY cs.SchNome_it";
            //echo $queryImg;
            $res_queryImg = $Db->php_Alder_getDbData($queryImg);

            if ($res_queryImg) {
                foreach ($res_queryImg as $c) {
                    $path = ($c["FotoM"] == "") ? 'Nofoto.jpg' : 'store/thumb/' . $c["FotoM"];

                    $objectAllCriteri = (object) [
                        'ID' => $c["FotoExtraID"],
                        'SchedaID' => $c["SchedaID"],
                        'titolo' => $c["SchNome_it"], // Non ho un titolo, aggiungere campo in DB
                        'pathFoto' => "/easyUp/$path",
                        'isEmpty' => (($c["FotoSEO_it"] == "" && $c["FotoSEO_it"] == "") || ($c["FotoSEO_it"] == null && $c["FotoSEO_it"] == null)) ? true : false
                    ];
                    array_push($arrObjAllCriteri, $objectAllCriteri);
                }
            }
        }

        if ($recursiveType == 3) {

            $queryImg = "SELECT DISTINCT po.PortaleID, po.PoAzienda, f.FotoSEO_it, f.FotoM, FotoExtraID FROM fotoextra AS f LEFT JOIN portale as po ON f.PortaleID = po.PortaleID LEFT JOIN categoria AS cat ON po.CategoriaID = cat.CategoriaID WHERE f.PortaleID > 0 " . $filter . "ORDER BY po.PoAzienda";

            $res_queryImg = $Db->php_Alder_getDbData($queryImg);

            if ($res_queryImg) {
                foreach ($res_queryImg as $c) {
                    $path = ($c["FotoM"] == "") ? 'Nofoto.jpg' : 'portal/thumb/' . $c["FotoM"];

                    $objectAllCriteri = (object) [
                        'ID' => $c["FotoExtraID"],
                        'SchedaID' => $c["PortaleID"],
                        'titolo' => $c["PoAzienda"], // Non ho un titolo, aggiungere campo in DB
                        'pathFoto' => "/easyUp/$path",
                        'isEmpty' => (($c["FotoSEO_it"] == "" && $c["FotoSEO_it"] == "") || ($c["FotoSEO_it"] == null && $c["FotoSEO_it"] == null)) ? true : false
                    ];
                    array_push($arrObjAllCriteri, $objectAllCriteri);
                }
            }
        }

        $objectAllCriteri = (object) [
            'Criteri' => $arrObjAllCriteri,
        ];

        $data = json_encode($objectAllCriteri);
        echo $data;

        break;

    case "saveData":
        if ($recursiveType == 1) {
            // Insert multiplo, meglio dell'update per tempistiche d'esecuzione: meno query da eseguire che accumulandosi aumenterebbero il ritardo
            $sql = "INSERT INTO pages (PageID, Keywords_it, MetaDescr_it) VALUES ";

            foreach ($selectedSchede as $k => $pageid) {

                $sql .= '(' . $pageid . ', "' . $arrTitleDescr[$k]->title . '","' . $arrTitleDescr[$k]->description . '")';

                $sql .= ($k < sizeof($arrTitleDescr) - 1) ? ", " : "";
            }

            $sql .= " ON DUPLICATE KEY UPDATE Keywords_it = VALUES (Keywords_it), MetaDescr_it = VALUES (MetaDescr_it)";
        } else if ($recursiveType == 2) {

            // Insert multiplo, meglio dell'update per tempistiche d'esecuzione: meno query da eseguire che accumulandosi aumenterebbero il ritardo
            $sql = "INSERT INTO catschede (SchedaID, SchKeywords_it, SchMetaDescr_it) VALUES ";

            foreach ($selectedSchede as $k => $pageid) {

                $sql .= '(' . $pageid . ', "' . $arrTitleDescr[$k]->title . '","' . $arrTitleDescr[$k]->description . '")';

                $sql .= ($k < sizeof($arrTitleDescr) - 1) ? ", " : "";
            }

            $sql .= " ON DUPLICATE KEY UPDATE SchKeywords_it = VALUES (SchKeywords_it), SchMetaDescr_it = VALUES (SchMetaDescr_it)";
        } else if ($recursiveType == 3) {

            // Insert multiplo, meglio dell'update per tempistiche d'esecuzione: meno query da eseguire che accumulandosi aumenterebbero il ritardo
            $sql = "INSERT INTO portale (PortaleID, Keywords_it, MetaDescr_it) VALUES ";

            foreach ($selectedSchede as $k => $pageid) {

                $sql .= '(' . $pageid . ', "' . $arrTitleDescr[$k]->title . '","' . $arrTitleDescr[$k]->description . '")';

                $sql .= ($k < sizeof($arrTitleDescr) - 1) ? ", " : "";
            }

            $sql .= " ON DUPLICATE KEY UPDATE Keywords_it = VALUES (Keywords_it), MetaDescr_it = VALUES (MetaDescr_it)";
        } else if ($recursiveType == 4) {

            $sql = "INSERT INTO fotoextra (PageID, FotoSeo_it) VALUES ";

            foreach ($selectedSchede as $k => $pageid) {

                $sql .= '(' . $pageid . ', "' . $arrTitleDescr[$k]->title . '")';

                $sql .= ($k < sizeof($arrTitleDescr) - 1) ? ", " : "";
            }

            $sql .= " ON DUPLICATE KEY UPDATE FotoSEO_it = VALUES (FotoSEO_it)";
        }

        $res = $Db->php_Alder_setDbData($sql);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;

    case "saveDataImg":

        // Insert multiplo, meglio dell'update per tempistiche d'esecuzione: meno query da eseguire che accumulandosi aumenterebbero il ritardo
        $sql = "INSERT INTO fotoextra (FotoExtraID, FotoSEO_it) VALUES ";

        foreach ($selectedSchede as $k => $pageid) {

            $sql .= '(' . $pageid . ', "' . $arrTitleDescr[$k]->title . '")';

            $sql .= ($k < sizeof($selectedSchede) - 1) ? ", " : "";
        }

        $sql .= " ON DUPLICATE KEY UPDATE FotoSEO_it = VALUES (FotoSEO_it)";


        $res = $Db->php_Alder_setDbData($sql);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;

    case "emptyDb":

        $sql = "";
        $filter = "";
        // Per questioni di sicurezza, siccome eseguo query  multiple controllo che effettivamente il numero di check selezionati sia minore del massimo recursiveType
        if (sizeof($selectedTbl) <= 4 && sizeof($selectedTbl) > 0) {

            foreach ($selectedTbl as $recursiveType) {

                if (sizeof($selectedSchede) > 0) {
                    $selected = implode(",", $selectedSchede);

                    if ($recursiveType == 1) {
                        $filter = " WHERE PageID IN ($selected)";
                    } else if ($recursiveType == 2) {
                        $filter = " WHERE SchedaID IN ($selected)";
                    } else if ($recursiveType == 3) {
                        $filter = " WHERE PortaleID IN ($selected)";
                    }
                } else {
                    if ($recursiveType == 1) {
                        $filter = " WHERE Keywords_it IS NOT NULL OR MetaDescr_it IS NOT NULL";
                    } else if ($recursiveType == 2) {
                        $filter = " WHERE SchKeywords_it IS NOT NULL OR SchMetaDescr_it IS NOT NULL";
                    } else if ($recursiveType == 3) {
                        $filter = " WHERE Keywords_it IS NOT NULL OR MetaDescr_it IS NOT NULL";
                    }
                }

                if ($recursiveType == 1) {
                    $sql = "UPDATE pages SET Keywords_it = NULL, MetaDescr_it = NULL" . $filter;
                } else if ($recursiveType == 2) {
                    $sql = "UPDATE catschede SET SchKeywords_it = NULL, SchMetaDescr_it = NULL" . $filter;
                } else if ($recursiveType == 3) {
                    $sql = "UPDATE portale SET Keywords_it = NULL, MetaDescr_it = NULL" . $filter;
                }

                $res = $Db->php_Alder_setDbData($sql);

                if ($res != "true") die("false");
            }
        }

        echo "true";

        break;

    case "emptyDbImg":

        $sql = "";
        $filter = "";
        // Per questioni di sicurezza, siccome eseguo query  multiple controllo che effettivamente il numero di check selezionati sia minore del massimo recursiveType

        foreach ($selectedTbl as $recursiveType) {

            if (sizeof($selectedSchede) > 0) {
                $selected = implode(",", $selectedSchede);

                $filter = " WHERE FotoExtraID IN ($selected)";
            } else {
                $filter = "  WHERE FotoSEO_it IS NOT NULL";
            }

            $sql = "UPDATE fotoextra SET FotoSEO_it = NULL" . $filter;

            $res = $Db->php_Alder_setDbData($sql);

            if ($res != "true") die("false");
        }


        echo "true";

        break;
}
