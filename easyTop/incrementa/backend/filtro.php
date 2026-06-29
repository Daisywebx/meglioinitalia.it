<?php

/* 
File di gestinoe visualizzazione/inserimento/modifica di criteri seo, termini da evitare ed eccezioni

Modifiche:

Ultima modifica: 25/01/2024
Effettuata da: Davide

*/

// All'aggiunta di termini o eccezioni: prendere tutte le righe del db e filtrarle
// All'aggiunta di preset passo da questo file per fare l'inserimento filtrato

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php';

$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);

$action = $Frm::fncVerify($_POST["action"] ?? null, "");
$preset = $Frm::fncVerify($_POST["presetNome"] ?? null, "0");
$presetCopia = $Frm::fncVerify($_POST["copiaPresetNome"] ?? null, "");
$presetID = $Frm::fncVerify($_POST["presetID"] ?? null, "");
$allPresetCheck = json_decode($Frm::fncVerify($_POST["allPresetCheck"] ?? null, "0"));
$stringSEO =  json_decode($Frm::fncVerify($_POST["arrStringhe"] ?? null, "0")); // Array criteri in stringa

if ($stringSEO != "0") {
    foreach ($stringSEO as $key => $criterio) {
        $stringSEO[$key] = trim($criterio);
    }
}

switch ($action) {
    case "addPreset":
        $queryInsert = "INSERT INTO seo_preset (PresetID, PresetNome, PresetList, PresetLang, AnagraficaID, FiltroPreset) VALUES ";

        $queryInsert .=  "('', '" . $preset . "', 9999, 0, 0, 0)";

        $queryInsert .= " ON DUPLICATE KEY UPDATE PresetNome = VALUES(PresetNome)";

        $res = $Db->php_Alder_setDbData($queryInsert);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;


    case "duplicatePreset":
        $queryInsertPreset = "INSERT INTO seo_preset (PresetID, PresetNome, PresetList, PresetLang, AnagraficaID, FiltroPreset) VALUES ";

        $queryInsertPreset .=  "('', '" . $presetCopia . "', 9999, 0, 0, 0)";

        $res = $Db->php_Alder_setDbData($queryInsertPreset);

        if ($res == "true") {
        } else die("false");

        $lastInsertedPresetID = $db->insert_id;

        $queryInsertCriteri = "INSERT INTO seo_criteri (CriterioID, CriterioNome, CriterioPeso, CriterioLang, PresetID, AnagraficaID) SELECT '', CriterioNome, CriterioPeso, CriterioLang, $lastInsertedPresetID, AnagraficaID FROM seo_criteri WHERE PresetID = $presetID ON DUPLICATE KEY UPDATE CriterioNome = VALUES(CriterioNome)";

        $res = $Db->php_Alder_setDbData($queryInsertCriteri);

        if ($res == "true") {
            echo "true";
        } else die("false");

        break;

        // ALL'AGGIUNTA DI TERMINI ED ECCEZIONI
    case "addTerminiEccezioni":
        $query_termini = "SELECT * FROM seo_rimozioni WHERE PresetID = $presetID";
        $query_eccezioni = "SELECT * FROM seo_sostituzioni WHERE PresetID = $presetID";
        $query_criteri = "SELECT * FROM seo_criteri" . (($allPresetCheck == true) ? "" : " WHERE PresetID = $presetID");

        $res_queryTermini = $Db->php_Alder_getDbData($query_termini);
        $res_queryEccezioni = $Db->php_Alder_getDbData($query_eccezioni);
        $res_queryCriteri = $Db->php_Alder_getDbData($query_criteri);

        $arrCriteri = array();
        $arrCriteriDel = array();
        $arrCriteriUpd = array();

        if ($res_queryCriteri) {

            foreach ($res_queryCriteri as $c) {
                $arrCriteri[$c['CriterioID']] = $c;
            }

            // Filtro per termini - mi segno gli id dei criteri contenenti i termini da evitare e li elimino
            if ($res_queryTermini) {

                // Preparo l'array di criteri
                foreach ($res_queryTermini as $t) {
                    foreach ($arrCriteri as $criterio) {

                        $pattern = '/\b(' . $t['termine'] . ')\b/i'; // spazio + parola + spazio, rimuovo solo i matchdi parole per intero

                        // Se il criterio contiene un termine da evitare
                        if (preg_match($pattern, $criterio['CriterioNome'])) {

                            // Tengo conto dell'ID del criterio da eliminare
                            array_push($arrCriteriDel, $criterio['CriterioID']);
                        } /* else {

                            // Pattern per riconoscere la parola alla fine di una stringa
                            $pattern = '/' . $t['termine'] . '$/';

                            if (preg_match($pattern, $criterio['CriterioNome'])) {
                                array_push($arrCriteriDel, $criterio['CriterioID']);
                            }
                        } */
                    }
                }
            }

            // Filtro eccezioni - ciclo i criteri e li modifico a  seconda delle eccezioni. Faccio l'insert update con le righe modificate
            if ($res_queryEccezioni) {

                $tempArrCriteriNome = array();

                foreach ($arrCriteri as $criterio) {
                    array_push($tempArrCriteriNome, $criterio['CriterioNome']);
                }


                foreach ($res_queryEccezioni as $e) {

                    foreach ($arrCriteri as $criterio) {

                        $pattern = '/\b(' . $e['eccezione'] . ')\b/i'; // spazio + parola + spazio, rimuovo solo i matchn di parole per intero
                        //$pattern = '/' . $rowEccezioni['eccezione'] . '\s/'; // Parola + spazio (\s)

                        // Se la parola nella stringa è nella tabella delle eccezioni
                        if (preg_match($pattern, $criterio['CriterioNome'])) {

                            $newCriterio = preg_replace($pattern, $e['res_eccezione'], $criterio['CriterioNome']);

                            if (in_array($newCriterio, $tempArrCriteriNome) == true) {
                                array_push($arrCriteriDel, $criterio['CriterioID']);
                            } else {
                                // Sostituisco la parola con la sua eccezione
                                array_push($arrCriteriUpd, $criterio['CriterioID']);
                                $arrCriteri[$criterio['CriterioID']]['CriterioNome'] = preg_replace($pattern, $e['res_eccezione'] . ' ', $criterio['CriterioNome']);
                            }
                        } else {
                            // Pattern per riconoscere la parola alla fine di una stringa
                            $pattern = '/' . $e['eccezione'] . '$/';

                            if (preg_match($pattern, $criterio['CriterioNome'])) {

                                $newCriterio = preg_replace($pattern, $e['res_eccezione'], $criterio['CriterioNome']);

                                if (in_array($newCriterio, $tempArrCriteriNome)) {
                                    array_push($arrCriteriDel, $criterio['CriterioID']);
                                } else {
                                    array_push($arrCriteriUpd, $criterio['CriterioID']);
                                    $arrCriteri[$criterio['CriterioID']]['CriterioNome'] = preg_replace($pattern, $e['res_eccezione'] . ' ', $criterio['CriterioNome']);
                                }
                            }
                        }
                    }
                }
            }
        }

        // Query cancellazione e aggiornamento
        if (sizeof($arrCriteriDel) > 0) {
            // Query di cancellazione
            $queryDelete = "DELETE FROM seo_criteri WHERE CriterioID IN (" . implode(",", $arrCriteriDel) . ")";

            $res = $Db->php_Alder_setDbData($queryDelete);

            if ($res == "true") {
            } else die("false");
        }

        if (sizeof($arrCriteriUpd) > 0) {
            // Query di aggiornamento
            $queryUpdate = "UPDATE seo_criteri SET CriterioNome = CASE";

            foreach ($arrCriteriUpd as $a) {
                $queryUpdate .= " WHEN CriterioID = " . $a . " THEN '" . $arrCriteri[$a]['CriterioNome'] . "'";
            }

            $queryUpdate .= " ELSE CriterioNome END";

            //echo $queryUpdate;

            $res = $Db->php_Alder_setDbData($queryUpdate);

            if ($res == "true") {
            } else die("false");
        }

        echo "true";


        break;


        // ALL'AGGIUNTA DI NUOVI CRITERI
    case "addCriteri":

        $filtroPresetID = 0;

        $queryFiltroPresetID = "SELECT p1.FiltroPreset, p2.PresetNome FROM seo_preset as p1 LEFT OUTER JOIN seo_preset as p2 ON p1.FiltroPreset = p2.PresetID WHERE p1.PresetID = " . $presetID;

        $res_queryFiltroPresetID = $Db->php_Alder_getDbData($queryFiltroPresetID);

        if ($res_queryFiltroPresetID) {
            $filtroPresetID = intval($res_queryFiltroPresetID[0]["FiltroPreset"]);
        }

        if ($filtroPresetID == 0) $filtroPresetID = $presetID;


        $query_daEvitare = "SELECT * FROM seo_rimozionidefault";
        $query_termini = "SELECT * FROM seo_rimozioni WHERE PresetID = $filtroPresetID";
        $query_eccezioni = "SELECT * FROM seo_sostituzioni WHERE PresetID = $filtroPresetID";

        $res_queryDaEvitare = $Db->php_Alder_getDbData($query_daEvitare);
        $res_queryTermini = $Db->php_Alder_getDbData($query_termini);
        $res_queryEccezioni = $Db->php_Alder_getDbData($query_eccezioni);

        // Rimuovo dalla stringa i termini ad evitare e poi la aggiorno con le eccezioni

        // Gestione termini
        if ($res_queryTermini && sizeof($stringSEO) > 0) {
            foreach ($res_queryTermini as $t) {

                foreach ($stringSEO as $key => $criterio) {

                    $pattern = '/\b(' . $t['termine'] . ')\b/i'; // spazio + parola + spazio, rimuovo solo i match di parole per intero


                    // Se la parola nella stringa è nella tabella dei termini da evitare
                    if (preg_match($pattern, $criterio)) {
                        // Sostituisco la parola con uno spazio
                        unset($stringSEO[$key]);
                    } /* else {
                        // Pattern per riconoscere la parola alla fine di una stringa
                        $pattern = '/' . $row['termine'] . '$/';

                        if (preg_match($pattern, $criterio)) {
                            // Sostituisco la parola con una stringa vuota
                            unset($stringSEO[$key]);
                        }
                    } */
                }
            }
        }

        if ($res_queryDaEvitare && sizeof($stringSEO) > 0) {
            foreach ($res_queryDaEvitare as $ev) {
                //echo $row['stringa'];
                foreach ($stringSEO as $key => $criterio) {
                    // Se la parola nella stringa è nella tabella dei termini da evitare
                    if ($criterio == $ev['stringa']) {
                        // Sostituisco la parola con uno spazio
                        unset($stringSEO[$key]);
                    }
                }
            }
        }

        $stringSEO = array_values($stringSEO);

        // Gestione eccezioni
        if ($res_queryEccezioni && sizeof($stringSEO) > 0) {

            foreach ($res_queryEccezioni as $e) {

                for ($i = 0; $i < sizeof($stringSEO); $i++) {

                    $pattern = '/' . $e['eccezione'] . '\s/'; // Parola + spazio (\s)

                    // Se la parola nella stringa è nella tabella delle eccezioni
                    if (preg_match($pattern, $stringSEO[$i]))
                        // Sostituisco la parola con la sua eccezione
                        $stringSEO[$i] = preg_replace($pattern, $e['res_eccezione'] . ' ', $stringSEO[$i]);
                    else {
                        // Pattern per riconoscere la parola alla fine di una stringa
                        $pattern = '/' . $e['eccezione'] . '$/';

                        if (preg_match($pattern, $stringSEO[$i]))
                            $stringSEO[$i] = preg_replace($pattern, $e['res_eccezione'] . ' ', $stringSEO[$i]);
                    }
                }
            }
        }

        // Inserimento dei valori ripuliti
        if (sizeof($stringSEO) > 0) {

            $queryInsert = "INSERT INTO seo_criteri (CriterioID, CriterioNome, CriterioPeso, CriterioLang, PresetID, AnagraficaID) VALUES ";

            $index = 0;

            foreach ($stringSEO as $key => $s) {
                $queryInsert .=  '("",' . '"' . $s . '", 1, 1, ' . $presetID . ', 0)';
                $queryInsert .= ($index < (sizeof($stringSEO) - 1)) ? ", " : "";

                $index++;
            }

            $queryInsert .= " ON DUPLICATE KEY UPDATE CriterioNome = VALUES(CriterioNome)";


            $res = $Db->php_Alder_setDbData($queryInsert);

            if ($res == "true") {
            } else die("false");
        }

        echo "true";

        break;
}
