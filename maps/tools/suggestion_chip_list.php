<?php
declare(strict_types=1);

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once __DIR__ . '/../includes/suggestion_chip_helper.php';

// IMPOSTAZIONI DASHBOARD X ADMIN
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

// Database connection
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
 * FILTRI
 * ========================================================= */
$q = getStringFromArray($_GET, 'q', 150);
$categoria = getStringFromArray($_GET, 'categoria', 50);
$regioneId = getIntFromArray($_GET, 'regione_id');
$stato = getStringFromArray($_GET, 'stato', 30);
$sorgente = getStringFromArray($_GET, 'sorgente', 30);
$showArchived = getIntFromArray($_GET, 'show_archived');

/* =========================================================
 * OPTIONS FILTRI
 * ========================================================= */
$regioni = loadAllRegions($pdo);

$stCategorie = $pdo->query("
    SELECT DISTINCT categoria
    FROM suggestion_chip
    WHERE categoria IS NOT NULL
      AND categoria <> ''
    ORDER BY categoria ASC
");
$categorie = $stCategorie->fetchAll(PDO::FETCH_COLUMN);

$stStati = $pdo->query("
    SELECT DISTINCT stato
    FROM suggestion_chip
    WHERE stato IS NOT NULL
      AND stato <> ''
    ORDER BY stato ASC
");
$stati = $stStati->fetchAll(PDO::FETCH_COLUMN);

$stSorgenti = $pdo->query("
    SELECT DISTINCT sorgente
    FROM suggestion_chip
    WHERE sorgente IS NOT NULL
      AND sorgente <> ''
    ORDER BY sorgente ASC
");
$sorgenti = $stSorgenti->fetchAll(PDO::FETCH_COLUMN);

/* =========================================================
 * QUERY ELENCO
 * ========================================================= */
$sql = "
SELECT
    sc.chip_id,
    sc.codice_chip,
    sc.titolo,
    sc.categoria,
    sc.icona,
    sc.colore_badge,
    sc.stato,
    sc.sorgente,
    sc.is_featured,
    sc.priority_score,
    sc.updated_at,
    COUNT(DISTINCT scr.regione_id) AS num_regioni,
    GROUP_CONCAT(DISTINCT r.nome ORDER BY r.nome SEPARATOR ', ') AS regioni_associate
FROM suggestion_chip sc
LEFT JOIN suggestion_chip_region scr
    ON scr.chip_id = sc.chip_id
LEFT JOIN regioni r
    ON r.regione_id = scr.regione_id
WHERE 1=1
";

$params = [];

if ($q !== '') {
    $sql .= "
    AND (
        sc.codice_chip LIKE :q
        OR sc.titolo LIKE :q
        OR sc.prompt_text LIKE :q
        OR sc.descrizione_breve LIKE :q
    )
    ";
    $params[':q'] = '%' . $q . '%';
}

if ($categoria !== '') {
    $sql .= " AND sc.categoria = :categoria ";
    $params[':categoria'] = $categoria;
}

if ($stato !== '') {
    $sql .= " AND sc.stato = :stato ";
    $params[':stato'] = $stato;
}

if ($sorgente !== '') {
    $sql .= " AND sc.sorgente = :sorgente ";
    $params[':sorgente'] = $sorgente;
}

if ($regioneId > 0) {
    $sql .= "
    AND EXISTS (
        SELECT 1
        FROM suggestion_chip_region scr2
        WHERE scr2.chip_id = sc.chip_id
          AND scr2.regione_id = :regione_id
    )
    ";
    $params[':regione_id'] = $regioneId;
}

if ($showArchived !== 1) {
    $sql .= " AND sc.stato <> 'archived' ";
}

$sql .= "
GROUP BY
    sc.chip_id,
    sc.codice_chip,
    sc.titolo,
    sc.categoria,
    sc.icona,
    sc.colore_badge,
    sc.stato,
    sc.sorgente,
    sc.is_featured,
    sc.priority_score,
    sc.updated_at
ORDER BY
    sc.is_featured DESC,
    sc.priority_score DESC,
    sc.updated_at DESC,
    sc.chip_id DESC
";

$st = $pdo->prepare($sql);
$st->execute($params);
$rows = $st->fetchAll(PDO::FETCH_ASSOC);


?>
<!doctype html>
<html lang="it">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Suggerimenti AI - Elenco</title>

    <link rel="stylesheet" href="/js/bootstrap/css/bootstrap.min.css">
    <link rel="stylesheet" href="/pagine/fontawesome6/css/all.min.css">
    <link rel="stylesheet" href="/easyAdmin/dashboard/css/AdmStile.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,0,0">

    <style>
        .table td,
        .table th {
            vertical-align: middle;
        }

        .code-chip {
            font-family: monospace;
            font-size: 0.9rem;
            color: #6c757d;
        }

        .regions-preview {
            max-width: 420px;
            white-space: normal;
            line-height: 1.25;
            font-size: 0.9rem;
        }

        .filter-card .form-label {
            font-size: 0.85rem;
            margin-bottom: .25rem;
            font-weight: 600;
        }

        .badge-soft {
            background: #f1f3f5;
            color: #495057;
            border: 1px solid #dee2e6;
        }

        .material-symbols-outlined {
            font-variation-settings:
                'FILL' 0,
                'wght' 400,
                'GRAD' 0,
                'opsz' 24;
            font-size: 18px;
            line-height: 1;
            vertical-align: middle;
        }

        .chip-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 34px;
            height: 34px;
            border-radius: 999px;
            background: #f8f9fa;
            border: 1px solid #dee2e6;
        }
    </style>
</head>

<body>

    <div class="container-fluid py-4">
        <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
            <div>
                <h1 class="h3 mb-1">Suggerimenti AI</h1>
                <div class="text-muted small">Elenco, ricerca e filtro dei suggestion chip</div>
            </div>
            <div>
                <a href="suggestion_chip_edit.php" class="btn btn-primary">
                    <i class="fa-solid fa-plus me-1"></i> Nuovo suggerimento
                </a>
            </div>
        </div>

        <div class="card shadow-sm mb-4 filter-card">
            <div class="card-body">
                <form method="get" class="row g-3">
                    <div class="col-12 col-lg-4">
                        <label class="form-label" for="q">Ricerca</label>
                        <input
                            type="text"
                            class="form-control"
                            id="q"
                            name="q"
                            value="<?= h($q) ?>"
                            placeholder="Titolo, codice, prompt, descrizione">
                    </div>

                    <div class="col-6 col-lg-2">
                        <label class="form-label" for="categoria">Categoria</label>
                        <select class="form-select" id="categoria" name="categoria">
                            <option value="">Tutte</option>
                            <?php foreach ($categorie as $cat): ?>
                                <option value="<?= h((string)$cat) ?>" <?= $categoria === (string)$cat ? 'selected' : '' ?>>
                                    <?= h((string)$cat) ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>

                    <div class="col-6 col-lg-2">
                        <label class="form-label" for="regione_id">Regione</label>
                        <select class="form-select" id="regione_id" name="regione_id">
                            <option value="">Tutte</option>
                            <?php foreach ($regioni as $reg): ?>
                                <option value="<?= (int)$reg['regione_id'] ?>" <?= $regioneId === (int)$reg['regione_id'] ? 'selected' : '' ?>>
                                    <?= h($reg['nome']) ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>

                    <div class="col-6 col-lg-2">
                        <label class="form-label" for="stato">Stato</label>
                        <select class="form-select" id="stato" name="stato">
                            <option value="">Tutti</option>
                            <?php foreach ($stati as $val): ?>
                                <option value="<?= h((string)$val) ?>" <?= $stato === (string)$val ? 'selected' : '' ?>>
                                    <?= h((string)$val) ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>

                    <div class="col-6 col-lg-2">
                        <label class="form-label" for="sorgente">Sorgente</label>
                        <select class="form-select" id="sorgente" name="sorgente">
                            <option value="">Tutte</option>
                            <?php foreach ($sorgenti as $val): ?>
                                <option value="<?= h((string)$val) ?>" <?= $sorgente === (string)$val ? 'selected' : '' ?>>
                                    <?= h((string)$val) ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>

                    <div class="col-12 col-lg-2 d-flex align-items-end">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" id="show_archived" name="show_archived" value="1" <?= $showArchived === 1 ? 'checked' : '' ?>>
                            <label class="form-check-label" for="show_archived">Mostra archiviati</label>
                        </div>
                    </div>

                    <div class="col-12 d-flex gap-2">
                        <button type="submit" class="btn btn-primary">
                            <i class="fa-solid fa-magnifying-glass me-1"></i> Cerca
                        </button>
                        <a href="suggestion_chip_list.php" class="btn btn-outline-secondary">
                            Reset
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <div class="card shadow-sm">
            <div class="card-header d-flex justify-content-between align-items-center">
                <strong>Risultati</strong>
                <span class="badge badge-soft"><?= count($rows) ?> record</span>
            </div>
            <div class="card-body p-0">
                <?php if (!$rows): ?>
                    <div class="p-4 text-muted">Nessun suggerimento trovato.</div>
                <?php else: ?>
                    <div class="table-responsive">
                        <table class="table table-hover table-sm mb-0 align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th style="width:70px;">ID</th>
                                    <th style="width:70px;">Icona</th>
                                    <th style="min-width:260px;">Suggerimento</th>
                                    <th style="width:140px;">Categoria</th>
                                    <th style="width:110px;">Stato</th>
                                    <th style="width:130px;">Sorgente</th>
                                    <th style="width:90px;">Feat.</th>
                                    <th style="width:90px;">Priorità</th>
                                    <th style="min-width:280px;">Regioni</th>
                                    <th style="width:150px;">Aggiornato</th>
                                    <th style="width:180px;">Azioni</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($rows as $row): ?>
                                    <?php
                                    $iconMeta = getChipIconMeta($row['icona'] ?? '');
                                    $badgeColor = chipColorClass($row['colore_badge'] ?? '');
                                    ?>

                                    <tr>
                                        <td><?= (int)$row['chip_id'] ?></td>

                                        <td>
                                            <span class="chip-icon" title="<?= h($iconMeta['label']) ?>">
                                                <span class="material-symbols-outlined"><?= h($iconMeta['glyph']) ?></span>
                                            </span>
                                        </td>

                                        <td>
                                            <div class="fw-semibold"><?= h($row['titolo']) ?></div>
                                            <div class="code-chip"><?= h($row['codice_chip']) ?></div>
                                        </td>

                                        <td>
                                            <span class="badge text-bg-<?= h($badgeColor) ?>">
                                                <?= h($row['categoria']) ?>
                                            </span>
                                        </td>

                                        <td>
                                            <span class="badge text-bg-secondary">
                                                <?= h($row['stato']) ?>
                                            </span>
                                        </td>

                                        <td><?= h($row['sorgente']) ?></td>

                                        <td>
                                            <?php if ((int)$row['is_featured'] === 1): ?>
                                                <span class="badge text-bg-success">Sì</span>
                                            <?php else: ?>
                                                <span class="badge text-bg-light border text-dark">No</span>
                                            <?php endif; ?>
                                        </td>

                                        <td><?= (int)$row['priority_score'] ?></td>

                                        <td>
                                            <div class="regions-preview">
                                                <?= h($row['regioni_associate'] ?? '') ?>
                                            </div>
                                            <div class="small text-muted">
                                                <?= (int)$row['num_regioni'] ?> regioni
                                            </div>
                                        </td>

                                        <td class="small">
                                            <?= h($row['updated_at']) ?>
                                        </td>

                                        <td>
                                            <div class="d-flex gap-1 flex-wrap">
                                                <a
                                                    href="suggestion_chip_edit.php?id=<?= (int)$row['chip_id'] ?>"
                                                    class="btn btn-sm btn-outline-primary"
                                                    title="Modifica">
                                                    <i class="fa-solid fa-pen"></i>
                                                </a>

                                                <a
                                                    href="suggestion_chip_edit.php?id=<?= (int)$row['chip_id'] ?>&action=duplicate"
                                                    class="btn btn-sm btn-outline-secondary"
                                                    title="Duplica">
                                                    <i class="fa-regular fa-copy"></i>
                                                </a>

                                                <?php if ($row['stato'] !== 'hidden'): ?>
                                                    <a
                                                        href="suggestion_chip_edit.php?id=<?= (int)$row['chip_id'] ?>&action=hide"
                                                        class="btn btn-sm btn-outline-warning"
                                                        title="Disattiva">
                                                        <i class="fa-solid fa-eye-slash"></i>
                                                    </a>
                                                <?php endif; ?>

                                                <?php if ($row['stato'] !== 'archived'): ?>
                                                    <a
                                                        href="suggestion_chip_edit.php?id=<?= (int)$row['chip_id'] ?>&action=archive"
                                                        class="btn btn-sm btn-outline-dark"
                                                        title="Archivia">
                                                        <i class="fa-solid fa-box-archive"></i>
                                                    </a>
                                                <?php endif; ?>

                                                <?php if ($row['stato'] !== 'active'): ?>
                                                    <a
                                                        href="suggestion_chip_edit.php?id=<?= (int)$row['chip_id'] ?>&action=activate"
                                                        class="btn btn-sm btn-outline-success"
                                                        title="Attiva">
                                                        <i class="fa-solid fa-eye"></i>
                                                    </a>
                                                <?php endif; ?>
                                            </div>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                <?php endif; ?>
            </div>
        </div>
    </div>

    <script src="/js/bootstrap/js/bootstrap.bundle.min.js"></script>
</body>

</html>