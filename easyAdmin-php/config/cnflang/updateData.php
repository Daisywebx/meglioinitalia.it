<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Db\DatabaseManager;
use App\Core\Config\ConfigHandler;

$Db = DatabaseManager::getInstance();
$Cnf = ConfigHandler::getInstance(); // Istanza della classe Cnf per la gestione dei file di configurazione

$id = $_GET["id"];

if (isset($_POST["chiave"]) && isset($_POST["valore"]) && isset($_POST["modulo"]) && isset($_POST["lang"])) {
    $chiave = $_POST['chiave'];
    $valore = $_POST['valore'];
    $moduloid = $_POST['modulo'];
    $lang = $_POST['lang'];
    $sql = "UPDATE cnflang SET `chiave`= '$chiave', `valore`= '$valore', `moduloID`= $moduloid, `Lang`= $lang  WHERE id = " . $id;

    if ($Db->execute($sql) > 0) {
        if ($Cnf->fetchConfValues($Db, "cnfLang", $lang))
            header("location: index.php");
    } else {
        echo "Something went wrong. Please try again later.";
    }
}
$pageMetaTitle = $Cnf->get('vCDSN') . " " . $etiPdc . ": " . "Vocabolario";
require_once $pathTemplate . '/inc/AdmTplStart.php';
?>

<section>

    <?
    $sql = "SELECT * FROM cnflang WHERE id = " . $id;

    $result = $Db->get($sql);

    if ($result) {
        foreach ($result as $row) {
            $chiave = $row['chiave'];
            $valore = $row['valore'];
            $moduloid = $row['moduloID'];
            $lang = $row['lang'];
    ?>
            <form action="updatedata.php?id=<?= $id; ?>" method="post">
                <div class="row">
                    <div class="form-group col-lg-3">
                        <label for="">Chiave</label>
                        <input type="text" name="chiave" id="chiave" class="form-control" value="<?= $chiave ?>" required>
                    </div>

                    <div class="form-group col-lg-3">
                        <label for="">Valore</label>
                        <input type="text" name="valore" id="valore" class="form-control" value="<?= $valore ?>" required>
                    </div>

                    <div class="form-group  col-lg-2">
                        <label for="">Modulo</label>
                        <select name="modulo" id="modulo" class="form-control" required>
                            <option value="">Seleziona un modulo</option>
                            <option value="1" <? if ($moduloid == "1") {
                                                    echo "Selected";
                                                } ?>>Modulo 1</option>
                            <option value="2" <? if ($moduloid == "2") {
                                                    echo "Selected";
                                                } ?>>Modulo 2</option>
                            <option value="3" <? if ($moduloid == "3") {
                                                    echo "Selected";
                                                } ?>>Modulo 3</option>
                            <option value="4" <? if ($moduloid == "4") {
                                                    echo "Selected";
                                                } ?>>Modulo 4</option>
                            <option value="5" <? if ($moduloid == "5") {
                                                    echo "Selected";
                                                } ?>>Modulo 5</option>
                        </select>
                    </div>
                    <div class="form-group  col-lg-2">
                        <label for="">Lingua</label>
                        <select name="lang" id="lang" class="form-control" required>
                            <option value="">Seleziona una lingua</option>
                            <option value="1" <? if ($lang == "1") {
                                                    echo "Selected";
                                                } ?>>Italiano</option>
                            <option value="2" <? if ($lang == "2") {
                                                    echo "Selected";
                                                } ?>>Inglese</option>
                            <option value="3" <? if ($lang == "3") {
                                                    echo "Selected";
                                                } ?>>Francese</option>
                            <option value="4" <? if ($lang == "4") {
                                                    echo "Selected";
                                                } ?>>Tedesco</option>
                            <option value="5" <? if ($lang == "5") {
                                                    echo "Selected";
                                                } ?>>Spagnolo</option>
                            <option value="6" <? if ($lang == "6") {
                                                    echo "Selected";
                                                } ?>>Russo</option>
                        </select>
                    </div>

                    <div class="form-group col-lg-2" style="display: grid;align-items:  flex-end;">
                        <input type="submit" name="submit" id="submit" class="btn btn-primary" value="Aggiorna">
                    </div>
                </div>
            </form>
    <?
        }
    } else {
        echo "Errore, nessun risultato per la query - " . $sql;
    }
    ?>
</section>

<?
require_once $pathTemplate . '/inc/AdmTplEnd-1.php';
require_once $pathTemplate . '/inc/AdmTplEnd-2.php';
?>