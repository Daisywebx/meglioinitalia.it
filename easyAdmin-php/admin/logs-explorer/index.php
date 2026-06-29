<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Testing\LogsHandler;
use App\View\Components\Pagination;
use App\Core\Http\Request;

$breadCrumbs->add("Dashboard Admin", "/easyAdmin-php/admin/dashboard.php");
$breadCrumbs->add("Logs Explorer", "/easyAdmin-php/admin/logs-explorer");

$LogsHandler = new LogsHandler();

// 1. Recupero dati grezzi (Responsabilità di LogsHandler)
$allLogs = $LogsHandler->fetchLogs(
    Request::get('date_from', ''),
    Request::get('date_to', '')
);

// 2. Calcolo navigazione (Responsabilità di Pagination)
$perPage = 10;

$pagination = new Pagination(
    count($allLogs),
    $perPage,
    Request::get('p', 1)
);

// 3. Estrazione della porzione di dati (Logica applicativa)
$logs = array_slice(
    $allLogs,
    ($pagination->getCurrentPage() - 1) * $perPage,
    $perPage
);

// Dati per il template
$folderTree = $LogsHandler->getFolderTree();
$relCat = $LogsHandler->relCat;

?>

<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <title>Log Explorer</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/themes/prism-tomorrow.min.css" rel="stylesheet" />

    <style>
        /* ── Token ────────────────────────────────────────────────── */
        :root {
            --sidebar-bg: #1e293b;
            --primary: #3b82f6;
            --primary-alt: #4e73df;
            /* accento dashboard GSC        */
            --success: #1cc88a;
            --warning: #f6c23e;
            --danger: #e74a3b;
            --bg-body: #f4f7f9;
            --border: #e2e8f0;
            --text: #334155;
            --text-muted: #64748b;
            --radius-sm: 6px;
            --radius-md: 10px;
            --radius-lg: 16px;
            --shadow-sm: 0 2px 8px rgba(0, 0, 0, 0.06);
            --shadow-md: 0 4px 20px rgba(0, 0, 0, 0.08);
            --shadow-lg: 0 8px 30px rgba(0, 0, 0, 0.11);
        }

        /* ── Reset & Base ─────────────────────────────────────────── */
        * {
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', system-ui, sans-serif;
            margin: 0;
            display: flex;
            height: 100vh;
            background: var(--bg-body);
            color: var(--text);
        }

        /* ── Sidebar ──────────────────────────────────────────────── */
        .sidebar {
            width: 260px;
            background: var(--sidebar-bg);
            color: #fff;
            overflow-y: auto;
            flex-shrink: 0;
            padding: 24px 16px;
            border-right: 1px solid rgba(255, 255, 255, .04);
        }

        .sidebar h2 {
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: .1em;
            color: #94a3b8;
            margin: 0 0 16px;
            padding-bottom: 12px;
            border-bottom: 1px solid #334155;
        }

        .folder-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .folder-link {
            color: #cbd5e1;
            text-decoration: none;
            font-size: 13px;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 10px;
            border-radius: var(--radius-sm);
            transition: background .15s, color .15s;
        }

        .folder-link:hover {
            background: #334155;
            color: #fff;
        }

        .folder-link.active {
            background: var(--primary);
            color: #fff;
            font-weight: 600;
            box-shadow: 0 2px 8px rgba(59, 130, 246, .35);
        }

        /* ── Main Content ─────────────────────────────────────────── */
        .content {
            flex-grow: 1;
            overflow-y: auto;
            padding: 36px 40px;
        }

        /* ── Header ───────────────────────────────────────────────── */
        .header-section {
            margin-bottom: 24px;
        }

        .header-section h1 {
            font-size: 22px;
            font-weight: 700;
            letter-spacing: -.4px;
            color: #0f172a;
            margin: 0 0 8px;
        }

        .header-section code {
            display: inline-block;
            background: #e2e8f0;
            padding: 3px 10px;
            border-radius: var(--radius-sm);
            color: #475569;
            font-size: 12px;
            font-family: 'Menlo', 'Consolas', monospace;
        }

        /* ── Toolbar ──────────────────────────────────────────────── */
        .toolbar {
            background: #fff;
            padding: 18px 20px;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            margin-bottom: 24px;
            display: flex;
            gap: 16px;
            align-items: flex-end;
            flex-wrap: wrap;
            box-shadow: var(--shadow-sm);
        }

        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 5px;
        }

        .filter-group label {
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .07em;
            text-transform: uppercase;
            color: var(--text-muted);
        }

        .toolbar input {
            padding: 7px 11px;
            border: 1px solid var(--border);
            border-radius: var(--radius-sm);
            font-size: 13px;
            color: var(--text);
            outline: none;
            transition: border-color .18s, box-shadow .18s;
            background: #f8fafc;
        }

        .toolbar input:focus {
            border-color: var(--primary);
            background: #fff;
            box-shadow: 0 0 0 3px rgba(59, 130, 246, .12);
        }

        .btn-apply {
            background: var(--primary);
            color: #fff;
            border: none;
            padding: 8px 18px;
            border-radius: var(--radius-sm);
            cursor: pointer;
            font-size: 13px;
            font-weight: 700;
            box-shadow: 0 2px 8px rgba(59, 130, 246, .3);
            transition: background .18s, box-shadow .18s, transform .18s;
            white-space: nowrap;
        }

        .btn-apply:hover {
            background: #2563eb;
            box-shadow: 0 4px 12px rgba(59, 130, 246, .4);
            transform: translateY(-1px);
        }

        .btn-reset {
            color: var(--danger);
            font-size: 12px;
            font-weight: 600;
            text-decoration: none;
            padding: 0 4px 8px;
            transition: opacity .15s;
        }

        .btn-reset:hover {
            opacity: .7;
        }

        /* ── Log Entry Card ───────────────────────────────────────── */
        .log-entry {
            background: #fff;
            border-radius: var(--radius-md);
            margin-bottom: 10px;
            border: 1px solid var(--border);
            overflow: hidden;
            box-shadow: var(--shadow-sm);
            transition: box-shadow .2s, transform .2s;
        }

        .log-entry:hover {
            box-shadow: var(--shadow-md);
            transform: translateY(-1px);
        }

        .log-entry.is-open {
            box-shadow: var(--shadow-md);
        }

        .log-entry.is-open .log-header {
            background: #f0f7ff;
            border-bottom: 1px solid rgba(59, 130, 246, .12);
        }

        .log-entry.is-open .log-body {
            display: block;
            animation: slideDown .25s ease-out forwards;
        }

        /* ── Log Header ───────────────────────────────────────────── */
        .log-header {
            cursor: pointer;
            display: flex;
            justify-content: space-between;
            align-items: stretch;
            transition: background .2s;
        }

        /* ── Date Box ─────────────────────────────────────────────── */
        .log-date-box {
            background: #f8fafc;
            padding: 14px 16px;
            width: 130px;
            min-width: 130px;
            text-align: center;
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            justify-content: center;
            gap: 2px;
        }

        .log-date-box .date {
            font-weight: 700;
            color: var(--primary);
            font-size: 12px;
            display: block;
            letter-spacing: .01em;
        }

        .log-date-box .time {
            font-size: 11px;
            color: var(--text-muted);
        }

        /* ── Info Box ─────────────────────────────────────────────── */
        .log-info-box {
            padding: 14px 18px;
            flex-grow: 1;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
        }

        /* ── Level Badge ──────────────────────────────────────────── */
        .level-badge {
            display: inline-block;
            font-size: 10px;
            font-weight: 800;
            letter-spacing: .06em;
            padding: 3px 9px;
            border-radius: var(--radius-sm);
            text-transform: uppercase;
            flex-shrink: 0;
            margin-right: 10px;
            /* Default — info / success */
            background: rgba(28, 200, 138, .12);
            color: #0e7a53;
        }

        .level-badge.warning {
            background: rgba(246, 194, 62, .15);
            color: #92620a;
        }

        .level-badge.error,
        .level-badge.critical {
            background: rgba(231, 74, 59, .12);
            color: #b91c1c;
        }

        /* ── Log Message & File ───────────────────────────────────── */
        .log-msg {
            font-weight: 600;
            font-size: 13px;
            color: #1e293b;
            flex-grow: 1;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .log-file {
            font-family: 'Menlo', 'Consolas', monospace;
            font-size: 11px;
            background: #f1f5f9;
            padding: 3px 8px;
            border-radius: var(--radius-sm);
            color: var(--text-muted);
            flex-shrink: 0;
            white-space: nowrap;
        }

        /* ── Chevron ──────────────────────────────────────────────── */
        .log-chevron {
            display: flex;
            align-items: center;
            padding: 0 18px;
            color: #a0aec0;
            flex-shrink: 0;
            transition: transform .25s ease, color .2s;
        }

        .log-entry.is-open .log-chevron {
            transform: rotate(180deg);
            color: var(--primary);
        }

        /* ── Log Body ─────────────────────────────────────────────── */
        .log-body {
            display: none;
            overflow: hidden;
            background: #1e293b;
            border-top: 1px solid rgba(255, 255, 255, .06);
        }

        pre[class*="language-"] {
            margin: 0 !important;
            border-radius: 0 !important;
            font-size: 12px !important;
            background: #1e293b !important;
        }

        /* ── Animazione ───────────────────────────────────────────── */
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-8px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* ── Pagination ───────────────────────────────────────────── */
        .pagination-container {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 10px;
            margin: 24px 0;
        }

        .pagination-info {
            font-size: 12px;
            color: var(--text-muted);
            font-weight: 500;
        }

        .pagination-buttons {
            display: flex;
            align-items: center;
            gap: 5px;
            flex-wrap: wrap;
            justify-content: center;
        }

        .pg-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 36px;
            height: 36px;
            padding: 0;
            background: #fff;
            border: 1px solid var(--border);
            border-radius: var(--radius-sm);
            color: #4a5568;
            text-decoration: none;
            font-size: 13px;
            font-weight: 500;
            cursor: pointer;
            box-shadow: 0 1px 2px rgba(0, 0, 0, .05);
            transition: all .18s ease;
        }

        .pg-btn.nav-text {
            padding: 0 14px;
            min-width: auto;
            font-weight: 600;
        }

        a.pg-btn:hover {
            background: #f0f4ff;
            border-color: var(--primary);
            color: var(--primary);
            transform: translateY(-1px);
            box-shadow: 0 2px 8px rgba(59, 130, 246, .15);
        }

        .pg-btn.active {
            background: var(--primary);
            border-color: var(--primary);
            color: #fff;
            cursor: default;
            box-shadow: 0 2px 8px rgba(59, 130, 246, .35);
        }

        .pg-btn.disabled {
            background: #f8f9fa;
            color: #cbd5e0;
            border-color: #edf2f7;
            cursor: not-allowed;
            box-shadow: none;
        }

        .pg-dots {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 22px;
            color: #a0aec0;
            font-size: 13px;
            font-weight: 700;
            user-select: none;
        }

        .icon {
            margin: 0 3px;
            font-weight: 700;
        }

        /* ── Empty state ──────────────────────────────────────────── */
        .empty-state {
            text-align: center;
            padding: 52px 20px;
            background: #fff;
            border-radius: var(--radius-md);
            border: 2px dashed var(--border);
            color: #94a3b8;
            font-size: 14px;
            font-weight: 500;
        }
    </style>
</head>

<body>

    <div class="sidebar">
        <h2>📂 System Logs</h2>
        <ul class="folder-list">
            <li><a href="?" class="folder-link <?= $relCat == '' ? 'active' : '' ?>">🏠 Root</a></li>
            <?php $LogsHandler->renderTree($folderTree, $relCat); ?>
        </ul>
    </div>

    <div class="content">
        <div class="header-section">
            <h1 style="margin-bottom: 10px;">Log Explorer</h1>
            <code>/<?= htmlspecialchars($relCat ?: 'root') ?></code>
        </div>

        <form class="toolbar" method="GET">
            <input type="hidden" name="cat" value="<?= htmlspecialchars($relCat) ?>">
            <div class="filter-group">
                <label>Dal</label>
                <input type="date" name="date_from" value="<?= $filterDateFrom ?>">
            </div>
            <div class="filter-group">
                <label>Al</label>
                <input type="date" name="date_to" value="<?= $filterDateTo ?>">
            </div>
            <div class="filter-group" style="flex-grow:1">
                <label>Ricerca Rapida</label>
                <input type="text" id="liveSearch" placeholder="Filtra tra i <?= $perPage ?> risultati della pagina...">
            </div>
            <button type="submit" class="btn-apply">Filtra</button>
            <a href="?cat=<?= urlencode($relCat) ?>" class="btn-reset">Reset</a>
        </form>

        <div id="logContainer">
            <?php if (empty($logs)): ?>
                <div style="text-align:center; padding:50px; background:#fff; border-radius:12px; border:2px dashed var(--border); color:#94a3b8;">
                    Nessun record trovato.
                </div>
            <?php else: ?>
                <?php foreach ($logs as $i => $log):
                    $ts = explode(' ', $log['timestamp'] ?? '0000-00-00 00:00:00');
                    $level = strtolower($log['level'] ?? 'info');
                ?>
                    <div class="log-entry" data-search="<?= htmlspecialchars(strtolower(($log['message'] ?? '') . ' ' . json_encode($log['data'] ?? []))) ?>">
                        <div class="log-header" onclick="toggle('log-<?= $i ?>')">
                            <div class="log-date-box">
                                <span class="date"><?= $ts[0] ?></span>
                                <span class="time"><?= $ts[1] ?></span>
                            </div>

                            <div class="log-info-box">
                                <div style="display:flex; align-items:center; flex-grow:1;">
                                    <span class="level-badge <?= $level ?>"><?= htmlspecialchars($level) ?></span>
                                    <span class="log-msg"><?= htmlspecialchars($log['message'] ?? 'Operazione') ?></span>
                                </div>
                                <span class="log-file"><?= htmlspecialchars($log['_filename'] ?? '') ?></span>
                            </div>

                            <div class="log-chevron">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="m6 9 6 6 6-6" />
                                </svg>
                            </div>
                        </div>

                        <div class="log-body" id="log-<?= $i ?>" style="display: none;">
                            <pre class="language-json"><code><?= htmlspecialchars(json_encode($log, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES)) ?></code></pre>
                        </div>
                    </div>
                <?php endforeach; ?>
            <?php endif; ?>
        </div>

        <?php echo $pagination->display() ?>
    </div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/prism.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/prism/1.29.0/components/prism-json.min.js"></script>

    <script>
        function toggle(id) {
            const el = document.getElementById(id);
            const container = el.parentElement;
            const isOpening = !container.classList.contains('is-open');

            // 1. Chiudiamo tutto (Reset)
            document.querySelectorAll('.log-entry').forEach(entry => {
                entry.classList.remove('is-open');
                entry.querySelector('.log-body').style.display = 'none';
            });

            // 2. Se stiamo aprendo, attiviamo l'elemento
            if (isOpening) {
                container.classList.add('is-open');
                el.style.display = 'block'; // Mostra l'elemento così l'animazione CSS può partire

                // 3. Highlight Prism
                const codeEl = el.querySelector('code');
                if (codeEl) {
                    Prism.highlightElement(codeEl);
                }
            }
        }

        document.getElementById('liveSearch').addEventListener('input', function(e) {
            const term = e.target.value.toLowerCase();
            document.querySelectorAll('.log-entry').forEach(entry => {
                entry.style.display = entry.getAttribute('data-search').includes(term) ? 'block' : 'none';
            });
        });
    </script>

</body>

</html>