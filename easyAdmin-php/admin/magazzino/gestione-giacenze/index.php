<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Db\DatabaseManager;
use App\Core\Http\Request;
use Magazzino\GestioneGiacenze;

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Magazzino", "/easyAdmin-php/admin/magazzino/gestione-giacenze");

$Db = DatabaseManager::getInstance();
$GestioneGiacenze = new GestioneGiacenze($Db);

$titoloPagina = 'Gestione Giacenze di Magazzino';
$formactionSearch = '/easyAdmin-php/admin/includes/livesearch/search.php';
$prodid = Request::get('prodid');

$resUpdate = $_SESSION['update_giacenza_mag'] ?? null;

$filters = [];

/* ------------------ Per ordinamento colonne ------------------ */

$orderTbl = $_GET["tbl"] ?? ''; // Tabella di riferimento della colonna da ordinare
$orderCol = $_GET["ordcol"] ?? ''; // Colonna da ordinare
$orderDir = $_GET['orddir'] ?? ''; // Direzione ordinamento
$orderGiacenzaDiff = $_GET["orddiff"] ?? '';
$orderDirNew = 'desc';
$queryOrderBy = '';
$orderIconDir = 'up';
$queryOrderBy = "";

if ($orderCol != '' && $orderDir != '') {
    $queryOrderBy = ' ORDER BY ' . $orderCol . " " . strtoupper($orderDir);

    if ($orderDir == 'asc') {
        $orderIconDir = 'up
        ';
        $orderDirNew = 'desc';
    }
    if ($orderDir == 'desc') {
        $orderIconDir = 'down';
        $orderDirNew = 'asc';
    }
} else {
    $queryOrderBy = " ORDER BY ProdDataMod DESC ";

    if ($orderGiacenzaDiff == '1') {
        $queryOrderBy = ' ORDER BY ABS(GiacenzaDiff) DESC';
    }
}

/* ------------------------------------------------------------ */


if (isset($prodid)) {
    array_push($filters, " ProdottoID = " . $prodid);
}

// ---------- Per paginazione ----------

$page = isset($_GET['page']) ? (int)$_GET['page'] : 1;
$limit = 100;
$offset = ($page - 1) * $limit;

$totaleRecord = $GestioneGiacenze->countProdotti($filters);
$totalePagine = ceil($totaleRecord / $limit);

// -------------------------------------


$prodotti = $GestioneGiacenze->getProdotti($filters, $queryOrderBy, $page, $limit);

$result = $_GET["result"] ?? ""; // Per la gestione del risultato dell'operazione di carico/scarico da file carico--scarico.php

require_once $pathTemplate . '/inc/AdmTplStart.php';
?>

<div class="container">
    <div class="d-flex align-items-center mb-3 alert alert-danger border-0 border-start border-4 rounded-0 border-danger" role="alert">
        <i class="bi bi-exclamation-triangle pe-2"></i>
        <p class="mb-0">Questa pagina consente la gestione delle singole quantità. Per evitare difformità, le modifiche devono essere effettuate a <strong>carrello sospeso</strong>.</p>
    </div>

    <?php
    if ($resUpdate !== null) {
        if (isset($resUpdate['success'])) {
            echo "<div class='alert alert-success' id='alertMessage'>{$resUpdate['success']}</div>";
        } else if ($resUpdate['error']) {
            echo "<div class='alert alert-danger' id='alertMessage'>{$resUpdate['error']}</div>";
        }

        unset($_SESSION['update_giacenza_mag']);
    }

    ?>

    <!--     <div class="row g-3">
        <div class="col">
            <h4><b>RIEPILOGO PRODOTTI</b></h4>
        </div>
    </div>
 -->

    <?php require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/admin/magazzino/gestione-giacenze/searchbar.php'; ?>

    <h4 class="my-4"><b>Lista Prodotti</b></h4>

    <div class="card border-0 shadow-sm my-3">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0" id="tableMagazzino">
                <thead class="bg-light">
                    <tr class="text-secondary small text-uppercase">
                        <th class="ps-3" style="width: 50px;">#</th>
                        <th>Codice
                            <a href="?orddir=<?= $orderDirNew ?>&tbl=catprodotti&ordcol=ProdCod&page=<?= $page ?>" class="text-decoration-none ms-1">
                                <i class="bi bi-sort-alpha-<?= $orderIconDir ?> text-muted"></i>
                            </a>
                        </th>
                        <th>Stato</th>
                        <th>Descrizione
                            <a href="?orddir=<?= $orderDirNew ?>&tbl=catprodotti&ordcol=ProdNome_it&page=<?= $page ?>" class="text-decoration-none ms-1">
                                <i class="bi bi-sort-alpha-<?= $orderIconDir ?> text-muted"></i>
                            </a>
                        </th>
                        <th class="text-center">Riserva</th>
                        <th class="text-center">Scorta</th>
                        <th class="text-center">Online
                            <a href="?orddir=<?= $orderDirNew ?>&tbl=catprodotti&ordcol=ProdGiacenza&page=<?= $page ?>" class="text-decoration-none ms-1">
                                <i class="bi bi-sort-numeric-<?= $orderIconDir ?>-alt text-muted"></i>
                            </a>
                        </th>
                        <th class="text-center text-primary">Ordinabile</th>
                        <th class="text-center">Magazzino
                            <a href="?orddir=<?= $orderDirNew ?>&tbl=catprodotti&ordcol=ProdGiacenzaMag&page=<?= $page ?>" class="text-decoration-none ms-1">
                                <i class="bi bi-sort-numeric-<?= $orderIconDir ?>-alt text-muted"></i>
                            </a>
                        </th>
                        <th class="pe-3 text-center">Azioni</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (isset($prodotti) && count($prodotti) > 0): ?>
                        <?php $conta = 1;
                        foreach ($prodotti as $row): ?>
                            <tr class="small" title="<?php echo "ProdottoID - " . $row['ProdottoID'] ?>">
                                <td class="ps-3 text-muted"><?= $offset + $conta ?></td>
                                <td class="fw-bold text-dark"><?= $row["ProdCod"] ?></td>
                                <td>
                                    <?php if ($row['InOrdine'] == 1): ?>
                                        <span class="badge bg-warning text-dark fw-normal">
                                            <i class="bi bi-clock-history me-1"></i> IN ORDINE
                                        </span>
                                    <?php else: ?>
                                        <span class="badge bg-light text-success border border-success fw-normal">LIBERO</span>
                                    <?php endif; ?>
                                </td>
                                <td>
                                    <div class="fw-bold"><?= $row["ProdNome_it"] ?></div>
                                    <div class="text-muted small font-monospace"><?= $row["ProdCodEAN"] ?></div>
                                </td>
                                <td class="text-center">
                                    <input type="number" class="form-control form-control-sm text-center border-0 bg-light"
                                        style="width: 70px;" value="<?= intval($row["ProdRiservaMag"]) ?>"
                                        id="qtaRiserva_<?= $row["ProdottoID"] ?>" title="Riserva">

                                </td>
                                <td class="text-center">

                                    <input type="number" class="form-control form-control-sm text-center border-0 bg-light text-muted"
                                        style="width: 70px; font-size: 0.75rem;" value="<?= intval($row["ProdScortaMin"]) ?>"
                                        id="qtaScortaMin_<?= $row["ProdottoID"] ?>" title="Scorta Minima">
                                </td>
                                <td class="text-center fs-6 fw-bold text-muted">
                                    <?= $row['ProdGiacenza'] ?>
                                </td>
                                <td class="text-center fs-5 fw-bold text-primary">
                                    <?= $row['QtaOrdinabile'] ?>
                                </td>
                                <td class="text-center">
                                    <input type="number" class="form-control form-control-sm text-center border-primary fw-bold mx-auto"
                                        style="width: 80px;" value="<?= intval($row["ProdGiacenzaMag"]) ?>"
                                        id="qtaGiacenza_<?= $row["ProdottoID"] ?>">
                                </td>
                                <td class="pe-3 text-center">
                                    <button type="button" class="btn btn-primary btn-sm rounded-pill px-3 shadow-sm"
                                        onclick="aggiornaGiacenza(<?= $row['ProdottoID'] ?>, document.getElementById('qtaGiacenza_<?= $row['ProdottoID'] ?>').value, document.getElementById('qtaRiserva_<?= $row['ProdottoID'] ?>').value, document.getElementById('qtaScortaMin_<?= $row['ProdottoID'] ?>').value)">
                                        <i class="bi bi-arrow-repeat me-1"></i> Salva
                                    </button>
                                </td>
                            </tr>
                        <?php $conta++;
                        endforeach; ?>
                    <?php else: ?>
                        <tr>
                            <td colspan="9" class="text-center py-5 text-muted">
                                <i class="bi bi-box-seam fs-1 d-block mb-2"></i>
                                Nessun prodotto trovato
                            </td>
                        </tr>
                    <?php endif; ?>


                    <form action="/easyAdmin-php/admin/magazzino/gestione-giacenze/save.php" method="post" id="formMagazzino">
                        <input type="hidden" id="prodid" name="prodid" value="">
                        <input type="hidden" id="qtaGiacenzaUpd" name="qtaGiacenzaUpd" value="">
                        <input type="hidden" id="qtaRiservaUpd" name="qtaRiservaUpd" value="">
                        <input type="hidden" id="qtaScortaMinUpd" name="qtaScortaMinUpd" value="">
                    </form>
                </tbody>
            </table>
        </div>
    </div>
    <?php if ($totalePagine > 1):

        $raggio = 10;
        $inizio = max(1, $page - $raggio);
        $fine = min($totalePagine, $page + $raggio);
    ?>
        <nav aria-label="Navigazione pagine">
            <ul class="pagination justify-content-center mt-4">

                <li class="page-item <?php echo $page <= 1 ? 'disabled' : ''; ?>">
                    <a class="page-link shadow-sm" href="?page=1" title="Prima Pagina">
                        <i class="bi bi-chevron-double-left"></i>
                    </a>
                </li>

                <li class="page-item <?php echo $page <= 1 ? 'disabled' : ''; ?>">
                    <a class="page-link shadow-sm" href="?page=<?php echo max(1, $page - 1); ?>">Precedente</a>
                </li>

                <?php if ($inizio > 1): ?>
                    <li class="page-item disabled"><span class="page-link">...</span></li>
                <?php endif; ?>

                <?php for ($i = $inizio; $i <= $fine; $i++): ?>
                    <li class="page-item <?php echo $page == $i ? 'active shadow-sm' : ''; ?>">
                        <a class="page-link" href="?page=<?php echo $i; ?>">
                            <?php echo $i; ?>
                        </a>
                    </li>
                <?php endfor; ?>

                <?php if ($fine < $totalePagine): ?>
                    <li class="page-item disabled"><span class="page-link">...</span></li>
                <?php endif; ?>

                <li class="page-item <?php echo $page >= $totalePagine ? 'disabled' : ''; ?>">
                    <a class="page-link shadow-sm" href="?page=<?php echo min($totalePagine, $page + 1); ?>">Successivo</a>
                </li>

                <li class="page-item <?php echo $page >= $totalePagine ? 'disabled' : ''; ?>">
                    <a class="page-link shadow-sm" href="?page=<?php echo $totalePagine; ?>" title="Ultima Pagina">
                        <i class="bi bi-chevron-double-right"></i>
                    </a>
                </li>

            </ul>
        </nav>
    <?php endif; ?>
</div>

<?
require_once $pathTemplate . "/inc/AdmTplEnd-1.php";
?>

<script type="text/javascript" async defer>
    var inserimentoAutomatico = 0;

    var result = "<?= $result ?>";
    var resKoElement = document.getElementById('res_ko');
    var resOkElement = document.getElementById('res_ok');

    // Variabili per il modal
    var currentProductId = null;
    var currentAction = null;
    var currentQuantity = 0;
    var currentFieldType = null;

    if (result != '') {
        if (result == '1') {
            resOkElement.classList.remove('d-none');
        } else if (result == '0') {
            resKoElement.classList.remove('d-none');
        }

        setTimeout(function() {
            resOkElement.classList.add('d-none');
            resKoElement.classList.add('d-none');
        }, 5000);
    }

    function aggiornaGiacenza(id, quantita, riserva, scorta) {
        // 1. Popola i campi del form
        document.getElementById('prodid').value = id;
        document.getElementById('qtaGiacenzaUpd').value = quantita; // Il valore preso dall'input
        document.getElementById('qtaRiservaUpd').value = riserva; // Il valore preso dall'input
        document.getElementById('qtaScortaMinUpd').value = scorta; // Il valore preso dall'input

        // 2. Invia il form
        if (confirm('Vuoi davvero reimpostare i valori del prodotto ID ' + id + '?.')) {
            document.getElementById('formMagazzino').submit();
        }
    }
</script>

<script src="<?= '/easyAdmin-php/admin/includes/js/layout.js' ?>"></script>
<script src="<?= '/easyAdmin-php/admin/includes/js/livesearch-gestione-giacenze.js' ?>"></script>


<?
require_once $pathTemplate . "/inc/AdmTplEnd-2.php";
?>