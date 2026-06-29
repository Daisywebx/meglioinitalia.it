<?php

/* 

La seguente pagina permette di elaborare l'output in formato XLSX della Google Search Console.

*/

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\View\Components\FlashMessage;
use PhpOffice\PhpSpreadsheet\IOFactory;

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Gestione GSC", "/easyAdmin-php/admin/analisi-gsc");

// --- Legge il primo file .xlsx nella cartella ---
$directory = $_SERVER['DOCUMENT_ROOT'] . '/easyUp/output-google-search-console/*.xlsx';
$files = glob($directory);

$rows = [];
$error = '';

if (empty($files)) {
    $error = 'Nessun file .xlsx trovato nella cartella specificata.';
} else {
    $filePath = $files[0];
    try {
        $spreadsheet = IOFactory::load($filePath);

        // Legge il foglio "Query"
        $sheet = $spreadsheet->getSheetByName('Query');
        if (!$sheet) {
            throw new Exception('Foglio "Query" non trovato nel file.');
        }

        $data = $sheet->toArray(null, true, true, true);

        // Prima riga = intestazioni → mappa nome colonna => indice (0-based)
        $headerRow = array_values(array_shift($data));
        $colMap = [];
        foreach ($headerRow as $i => $name) {
            if ($name !== null) {
                $colMap[strtolower(trim((string)$name))] = $i;
            }
        }

        // Indici colonne (fallback posizionale se l'intestazione non combacia)
        $iQuery       = $colMap['query']       ?? 0;
        $iClic        = $colMap['clic']        ?? 1;
        $iImpressioni = $colMap['impressioni'] ?? 2;
        $iCtr         = $colMap['ctr']         ?? 3;
        $iPosizione   = $colMap['posizione']   ?? 4;

        foreach ($data as $row) {
            $vals = array_values($row);
            if (count($vals) < 5) continue;
            $query = trim((string)($vals[$iQuery] ?? ''));
            if ($query === '') continue;
            $rows[] = [
                'query'       => $query,
                'clic'        => (int)($vals[$iClic] ?? 0),
                'impressioni' => (int)($vals[$iImpressioni] ?? 0),
                'ctr'         => str_replace(['%', ','], ['', '.'], (string)($vals[$iCtr] ?? '0')),
                'posizione'   => str_replace(',', '.', (string)($vals[$iPosizione] ?? '0')),
            ];
        }

        // Ordina per Impressioni decrescente
        usort($rows, fn($a, $b) => $b['impressioni'] - $a['impressioni']);

        // Prendi le prime 50
        $rows = array_slice($rows, 0, 50);
    } catch (Exception $e) {
        $error = 'Errore nella lettura del file: ' . htmlspecialchars($e->getMessage());
    }
}

// Prepara i dati JSON per Google Charts
$chartDataImprClic  = [['Query', 'Impressioni', 'Clic']];
$chartDataCTR       = [['Query', 'CTR (%)']];
$chartDataPosizione = [['Query', 'Posizione media']];
$tableData          = [];

foreach ($rows as $r) {
    // Tronca query lunghe nell'etichetta grafico per leggibilità
    $label = htmlspecialchars(mb_strlen($r['query']) > 40 ? mb_substr($r['query'], 0, 37) . '…' : $r['query']);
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
$jsonTable     = json_encode($tableData);
$nomeFile      = isset($filePath) ? basename($filePath) : '';

require_once $pathTemplate . '/inc/AdmTplStart.php';

?>
<script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>

<style>
    <?php require_once $_SERVER['DOCUMENT_ROOT'] . "/easyAdmin-php/dashboard/css/style-dashboard.css"; ?>
</style>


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

    <div class="container px-4 py-4">

        <?php echo FlashMessage::display(); ?>

        <!-- Info file -->
        <p class="text-muted small mb-3">
            <i class="bi bi-file-earmark-spreadsheet me-1"></i>
            File: <strong><?= htmlspecialchars($nomeFile) ?></strong>
            &nbsp;·&nbsp; Top 50 risultati ordinati per Impressioni
        </p>

        <!-- ── KPI row ── -->
        <div class="row g-3 mb-4">

            <div class="col-12 col-sm-6 col-xl">
                <div class="kpi-card kpi-blue">
                    <div class="kpi-icon-wrap"><i class="bi bi-eye"></i></div>
                    <div class="kpi-content">
                        <div class="kpi-label">Impressioni Totali</div>
                        <div class="kpi-value"><?= number_format($totImpressioni, 0, ',', '.') ?></div>
                        <div class="kpi-sub"><span class="kpi-sub-dot"></span> top 50 per impressioni</div>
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
                        <div class="kpi-label">Record Analizzati</div>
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
                                <div class="chart-title-sub">Top 50 · ordinati per impressioni decrescenti</div>
                            </div>
                        </div>
                    </div>
                    <div class="chart-card-body">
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
                                <div class="chart-title-sub">Percentuale di click per data</div>
                            </div>
                        </div>
                    </div>
                    <div class="chart-card-body">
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
                        <div id="chart_posizione" style="height:240px; width:100%;"></div>
                    </div>
                </div>
            </div>

        </div><!-- /Grafici -->

        <!-- ── Tabella ── -->
        <div class="chart-card">
            <div class="chart-card-header chart-header-blue">
                <div class="chart-card-title">
                    <div class="chart-header-icon"><i class="bi bi-table"></i></div>
                    <div>
                        <div class="chart-title-text">Dati Tabellari</div>
                        <div class="chart-title-sub">Top 50 · ordinati per impressioni decrescenti</div>
                    </div>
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
                                    <td class="small"><?= htmlspecialchars($r['query']) ?></td>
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

    </div><!-- /container-fluid -->

<?php endif; ?>

<?
require_once $pathTemplate . "/inc/AdmTplEnd-1.php";
?>

<script>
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

        // 1. Impressioni + Clic (combo)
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
        new google.visualization.ComboChart(document.getElementById('chart_impressioni_clic')).draw(dtIC, optIC);

        // 2. CTR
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
        new google.visualization.AreaChart(document.getElementById('chart_ctr')).draw(dtCTR, optCTR);

        // 3. Posizione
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
                },
                gridlines: {
                    color: '#f0f0f0'
                },
                baselineColor: '#dee2e6',
            },
        });
        new google.visualization.LineChart(document.getElementById('chart_posizione')).draw(dtPos, optPos);
    }
</script>

<?
require_once $pathTemplate . "/inc/AdmTplEnd-2.php";
?>