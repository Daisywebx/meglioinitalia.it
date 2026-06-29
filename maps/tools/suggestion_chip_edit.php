<?php

declare(strict_types=1);

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
//require_once __DIR__ . '/../includes/portal_region_helper.php';
require_once __DIR__ . '/../includes/suggestion_chip_helper.php';

// IMPOSTAZIONI DASHBOARD X ADMIN
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Db\DatabaseManager;

try {
    $db = DatabaseManager::getInstance();
    $pdo = $db->getPdo();
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (Exception $e) {
    http_response_code(500);
    echo 'DB connection error';
    exit;
}

/* =========================================================
 * OPTIONS FORM
 * ========================================================= */
$categorie = [
    'STORIA',
    'TRADIZIONE',
    'INSOLITO',
    'RELAX',
    'FOOD & WINE',
    'WEEKEND',
    'MARE',
    'SPIRITUALITÀ',
];

$stati = ['draft', 'active', 'hidden', 'archived'];
$sorgenti = ['editoriale', 'utente_approvato', 'ibrido'];
$badgeColors = ['primary', 'secondary', 'success', 'danger', 'warning', 'info', 'dark'];
$iconOptions = getChipIconOptions();
$regions = loadAllRegions($pdo);

/* =========================================================
 * INIT
 * ========================================================= */
$errors = [];
$successMsg = '';

$chipId = isset($_GET['id']) ? max(0, (int)$_GET['id']) : 0;
$action = isset($_GET['action']) ? trim((string)$_GET['action']) : '';

$chip = buildDefaultChip();
$regionRows = [];

/* =========================================================
 * AZIONI RAPIDE
 * ========================================================= */
if ($chipId > 0 && $action !== '') {
    try {
        if ($action === 'hide') {
            setChipStatus($pdo, $chipId, 'hidden');
            header('Location: suggestion_chip_edit.php?id=' . $chipId . '&saved=1');
            exit;
        }

        if ($action === 'archive') {
            setChipStatus($pdo, $chipId, 'archived');
            header('Location: suggestion_chip_edit.php?id=' . $chipId . '&saved=1');
            exit;
        }

        if ($action === 'activate') {
            setChipStatus($pdo, $chipId, 'active');
            header('Location: suggestion_chip_edit.php?id=' . $chipId . '&saved=1');
            exit;
        }

        if ($action === 'duplicate') {
            $newChipId = duplicateChip($pdo, $chipId);
            header('Location: suggestion_chip_edit.php?id=' . $newChipId . '&saved=1');
            exit;
        }
    } catch (Throwable $e) {
        $errors[] = 'Errore azione: ' . $e->getMessage();
    }
}

/* =========================================================
 * LOAD INITIAL
 * ========================================================= */
if ($chipId > 0) {
    $loaded = loadChipById($pdo, $chipId);
    if (!$loaded) {
        http_response_code(404);
        echo 'Suggerimento non trovato';
        exit;
    }

    $chip = $loaded;
    $regionRows = loadChipRegions($pdo, $chipId);
}

/* =========================================================
 * POST SAVE
 * ========================================================= */
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $chipId = getIntFromArray($_POST, 'chip_id');

    $chip = [
        'chip_id' => $chipId,
        'codice_chip' => normalizeChipCode(getStringFromArray($_POST, 'codice_chip', 80)),
        'titolo' => getStringFromArray($_POST, 'titolo', 150),
        'prompt_text' => getStringFromArray($_POST, 'prompt_text', 10000),
        'categoria' => getStringFromArray($_POST, 'categoria', 50),
        'descrizione_breve' => getStringFromArray($_POST, 'descrizione_breve', 255),
        'icona' => getStringFromArray($_POST, 'icona', 50),
        'colore_badge' => getStringFromArray($_POST, 'colore_badge', 30),
        'stato' => getStringFromArray($_POST, 'stato', 30),
        'sorgente' => getStringFromArray($_POST, 'sorgente', 30),
        'priority_score' => max(0, getIntFromArray($_POST, 'priority_score')),
        'is_featured' => isset($_POST['is_featured']) ? 1 : 0,
    ];

    $postRegions = $_POST['region'] ?? [];
    if (!is_array($postRegions)) {
        $postRegions = [];
    }

    $errors = validateChipData($pdo, $chip, $chipId);

    if (!$errors) {
        try {
            $pdo->beginTransaction();

            $savedChipId = saveChip($pdo, $chip, $chipId);
            saveChipRegions($pdo, $savedChipId, $regions, $postRegions);

            $pdo->commit();

            header('Location: suggestion_chip_edit.php?id=' . $savedChipId . '&saved=1');
            exit;
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            $errors[] = 'Errore in salvataggio: ' . $e->getMessage();
        }
    }

    $chip['chip_id'] = $chipId;
    $regionRows = [];
}

if (isset($_GET['saved']) && (int)$_GET['saved'] === 1) {
    $successMsg = 'Suggerimento salvato correttamente.';
}

if (!$regionRows && $chipId > 0) {
    $regionRows = loadChipRegions($pdo, $chipId);
}

/* =========================================================
 * MAPPA REGIONI PER RENDERING
 * ========================================================= */
$regionValueMap = [];

foreach ($regionRows as $row) {
    $regioneId = (int)$row['regione_id'];
    $regionValueMap[$regioneId] = [
        'selected' => ((int)($row['chip_region_id'] ?? 0) > 0),
        'attivo' => ((int)($row['attivo'] ?? 0) === 1),
        'ordinamento' => ($row['ordinamento'] !== null ? (int)$row['ordinamento'] : 999),
        'titolo_override' => (string)($row['titolo_override'] ?? ''),
        'descrizione_override' => (string)($row['descrizione_override'] ?? ''),
        'prompt_override' => (string)($row['prompt_override'] ?? ''),
    ];
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $postRegions = $_POST['region'] ?? [];
    if (is_array($postRegions)) {
        foreach ($regions as $region) {
            $regioneId = (int)$region['regione_id'];
            $cfg = $postRegions[$regioneId] ?? null;

            if (is_array($cfg)) {
                $regionValueMap[$regioneId] = [
                    'selected' => !empty($cfg['selected']),
                    'attivo' => !empty($cfg['attivo']),
                    'ordinamento' => isset($cfg['ordinamento']) ? (int)$cfg['ordinamento'] : 999,
                    'titolo_override' => trim((string)($cfg['titolo_override'] ?? '')),
                    'descrizione_override' => trim((string)($cfg['descrizione_override'] ?? '')),
                    'prompt_override' => trim((string)($cfg['prompt_override'] ?? '')),
                ];
            }
        }
    }
}

$isEdit = ((int)$chip['chip_id'] > 0);
$previewIconMeta = getChipIconMeta($chip['icona'] ?? '');
?>
<!doctype html>
<html lang="it">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= $isEdit ? 'Modifica' : 'Nuovo' ?> suggerimento AI</title>

    <link rel="stylesheet" href="/js/bootstrap/css/bootstrap.min.css">
    <link rel="stylesheet" href="/pagine/fontawesome6/css/all.min.css">
    <link rel="stylesheet" href="/easyAdmin/dashboard/css/AdmStile.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0">

    <style>
        .form-label {
            font-size: .88rem;
            font-weight: 600;
            margin-bottom: .25rem;
        }

        .code-chip-preview {
            font-family: monospace;
            color: #6c757d;
            font-size: .9rem;
        }

        .region-table textarea {
            min-width: 260px;
            font-size: .9rem;
        }

        .sticky-actions {
            position: sticky;
            top: 0;
            z-index: 20;
            background: #fff;
        }

        .preview-chip {
            border: 1px solid #dee2e6;
            border-radius: .75rem;
            padding: 1rem;
            background: #fff;
        }

        .preview-badge {
            display: inline-block;
            padding: .25rem .6rem;
            border-radius: 999px;
            font-size: .75rem;
            font-weight: 700;
            border: 1px solid #dee2e6;
            background: #f8f9fa;
        }

        .small-muted {
            font-size: .86rem;
            color: #6c757d;
        }

        .material-symbols-outlined {
            font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 24;
            font-size: 20px;
            line-height: 1;
            vertical-align: middle;
        }

        .preview-icon-badge {
            display: inline-flex;
            align-items: center;
            gap: .35rem;
            padding: .2rem .55rem;
            border-radius: 999px;
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            font-size: .78rem;
        }

        .preview-chip.is-primary .preview-badge {
            background: #0d6efd;
            color: #fff;
            border-color: #0d6efd;
        }

        .preview-chip.is-secondary .preview-badge {
            background: #6c757d;
            color: #fff;
            border-color: #6c757d;
        }

        .preview-chip.is-success .preview-badge {
            background: #198754;
            color: #fff;
            border-color: #198754;
        }

        .preview-chip.is-danger .preview-badge {
            background: #dc3545;
            color: #fff;
            border-color: #dc3545;
        }

        .preview-chip.is-warning .preview-badge {
            background: #ffc107;
            color: #212529;
            border-color: #ffc107;
        }

        .preview-chip.is-info .preview-badge {
            background: #0dcaf0;
            color: #212529;
            border-color: #0dcaf0;
        }

        .preview-chip.is-dark .preview-badge {
            background: #212529;
            color: #fff;
            border-color: #212529;
        }
    </style>
</head>

<body>
    <div class="container-fluid py-4">
        <div class="sticky-actions pb-3 mb-3 border-bottom">
            <div class="d-flex gap-2 flex-wrap">
                <a href="suggestion_chip_list.php" class="btn btn-outline-secondary">
                    <i class="fa-solid fa-arrow-left me-1"></i> Elenco
                </a>

                <?php if ($isEdit): ?>
                    <a href="suggestion_chip_edit.php?id=<?= (int)$chip['chip_id'] ?>&action=duplicate" class="btn btn-outline-primary">
                        <i class="fa-regular fa-copy me-1"></i> Duplica
                    </a>

                    <?php if (($chip['stato'] ?? '') !== 'active'): ?>
                        <a href="suggestion_chip_edit.php?id=<?= (int)$chip['chip_id'] ?>&action=activate" class="btn btn-outline-success">
                            <i class="fa-solid fa-eye me-1"></i> Attiva
                        </a>
                    <?php endif; ?>

                    <?php if (($chip['stato'] ?? '') !== 'hidden'): ?>
                        <a href="suggestion_chip_edit.php?id=<?= (int)$chip['chip_id'] ?>&action=hide" class="btn btn-outline-warning">
                            <i class="fa-solid fa-eye-slash me-1"></i> Disattiva
                        </a>
                    <?php endif; ?>

                    <?php if (($chip['stato'] ?? '') !== 'archived'): ?>
                        <a href="suggestion_chip_edit.php?id=<?= (int)$chip['chip_id'] ?>&action=archive" class="btn btn-outline-dark">
                            <i class="fa-solid fa-box-archive me-1"></i> Archivia
                        </a>
                    <?php endif; ?>
                <?php endif; ?>

                <button type="submit" form="chipForm" class="btn btn-primary">
                    <i class="fa-solid fa-floppy-disk me-1"></i> Salva
                </button>
            </div>
        </div>

        <?php if ($successMsg !== ''): ?>
            <div class="alert alert-success"><?= h($successMsg) ?></div>
        <?php endif; ?>

        <?php if ($errors): ?>
            <div class="alert alert-danger">
                <div class="fw-semibold mb-1">Correggi questi punti:</div>
                <ul class="mb-0">
                    <?php foreach ($errors as $err): ?>
                        <li><?= h($err) ?></li>
                    <?php endforeach; ?>
                </ul>
            </div>
        <?php endif; ?>

        <form id="chipForm" method="post" novalidate>
            <input type="hidden" name="chip_id" value="<?= (int)$chip['chip_id'] ?>">

            <div class="row g-4">
                <div class="col-12 col-xl-8">
                    <div class="card shadow-sm mb-4">
                        <div class="card-header"><strong>Dati generali</strong></div>
                        <div class="card-body">
                            <div class="row g-3">
                                <div class="col-md-4">
                                    <label class="form-label" for="codice_chip">Codice chip</label>
                                    <input type="text" class="form-control" id="codice_chip" name="codice_chip" value="<?= h($chip['codice_chip']) ?>" maxlength="80" required>
                                    <div class="code-chip-preview mt-1"><?= h($chip['codice_chip']) ?></div>
                                </div>

                                <div class="col-md-8">
                                    <label class="form-label" for="titolo">Titolo</label>
                                    <input type="text" class="form-control" id="titolo" name="titolo" value="<?= h($chip['titolo']) ?>" maxlength="150" required>
                                </div>

                                <div class="col-12">
                                    <label class="form-label" for="prompt_text">Prompt base</label>
                                    <textarea class="form-control" id="prompt_text" name="prompt_text" rows="5" required><?= h($chip['prompt_text']) ?></textarea>
                                </div>

                                <div class="col-12">
                                    <label class="form-label" for="descrizione_breve">Descrizione breve</label>
                                    <textarea class="form-control" id="descrizione_breve" name="descrizione_breve" rows="2"><?= h($chip['descrizione_breve']) ?></textarea>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label" for="categoria">Categoria</label>
                                    <select class="form-select" id="categoria" name="categoria" required>
                                        <option value="">Seleziona...</option>
                                        <?php foreach ($categorie as $cat): ?>
                                            <option value="<?= h($cat) ?>" <?= $chip['categoria'] === $cat ? 'selected' : '' ?>><?= h($cat) ?></option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label" for="stato">Stato</label>
                                    <select class="form-select" id="stato" name="stato" required>
                                        <?php foreach ($stati as $val): ?>
                                            <option value="<?= h($val) ?>" <?= $chip['stato'] === $val ? 'selected' : '' ?>><?= h($val) ?></option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label" for="sorgente">Sorgente</label>
                                    <select class="form-select" id="sorgente" name="sorgente" required>
                                        <?php foreach ($sorgenti as $val): ?>
                                            <option value="<?= h($val) ?>" <?= $chip['sorgente'] === $val ? 'selected' : '' ?>><?= h($val) ?></option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>

                                <div class="col-md-3">
                                    <label class="form-label" for="priority_score">Priority score</label>
                                    <input type="number" class="form-control" id="priority_score" name="priority_score" value="<?= (int)$chip['priority_score'] ?>" min="0" step="1">
                                </div>

                                <div class="col-md-4">
                                    <label class="form-label" for="icona">Icona</label>
                                    <select class="form-select" id="icona" name="icona">
                                        <option value="">Seleziona...</option>
                                        <?php foreach ($iconOptions as $groupLabel => $items): ?>
                                            <optgroup label="<?= h($groupLabel) ?>">
                                                <?php foreach ($items as $iconValue => $iconLabel): ?>
                                                    <option value="<?= h($iconValue) ?>" <?= ($chip['icona'] ?? '') === $iconValue ? 'selected' : '' ?>>
                                                        <?= h($iconLabel) ?> (<?= h($iconValue) ?>)
                                                    </option>
                                                <?php endforeach; ?>
                                            </optgroup>
                                        <?php endforeach; ?>
                                    </select>
                                </div>

                                <div class="col-md-4">
                                    <label class="form-label" for="colore_badge">Colore badge</label>
                                    <select class="form-select" id="colore_badge" name="colore_badge">
                                        <option value="">Seleziona...</option>
                                        <?php foreach ($badgeColors as $val): ?>
                                            <option value="<?= h($val) ?>" <?= $chip['colore_badge'] === $val ? 'selected' : '' ?>><?= h($val) ?></option>
                                        <?php endforeach; ?>
                                    </select>
                                </div>

                                <div class="col-md-4 d-flex align-items-end">
                                    <div class="form-check form-switch mb-2">
                                        <input class="form-check-input" type="checkbox" id="is_featured" name="is_featured" value="1" <?= (int)$chip['is_featured'] === 1 ? 'checked' : '' ?>>
                                        <label class="form-check-label" for="is_featured">Featured</label>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card shadow-sm">
                        <div class="card-header d-flex justify-content-between align-items-center flex-wrap gap-2">
                            <strong>Associazioni regionali</strong>
                            <div class="d-flex gap-2">
                                <button type="button" class="btn btn-sm btn-outline-primary" id="btnSelectAll">Seleziona tutte</button>
                                <button type="button" class="btn btn-sm btn-outline-secondary" id="btnDeselectAll">Deseleziona tutte</button>
                                <button type="button" class="btn btn-sm btn-outline-success" id="btnActivateSelected">Attiva selezionate</button>
                            </div>
                        </div>
                        <div class="card-body p-0">
                            <div class="table-responsive region-table">
                                <table class="table table-sm table-hover mb-0 align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th style="width:70px;">Usa</th>
                                            <th style="width:170px;">Regione</th>
                                            <th style="width:80px;">Attiva</th>
                                            <th style="width:100px;">Ord.</th>
                                            <th style="min-width:220px;">Titolo override</th>
                                            <th style="min-width:260px;">Descrizione override</th>
                                            <th style="min-width:320px;">Prompt override</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <?php foreach ($regions as $region): ?>
                                            <?php
                                            $regioneId = (int)$region['regione_id'];
                                            $rv = $regionValueMap[$regioneId] ?? [
                                                'selected' => false,
                                                'attivo' => true,
                                                'ordinamento' => 999,
                                                'titolo_override' => '',
                                                'descrizione_override' => '',
                                                'prompt_override' => '',
                                            ];
                                            ?>
                                            <tr>
                                                <td><input class="form-check-input region-selected" type="checkbox" name="region[<?= $regioneId ?>][selected]" value="1" <?= !empty($rv['selected']) ? 'checked' : '' ?>></td>
                                                <td>
                                                    <div class="fw-semibold"><?= h($region['nome']) ?></div>
                                                    <div class="small text-muted"><?= h($region['slug']) ?></div>
                                                </td>
                                                <td><input class="form-check-input region-active" type="checkbox" name="region[<?= $regioneId ?>][attivo]" value="1" <?= !empty($rv['attivo']) ? 'checked' : '' ?>></td>
                                                <td><input type="number" class="form-control form-control-sm" name="region[<?= $regioneId ?>][ordinamento]" value="<?= (int)$rv['ordinamento'] ?>" min="0" step="1"></td>
                                                <td><input type="text" class="form-control form-control-sm" name="region[<?= $regioneId ?>][titolo_override]" value="<?= h((string)$rv['titolo_override']) ?>"></td>
                                                <td><textarea class="form-control form-control-sm" name="region[<?= $regioneId ?>][descrizione_override]" rows="2"><?= h((string)$rv['descrizione_override']) ?></textarea></td>
                                                <td><textarea class="form-control form-control-sm" name="region[<?= $regioneId ?>][prompt_override]" rows="3"><?= h((string)$rv['prompt_override']) ?></textarea></td>
                                            </tr>
                                        <?php endforeach; ?>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-xl-4">
                    <div class="card shadow-sm mb-4">
                        <div class="card-header"><strong>Anteprima</strong></div>
                        <div class="card-body">
                            <div class="preview-chip" id="chipPreviewBox">
                                <div class="d-flex align-items-center gap-2 mb-2">
                                    <span class="preview-badge" id="previewBadge"><?= h($chip['categoria'] ?: 'Categoria') ?></span>
                                    <span class="preview-icon-badge" id="previewIconWrap" <?= ($chip['icona'] ?? '') === '' ? 'style="display:none;"' : '' ?>>
                                        <span class="material-symbols-outlined" id="previewIconGlyph"><?= h($previewIconMeta['glyph']) ?></span>
                                        <span id="previewIconLabel"><?= h($previewIconMeta['label']) ?></span>
                                    </span>
                                </div>
                                <h5 class="mt-2 mb-2" id="previewTitle"><?= h($chip['titolo'] ?: 'Titolo suggerimento') ?></h5>
                                <div class="small-muted mb-2 code-chip-preview" id="previewCode"><?= h($chip['codice_chip'] ?: 'codice_chip') ?></div>
                                <div class="small-muted mb-3" id="previewDescription"><?= h($chip['descrizione_breve'] ?: 'Descrizione breve del suggerimento') ?></div>
                                <div class="border rounded p-3 bg-light">
                                    <div class="fw-semibold small mb-2">Prompt base</div>
                                    <div id="previewPrompt" style="white-space: pre-wrap; line-height: 1.35;"><?= h($chip['prompt_text'] ?: 'Prompt...') ?></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card shadow-sm">
                        <div class="card-header"><strong>Note</strong></div>
                        <div class="card-body">
                            <div class="small text-muted">
                                Le associazioni regionali non selezionate vengono rimosse.
                                Gli override sono opzionali: se lasciati vuoti, il frontend usa i valori base del chip.
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </form>
    </div>

    <script src="/js/bootstrap/js/bootstrap.bundle.min.js"></script>
    <script>
        const CHIP_ICON_MAP = {
            castle: {
                glyph: 'castle',
                label: 'Castello'
            },
            church: {
                glyph: 'church',
                label: 'Chiesa / Abbazia'
            },
            museum: {
                glyph: 'museum',
                label: 'Museo'
            },
            monument: {
                glyph: 'account_balance',
                label: 'Monumento / Sito storico'
            },
            archaeology: {
                glyph: 'history_edu',
                label: 'Archeologia'
            },
            village: {
                glyph: 'location_city',
                label: 'Borgo / Centro storico'
            },
            tower: {
                glyph: 'home_work',
                label: 'Torre / Rocca'
            },
            palace: {
                glyph: 'account_balance',
                label: 'Palazzo / Villa storica'
            },
            legend: {
                glyph: 'auto_stories',
                label: 'Leggende / Racconti'
            },
            mountain: {
                glyph: 'terrain',
                label: 'Montagna'
            },
            sea: {
                glyph: 'waves',
                label: 'Mare'
            },
            lake: {
                glyph: 'water',
                label: 'Lago'
            },
            river: {
                glyph: 'water',
                label: 'Fiume'
            },
            forest: {
                glyph: 'forest',
                label: 'Bosco'
            },
            park: {
                glyph: 'park',
                label: 'Parco naturale'
            },
            cave: {
                glyph: 'landscape',
                label: 'Grotta / Paesaggio'
            },
            waterfall: {
                glyph: 'waterfall_chart',
                label: 'Cascata'
            },
            viewpoint: {
                glyph: 'photo_camera',
                label: 'Belvedere'
            },
            sunset: {
                glyph: 'wb_twilight',
                label: 'Tramonto'
            },
            walk: {
                glyph: 'directions_walk',
                label: 'Passeggiata'
            },
            hiking: {
                glyph: 'hiking',
                label: 'Trekking / Sentiero'
            },
            bike: {
                glyph: 'directions_bike',
                label: 'Bici'
            },
            trail: {
                glyph: 'route',
                label: 'Percorso / Traccia'
            },
            pilgrimage: {
                glyph: 'conversion_path',
                label: 'Cammino spirituale'
            },
            route: {
                glyph: 'route',
                label: 'Itinerario'
            },
            food: {
                glyph: 'restaurant',
                label: 'Cucina locale'
            },
            wine: {
                glyph: 'wine_bar',
                label: 'Vino / Cantine'
            },
            olive_oil: {
                glyph: 'nutrition',
                label: 'Olio'
            },
            market: {
                glyph: 'storefront',
                label: 'Mercato / Botteghe'
            },
            bakery: {
                glyph: 'bakery_dining',
                label: 'Forno / Panificio'
            },
            sweets: {
                glyph: 'cake',
                label: 'Dolci'
            },
            cheese: {
                glyph: 'lunch_dining',
                label: 'Formaggi'
            },
            beach: {
                glyph: 'beach_access',
                label: 'Spiaggia'
            },
            boat: {
                glyph: 'sailing',
                label: 'Barca / Navigazione'
            },
            island: {
                glyph: 'travel',
                label: 'Isola / Arcipelago'
            },
            relax: {
                glyph: 'spa',
                label: 'Relax / Benessere'
            },
            festival: {
                glyph: 'celebration',
                label: 'Festa / Evento'
            },
            artisan: {
                glyph: 'handyman',
                label: 'Artigianato'
            },
            photography: {
                glyph: 'photo_camera',
                label: 'Fotografia'
            },
            train: {
                glyph: 'train',
                label: 'Treno / Ferrovia storica'
            },
            hidden_gem: {
                glyph: 'diamond',
                label: 'Luogo nascosto'
            },
            unusual: {
                glyph: 'flare',
                label: 'Insolito / Curioso'
            },
            spirituality: {
                glyph: 'self_improvement',
                label: 'Spiritualità'
            },
            sanctuary: {
                glyph: 'church',
                label: 'Santuario'
            },
            tradition: {
                glyph: 'theater_comedy',
                label: 'Tradizione locale'
            }
        };

        function setText(id, value, fallback = '') {
            const el = document.getElementById(id);
            if (!el) return;
            el.textContent = (value && value.trim() !== '') ? value : fallback;
        }

        function syncChipPreview() {
            const codice = document.getElementById('codice_chip')?.value || '';
            const titolo = document.getElementById('titolo')?.value || '';
            const categoria = document.getElementById('categoria')?.value || '';
            const descrizione = document.getElementById('descrizione_breve')?.value || '';
            const prompt = document.getElementById('prompt_text')?.value || '';
            const icona = document.getElementById('icona')?.value || '';
            const colore = document.getElementById('colore_badge')?.value || '';

            setText('previewCode', codice, 'codice_chip');
            setText('previewTitle', titolo, 'Titolo suggerimento');
            setText('previewBadge', categoria, 'Categoria');
            setText('previewDescription', descrizione, 'Descrizione breve del suggerimento');
            setText('previewPrompt', prompt, 'Prompt...');

            const iconWrap = document.getElementById('previewIconWrap');
            const iconGlyph = document.getElementById('previewIconGlyph');
            const iconLabel = document.getElementById('previewIconLabel');

            if (iconWrap && iconGlyph && iconLabel) {
                if (icona && CHIP_ICON_MAP[icona]) {
                    iconWrap.style.display = '';
                    iconGlyph.textContent = CHIP_ICON_MAP[icona].glyph;
                    iconLabel.textContent = CHIP_ICON_MAP[icona].label;
                } else if (icona) {
                    iconWrap.style.display = '';
                    iconGlyph.textContent = 'sell';
                    iconLabel.textContent = icona;
                } else {
                    iconWrap.style.display = 'none';
                    iconGlyph.textContent = 'sell';
                    iconLabel.textContent = '';
                }
            }

            const box = document.getElementById('chipPreviewBox');
            if (box) {
                box.classList.remove('is-primary', 'is-secondary', 'is-success', 'is-danger', 'is-warning', 'is-info', 'is-dark');
                if (colore.trim() !== '') {
                    box.classList.add('is-' + colore.trim());
                }
            }
        }

        document.getElementById('btnSelectAll')?.addEventListener('click', function() {
            document.querySelectorAll('.region-selected').forEach(function(el) {
                el.checked = true;
            });
        });

        document.getElementById('btnDeselectAll')?.addEventListener('click', function() {
            document.querySelectorAll('.region-selected').forEach(function(el) {
                el.checked = false;
            });
        });

        document.getElementById('btnActivateSelected')?.addEventListener('click', function() {
            document.querySelectorAll('tbody tr').forEach(function(row) {
                const selected = row.querySelector('.region-selected');
                const active = row.querySelector('.region-active');
                if (selected && active && selected.checked) {
                    active.checked = true;
                }
            });
        });

        ['codice_chip', 'titolo', 'categoria', 'descrizione_breve', 'prompt_text', 'icona', 'colore_badge']
        .forEach(function(id) {
            const el = document.getElementById(id);
            if (!el) return;
            el.addEventListener('input', syncChipPreview);
            el.addEventListener('change', syncChipPreview);
        });

        syncChipPreview();
    </script>
</body>

</html>