<?php

/* 
Pagina id lettura dati della Google Search Console secondo un filtro data.

Perchè funzioni, è necessario includere la libreria google/apiclient tramite composer in modo da poterla usare con autoload. 
La mail predente all'interno del file json generato nella search console all'interno di un progetto (che può essere unico per più domini), deve essere aggiunta come mail appartenente agli account con permessi completi relativi ad un dominio. La stessa mail può essere utilizzata per più domini.

*/

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\View\Components\FlashMessage;
use Google\Client;
use Google\Service\SearchConsole;
use App\Core\Config\ConfigHandler;
use App\Core\Http\Csrf;

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Gestione GSC", "/easyAdmin-php/admin/analisi-gsc");

$Cnf = ConfigHandler::getInstance();

/* ══════════════════════════════════════════════════════════════════
   CONFIGURAZIONE  — adatta questi valori al tuo progetto
   ═════════════════════════════════════════════════════════════════ */

// Percorso assoluto al file JSON del Service Account
define('GSC_SERVICE_ACCOUNT_JSON', $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/config/velvety-broker-135523-f018f3d89e43.json');

$gscSiteUrl = 'http' . (($Cnf->get('ModHttpsAttivo') === 'true') ? 's' : '') . '://www.' . $Cnf->get('vCDSN');

// Proprietà GSC (URL prefix) — es. "https://www.tuosito.it/"
define('GSC_SITE_URL', $gscSiteUrl);

// Numero massimo di righe restituite dall'API (max 25000)
define('GSC_ROW_LIMIT', 50);

/* ══════════════════════════════════════════════════════════════════
   RANGE DATE  (parametri GET: date_from, date_to)
   Default: ultimi 28 giorni se non passati
   ══════════════════════════════════════════════════════════════════ */

$today       = new DateTimeImmutable('today');
$defaultFrom = $today->modify('-3 months')->format('Y-m-d');
$defaultTo   = $today->format('Y-m-d');

// Valida e sanifica i parametri GET
$filterFrom = '';
$filterTo   = '';

if (!empty($_GET['date_from']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['date_from'])) {
    $filterFrom = $_GET['date_from'];
}
if (!empty($_GET['date_to']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['date_to'])) {
    $filterTo = $_GET['date_to'];
}

// Se uno dei due è vuoto usa i default
if ($filterFrom === '' || $filterTo === '') {
    $filterFrom = $defaultFrom;
    $filterTo   = $defaultTo;
}

// Assicura che from <= to
if ($filterFrom > $filterTo) {
    [$filterFrom, $filterTo] = [$filterTo, $filterFrom];
}

// --- Preset attivo ---
$preset = $_GET['preset'] ?? '3m';

/* ══════════════════════════════════════════════════════════════════
   CHIAMATA API GOOGLE SEARCH CONSOLE
   ══════════════════════════════════════════════════════════════════ */

$rows  = [];
$error = '';

try {
    // 1. Autenticazione con Service Account
    $client = new Client();
    $client->setAuthConfig(GSC_SERVICE_ACCOUNT_JSON);
    $client->addScope(SearchConsole::WEBMASTERS_READONLY);

    // 2. Inizializza il servizio
    $service = new SearchConsole($client);

    // 3. Costruisce il corpo della richiesta
    //    dimension "query" → raggruppa per parola chiave
    $requestBody = new Google\Service\SearchConsole\SearchAnalyticsQueryRequest([
        'startDate'  => $filterFrom,
        'endDate'    => $filterTo,
        'dimensions' => ['query'],
        'rowLimit'   => GSC_ROW_LIMIT,
        'startRow'   => 0,
        // Ordine: impressioni decrescenti (l'API non supporta orderBy nativo,
        // ordiniamo lato PHP dopo aver ricevuto i dati)
    ]);

    // 4. Esegue la query
    $response = $service->searchanalytics->query(GSC_SITE_URL, $requestBody);
    $apiRows  = $response->getRows() ?? [];

    if (empty($apiRows)) {
        $error = 'Nessun dato disponibile per il periodo selezionato.';
    }

    // 5. Normalizza i dati nel formato usato dalla view
    foreach ($apiRows as $apiRow) {
        $rows[] = [
            'query'       => $apiRow->getKeys()[0] ?? '',
            'clic'        => (int)   $apiRow->getClicks(),
            'impressioni' => (int)   $apiRow->getImpressions(),
            'ctr'         => (float) round($apiRow->getCtr() * 100, 2),   // API restituisce 0-1
            'posizione'   => (float) round($apiRow->getPosition(), 2),
        ];
    }

    // 6. Ordina per impressioni decrescenti e prendi le prime GSC_ROW_LIMIT
    usort($rows, fn($a, $b) => $b['impressioni'] - $a['impressioni']);
    $rows = array_slice($rows, 0, GSC_ROW_LIMIT);
} catch (Google\Service\Exception $e) {
    // Errore specifico dell'API Google (quota, permessi, ecc.)
    $decoded = json_decode($e->getMessage(), true);
    $apiMsg  = $decoded['error']['message'] ?? $e->getMessage();
    $error   = 'Errore API Google: ' . htmlspecialchars($apiMsg);
} catch (Exception $e) {
    $error = 'Errore: ' . htmlspecialchars($e->getMessage());
}

/* ══════════════════════════════════════════════════════════════════
   PREPARA I DATI PER GOOGLE CHARTS
   ══════════════════════════════════════════════════════════════════ */

$chartDataImprClic  = [['Query', 'Impressioni', 'Clic']];
$chartDataCTR       = [['Query', 'CTR (%)']];
$chartDataPosizione = [['Query', 'Posizione media']];
$tableData          = [];

foreach ($rows as $r) {
    // Tronca query lunghe per leggibilità sull'asse del grafico
    $label = htmlspecialchars(
        mb_strlen($r['query']) > 40
            ? mb_substr($r['query'], 0, 37) . '…'
            : $r['query']
    );

    $chartDataImprClic[]  = [$label, $r['impressioni'], $r['clic']];
    $chartDataCTR[]       = [$label, (float)$r['ctr']];
    $chartDataPosizione[] = [$label, (float)$r['posizione']];
    $tableData[]          = [
        $r['query'],
        $r['clic'],
        $r['impressioni'],
        number_format((float)$r['ctr'], 2) . '%',
        number_format((float)$r['posizione'], 2),
    ];
}

$jsonImprClic  = json_encode($chartDataImprClic);
$jsonCTR       = json_encode($chartDataCTR);
$jsonPosizione = json_encode($chartDataPosizione);

require_once PATH_TEMPLATE . 'inc/AdmTplStart.php';
?>

<style>
    <?php require_once $_SERVER['DOCUMENT_ROOT'] . "/easyAdmin-php/dashboard/css/style-dashboard.css"; ?>
</style>

<script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>

<?php if ($error): ?>
    <div class="container mt-4">
        <div class="alert alert-danger">⚠ <?= $error ?></div>
    </div>
<?php else:
    $totImpressioni = array_sum(array_column($rows, 'impressioni'));
    $totClic        = array_sum(array_column($rows, 'clic'));
    $avgCTR         = $totImpressioni > 0 ? round(($totClic / $totImpressioni) * 100, 2) : 0;
    $avgPos         = count($rows) ? round(array_sum(array_column($rows, 'posizione')) / count($rows), 1) : 0;
?>

    <div class="container-fluid px-4 py-4">

        <?php echo FlashMessage::display(); ?>

        <!------ Filtro date ------>
        <form method="GET" id="filterForm" class="dash-filter-bar mb-4">
            <input type="hidden" name="preset" id="presetInput" value="<?= htmlspecialchars($preset) ?>">
            <div class="dash-filter-form">

                <!-- Preset rapidi -->
                <div class="dash-filter-presets">
                    <?php
                    $presets = [
                        '3m'  => '3 mesi',
                        '6m'  => '6 mesi',
                        '1y'  => '1 anno'
                    ];
                    foreach ($presets as $key => $label): ?>
                        <button type="button"
                            class="dash-preset-btn <?= $preset === $key ? 'active' : '' ?>"
                            data-preset="<?= $key ?>">
                            <?= $label ?>
                        </button>
                    <?php endforeach; ?>
                </div>

                <!-- Divider -->
                <div class="dash-filter-divider"></div>

                <div class="dash-filter-dates">
                    <div class="dash-date-field">
                        <i class="bi bi-calendar3"></i>
                        <label for="date_from">Dal</label>
                        <input type="date" id="date_from" name="date_from"
                            value="<?= htmlspecialchars($filterFrom) ?>"
                            max="<?= $filterTo ?>">
                    </div>

                    <span class="dash-filter-arrow"><i class="bi bi-arrow-right"></i></span>

                    <div class="dash-date-field">
                        <i class="bi bi-calendar3"></i>
                        <label for="date_to">Al</label>
                        <input type="date" id="date_to" name="date_to"
                            value="<?= htmlspecialchars($filterTo) ?>"
                            min="<?= $filterFrom ?>"
                            max="<?= $defaultTo ?>">
                    </div>
                </div>

                <div class="dash-filter-divider"></div>

                <div class="dash-filter-actions">
                    <button type="submit" class="dash-btn-apply">
                        <i class="bi bi-search me-1"></i> Analizza
                    </button>
                    <a href="?" class="dash-btn-reset" title="Reset filtri">
                        <i class="fas fa-undo"></i>
                    </a>
                </div>

                <!-- Periodo attivo -->
                <div class="dash-active-period ms-auto">
                    <i class="bi bi-clock-history"></i>
                    <?= htmlspecialchars($filterFrom) ?>
                    <em>→</em>
                    <?= htmlspecialchars($filterTo) ?>
                </div>

            </div>
        </form>

        <!-- Info proprietà -->
        <p class="text-muted small mb-3">
            <i class="bi bi-globe2 me-1"></i>
            Proprietà: <strong><?= htmlspecialchars(GSC_SITE_URL) ?></strong>
            &nbsp;·&nbsp; Top <?= GSC_ROW_LIMIT ?> query per impressioni
        </p>

        <!-- ── KPI row ── -->
        <div class="row g-3 mb-4">

            <div class="col-12 col-sm-6 col-xl">
                <div class="kpi-card kpi-blue">
                    <div class="kpi-icon-wrap"><i class="bi bi-eye"></i></div>
                    <div class="kpi-content">
                        <div class="kpi-label">Impressioni Totali</div>
                        <div class="kpi-value"><?= number_format($totImpressioni, 0, ',', '.') ?></div>
                        <div class="kpi-sub"><span class="kpi-sub-dot"></span> top <?= GSC_ROW_LIMIT ?> per impressioni</div>
                    </div>
                    <div class="kpi-bg-icon"><i class="bi bi-eye"></i></div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl">
                <div class="kpi-card kpi-green">
                    <div class="kpi-icon-wrap"><i class="bi bi-cursor"></i></div>
                    <div class="kpi-content">
                        <div class="kpi-label">Clic Totali</div>
                        <div class="kpi-value"><?= number_format($totClic, 0, ',', '.') ?></div>
                        <div class="kpi-sub"><span class="kpi-sub-dot"></span> click ricevuti</div>
                    </div>
                    <div class="kpi-bg-icon"><i class="bi bi-cursor"></i></div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl">
                <div class="kpi-card kpi-yellow">
                    <div class="kpi-icon-wrap"><i class="bi bi-percent"></i></div>
                    <div class="kpi-content">
                        <div class="kpi-label">CTR Medio</div>
                        <div class="kpi-value"><?= $avgCTR ?>%</div>
                        <div class="kpi-sub"><span class="kpi-sub-dot"></span> click / impressioni</div>
                    </div>
                    <div class="kpi-bg-icon"><i class="bi bi-percent"></i></div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl">
                <div class="kpi-card kpi-red">
                    <div class="kpi-icon-wrap"><i class="bi bi-bar-chart-steps"></i></div>
                    <div class="kpi-content">
                        <div class="kpi-label">Posizione Media</div>
                        <div class="kpi-value"><?= $avgPos ?></div>
                        <div class="kpi-sub"><span class="kpi-sub-dot"></span> media SERP</div>
                    </div>
                    <div class="kpi-bg-icon"><i class="bi bi-bar-chart-steps"></i></div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-xl">
                <div class="kpi-card kpi-blue" style="background: linear-gradient(135deg,#344767 0%,#1a2540 100%);">
                    <div class="kpi-icon-wrap"><i class="bi bi-table"></i></div>
                    <div class="kpi-content">
                        <div class="kpi-label">Query Analizzate</div>
                        <div class="kpi-value"><?= count($rows) ?></div>
                        <div class="kpi-sub"><span class="kpi-sub-dot"></span> righe nel dataset</div>
                    </div>
                    <div class="kpi-bg-icon"><i class="bi bi-table"></i></div>
                </div>
            </div>

        </div><!-- /KPI row -->

        <!-- ── Grafici ── -->
        <div class="row g-3 mb-4">

            <!-- Impressioni + Clic -->
            <div class="col-12 col-xl-8">
                <div class="chart-card">
                    <div class="chart-card-header chart-header-blue">
                        <div class="chart-card-title">
                            <div class="chart-header-icon"><i class="bi bi-bar-chart-line"></i></div>
                            <div>
                                <div class="chart-title-text">Impressioni &amp; Clic</div>
                                <div class="chart-title-sub">Top <?= GSC_ROW_LIMIT ?> · ordinati per impressioni decrescenti</div>
                            </div>
                        </div>
                    </div>
                    <div class="chart-card-body">
                        <div id="loader_impressioni" class="chart-loader">
                            <div class="spinner-border text-primary" role="status"></div>
                            <div class="mt-2">Caricamento dati...</div>
                        </div>
                        <div id="chart_impressioni_clic" style="height:300px; width:100%;"></div>
                    </div>
                </div>
            </div>

            <!-- CTR -->
            <div class="col-12 col-xl-4">
                <div class="chart-card">
                    <div class="chart-card-header chart-header-green">
                        <div class="chart-card-title">
                            <div class="chart-header-icon"><i class="bi bi-percent"></i></div>
                            <div>
                                <div class="chart-title-text">CTR (%)</div>
                                <div class="chart-title-sub">Percentuale di click per query</div>
                            </div>
                        </div>
                    </div>
                    <div class="chart-card-body">
                        <div id="loader_ctr" class="chart-loader">
                            <div class="spinner-border text-primary" role="status"></div>
                            <div class="mt-2">Caricamento dati...</div>
                        </div>
                        <div id="chart_ctr" style="height:300px; width:100%;"></div>
                    </div>
                </div>
            </div>

            <!-- Posizione -->
            <div class="col-12">
                <div class="chart-card">
                    <div class="chart-card-header chart-header-yellow">
                        <div class="chart-card-title">
                            <div class="chart-header-icon"><i class="bi bi-graph-down-arrow"></i></div>
                            <div>
                                <div class="chart-title-text">Posizione Media</div>
                                <div class="chart-title-sub">Minore è il valore, migliore è il posizionamento</div>
                            </div>
                        </div>
                    </div>
                    <div class="chart-card-body">
                        <div id="loader_posizione" class="chart-loader">
                            <div class="spinner-border text-primary" role="status"></div>
                            <div class="mt-2">Caricamento dati...</div>
                        </div>
                        <div id="chart_posizione" style="height:240px; width:100%;"></div>
                    </div>
                </div>
            </div>

        </div><!-- /Grafici -->


        <!-- ── Tabella ── -->
        <div class="chart-card">
            <div class="chart-card-header chart-header-blue d-flex justify-content-between align-items-center">
                <div class="chart-card-title d-flex align-items-center">
                    <div class="chart-header-icon"><i class="bi bi-table"></i></div>
                    <div>
                        <div class="chart-title-text">Dati Tabellari</div>
                        <div class="chart-title-sub">Top <?= GSC_ROW_LIMIT ?> · ordinati per impressioni decrescenti</div>
                    </div>
                </div>
                <div class="chart-actions d-flex gap-2 pe-3">
                    <button type="button" class="dash-btn-reset-criteri" title="Reset criteri" id="btn-reset-words">
                        Annulla selezione <i class="fas fa-undo ms-2"></i>
                    </button>
                    <button type="button" id="btn-submit-words" class="dash-btn-apply-criteri">
                        Analizza i criteri selezionati (<span id="count-badge">0</span>)<i class="bi bi-chevron-right ms-2"></i>
                    </button>
                </div>
            </div>
            <div class="chart-card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover table-sm mb-0 align-middle">
                        <thead class="table-light">
                            <tr>
                                <th class="text-muted fw-semibold small ps-3">#</th>
                                <th class="text-muted fw-semibold small">Query</th>
                                <th class="text-muted fw-semibold small">Impressioni</th>
                                <th class="text-muted fw-semibold small">Clic</th>
                                <th class="text-muted fw-semibold small">CTR</th>
                                <th class="text-muted fw-semibold small">Posizione</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php foreach ($rows as $i => $r): ?>
                                <tr>
                                    <td class="text-muted small ps-3"><?= $i + 1 ?></td>
                                    <td class="small">
                                        <?php
                                        $words = preg_split('/[\s,.]+/', $r['query'], -1, PREG_SPLIT_NO_EMPTY);
                                        foreach ($words as $word):
                                            $wordClean = htmlspecialchars($word);
                                        ?>
                                            <span class="seo-tag query-token"
                                                data-id="tag-<?= uniqid() ?>"
                                                data-word="<?= $wordClean ?>"
                                                title="Clicca per selezionare">
                                                <?= $wordClean ?>
                                            </span>
                                        <?php endforeach; ?>
                                    </td>
                                    <td><span class="badge" style="background:rgba(78,115,223,.12);color:#4e73df;"><?= number_format($r['impressioni'], 0, ',', '.') ?></span></td>
                                    <td><span class="badge" style="background:rgba(28,200,138,.12);color:#1cc88a;"><?= number_format($r['clic'], 0, ',', '.') ?></span></td>
                                    <td class="small"><?= number_format((float)$r['ctr'], 2) ?>%</td>
                                    <td><span class="badge" style="background:rgba(231,74,59,.12);color:#e74a3b;"><?= number_format((float)$r['posizione'], 2) ?></span></td>
                                </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            </div>
        </div><!-- /Tabella -->

    </div><!-- /container -->

    <div class="modal fade" id="modalQueryBuilder" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-xl modal-dialog-scrollable">
            <div class="modal-content border-0 shadow-lg">
                <div class="modal-header bg-white py-2 px-3 border-bottom">
                    <div class="d-flex align-center align-items-center">
                        <div class="bg-primary text-white rounded-circle p-2 me-3" style="width: 40px; height: 40px; display: flex; align-items: center; justify-content: center;">
                            <i class="bi bi-gear-fill"></i>
                        </div>
                        <div>
                            <h5 class="modal-title fw-bold">SEO Query Builder</h5>
                            <small class="text-muted">Trascina i criteri per costruire le tue query</small>
                        </div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>

                    <div id="delete-feedback" class="position-absolute start-50 translate-middle-x d-none" style="top: 15px; z-index: 10000;">
                        <span class="badge rounded-pill bg-dark px-3 py-2 shadow-sm">Criterio eliminato</span>
                    </div>
                </div>

                <div class="modal-body p-4 bg-light">
                    <div class="row mb-3 align-items-end">
                        <div class="col-md-4">
                            <span class="fw-bold text-uppercase text-muted" style="font-size: 0.75rem; letter-spacing: 1px;">Criteri Disponibili</span>
                        </div>
                        <div class="col-md-8 d-flex justify-content-between align-items-end">
                            <span class="fw-bold text-uppercase text-muted" style="font-size: 0.75rem; letter-spacing: 1px;">Composizione Stringhe</span>
                            <div class="d-flex gap-2">
                                <button type="button" id="btn-reset-modal" class="btn btn-outline-danger btn-sm rounded-pill px-3" title="Svuota tutto">
                                    <i class="bi bi-trash3 me-1"></i> Reset
                                </button>
                                <button type="button" id="add-row" class="btn btn-dark btn-sm rounded-pill px-3">
                                    <i class="bi bi-plus-lg me-1"></i> Nuova Riga
                                </button>
                            </div>
                        </div>
                    </div>

                    <div class="row g-3">
                        <div class="col-md-4">
                            <div class="card border-0 shadow-sm" style="height: 60vh; display: flex; flex-direction: column;">
                                <div class="p-3 border-bottom bg-white rounded-top">
                                    <div class="input-group custom-query-input-group">
                                        <input type="text" id="custom-criterion-input" class="form-control" placeholder="Aggiungi manualmente...">
                                        <button class="btn btn-add-query" type="button" id="btn-add-custom">
                                            <i class="bi bi-plus-lg"></i>
                                        </button>
                                    </div>
                                </div>

                                <div class="card-body p-3 overflow-auto" id="source-words-container" style="flex-grow: 1;">
                                    <div id="source-words" class="d-flex flex-wrap gap-1">
                                    </div>
                                </div>

                                <div class="p-3 bg-white rounded-bottom border-top">
                                    <div id="trash-zone" class="text-center py-3 border rounded-3 transition-all"
                                        style="border: 2px dashed #dee2e6 !important; background-color: #fafafa;">
                                        <small id="trash-text" class="text-muted fw-bold" style="font-size: 0.75rem;">
                                            <i class="bi bi-trash3-fill me-1"></i> TRASCINA QUI PER ELIMINARE
                                        </small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-8">
                            <div id="rows-container" style="max-height: 60vh; overflow-y: auto; padding-right: 10px;">
                            </div>

                            <div id="empty-state" class="text-center py-5 bg-white rounded-3 shadow-sm border d-none">
                                <i class="bi bi-layers text-muted opacity-25" style="font-size: 3rem;"></i>
                                <p class="text-muted mt-2">Nessuna riga creata. Clicca su "Nuova Riga" per iniziare.</p>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-white py-3 border-top">
                    <button type="button" id="send-all" class="dash-btn-apply-criteri shadow-sm">
                        Conferma Analisi <i class="bi bi-chevron-right ms-2"></i>
                    </button>
                </div>
            </div>
        </div>
    </div>

<?php endif; ?>

<?php require_once PATH_TEMPLATE . 'inc/AdmTplEnd-1.php'; ?>


<!-- Nella pagina di arrivo:
if (isset($_POST['selected_words'])) {
    $selectedWords = json_decode($_POST['selected_words'], true);
    
    // Ora $selectedWords è un array PHP pulito
    // print_r($selectedWords); 
} 
-->
<form id="form-keyword-analysis" action="/easyAdmin-php/admin/analisi-gsc/analisi-criteri.php" method="POST" style="display:none;">
    <input type="hidden" name="csrf" value="<?php echo Csrf::csrf_token() ?>">
    <input type="hidden" name="selected_words" id="input-selected-words">
</form>

<!-- 

-->

<script>
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Control' || e.key === 'Meta') document.body.classList.add('ctrl-down');
    });
    document.addEventListener('keyup', (e) => {
        if (e.key === 'Control' || e.key === 'Meta') document.body.classList.remove('ctrl-down');
    });

    document.addEventListener('DOMContentLoaded', function() {
        // 1. Inizializzazione variabili e Mappa
        const selectedTags = new Map();
        let currentGroupIds = [];
        let isCtrlPressed = false;
        let colorIndex = 0;

        const groupColors = [
            '#4e73df', '#f6c23e', '#e74a3b', '#36b9cc', '#590bd6', '#fd7e14',
            '#e83e8c', '#2c3e50', '#000000', '#5a0000', '#b700ff', '#2e9c2e',
            '#808080', '#794155'
        ];

        const btnSubmit = document.getElementById('btn-submit-words');
        const btnReset = document.getElementById('btn-reset-words'); // Il tuo tasto annulla
        const rowsContainer = document.getElementById('rows-container');
        const sourceZone = document.getElementById('source-words');

        // --- LOGICA TASTO ANNULLA SELEZIONE ---
        if (btnReset) {
            btnReset.addEventListener('click', function() {
                // Svuota i dati
                selectedTags.clear();
                currentGroupIds = [];
                colorIndex = 0;

                // Aggiorna la UI (rimuove stili e classi dai badge)
                updateUI();

                console.log("Selezione resettata.");
            });
        }

        // 2. Feedback Visivo Modalità CTRL
        const ctrlIndicator = document.createElement('div');
        ctrlIndicator.innerHTML = '<i class="bi bi-link-45deg me-2"></i>COSTRUZIONE STRINGA ATTIVA';
        Object.assign(ctrlIndicator.style, {
            position: 'fixed',
            top: '20px',
            left: '50%',
            transform: 'translateX(-50%)',
            zIndex: '9999',
            padding: '10px 20px',
            background: '#333',
            color: '#fff',
            borderRadius: '50px',
            fontWeight: 'bold',
            display: 'none',
            boxShadow: '0 4px 15px rgba(0,0,0,0.3)'
        });
        document.body.appendChild(ctrlIndicator);

        // 3. Gestione Tastiera
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Control' || e.key === 'Meta') {
                isCtrlPressed = true;
                ctrlIndicator.style.display = 'block';
            }
        });

        document.addEventListener('keyup', (e) => {
            if (e.key === 'Control' || e.key === 'Meta') {
                isCtrlPressed = false;
                ctrlIndicator.style.display = 'none';

                if (currentGroupIds.length > 0) {
                    const isGroup = currentGroupIds.length > 1;
                    const color = isGroup ? groupColors[colorIndex % groupColors.length] : '#1cc88a';
                    const gId = isGroup ? 'group-' + Date.now() : null;

                    currentGroupIds.forEach(id => {
                        const el = document.querySelector(`[data-id="${id}"]`);
                        if (el) {
                            selectedTags.set(id, {
                                word: el.dataset.word,
                                color: color,
                                groupId: gId
                            });
                        }
                    });

                    if (isGroup) colorIndex++;
                    currentGroupIds = [];
                    updateUI();
                }
            }
        });

        // 4. Click sui Badge nella Tabella
        document.querySelectorAll('.query-token').forEach(badge => {
            badge.addEventListener('click', function() {
                const id = this.getAttribute('data-id');
                if (!id) return;

                if (isCtrlPressed) {
                    if (!currentGroupIds.includes(id)) {
                        currentGroupIds.push(id);
                        this.style.setProperty('background-color', '#5a5c69', 'important');
                        this.style.setProperty('color', '#fff', 'important');
                    }
                } else {
                    if (selectedTags.has(id)) {
                        selectedTags.delete(id);
                    } else {
                        selectedTags.set(id, {
                            word: this.dataset.word,
                            color: '#1cc88a',
                            groupId: null
                        });
                    }
                    updateUI();
                }
            });
        });

        // 5. Funzione di aggiornamento Interfaccia
        function updateUI() {
            // Rimuove stili inline e classe attiva da tutti i badge
            document.querySelectorAll('.query-token').forEach(b => {
                b.style.removeProperty('background-color');
                b.style.removeProperty('border-color');
                b.style.removeProperty('color');
                b.classList.remove('active');
            });

            // Applica stili solo ai tag presenti nella mappa
            selectedTags.forEach((data, id) => {
                const el = document.querySelector(`[data-id="${id}"]`);
                if (el) {
                    el.style.setProperty('background-color', data.color, 'important');
                    el.style.setProperty('border-color', data.color, 'important');
                    el.style.setProperty('color', '#ffffff', 'important');
                    el.classList.add('active');
                }
            });

            const countBadge = document.getElementById('count-badge');
            if (countBadge) countBadge.innerText = selectedTags.size;
        }

        // 6. Modifica al Popolamento Modal (Aggiornata)
        btnSubmit.addEventListener('click', function() {
            sourceZone.innerHTML = '';
            rowsContainer.innerHTML = '';

            // Aggiungi riga vuota se non c'è nulla
            if (selectedTags.size === 0 && customCriteria.size === 0) {
                addNewRow();
            }

            // --- Rigenera i criteri manuali salvati ---
            customCriteria.forEach(text => {
                sourceZone.appendChild(createDraggable(text));
            });

            // --- Rigenera i criteri dalla tabella (API) ---
            const groups = {};
            const singles = [];
            selectedTags.forEach(data => {
                if (data.groupId) {
                    if (!groups[data.groupId]) groups[data.groupId] = {
                        color: data.color,
                        words: []
                    };
                    groups[data.groupId].words.push(data.word);
                } else {
                    singles.push(data.word);
                }
            });

            // Popola gruppi e singoli (codice esistente...)
            Object.values(groups).forEach(g => {
                const rId = addNewRow();
                const row = document.getElementById(rId);
                row.style.borderLeftColor = g.color;
                const zone = row.querySelector('.drop-zone-row');
                g.words.forEach(w => zone.appendChild(createDraggable(w)));
            });
            singles.forEach(w => sourceZone.appendChild(createDraggable(w)));

            refreshAllPreviews();
            bootstrap.Modal.getOrCreateInstance(document.getElementById('modalQueryBuilder')).show();
        });

        // --- NUOVA GESTIONE CESTINO (TRASH ZONE) ---
        const trashZone = document.getElementById('trash-zone');
        const feedback = document.getElementById('delete-feedback');

        // Funzione per mostrare il messaggio temporaneo
        function showDeleteMessage() {
            feedback.classList.remove('d-none');
            setTimeout(() => {
                feedback.classList.add('d-none');
            }, 2000);
        }

        // Eventi Drag & Drop
        trashZone.addEventListener('dragover', e => {
            e.preventDefault();
            trashZone.classList.add('trash-active');
        });

        trashZone.addEventListener('dragleave', () => {
            trashZone.classList.remove('trash-active');
        });

        trashZone.addEventListener('drop', e => {
            e.preventDefault();
            trashZone.classList.remove('trash-active');

            const draggingElement = document.querySelector('.dragging');

            if (draggingElement) {
                const textToRemove = draggingElement.innerText.trim();

                // 1. Rimuove dai criteri manuali (Set)
                if (customCriteria.has(textToRemove)) {
                    customCriteria.delete(textToRemove);
                }

                // 2. Rimuove dai criteri selezionati dalla tabella (Map)
                // Cerchiamo l'ID corrispondente al testo per pulire la selezione API
                for (let [id, data] of selectedTags.entries()) {
                    if (data.word === textToRemove) {
                        selectedTags.delete(id);
                    }
                }

                // 3. Rimuove l'elemento dal DOM
                draggingElement.remove();

                // 4. Aggiorna l'interfaccia principale (tabella) e le anteprime
                updateUI();
                refreshAllPreviews();

                // 5. Feedback all'utente
                showDeleteMessage();
            }
        });

        // --- RESET TOTALE DAL MODAL ---
        document.getElementById('btn-reset-modal').addEventListener('click', function() {
            if (confirm("Vuoi svuotare tutti i criteri?")) {
                selectedTags.clear();
                customCriteria.clear();
                sourceZone.innerHTML = '';
                rowsContainer.innerHTML = '';
                addNewRow();
                updateUI();
                refreshAllPreviews();
            }
        });


        // --- FUNZIONI UTILI ---
        function createDraggable(word) {
            const div = document.createElement('div');
            div.className = 'draggable-item';
            div.draggable = true;
            div.innerText = word;
            div.addEventListener('dragstart', () => div.classList.add('dragging'));
            div.addEventListener('dragend', () => div.classList.remove('dragging'));
            return div;
        }

        function addNewRow() {
            const id = 'row-' + Math.random().toString(36).substr(2, 9);
            const html = `
                <div class="query-row card mb-2 shadow-sm border-0" id="${id}" style="border-left: 4px solid #4e73df;">
                    <div class="card-body p-2">
                        <div class="row align-items-center g-2">
                            <div class="col">
                                <div class="drop-zone-row d-flex flex-wrap align-items-center gap-1 p-2 rounded" 
                                    style="min-height:40px; background:#f8f9fc; border: 1px dashed #cfd8dc;">
                                </div>
                            </div>
                            
                            <div class="col-md-4 border-start ps-3">
                                <div class="d-flex flex-column">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <small class="text-muted text-uppercase fw-bold" style="font-size: 0.65rem;">Stringa risultante</small>
                                        <button type="button" class="btn btn-link text-danger p-0 btn-remove-row" style="line-height:1;">
                                            <i class="bi bi-trash3" style="font-size: 0.9rem;"></i>
                                        </button>
                                    </div>
                                    <span class="string-preview-box fw-bold text-dark small text-truncate" 
                                        style="font-family: monospace; display: block; max-width: 100%;"></span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>`;
            rowsContainer.insertAdjacentHTML('beforeend', html);

            const r = document.getElementById(id);
            const z = r.querySelector('.drop-zone-row');
            z.addEventListener('dragover', e => e.preventDefault());
            z.addEventListener('drop', e => {
                e.preventDefault();
                const d = document.querySelector('.dragging');
                if (d) {
                    z.appendChild(d);
                    refreshAllPreviews();
                }
            });
            r.querySelector('.btn-remove-row').addEventListener('click', () => {
                z.querySelectorAll('.draggable-item').forEach(i => sourceZone.appendChild(i));
                r.remove();
                refreshAllPreviews();
            });
            return id;
        }

        function refreshAllPreviews() {
            document.querySelectorAll('.query-row').forEach(row => {
                const txt = [...row.querySelectorAll('.draggable-item')].map(el => el.innerText.trim()).join(' ');
                row.querySelector('.string-preview-box').innerText = txt;
            });
        }

        const addRowBtn = document.getElementById('add-row');
        if (addRowBtn) addRowBtn.addEventListener('click', () => addNewRow());

        sourceZone.addEventListener('dragover', e => e.preventDefault());
        sourceZone.addEventListener('drop', e => {
            e.preventDefault();
            const d = document.querySelector('.dragging');
            if (d) {
                sourceZone.appendChild(d);
                refreshAllPreviews();
            }
        });

        // --- GESTIONE INVIO DEI CRITERI TRAMITE FORM POST ---
        const btnSendAll = document.getElementById('send-all');
        const hiddenInput = document.getElementById('input-selected-words');
        const mainForm = document.getElementById('form-keyword-analysis');

        if (btnSendAll) {
            btnSendAll.addEventListener('click', function() {
                const finalData = [];

                // 1. Raccogliamo i gruppi composti nelle righe (rows-container)
                document.querySelectorAll('.query-row').forEach(row => {
                    const wordsInRow = [...row.querySelectorAll('.draggable-item')]
                        .map(el => el.innerText.trim());

                    if (wordsInRow.length > 0) {
                        // Uniamo le parole con uno spazio (es. "Parola1 Parola2")
                        finalData.push(wordsInRow.join(' '));
                    }
                });

                // 2. Raccogliamo i singoli rimasti nella zona sorgente (source-words)
                document.querySelectorAll('#source-words .draggable-item').forEach(item => {
                    finalData.push(item.innerText.trim());
                });

                if (finalData.length === 0) {
                    alert("Non ci sono criteri da inviare!");
                    return;
                }

                // 3. Popoliamo il campo hidden con l'array convertito in stringa JSON
                if (hiddenInput) {
                    hiddenInput.value = JSON.stringify(finalData);

                    // 4. Invio del form
                    if (mainForm) {
                        mainForm.submit();
                    } else {
                        console.error("Form non trovato. Assicurati che l'ID sia corretto.");
                        // Se non vuoi usare il submit automatico, puoi loggare i dati:
                        console.log("Dati pronti per l'invio:", finalData);
                    }
                } else {
                    console.error("Campo hidden 'selected_words' non trovato nell'HTML.");
                }
            });
        }

        // --- GESTIONE CRITERI PERSONALIZZATI ---
        const customInput = document.getElementById('custom-criterion-input');
        const btnAddCustom = document.getElementById('btn-add-custom');

        const customCriteria = new Set(); // Memorizza le stringhe inserite a mano

        // 3. Gestione Inserimento Manuale (Aggiornata per Persistenza)
        function handleAddCustom() {
            const val = customInput.value.trim();
            if (val !== "" && !customCriteria.has(val)) {
                customCriteria.add(val); // Salva nel Set per la persistenza
                const newItem = createDraggable(val);
                sourceZone.prepend(newItem);

                customInput.value = "";
                customInput.focus();
                refreshAllPreviews();
            }
        }

        // Aggiunta al click del tasto +
        if (btnAddCustom) {
            btnAddCustom.addEventListener('click', handleAddCustom);
        }

        // Aggiunta alla pressione del tasto INVIO nell'input
        if (customInput) {
            customInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    e.preventDefault();
                    handleAddCustom();
                }
            });
        }

    });
</script>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        /* ── 1. GESTIONE LOADER & FEEDBACK ────────────────────────────────────── */

        // Nasconde il loader di una specifica card con dissolvenza
        const hideLoader = (chartId) => {
            const container = document.getElementById(chartId);
            if (container) {
                const loader = container.parentElement.querySelector('.chart-loader');
                if (loader) {
                    loader.classList.add('fade-out');
                    setTimeout(() => loader.style.display = 'none', 400);
                }
            }
        };

        // Mostra tutti i loader (utile durante il submit del form)
        const showAllLoaders = (message = "Elaborazione...") => {
            document.querySelectorAll('.chart-loader').forEach(l => {
                l.classList.remove('fade-out');
                l.style.display = 'flex';
                const text = l.querySelector('.loader-text');
                if (text) text.innerText = message;
            });
        };

        /* ── 2. GOOGLE CHARTS LOGIC ───────────────────────────────────────────── */

        google.charts.load('current', {
            packages: ['corechart']
        });
        google.charts.setOnLoadCallback(drawCharts);

        function baseOptions() {
            return {
                backgroundColor: '#ffffff',
                titleTextStyle: {
                    color: '#344767',
                    fontSize: 13,
                    bold: false
                },
                legendTextStyle: {
                    color: '#adb5bd',
                    fontSize: 11
                },
                hAxis: {
                    textStyle: {
                        color: '#adb5bd',
                        fontSize: 10
                    },
                    gridlines: {
                        color: '#f0f0f0'
                    },
                    baselineColor: '#dee2e6',
                },
                vAxis: {
                    textStyle: {
                        color: '#adb5bd',
                        fontSize: 10
                    },
                    gridlines: {
                        color: '#f0f0f0'
                    },
                    baselineColor: '#dee2e6',
                },
                chartArea: {
                    left: 56,
                    right: 24,
                    top: 12,
                    bottom: 60
                },
                tooltip: {
                    textStyle: {
                        color: '#344767'
                    },
                    showColorCode: true
                },
            };
        }

        function drawCharts() {
            // --- 1. Impressioni + Clic ---
            const rawIC = <?= $jsonImprClic ?>;
            const dtIC = google.visualization.arrayToDataTable(rawIC);
            const optIC = Object.assign(baseOptions(), {
                seriesType: 'bars',
                series: {
                    0: {
                        type: 'bars',
                        color: '#4e73df',
                        targetAxisIndex: 0
                    },
                    1: {
                        type: 'line',
                        color: '#1cc88a',
                        lineWidth: 2,
                        pointSize: 4,
                        targetAxisIndex: 1
                    },
                },
                vAxes: {
                    0: {
                        title: 'Impressioni',
                        titleTextStyle: {
                            color: '#adb5bd',
                            fontSize: 10
                        }
                    },
                    1: {
                        title: 'Clic',
                        titleTextStyle: {
                            color: '#adb5bd',
                            fontSize: 10
                        }
                    },
                },
                legend: {
                    position: 'top',
                    alignment: 'end'
                },
            });
            const chartIC = new google.visualization.ComboChart(document.getElementById('chart_impressioni_clic'));
            google.visualization.events.addListener(chartIC, 'ready', () => hideLoader('chart_impressioni_clic'));
            chartIC.draw(dtIC, optIC);

            // --- 2. CTR ---
            const rawCTR = <?= $jsonCTR ?>;
            const dtCTR = google.visualization.arrayToDataTable(rawCTR);
            const optCTR = Object.assign(baseOptions(), {
                colors: ['#1cc88a'],
                legend: {
                    position: 'none'
                },
                areaOpacity: 0.12,
                lineWidth: 2,
                pointSize: 4,
            });
            const chartCTR = new google.visualization.AreaChart(document.getElementById('chart_ctr'));
            google.visualization.events.addListener(chartCTR, 'ready', () => hideLoader('chart_ctr'));
            chartCTR.draw(dtCTR, optCTR);

            // --- 3. Posizione ---
            const rawPos = <?= $jsonPosizione ?>;
            const dtPos = google.visualization.arrayToDataTable(rawPos);
            const optPos = Object.assign(baseOptions(), {
                colors: ['#f6c23e'],
                legend: {
                    position: 'none'
                },
                lineWidth: 2,
                pointSize: 3,
                vAxis: {
                    direction: -1,
                    textStyle: {
                        color: '#adb5bd',
                        fontSize: 10
                    }
                },
            });
            const chartPos = new google.visualization.LineChart(document.getElementById('chart_posizione'));
            google.visualization.events.addListener(chartPos, 'ready', () => hideLoader('chart_posizione'));
            chartPos.draw(dtPos, optPos);
        }

        /* ── 3. PRESET RAPIDI (FILTRI DATA) ───────────────────────────────────── */

        const today = new Date();
        const fmt = d => d.toISOString().split('T')[0];
        const presets = {
            '3m': () => ({
                from: fmt(new Date(today.getFullYear(), today.getMonth() - 3, today.getDate())),
                to: fmt(today)
            }),
            '6m': () => ({
                from: fmt(new Date(today.getFullYear(), today.getMonth() - 6, today.getDate())),
                to: fmt(today)
            }),
            '1y': () => ({
                from: fmt(new Date(today.getFullYear() - 1, today.getMonth(), today.getDate())),
                to: fmt(today)
            })
        };

        document.querySelectorAll('[data-preset]').forEach(btn => {
            btn.addEventListener('click', function() {
                const range = presets[this.dataset.preset]();
                document.getElementById('date_from').value = range.from;
                document.getElementById('date_to').value = range.to;
                document.getElementById('presetInput').value = this.dataset.preset;
                showAllLoaders("Aggiornamento date...");
                document.getElementById('filterForm').submit();
            });
        });

        /* ── 4. QUERY BUILDER & TAG SELECTION ─────────────────────────────────── */

        const selectedTags = new Map();
        const customCriteria = new Set();
        let currentGroupIds = [];
        let isCtrlPressed = false;
        let colorIndex = 0;
        const groupColors = ['#4e73df', '#f6c23e', '#e74a3b', '#36b9cc', '#590bd6', '#fd7e14', '#e83e8c', '#2c3e50', '#000000'];

        const btnSubmit = document.getElementById('btn-submit-words');
        const btnReset = document.getElementById('btn-reset-words');
        const rowsContainer = document.getElementById('rows-container');
        const sourceZone = document.getElementById('source-words');
        const mainForm = document.getElementById('form-keyword-analysis');

        // Feedback visivo modalità CTRL
        const ctrlIndicator = document.createElement('div');
        ctrlIndicator.innerHTML = '<i class="bi bi-link-45deg me-2"></i>COSTRUZIONE STRINGA ATTIVA';
        Object.assign(ctrlIndicator.style, {
            position: 'fixed',
            top: '20px',
            left: '50%',
            transform: 'translateX(-50%)',
            zIndex: '9999',
            padding: '10px 20px',
            background: '#333',
            color: '#fff',
            borderRadius: '50px',
            fontWeight: 'bold',
            display: 'none',
            boxShadow: '0 4px 15px rgba(0,0,0,0.3)'
        });
        document.body.appendChild(ctrlIndicator);

        // Gestione tastiera CTRL
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Control' || e.key === 'Meta') {
                isCtrlPressed = true;
                ctrlIndicator.style.display = 'block';
                document.body.classList.add('ctrl-down');
            }
        });
        document.addEventListener('keyup', (e) => {
            if (e.key === 'Control' || e.key === 'Meta') {
                isCtrlPressed = false;
                ctrlIndicator.style.display = 'none';
                document.body.classList.remove('ctrl-down');
                processGroup();
            }
        });

        function processGroup() {
            if (currentGroupIds.length > 0) {
                const isGroup = currentGroupIds.length > 1;
                const color = isGroup ? groupColors[colorIndex % groupColors.length] : '#1cc88a';
                const gId = isGroup ? 'group-' + Date.now() : null;

                currentGroupIds.forEach(id => {
                    const el = document.querySelector(`[data-id="${id}"]`);
                    if (el) {
                        selectedTags.set(id, {
                            word: el.dataset.word,
                            color: color,
                            groupId: gId
                        });
                    }
                });
                if (isGroup) colorIndex++;
                currentGroupIds = [];
                updateUI();
            }
        }

        // Click sui Badge
        document.querySelectorAll('.query-token').forEach(badge => {
            badge.addEventListener('click', function() {
                const id = this.getAttribute('data-id');
                if (!id) return;

                if (isCtrlPressed) {
                    if (!currentGroupIds.includes(id)) {
                        currentGroupIds.push(id);
                        this.style.setProperty('background-color', '#5a5c69', 'important');
                        this.style.setProperty('color', '#fff', 'important');
                    }
                } else {
                    if (selectedTags.has(id)) selectedTags.delete(id);
                    else selectedTags.set(id, {
                        word: this.dataset.word,
                        color: '#1cc88a',
                        groupId: null
                    });
                    updateUI();
                }
            });
        });

        function updateUI() {
            document.querySelectorAll('.query-token').forEach(b => {
                b.style.removeProperty('background-color');
                b.style.removeProperty('color');
                b.classList.remove('active');
            });
            selectedTags.forEach((data, id) => {
                const el = document.querySelector(`[data-id="${id}"]`);
                if (el) {
                    Object.assign(el.style, {
                        backgroundColor: data.color,
                        borderColor: data.color,
                        color: '#fff'
                    });
                    el.classList.add('active');
                }
            });
            const cb = document.getElementById('count-badge');
            if (cb) cb.innerText = selectedTags.size;
        }

        /* ── 5. LOGICA MODAL & DRAG/DROP ─────────────────────────────────────── */

        btnSubmit.addEventListener('click', function() {
            sourceZone.innerHTML = '';
            rowsContainer.innerHTML = '';
            if (selectedTags.size === 0 && customCriteria.size === 0) addNewRow();

            customCriteria.forEach(text => sourceZone.appendChild(createDraggable(text)));

            const groups = {};
            const singles = [];
            selectedTags.forEach(data => {
                if (data.groupId) {
                    if (!groups[data.groupId]) groups[data.groupId] = {
                        color: data.color,
                        words: []
                    };
                    groups[data.groupId].words.push(data.word);
                } else singles.push(data.word);
            });

            Object.values(groups).forEach(g => {
                const rId = addNewRow();
                const row = document.getElementById(rId);
                row.style.borderLeftColor = g.color;
                const zone = row.querySelector('.drop-zone-row');
                g.words.forEach(w => zone.appendChild(createDraggable(w)));
            });
            singles.forEach(w => sourceZone.appendChild(createDraggable(w)));

            refreshAllPreviews();
            bootstrap.Modal.getOrCreateInstance(document.getElementById('modalQueryBuilder')).show();
        });

        function createDraggable(word) {
            const div = document.createElement('div');
            div.className = 'draggable-item';
            div.draggable = true;
            div.innerText = word;
            div.addEventListener('dragstart', () => div.classList.add('dragging'));
            div.addEventListener('dragend', () => div.classList.remove('dragging'));
            return div;
        }

        function addNewRow() {
            const id = 'row-' + Math.random().toString(36).substr(2, 9);
            const html = `
            <div class="query-row card mb-2 shadow-sm border-0" id="${id}" style="border-left: 4px solid #4e73df;">
                <div class="card-body p-2">
                    <div class="row align-items-center g-2">
                        <div class="col"><div class="drop-zone-row d-flex flex-wrap align-items-center gap-1 p-2 rounded" style="min-height:40px; background:#f8f9fc; border: 1px dashed #cfd8dc;"></div></div>
                        <div class="col-md-4 border-start ps-3">
                            <div class="d-flex justify-content-between"><small class="text-muted fw-bold" style="font-size:0.65rem;">STRINGA</small>
                            <button type="button" class="btn btn-link text-danger p-0 btn-remove-row"><i class="bi bi-trash3"></i></button></div>
                            <span class="string-preview-box fw-bold text-dark small text-truncate" style="font-family:monospace; display:block;"></span>
                        </div>
                    </div>
                </div>
            </div>`;
            rowsContainer.insertAdjacentHTML('beforeend', html);
            const r = document.getElementById(id);
            const z = r.querySelector('.drop-zone-row');
            z.addEventListener('dragover', e => e.preventDefault());
            z.addEventListener('drop', () => {
                const d = document.querySelector('.dragging');
                if (d) {
                    z.appendChild(d);
                    refreshAllPreviews();
                }
            });
            r.querySelector('.btn-remove-row').addEventListener('click', () => {
                z.querySelectorAll('.draggable-item').forEach(i => sourceZone.appendChild(i));
                r.remove();
                refreshAllPreviews();
            });
            return id;
        }

        function refreshAllPreviews() {
            document.querySelectorAll('.query-row').forEach(row => {
                const txt = [...row.querySelectorAll('.draggable-item')].map(el => el.innerText.trim()).join(' ');
                row.querySelector('.string-preview-box').innerText = txt;
            });
        }

        /* ── 6. INVIO FINALE ─────────────────────────────────────────────────── */

        const btnSendAll = document.getElementById('send-all');
        if (btnSendAll) {
            btnSendAll.addEventListener('click', function() {
                const finalData = [];
                document.querySelectorAll('.query-row').forEach(row => {
                    const words = [...row.querySelectorAll('.draggable-item')].map(el => el.innerText.trim());
                    if (words.length > 0) finalData.push(words.join(' '));
                });
                document.querySelectorAll('#source-words .draggable-item').forEach(item => {
                    finalData.push(item.innerText.trim());
                });

                if (finalData.length === 0) {
                    alert("Seleziona almeno un criterio!");
                    return;
                }

                const hiddenInput = document.getElementById('input-selected-words');
                if (hiddenInput && mainForm) {
                    hiddenInput.value = JSON.stringify(finalData);
                    showAllLoaders("Analisi in corso...");
                    mainForm.submit();
                }
            });
        }

        // Gestione input manuale
        const btnAddCustom = document.getElementById('btn-add-custom');
        const customInput = document.getElementById('custom-criterion-input');

        function addManual() {
            const val = customInput.value.trim();
            if (val && !customCriteria.has(val)) {
                customCriteria.add(val);
                sourceZone.prepend(createDraggable(val));
                customInput.value = "";
                refreshAllPreviews();
            }
        }
        if (btnAddCustom) btnAddCustom.addEventListener('click', addManual);
        if (customInput) customInput.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') addManual();
        });

    });
</script>

<?php require_once PATH_TEMPLATE . 'inc/AdmTplEnd-2.php'; ?>