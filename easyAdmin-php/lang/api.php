<?php
declare(strict_types=1);
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init-new.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

require_once PATH_SYS_FILE . "lang/config/config.php';
require_once PATH_SYS_FILE . "app/Db/dbConnConfig.php'; 
$db = DatabaseManager::getInstance(); // Default = principale


/* ==== Utility risposta JSON =============================================== */
function json_ok(array $payload = [], int $code = 200): void {
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['ok'=>true] + $payload, JSON_UNESCAPED_UNICODE);
    exit;
}
function json_err(string $message, int $code = 400): void {
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['ok'=>false,'error'=>$message], JSON_UNESCAPED_UNICODE);
    exit;
}

/* ==== Routing ============================================================== */
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$action = $_GET['action'] ?? $_POST['action'] ?? 'list';

/* ==== Azioni ============================================================== */
try {
    $pdo = $db->getPdo();

    switch ($action) {
        /* LIST ----------------------------------------------------------------
           Compat MySQL vecchi: NIENTE placeholder su LIMIT/OFFSET
           -> usiamo LIMIT offset, row_count con interi sanitizzati
        --------------------------------------------------------------------- */
        case 'list': {
            $page = max(1, (int)($_GET['page'] ?? 1));
            $per  = (int)($_GET['per_page'] ?? 20);
            if ($per < 5) $per = 5;
            if ($per > 100) $per = 100;
            $offset = ($page - 1) * $per;
            if ($offset < 0) $offset = 0;

            $lang = trim((string)($_GET['lang'] ?? ''));
            $q    = trim((string)($_GET['q'] ?? ''));
            $mod  = isset($_GET['moduloID']) && $_GET['moduloID'] !== '' ? (int)$_GET['moduloID'] : null;

            $where = []; $params = [];
            if ($lang !== '') { $where[] = 'lang = ?'; $params[] = $lang; }
            if ($q !== '')    { $where[] = '(chiave LIKE ? OR valore LIKE ?)'; $params[] = "%$q%"; $params[] = "%$q%"; }
            if ($mod !== null){ $where[] = 'moduloID = ?'; $params[] = $mod; }
            $whereSql = $where ? ('WHERE ' . implode(' AND ', $where)) : '';

            // Count
            $stmtCount = $pdo->prepare("SELECT COUNT(*) AS c FROM cnflang $whereSql");
            $stmtCount->execute($params);
            $totalRow = $stmtCount->fetch();
            $total = (int)($totalRow['c'] ?? 0);

            // Data (NO placeholder su LIMIT/OFFSET)
            $sql = "SELECT ID, chiave, valore, lang, moduloID
                    FROM cnflang
                    $whereSql
                    ORDER BY lang, chiave, moduloID
                    LIMIT $offset, $per";
            $stmt = $pdo->prepare($sql);
            $stmt->execute($params);
            $items = $stmt->fetchAll();

            json_ok(['items'=>$items,'total'=>$total,'page'=>$page,'per_page'=>$per]);
        }

        /* CREATE --------------------------------------------------------------- */
        case 'create': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $chiave = trim((string)($_POST['chiave'] ?? ''));
            $valore = trim((string)($_POST['valore'] ?? ''));
            $lang   = trim((string)($_POST['lang'] ?? ''));
            $mod    = (int)($_POST['moduloID'] ?? 0);
            if ($chiave === '' || $lang === '') throw new Exception('chiave e lang sono obbligatori');
            $sql = "INSERT INTO cnflang (chiave, valore, lang, moduloID) VALUES (?,?,?,?)
                    ON DUPLICATE KEY UPDATE valore = VALUES(valore)";
            $stmt = $pdo->prepare($sql);
            $stmt->execute([$chiave, $valore, $lang, $mod]);
            json_ok();
        }

        /* UPDATE --------------------------------------------------------------- */
        case 'update': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $id = (int)($_POST['ID'] ?? 0);
            if ($id <= 0) throw new Exception('ID mancante');
            $chiave = trim((string)($_POST['chiave'] ?? ''));
            $valore = trim((string)($_POST['valore'] ?? ''));
            $lang   = trim((string)($_POST['lang'] ?? ''));
            $mod    = (int)($_POST['moduloID'] ?? 0);
            $stmt = $pdo->prepare("UPDATE cnflang SET chiave=?, valore=?, lang=?, moduloID=? WHERE ID=?");
            $stmt->execute([$chiave, $valore, $lang, $mod, $id]);
            json_ok();
        }

        /* DELETE --------------------------------------------------------------- */
        case 'delete': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $id = (int)($_POST['ID'] ?? 0);
            if ($id <= 0) throw new Exception('ID mancante');
            $stmt = $pdo->prepare("DELETE FROM cnflang WHERE ID=?");
            $stmt->execute([$id]);
            json_ok();
        }

        /* BUILD FILES ---------------------------------------------------------- */
        case 'build_files': {
            PATH_SYS_FILE . "lang/generator/generate_lang_files.php';
            // generateLangFiles accetta un PDO
            $cacheDir = isset($GLOBALS['langCacheDir']) ? $GLOBALS['langCacheDir'] : (__DIR__ . '/../../lang_cache');
            $prefix   = isset($GLOBALS['langFilePrefix']) ? $GLOBALS['langFilePrefix'] : 'lang-';
            $files = generateLangFiles($pdo, $cacheDir, $prefix);
            json_ok(['written'=>$files]);
        }

        /* DISTINCT LANGS ------------------------------------------------------- */
        case 'distinct_langs': {
            $rows = $pdo->query("SELECT DISTINCT lang FROM cnflang ORDER BY lang")->fetchAll(PDO::FETCH_ASSOC);
            $langs = array_map(fn($r) => $r['lang'], $rows);
            json_ok(['langs'=>$langs]);
        }

        /* ========== MISSING / CSV / BULK SELECTED ============================ */
        case 'missing': {
            $target = trim((string)($_GET['target_lang'] ?? ''));
            if ($target === '') throw new Exception('target_lang è obbligatoria');
            $base   = trim((string)($_GET['base_lang'] ?? ''));
            $mod    = isset($_GET['moduloID']) && $_GET['moduloID'] !== '' ? (int)$_GET['moduloID'] : null;
            $q      = trim((string)($_GET['q'] ?? ''));
            $page   = max(1, (int)($_GET['page'] ?? 1));
            $per    = min(200, max(5, (int)($_GET['per_page'] ?? 50)));
            $offset = ($page - 1) * $per;

            if ($base !== '') {
                $whereBase = "WHERE lang = ?";
                $paramsBase = [$base];
                if ($mod !== null) { $whereBase .= " AND moduloID = ?"; $paramsBase[] = $mod; }

                $sqlBase = "SELECT chiave, moduloID, MAX(valore) AS base_val FROM cnflang $whereBase GROUP BY chiave, moduloID";
                $tmpBase = $pdo->prepare($sqlBase);
                $tmpBase->execute($paramsBase);
                $baseRows = $tmpBase->fetchAll(PDO::FETCH_ASSOC);

                $missing = [];
                $check = $pdo->prepare("SELECT 1 FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
                foreach ($baseRows as $r) {
                    $check->execute([$r['chiave'], (int)$r['moduloID'], $target]);
                    if (!$check->fetchColumn()) {
                        if ($q !== '') {
                            $ok = (stripos($r['chiave'], $q) !== false) || (stripos((string)$r['base_val'], $q) !== false);
                            if (!$ok) continue;
                        }
                        $missing[] = ['chiave'=>$r['chiave'],'moduloID'=>(int)$r['moduloID'],'base_val'=>$r['base_val']];
                    }
                }
                $total = count($missing);
                $items = array_slice($missing, $offset, $per);
                json_ok(['items'=>$items,'total'=>$total,'page'=>$page,'per_page'=>$per,'has_base'=>true]);
            } else {
                $paramsU = [];
                $whereUnion = "";
                if ($mod !== null) { $whereUnion = "WHERE moduloID = ?"; $paramsU[] = $mod; }

                $stmtU = $pdo->prepare("SELECT chiave, moduloID FROM cnflang $whereUnion GROUP BY chiave, moduloID");
                $stmtU->execute($paramsU);
                $unionRows = $stmtU->fetchAll(PDO::FETCH_ASSOC);

                $missing = [];
                $check = $pdo->prepare("SELECT 1 FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
                foreach ($unionRows as $r) {
                    $check->execute([$r['chiave'], (int)$r['moduloID'], $target]);
                    if (!$check->fetchColumn()) {
                        if ($q !== '' && stripos($r['chiave'], $q) === false) continue;
                        $missing[] = ['chiave'=>$r['chiave'],'moduloID'=>(int)$r['moduloID'],'base_val'=>null];
                    }
                }
                $total = count($missing);
                $items = array_slice($missing, $offset, $per);
                json_ok(['items'=>$items,'total'=>$total,'page'=>$page,'per_page'=>$per,'has_base'=>false]);
            }
        }

        case 'missing_csv': {
            $target = trim((string)($_GET['target_lang'] ?? ''));
            if ($target === '') throw new Exception('target_lang è obbligatoria');
            $base   = trim((string)($_GET['base_lang'] ?? ''));
            $mod    = isset($_GET['moduloID']) && $_GET['moduloID'] !== '' ? (int)$_GET['moduloID'] : null;
            $q      = trim((string)($_GET['q'] ?? ''));

            header('Content-Type: text/csv; charset=utf-8');
            header('Content-Disposition: attachment; filename="missing_' . ($base ? $base . '_to_' : '') . $target . '.csv"');
            $out = fopen('php://output', 'w');
            fputcsv($out, ['chiave','moduloID','base_val','target_lang']);

            if ($base !== '') {
                $whereBase = "WHERE lang = ?"; $paramsBase = [$base];
                if ($mod !== null) { $whereBase .= " AND moduloID = ?"; $paramsBase[] = $mod; }
                $sqlBase = "SELECT chiave, moduloID, MAX(valore) AS base_val FROM cnflang $whereBase GROUP BY chiave, moduloID";
                $tmpBase = $pdo->prepare($sqlBase); $tmpBase->execute($paramsBase);
                $baseRows = $tmpBase->fetchAll(PDO::FETCH_ASSOC);
                $check = $pdo->prepare("SELECT 1 FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
                foreach ($baseRows as $r) {
                    $check->execute([$r['chiave'], (int)$r['moduloID'], $target]);
                    if (!$check->fetchColumn()) {
                        if ($q !== '') {
                            $ok = (stripos($r['chiave'], $q) !== false) || (stripos((string)$r['base_val'], $q) !== false);
                            if (!$ok) continue;
                        }
                        fputcsv($out, [$r['chiave'], (int)$r['moduloID'], $r['base_val'], $target]);
                    }
                }
            } else {
                $params = []; $whereUnion = "";
                if ($mod !== null) { $whereUnion = "WHERE moduloID = ?"; $params[] = $mod; }
                $stmtU = $pdo->prepare("SELECT chiave, moduloID FROM cnflang $whereUnion GROUP BY chiave, moduloID");
                $stmtU->execute($params);
                $unionRows = $stmtU->fetchAll(PDO::FETCH_ASSOC);
                $check = $pdo->prepare("SELECT 1 FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
                foreach ($unionRows as $r) {
                    $check->execute([$r['chiave'], (int)$r['moduloID'], $target]);
                    if (!$check->fetchColumn()) {
                        if ($q !== '' && stripos($r['chiave'], $q) === false) continue;
                        fputcsv($out, [$r['chiave'], (int)$r['moduloID'], '', $target]);
                    }
                }
            }
            fclose($out); exit;
        }

        case 'bulk_create_missing': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $target = trim((string)($_POST['target_lang'] ?? ''));
            if ($target === '') throw new Exception('target_lang è obbligatoria');
            $base   = trim((string)($_POST['base_lang'] ?? ''));
            $mod    = isset($_POST['moduloID']) && $_POST['moduloID'] !== '' ? (int)$_POST['moduloID'] : null;
            $copy   = (int)($_POST['copy_from_base'] ?? 0);

            $missingItems = [];
            if ($base !== '') {
                $whereBase = "WHERE lang = ?"; $paramsBase = [$base];
                if ($mod !== null) { $whereBase .= " AND moduloID = ?"; $paramsBase[] = $mod; }
                $sqlBase = "SELECT chiave, moduloID, MAX(valore) AS base_val FROM cnflang $whereBase GROUP BY chiave, moduloID";
                $tmpBase = $pdo->prepare($sqlBase); $tmpBase->execute($paramsBase);
                $baseRows = $tmpBase->fetchAll(PDO::FETCH_ASSOC);
                $check = $pdo->prepare("SELECT 1 FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
                foreach ($baseRows as $r) {
                    $check->execute([$r['chiave'], (int)$r['moduloID'], $target]);
                    if (!$check->fetchColumn()) {
                        $missingItems[] = ['chiave'=>$r['chiave'],'moduloID'=>(int)$r['moduloID'],'base_val'=>$r['base_val']];
                    }
                }
            } else {
                $paramsU = []; $whereUnion = "";
                if ($mod !== null) { $whereUnion = "WHERE moduloID = ?"; $paramsU[] = $mod; }
                $stmtU = $pdo->prepare("SELECT chiave, moduloID FROM cnflang $whereUnion GROUP BY chiave, moduloID");
                $stmtU->execute($paramsU);
                $unionRows = $stmtU->fetchAll(PDO::FETCH_ASSOC);
                $check = $pdo->prepare("SELECT 1 FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
                foreach ($unionRows as $r) {
                    $check->execute([$r['chiave'], (int)$r['moduloID'], $target]);
                    if (!$check->fetchColumn()) {
                        $missingItems[] = ['chiave'=>$r['chiave'],'moduloID'=>(int)$r['moduloID'],'base_val'=>null];
                    }
                }
            }

            $ins = $pdo->prepare("INSERT INTO cnflang (chiave, valore, lang, moduloID) VALUES (?,?,?,?) ON DUPLICATE KEY UPDATE valore = VALUES(valore)");
            $count = 0;
            foreach ($missingItems as $it) {
                $val = "";
                if ($copy && $base !== '' && isset($it['base_val'])) $val = (string)$it['base_val'];
                $ins->execute([$it['chiave'], $val, $target, (int)$it['moduloID']]);
                $count++;
            }
            json_ok(['inserted'=>$count]);
        }

        case 'bulk_create_selected': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $target = trim((string)($_POST['target_lang'] ?? ''));
            if ($target === '') throw new Exception('target_lang è obbligatoria');
            $base   = trim((string)($_POST['base_lang'] ?? ''));
            $copy   = (int)($_POST['copy_from_base'] ?? 0);
            $items  = json_decode((string)($_POST['items'] ?? '[]'), true);
            if (!is_array($items) || empty($items)) throw new Exception('Nessuna voce selezionata');

            $ins = $pdo->prepare("INSERT INTO cnflang (chiave, valore, lang, moduloID) VALUES (?,?,?,?) ON DUPLICATE KEY UPDATE valore = VALUES(valore)");
            $selBase = $pdo->prepare("SELECT valore FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
            $count = 0;
            foreach ($items as $it) {
                $chiave = (string)($it['chiave'] ?? '');
                $mod    = (int)($it['moduloID'] ?? 0);
                $val = "";
                if ($copy && $base !== '') {
                    $selBase->execute([$chiave, $mod, $base]);
                    $val = (string)($selBase->fetchColumn() ?: '');
                }
                $ins->execute([$chiave, $val, $target, $mod]);
                $count++;
            }
            json_ok(['inserted'=>$count]);
        }

        /* ===================== DIFF / CSV / ALLINEA ========================== */
        case 'diff': {
            $base   = trim((string)($_GET['base_lang'] ?? ''));
            $target = trim((string)($_GET['target_lang'] ?? ''));
            if ($base === '' || $target === '') throw new Exception('base_lang e target_lang sono obbligatorie');
            $mod    = isset($_GET['moduloID']) && $_GET['moduloID'] !== '' ? (int)$_GET['moduloID'] : null;
            $q      = trim((string)($_GET['q'] ?? ''));
            $page   = max(1, (int)($_GET['page'] ?? 1));
            $per    = min(200, max(5, (int)($_GET['per_page'] ?? 50)));
            $offset = ($page - 1) * $per;

            $params = [$target, $base];
            $where = "";
            if ($mod !== null) { $where .= " AND b.moduloID = ?"; $params[] = $mod; }
            $sql = "SELECT b.chiave, b.moduloID, b.valore AS base_val, t.valore AS target_val
                    FROM cnflang b
                    INNER JOIN cnflang t ON t.chiave=b.chiave AND t.moduloID=b.moduloID AND t.lang=?
                    WHERE b.lang=? $where";
            $stmt = $pdo->prepare($sql);
            $stmt->execute($params);
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

            $diffs = [];
            foreach ($rows as $r) {
                if ((string)$r['base_val'] !== (string)$r['target_val']) {
                    if ($q !== '') {
                        $ok = (stripos($r['chiave'], $q) !== false) || (stripos((string)$r['base_val'], $q) !== false) || (stripos((string)$r['target_val'], $q) !== false);
                        if (!$ok) continue;
                    }
                    $diffs[] = ['chiave'=>$r['chiave'],'moduloID'=>(int)$r['moduloID'],'base_val'=>$r['base_val'],'target_val'=>$r['target_val']];
                }
            }
            $total = count($diffs);
            $items = array_slice($diffs, $offset, $per);
            json_ok(['items'=>$items,'total'=>$total,'page'=>$page,'per_page'=>$per]);
        }

        case 'diff_csv': {
            $base   = trim((string)($_GET['base_lang'] ?? ''));
            $target = trim((string)($_GET['target_lang'] ?? ''));
            if ($base === '' || $target === '') throw new Exception('base_lang e target_lang sono obbligatorie');
            $mod    = isset($_GET['moduloID']) && $_GET['moduloID'] !== '' ? (int)$_GET['moduloID'] : null;
            $q      = trim((string)($_GET['q'] ?? ''));

            header('Content-Type: text/csv; charset=utf-8');
            header('Content-Disposition: attachment; filename="diff_' . $base . '_vs_' . $target . '.csv"');
            $out = fopen('php://output', 'w');
            fputcsv($out, ['chiave','moduloID','base_val','target_val']);

            $params = [$target, $base];
            $where = "";
            if ($mod !== null) { $where .= " AND b.moduloID = ?"; $params[] = $mod; }
            $sql = "SELECT b.chiave, b.moduloID, b.valore AS base_val, t.valore AS target_val
                    FROM cnflang b
                    INNER JOIN cnflang t ON t.chiave=b.chiave AND t.moduloID=b.moduloID AND t.lang=?
                    WHERE b.lang=? $where";
            $stmt = $pdo->prepare($sql); $stmt->execute($params);
            while ($r = $stmt->fetch(PDO::FETCH_ASSOC)) {
                if ((string)$r['base_val'] !== (string)$r['target_val']) {
                    if ($q !== '') {
                        $ok = (stripos($r['chiave'], $q) !== false) || (stripos((string)$r['base_val'], $q) !== false) || (stripos((string)$r['target_val'], $q) !== false);
                        if (!$ok) continue;
                    }
                    fputcsv($out, [$r['chiave'], (int)$r['moduloID'], $r['base_val'], $r['target_val']]);
                }
            }
            fclose($out); exit;
        }

        case 'update_from_base_selected': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $base   = trim((string)($_POST['base_lang'] ?? ''));
            $target = trim((string)($_POST['target_lang'] ?? ''));
            if ($base === '' || $target === '') throw new Exception('base_lang e target_lang sono obbligatorie');
            $items  = json_decode((string)($_POST['items'] ?? '[]'), true);
            if (!is_array($items) || empty($items)) throw new Exception('Nessuna voce selezionata');

            $selBase = $pdo->prepare("SELECT valore FROM cnflang WHERE chiave=? AND moduloID=? AND lang=? LIMIT 1");
            $upsert  = $pdo->prepare("INSERT INTO cnflang (chiave, valore, lang, moduloID) VALUES (?,?,?,?) ON DUPLICATE KEY UPDATE valore=VALUES(valore)");
            $count = 0;
            foreach ($items as $it) {
                $chiave = (string)($it['chiave'] ?? '');
                $mod    = (int)($it['moduloID'] ?? 0);
                $selBase->execute([$chiave, $mod, $base]);
                $val = (string)($selBase->fetchColumn() ?: '');
                $upsert->execute([$chiave, $val, $target, $mod]);
                $count++;
            }
            json_ok(['updated'=>$count]);
        }

        case 'update_from_base_all': {
            if ($method !== 'POST') throw new Exception('Metodo non valido');
            $base   = trim((string)($_POST['base_lang'] ?? ''));
            $target = trim((string)($_POST['target_lang'] ?? ''));
            if ($base === '' || $target === '') throw new Exception('base_lang e target_lang sono obbligatorie');
            $mod    = isset($_POST['moduloID']) && $_POST['moduloID'] !== '' ? (int)$_POST['moduloID'] : null;
            $q      = trim((string)($_POST['q'] ?? ''));

            $params = [$target, $base];
            $where = "";
            if ($mod !== null) { $where .= " AND b.moduloID = ?"; $params[] = $mod; }
            $sql = "SELECT b.chiave, b.moduloID, b.valore AS base_val, t.valore AS target_val
                    FROM cnflang b
                    INNER JOIN cnflang t ON t.chiave=b.chiave AND t.moduloID=b.moduloID AND t.lang=?
                    WHERE b.lang=? $where";
            $stmt = $pdo->prepare($sql); $stmt->execute($params);
            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

            $upsert = $pdo->prepare("INSERT INTO cnflang (chiave, valore, lang, moduloID) VALUES (?,?,?,?) ON DUPLICATE KEY UPDATE valore=VALUES(valore)");
            $count = 0;
            foreach ($rows as $r) {
                if ((string)$r['base_val'] !== (string)$r['target_val']) {
                    if ($q !== '') {
                        $ok = (stripos($r['chiave'], $q) !== false) || (stripos((string)$r['base_val'], $q) !== false) || (stripos((string)$r['target_val'], $q) !== false);
                        if (!$ok) continue;
                    }
                    $upsert->execute([$r['chiave'], (string)$r['base_val'], $target, (int)$r['moduloID']]);
                    $count++;
                }
            }
            json_ok(['updated'=>$count]);
        }

        default:
            throw new Exception('Azione non riconosciuta');
    }
} catch (Throwable $e) {
    json_err($e->getMessage(), 400);
}
