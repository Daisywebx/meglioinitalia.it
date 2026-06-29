<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";


$moduloid = 102;
$modHome = "/easyAdmin-php/config/cnflang/index.php";
$modTitolo = "Configurazione";
$titoloPagina = "Lingue/Traduzioni";
//https://www.linkedin.com/pulse/php-crud-operations-mysql-html-bootstrap-2022-udara-liyanage
//valori default

// Filtro
// $moduloSel = 1: generale (Pages); 99: gestione
$moduloSel = (isset($_POST['moduloid'])) ? $_POST['moduloid'] : null;
$moduloSel = (isset($_GET['moduloid'])) ? $_GET['moduloid'] : 1;
$cerca = (isset($_GET['cercatermine'])) ? $cerca = $_GET['cercatermine'] : "";
$langSel = (isset($_GET['lang'])) ? $_GET['lang'] : $Cnf->get('LangPred', '1');
$pg = (isset($_GET['pg'])) ? $_GET['pg'] : 1;
// $cerca = "";
// if (isset($_GET['searchTerm']) && $_GET['searchTerm'] != "") $cerca = $_GET['searchTerm'];

$returnVal = $_GET['res'] ?? -1;

//if (isset($_GET['pg']) && $_GET['pg'] != "") $pg = $_GET['pg'];
//if (isset($_GET['moduloid']) && $_GET['moduloid'] != "") $moduloid = $_GET['moduloid'];
//if (isset($_GET['lang']) && $_GET['lang'] != "") $lang = $_GET['lang'];

$pageMetaTitle = $Cnf->get('vCDSN') . " " . $etiPdc . ": " . $titoloPagina;
require_once $pathTemplate . '/inc/AdmTplStart.php';
?>
<!-- INIZIO CONTENUTO -->
<div class="container">
    <!-- Nuovi termini -->
    <section>
        <div class="panel border">
            <div class="panel-heading bg-arancio">
                <h4 class="panel-title">Aggiungi &nbsp;termini</h4>
            </div>
            <div class="panel-body">
                <form action="adddata.php" method="post">
                    <div class="row">
                        <div class="form-group col-lg-3">
                            <label for="chiave">Chiave</label>
                            <input type="text" name="chiave" id="chiave" class="form-control" required>
                        </div>
                        <div class="form-group col-lg-3">
                            <label for="valore">Valore</label>
                            <input type="text" name="valore" id="valore" class="form-control" required>
                        </div>
                        <div class="form-group  col-lg-2">
                            <label for="moduloid">Disponibilità</label>
                            <select name="moduloid" id="moduloid" class="form-control" required>
                                <option value="1" <?= selected(1, $moduloSel) ?>>Sempre attivo</option>
                                <option value="2" <?= selected(2, $moduloSel) ?>>Solo Store/Commerce</option>
                                <option value="99" <?= selected(99, $moduloSel) ?>>Solo Pannello di controllo</option>
                            </select>
                        </div>
                        <div class="form-group  col-lg-2">
                            <label for="lang">Lingua</label>
                            <select name="lang" id="lang" class="form-control" required>
                                <option value="1" <?= selected(1, $langSel) ?>>Italiano</option>
                                <option value="2" <?= selected(2, $langSel) ?>>Inglese</option>
                                <option value="3" <?= selected(3, $langSel) ?>>Francese</option>
                                <option value="4" <?= selected(4, $langSel) ?>>Tedesco</option>
                                <option value="5" <?= selected(5, $langSel) ?>>Spagnolo</option>
                                <option value="6" <?= selected(1, $langSel) ?>>Russo</option>
                            </select>
                        </div>
                        <div class="form-group col-lg-2" style="display: grid;align-items: flex-end;">
                            <input type="submit" name="submit" id="submit" class="btn btn-primary" value="Aggiungi">
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </section>
    <section class="mt-5">
        <div class="panel border">
            <div class="panel-heading bg-verde">
                <h4 class="panel-title">Cerca</h4>
            </div>
            <div class="panel-body">
                <div class="row">
                    <div class="col-auto">
                        <select class="form-select" name="moduloid" id="moduloidFiltro" class="form-control" style="width: 200px; margin-right: 20px">
                            <option value="0">Tutti</option>
                            <option value="1" <?= selected(1, $moduloSel) ?>>Sempre attivo</option>
                            <option value="2" <?= selected(1, $moduloSel) ?>>Store/Commerce</option>
                            <option value="99">Solo PdC</option>
                        </select>
                    </div>
                    <div class="col-auto">
                        <select class="form-select" name="lang" id="langFiltro" class="form-control">
                            <option value="0" <?= selected(0, $langSel) ?>>Qualsiasi lingua</option>
                            <option value="1" <?= selected(1, $langSel) ?>>Italiano</option>
                            <option value="2" <?= selected(2, $langSel) ?>>Inglese</option>
                            <option value="3" <?= selected(3, $langSel) ?>>Francese</option>
                            <option value="4" <?= selected(4, $langSel) ?>>Tedesco</option>
                            <option value="5" <?= selected(5, $langSel) ?>>Spagnolo</option>
                            <option value="6" <?= selected(6, $langSel) ?>>Russo</option>
                        </select>
                    </div>
                    <div class="col-auto">
                        <input placeholder="Cerca un termine..." value="<?= $cerca ?>" type="text" name="cercatermine" id="cercatermine" onkeyup="filtra()" class="form-control" autocomplete="off">
                    </div>
                </div>
                <br>
                <table class="table table-bordered table-striped table-hover table-sm" id="tblLang">
                    <thead>
                        <tr>
                            <th scope="col">id</th>
                            <th scope="col">Chiave</th>
                            <th scope="col">Valore</th>
                            <th scope="col">moduloid</th>
                            <th scope="col">lang</th>
                            <th scope="col">Edit</th>
                            <th scope="col">Delete</th>
                        </tr>
                    </thead>
                    <tbody id="tblLangBody">
                    </tbody>
                </table>
            </div>
            <div id="pagination"></div>

        </div>
    </section>
    <!-- FINE CONTENUTO -->
    <div class="container">
        <ul class="elenco">
            <li><i class="bi bi-filetype-php"></i> Aggiorna <a href="/easyAdmin-php/config/updateConfig.php?f=cnfLang&l=<?= $langSel ?>&back=<?= $activePage ?>"> configurazione PHP (cnfLang.php)</a>
                <? if ($returnVal == "1") {
                    echo "<span class='text-success'><i class='bi bi-check-lg'></i> Aggiornamento eseguito</span>";
                }
                ?>
                <? if ($returnVal == "0") {
                    echo "<span class='text-danger'><i class='bi bi-exclamation-triangle-fill'></i> Errore nell'aggiornamento</span>";
                }
                ?>
            </li>
        </ul>

    </div>
    <?
    require_once $pathTemplate . '/inc/AdmTplEnd-1.php';
    ?>
    
    <!-- Other JavaScript Libraries -->
    <script async defer>
        var currPage = "<?= $pg ?>";
        var currTermine = "<?= $cerca ?>";
        var moduloid = <?= $moduloSel ?>;
        var lang = <?= $langSel ?>;
    </script>
    <script src="/easyAdmin-php/config/cnflang/js/cerca.js" async></script>

    <?
    require_once $pathTemplate . '/inc/AdmTplEnd-2.php';
    ?>