<?php

// CREATE TABLE IF NOT EXISTS `cnftoken` (
//   `tknKey`    VARCHAR(64) NOT NULL,
//   `tknValue`  TEXT        NOT NULL,
//   `UpdatedAt` TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
//   `ExpiresAt` DATETIME    NULL DEFAULT NULL,
//   PRIMARY KEY (`tknKey`),
//   KEY `idx_ExpiresAt` (`ExpiresAt`)
// ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


/*******************************************************
 * admin_tokens.php — Pannello Admin Rotazione Token (+ExpiresAt)
 * Stack: PHP 8+, PDO MySQL, Bootstrap 5
 *******************************************************/
declare(strict_types=1);
session_start();
date_default_timezone_set('Europe/Rome');

/* ====== CONFIG DB (aggiorna!) ====== */
const DB_HOST = 'localhost';
const DB_NAME = 'nome_database';
const DB_USER = 'utente_db';
const DB_PASS = 'password_db';
const DB_CHARSET = 'utf8mb4';

/* ====== OPZIONI ====== */
const TOKEN_BYTES_DEFAULT     = 32;           // 256 bit
const TOKEN_ENCODING_DEFAULT  = 'base64url';  // 'hex' | 'base64url'
const KEY_REGEX               = '/^[A-Za-z0-9._:-]{3,64}$/';
const DEFAULT_EXPIRES_DAYS    = 90;           // default “nuova scadenza” sulle rotazioni

/* ====== PDO ====== */
function pdo(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $dsn = 'mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset='.DB_CHARSET;
        $opt = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ];
        $pdo = new PDO($dsn, DB_USER, DB_PASS, $opt);
    }
    return $pdo;
}

/* ====== UTILS ====== */
function h(?string $s): string { return htmlspecialchars((string)$s, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }

function ensureCsrf(): void {
    if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(16));
}
function checkCsrf(): void {
    if (($_POST['csrf'] ?? '') !== ($_SESSION['csrf'] ?? '')) throw new RuntimeException('CSRF token non valido.');
}
function validKey(string $k): bool { return (bool)preg_match(KEY_REGEX, $k); }

function generateToken(int $bytes = TOKEN_BYTES_DEFAULT, string $encoding = TOKEN_ENCODING_DEFAULT): string {
    $raw = random_bytes($bytes);
    if ($encoding === 'hex') return bin2hex($raw);
    return rtrim(strtr(base64_encode($raw), '+/', '-_'), '=');
}
function maskToken(string $value, int $showTail = 6): string {
    $len = mb_strlen($value, 'UTF-8');
    if ($len <= $showTail) return $value;
    return str_repeat('•', max(0, $len - $showTail)) . mb_substr($value, -$showTail, null, 'UTF-8');
}
function flash(string $type, string $msg): void { $_SESSION['flash'][] = ['type'=>$type, 'msg'=>$msg]; }
function takeFlash(): array { $f = $_SESSION['flash'] ?? []; unset($_SESSION['flash']); return $f; }
function redirect(string $url): void { header("Location: $url"); exit; }

/** Converte un input HTML datetime-local (Europe/Rome) in stringa MySQL DATETIME */
function parseDatetimeLocal(?string $val): ?string {
    $val = trim((string)$val);
    if ($val === '') return null;
    // attesi formati: "YYYY-MM-DDTHH:MM" o "YYYY-MM-DDTHH:MM:SS"
    $fmt = (strlen($val) === 16) ? 'Y-m-d\TH:i' : 'Y-m-d\TH:i:s';
    $dt  = DateTime::createFromFormat($fmt, $val, new DateTimeZone('Europe/Rome'));
    if (!$dt) return null;
    return $dt->format('Y-m-d H:i:s'); // manteniamo orario Europe/Rome in DB
}

/* ====== ACTIONS ====== */
ensureCsrf();
$pdo = pdo();

$action = $_POST['action'] ?? '';
try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        checkCsrf();

        if ($action === 'add') {
            $key         = trim((string)($_POST['tknKey'] ?? ''));
            $mode        = (string)($_POST['createMode'] ?? 'auto');
            $encoding    = (string)($_POST['encoding'] ?? TOKEN_ENCODING_DEFAULT);
            $bytes       = (int)($_POST['bytes'] ?? TOKEN_BYTES_DEFAULT);
            $manualValue = trim((string)($_POST['tknValue'] ?? ''));

            $expiresDays = (int)($_POST['expires_days'] ?? 0);
            $expiresAtIn = (string)($_POST['expires_at'] ?? '');
            $expiresAt   = $expiresAtIn !== '' ? parseDatetimeLocal($expiresAtIn) : null;
            if (!$expiresAt && $expiresDays > 0) {
                $expiresAt = (new DateTime('now', new DateTimeZone('Europe/Rome')))
                    ->modify("+$expiresDays days")->format('Y-m-d H:i:s');
            }

            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida. Ammessi: 3-64 char [A-Za-z0-9._:-]');
            $stmt = $pdo->prepare('SELECT 1 FROM cnftoken WHERE tknKey = ?');
            $stmt->execute([$key]);
            if ($stmt->fetchColumn()) throw new RuntimeException("La chiave '$key' esiste già.");

            $value = ($mode === 'manual') ? $manualValue
                : generateToken($bytes > 0 ? $bytes : TOKEN_BYTES_DEFAULT, in_array($encoding, ['hex','base64url'], true) ? $encoding : TOKEN_ENCODING_DEFAULT);
            if ($value === '') throw new InvalidArgumentException('Valore del token vuoto.');

            $stmt = $pdo->prepare('INSERT INTO cnftoken (tknKey, tknValue, ExpiresAt) VALUES (?, ?, ?)');
            $stmt->execute([$key, $value, $expiresAt]);

            flash('success', "Token '$key' creato.");
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'update') {
            $key       = trim((string)($_POST['tknKey'] ?? ''));
            $value     = trim((string)($_POST['tknValue'] ?? ''));
            $expiresIn = (string)($_POST['expires_at'] ?? ''); // datetime-local
            $expiresAt = $expiresIn !== '' ? parseDatetimeLocal($expiresIn) : null;  // vuoto = azzera

            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida.');
            if ($value === '') throw new InvalidArgumentException('Valore del token vuoto.');

            $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ?, ExpiresAt = ? WHERE tknKey = ?');
            $stmt->execute([$value, $expiresAt, $key]);
            if ($stmt->rowCount() === 0) throw new RuntimeException("Token '$key' non trovato.");

            flash('success', "Token '$key' aggiornato.");
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'rotate') {
            $key        = trim((string)($_POST['tknKey'] ?? ''));
            $encoding   = (string)($_POST['encoding'] ?? TOKEN_ENCODING_DEFAULT);
            $bytes      = (int)($_POST['bytes'] ?? TOKEN_BYTES_DEFAULT);
            $extendDays = (int)($_POST['extend_days'] ?? 0);

            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida.');
            $newValue = generateToken($bytes > 0 ? $bytes : TOKEN_BYTES_DEFAULT, in_array($encoding, ['hex','base64url'], true) ? $encoding : TOKEN_ENCODING_DEFAULT);

            if ($extendDays > 0) {
                $newExp = (new DateTime('now', new DateTimeZone('Europe/Rome')))
                    ->modify("+$extendDays days")->format('Y-m-d H:i:s');
                $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ?, ExpiresAt = ? WHERE tknKey = ?');
                $stmt->execute([$newValue, $newExp, $key]);
            } else {
                $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ? WHERE tknKey = ?');
                $stmt->execute([$newValue, $key]);
            }

            if ($stmt->rowCount() === 0) throw new RuntimeException("Token '$key' non trovato.");
            flash('success', "Token '$key' ruotato.");
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'rotate_all') {
            $encoding   = (string)($_POST['encoding'] ?? TOKEN_ENCODING_DEFAULT);
            $bytes      = (int)($_POST['bytes'] ?? TOKEN_BYTES_DEFAULT);
            $extendDays = (int)($_POST['extend_days'] ?? 0);

            $pdo->beginTransaction();
            $rows = $pdo->query('SELECT tknKey FROM cnftoken')->fetchAll(PDO::FETCH_COLUMN);
            foreach ($rows as $key) {
                $newValue = generateToken($bytes > 0 ? $bytes : TOKEN_BYTES_DEFAULT, in_array($encoding, ['hex','base64url'], true) ? $encoding : TOKEN_ENCODING_DEFAULT);
                if ($extendDays > 0) {
                    $newExp = (new DateTime('now', new DateTimeZone('Europe/Rome')))
                        ->modify("+$extendDays days")->format('Y-m-d H:i:s');
                    $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ?, ExpiresAt = ? WHERE tknKey = ?');
                    $stmt->execute([$newValue, $newExp, $key]);
                } else {
                    $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ? WHERE tknKey = ?');
                    $stmt->execute([$newValue, $key]);
                }
            }
            $pdo->commit();

            flash('success', 'Tutti i token sono stati ruotati.');
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'delete') {
            $key = trim((string)($_POST['tknKey'] ?? ''));
            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida.');
            $stmt = $pdo->prepare('DELETE FROM cnftoken WHERE tknKey = ?');
            $stmt->execute([$key]);
            flash('success', "Token '$key' eliminato.");
            redirect($_SERVER['REQUEST_URI']);
        }
    }
} catch (Throwable $e) {
    flash('danger', $e->getMessage());
    redirect($_SERVER['REQUEST_URI']);
}

/* ====== DATA ====== */
$q = trim((string)($_GET['q'] ?? ''));
if ($q !== '') {
    $stmt = $pdo->prepare('SELECT tknKey, tknValue, UpdatedAt, ExpiresAt FROM cnftoken WHERE tknKey LIKE ? ORDER BY tknKey ASC');
    $stmt->execute(['%'.$q.'%']);
} else {
    $stmt = $pdo->query('SELECT tknKey, tknValue, UpdatedAt, ExpiresAt FROM cnftoken ORDER BY tknKey ASC');
}
$tokens = $stmt->fetchAll() ?: [];
$flashes = takeFlash();
$now = new DateTime('now', new DateTimeZone('Europe/Rome'));
?>
<!doctype html>
<html lang="it">
<head>
  <meta charset="utf-8">
  <title>Admin Token</title>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    .token-mono { font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", monospace; }
    .masked { user-select: none; }
    .row-expired { background: #fff2f2; }
  </style>
</head>
<body class="bg-light">
<div class="container py-4">
  <h1 class="h3 mb-3">Pannello Token</h1>

  <?php foreach ($flashes as $f): ?>
    <div class="alert alert-<?=h($f['type'])?>"><?=h($f['msg'])?></div>
  <?php endforeach; ?>

  <!-- Barra azioni -->
  <div class="card mb-4">
    <div class="card-body">
      <form class="row gy-2 gx-2 align-items-end" method="get">
        <div class="col-md-4">
          <label class="form-label">Cerca per chiave</label>
          <input type="text" class="form-control" name="q" value="<?=h($q)?>" placeholder="es. API_PAYPAL">
        </div>
        <div class="col-md-2">
          <label class="form-label d-block">&nbsp;</label>
          <button class="btn btn-outline-primary w-100">Cerca</button>
        </div>
        <div class="col-md-6 text-md-end">
          <button class="btn btn-danger" data-bs-toggle="modal" data-bs-target="#rotateAllModal" type="button">Ruota tutti</button>
          <button class="btn btn-success" data-bs-toggle="modal" data-bs-target="#addModal" type="button">Nuovo token</button>
        </div>
      </form>
    </div>
  </div>

  <!-- Tabella token -->
  <div class="card">
    <div class="card-body">
      <div class="table-responsive">
      <table class="table align-middle">
        <thead>
          <tr>
            <th>Chiave</th>
            <th>Valore</th>
            <th>Aggiornato</th>
            <th>Scadenza</th>
            <th class="text-end">Azioni</th>
          </tr>
        </thead>
        <tbody>
          <?php if (!$tokens): ?>
            <tr><td colspan="5" class="text-muted">Nessun token.</td></tr>
          <?php endif; ?>
          <?php foreach ($tokens as $row): ?>
            <?php
              $key   = $row['tknKey'];
              $val   = $row['tknValue'];
              $masked= maskToken($val);
              $timeU = (new DateTime($row['UpdatedAt'], new DateTimeZone('Europe/Rome')))->format('d/m/Y H:i:s');
              $exp   = $row['ExpiresAt'] ? new DateTime($row['ExpiresAt'], new DateTimeZone('Europe/Rome')) : null;
              $isExpired = $exp ? ($exp <= $now) : false;
              $timeE = $exp ? $exp->format('d/m/Y H:i') : '—';
            ?>
            <tr class="<?= $isExpired ? 'row-expired' : '' ?>">
              <td class="token-mono"><?=h($key)?></td>
              <td>
                <span class="token-mono masked" data-raw="<?=h($val)?>"><?=h($masked)?></span>
                <button class="btn btn-sm btn-outline-secondary ms-2 btn-reveal" type="button">Mostra</button>
                <button class="btn btn-sm btn-outline-secondary ms-1 btn-copy" type="button" data-copy="<?=h($val)?>">Copia</button>
              </td>
              <td><span class="text-muted"><?=h($timeU)?></span></td>
              <td>
                <?php if ($isExpired): ?>
                  <span class="badge text-bg-danger">Scaduto</span>
                  <div class="small text-muted mt-1"><?=h($timeE)?></div>
                <?php else: ?>
                  <span class="small"><?=h($timeE)?></span>
                <?php endif; ?>
              </td>
              <td class="text-end">
                <button class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#editModal"
                        data-key="<?=h($key)?>" data-value="<?=h($val)?>" data-exp="<?=h($row['ExpiresAt'] ?? '')?>">Modifica</button>
                <button class="btn btn-sm btn-outline-warning" data-bs-toggle="modal" data-bs-target="#rotateModal"
                        data-key="<?=h($key)?>">Ruota</button>
                <button class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteModal"
                        data-key="<?=h($key)?>">Elimina</button>
              </td>
            </tr>
          <?php endforeach; ?>
        </tbody>
      </table>
      </div>
    </div>
  </div>
</div>

<!-- Modals -->

<!-- Add -->
<div class="modal fade" id="addModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Nuovo token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="add">
        <div class="mb-3">
          <label class="form-label">Chiave (univoca)</label>
          <input class="form-control" name="tknKey" required pattern="[A-Za-z0-9._:-]{3,64}" placeholder="es. API_PAYPAL">
          <div class="form-text">Ammessi: lettere, numeri, . _ : - (3-64 char)</div>
        </div>
        <div class="mb-3">
          <label class="form-label">Modalità creazione</label>
          <select class="form-select" name="createMode" id="createMode">
            <option value="auto" selected>Genera sul server</option>
            <option value="manual">Inserimento manuale</option>
          </select>
        </div>
        <div class="row g-2 mode-auto">
          <div class="col-6">
            <label class="form-label">Bytes</label>
            <input type="number" min="16" step="1" class="form-control" name="bytes" value="<?=TOKEN_BYTES_DEFAULT?>">
            <div class="form-text">16=128bit, 32=256bit…</div>
          </div>
          <div class="col-6">
            <label class="form-label">Encoding</label>
            <select class="form-select" name="encoding">
              <option value="base64url" <?=TOKEN_ENCODING_DEFAULT==='base64url'?'selected':''?>>base64url</option>
              <option value="hex" <?=TOKEN_ENCODING_DEFAULT==='hex'?'selected':''?>>hex</option>
            </select>
          </div>
        </div>

        <hr class="my-3">
        <div class="row g-2">
          <div class="col-6">
            <label class="form-label">Scade tra (giorni)</label>
            <input type="number" min="0" step="1" class="form-control" name="expires_days" value="<?=DEFAULT_EXPIRES_DAYS?>">
            <div class="form-text">0 = nessuna scadenza</div>
          </div>
          <div class="col-6">
            <label class="form-label">Oppure data/ora esatta</label>
            <input type="datetime-local" class="form-control" name="expires_at">
            <div class="form-text">Se impostata, ha priorità sui giorni</div>
          </div>
        </div>

        <div class="mt-3 mode-manual d-none">
          <label class="form-label">Valore (manuale)</label>
          <textarea class="form-control" name="tknValue" rows="2" placeholder="Incolla qui il token"></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button class="btn btn-success">Crea</button>
      </div>
    </form>
  </div>
</div>

<!-- Edit -->
<div class="modal fade" id="editModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Modifica token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="update">
        <div class="mb-2">
          <label class="form-label">Chiave</label>
          <input class="form-control token-mono" name="tknKey" id="editKey" readonly>
        </div>
        <div class="mb-3">
          <label class="form-label">Valore</label>
          <textarea class="form-control token-mono" name="tknValue" id="editValue" rows="3"></textarea>
        </div>
        <div>
          <label class="form-label">Scadenza (vuoto = nessuna)</label>
          <input type="datetime-local" class="form-control" name="expires_at" id="editExp">
        </div>
      </div>
      <div class="modal-footer"><button class="btn btn-primary">Salva</button></div>
    </form>
  </div>
</div>

<!-- Rotate -->
<div class="modal fade" id="rotateModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Ruota token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="rotate">
        <input type="hidden" name="tknKey" id="rotateKey">
        <p>Nuovo valore per <strong class="token-mono" id="rotateKeyLabel"></strong>.</p>
        <div class="row g-2">
          <div class="col-4">
            <label class="form-label">Bytes</label>
            <input type="number" min="16" class="form-control" name="bytes" value="<?=TOKEN_BYTES_DEFAULT?>">
          </div>
          <div class="col-4">
            <label class="form-label">Encoding</label>
            <select class="form-select" name="encoding">
              <option value="base64url">base64url</option>
              <option value="hex">hex</option>
            </select>
          </div>
          <div class="col-4">
            <label class="form-label">Nuova scadenza (giorni)</label>
            <input type="number" min="0" class="form-control" name="extend_days" value="<?=DEFAULT_EXPIRES_DAYS?>">
            <div class="form-text">0 = non toccare scadenza</div>
          </div>
        </div>
      </div>
      <div class="modal-footer"><button class="btn btn-warning">Ruota</button></div>
    </form>
  </div>
</div>

<!-- Rotate All -->
<div class="modal fade" id="rotateAllModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Ruota tutti i token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="rotate_all">
        <p class="mb-3">Confermi la rotazione di <strong>tutti</strong> i token?</p>
        <div class="row g-2">
          <div class="col-4">
            <label class="form-label">Bytes</label>
            <input type="number" min="16" class="form-control" name="bytes" value="<?=TOKEN_BYTES_DEFAULT?>">
          </div>
          <div class="col-4">
            <label class="form-label">Encoding</label>
            <select class="form-select" name="encoding">
              <option value="base64url">base64url</option>
              <option value="hex">hex</option>
            </select>
          </div>
          <div class="col-4">
            <label class="form-label">Nuova scadenza (giorni)</label>
            <input type="number" min="0" class="form-control" name="extend_days" value="<?=DEFAULT_EXPIRES_DAYS?>">
            <div class="form-text">0 = non toccare scadenza</div>
          </div>
        </div>
        <div class="form-text mt-2">Suggerimento: coordina le app che leggono questi token.</div>
      </div>
      <div class="modal-footer"><button class="btn btn-danger">Ruota tutti</button></div>
    </form>
  </div>
</div>

<!-- Delete -->
<div class="modal fade" id="deleteModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Elimina token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="tknKey" id="deleteKey">
        <p>Confermi l’eliminazione di <strong class="token-mono" id="deleteKeyLabel"></strong>?</p>
      </div>
      <div class="modal-footer"><button class="btn btn-outline-danger">Elimina</button></div>
    </form>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
(function(){
  // Reveal / Hide
  document.querySelectorAll('.btn-reveal').forEach(btn => {
    btn.addEventListener('click', () => {
      const span = btn.previousElementSibling; // .masked
      const raw = span.getAttribute('data-raw');
      const isMasked = span.classList.contains('masked');
      if (isMasked) {
        span.textContent = raw; span.classList.remove('masked'); btn.textContent = 'Nascondi';
      } else {
        const tail = raw.slice(-6);
        span.textContent = '•'.repeat(Math.max(0, raw.length - 6)) + tail;
        span.classList.add('masked'); btn.textContent = 'Mostra';
      }
    });
  });

  // Copy
  document.querySelectorAll('.btn-copy').forEach(btn => {
    btn.addEventListener('click', async () => {
      try { await navigator.clipboard.writeText(btn.getAttribute('data-copy') || ''); btn.textContent = 'Copiato!';
        setTimeout(() => btn.textContent = 'Copia', 1200);
      } catch(e) { alert('Copia non riuscita'); }
    });
  });

  // Switch UI add manual/auto
  const createMode = document.getElementById('createMode');
  function syncMode(){ const v = createMode?.value || 'auto';
    document.querySelectorAll('.mode-auto').forEach(el => el.classList.toggle('d-none', v !== 'auto'));
    document.querySelectorAll('.mode-manual').forEach(el => el.classList.toggle('d-none', v !== 'manual'));
  }
  createMode?.addEventListener('change', syncMode); syncMode();

  // Fill modals
  document.getElementById('editModal')?.addEventListener('show.bs.modal', ev => {
    const btn = ev.relatedTarget;
    document.getElementById('editKey').value = btn.getAttribute('data-key');
    document.getElementById('editValue').value = btn.getAttribute('data-value');
    const exp = btn.getAttribute('data-exp') || '';
    // convert "YYYY-MM-DD HH:MM:SS" to "YYYY-MM-DDTHH:MM"
    const dt = exp ? exp.replace(' ', 'T').slice(0,16) : '';
    document.getElementById('editExp').value = dt;
  });

  document.getElementById('rotateModal')?.addEventListener('show.bs.modal', ev => {
    const key = ev.relatedTarget.getAttribute('data-key');
    document.getElementById('rotateKey').value = key;
    document.getElementById('rotateKeyLabel').textContent = key;
  });

  document.getElementById('deleteModal')?.addEventListener('show.bs.modal', ev => {
    const key = ev.relatedTarget.getAttribute('data-key');
    document.getElementById('deleteKey').value = key;
    document.getElementById('deleteKeyLabel').textContent = key;
  });
})();
</script>
</body>
</html>


/* ====== OPZIONI ====== */
// Lunghezza token generato (in byte; 32 = 256 bit). Encoding: 'hex' o 'base64url'
const TOKEN_BYTES_DEFAULT = 32;
const TOKEN_ENCODING_DEFAULT = 'base64url'; // 'hex' oppure 'base64url'

// Limita i caratteri ammessi nel tknKey (a-z A-Z 0-9 _ . : -)
const KEY_REGEX = '/^[A-Za-z0-9._:-]{3,64}$/';

/* ====== PDO ====== */
function pdo(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $dsn = 'mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset='.DB_CHARSET;
        $opt = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ];
        $pdo = new PDO($dsn, DB_USER, DB_PASS, $opt);
    }
    return $pdo;
}

/* ====== UTILS ====== */
function h(?string $s): string { return htmlspecialchars((string)$s, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }

function ensureCsrf(): void {
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(16));
    }
}
function checkCsrf(): void {
    if (($_POST['csrf'] ?? '') !== ($_SESSION['csrf'] ?? '')) {
        throw new RuntimeException('CSRF token non valido.');
    }
}
function validKey(string $k): bool {
    return (bool)preg_match(KEY_REGEX, $k);
}
function generateToken(int $bytes = TOKEN_BYTES_DEFAULT, string $encoding = TOKEN_ENCODING_DEFAULT): string {
    $raw = random_bytes($bytes);
    if ($encoding === 'hex') {
        return bin2hex($raw);
    }
    // base64url senza = e / +
    $b64 = rtrim(strtr(base64_encode($raw), '+/', '-_'), '=');
    return $b64;
}
function maskToken(string $value, int $showTail = 6): string {
    $len = mb_strlen($value, 'UTF-8');
    if ($len <= $showTail) return $value;
    return str_repeat('•', max(0, $len - $showTail)) . mb_substr($value, -$showTail, null, 'UTF-8');
}
function flash(string $type, string $msg): void {
    $_SESSION['flash'][] = ['type'=>$type, 'msg'=>$msg];
}
function takeFlash(): array {
    $f = $_SESSION['flash'] ?? [];
    unset($_SESSION['flash']);
    return $f;
}
function redirect(string $url): void {
    header("Location: $url");
    exit;
}

/* ====== ACTIONS ====== */
ensureCsrf();
$pdo = pdo();

$action = $_POST['action'] ?? '';
try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        checkCsrf();

        if ($action === 'add') {
            $key = trim((string)($_POST['tknKey'] ?? ''));
            $mode = (string)($_POST['createMode'] ?? 'auto'); // 'auto' | 'manual'
            $encoding = (string)($_POST['encoding'] ?? TOKEN_ENCODING_DEFAULT);
            $bytes = (int)($_POST['bytes'] ?? TOKEN_BYTES_DEFAULT);
            $manualValue = trim((string)($_POST['tknValue'] ?? ''));

            if (!validKey($key)) {
                throw new InvalidArgumentException('Chiave non valida. Ammessi: 3-64 char [A-Za-z0-9._:-]');
            }
            // esiste già?
            $stmt = $pdo->prepare('SELECT 1 FROM cnftoken WHERE tknKey = ?');
            $stmt->execute([$key]);
            if ($stmt->fetchColumn()) {
                throw new RuntimeException("La chiave '$key' esiste già.");
            }

            $value = ($mode === 'manual')
                ? $manualValue
                : generateToken($bytes > 0 ? $bytes : TOKEN_BYTES_DEFAULT, in_array($encoding, ['hex','base64url'], true) ? $encoding : TOKEN_ENCODING_DEFAULT);

            if ($value === '') {
                throw new InvalidArgumentException('Valore del token vuoto.');
            }

            $stmt = $pdo->prepare('INSERT INTO cnftoken (tknKey, tknValue) VALUES (?, ?)');
            $stmt->execute([$key, $value]);

            flash('success', "Token '$key' creato.");
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'update') {
            $key = trim((string)($_POST['tknKey'] ?? ''));
            $value = trim((string)($_POST['tknValue'] ?? ''));
            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida.');
            if ($value === '') throw new InvalidArgumentException('Valore del token vuoto.');
            $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ? WHERE tknKey = ?');
            $stmt->execute([$value, $key]);
            if ($stmt->rowCount() === 0) throw new RuntimeException("Token '$key' non trovato.");
            flash('success', "Token '$key' aggiornato.");
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'rotate') {
            $key = trim((string)($_POST['tknKey'] ?? ''));
            $encoding = (string)($_POST['encoding'] ?? TOKEN_ENCODING_DEFAULT);
            $bytes = (int)($_POST['bytes'] ?? TOKEN_BYTES_DEFAULT);
            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida.');
            $newValue = generateToken($bytes > 0 ? $bytes : TOKEN_BYTES_DEFAULT, in_array($encoding, ['hex','base64url'], true) ? $encoding : TOKEN_ENCODING_DEFAULT);
            $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ? WHERE tknKey = ?');
            $stmt->execute([$newValue, $key]);
            if ($stmt->rowCount() === 0) throw new RuntimeException("Token '$key' non trovato.");
            flash('success', "Token '$key' ruotato.");
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'rotate_all') {
            $encoding = (string)($_POST['encoding'] ?? TOKEN_ENCODING_DEFAULT);
            $bytes = (int)($_POST['bytes'] ?? TOKEN_BYTES_DEFAULT);

            $pdo->beginTransaction();
            $rows = $pdo->query('SELECT tknKey FROM cnftoken')->fetchAll(PDO::FETCH_COLUMN);
            foreach ($rows as $key) {
                $newValue = generateToken($bytes > 0 ? $bytes : TOKEN_BYTES_DEFAULT, in_array($encoding, ['hex','base64url'], true) ? $encoding : TOKEN_ENCODING_DEFAULT);
                $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ? WHERE tknKey = ?');
                $stmt->execute([$newValue, $key]);
            }
            $pdo->commit();

            flash('success', 'Tutti i token sono stati ruotati.');
            redirect($_SERVER['REQUEST_URI']);
        }

        if ($action === 'delete') {
            $key = trim((string)($_POST['tknKey'] ?? ''));
            if (!validKey($key)) throw new InvalidArgumentException('Chiave non valida.');
            $stmt = $pdo->prepare('DELETE FROM cnftoken WHERE tknKey = ?');
            $stmt->execute([$key]);
            flash('success', "Token '$key' eliminato.");
            redirect($_SERVER['REQUEST_URI']);
        }
    }
} catch (Throwable $e) {
    flash('danger', $e->getMessage());
    redirect($_SERVER['REQUEST_URI']);
}

/* ====== DATA ====== */
$q = trim((string)($_GET['q'] ?? ''));
if ($q !== '') {
    $stmt = $pdo->prepare('SELECT tknKey, tknValue, UpdatedAt FROM cnftoken WHERE tknKey LIKE ? ORDER BY tknKey ASC');
    $stmt->execute(['%'.$q.'%']);
} else {
    $stmt = $pdo->query('SELECT tknKey, tknValue, UpdatedAt FROM cnftoken ORDER BY tknKey ASC');
}
$tokens = $stmt->fetchAll() ?: [];
$flashes = takeFlash();
?>
<!doctype html>
<html lang="it">
<head>
  <meta charset="utf-8">
  <title>Admin Token</title>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <!-- Bootstrap 5 (CDN) -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    .token-mono { font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", monospace; }
    .masked { user-select: none; }
  </style>
</head>
<body class="bg-light">
<div class="container py-4">
  <h1 class="h3 mb-3">Pannello Token</h1>

  <?php foreach ($flashes as $f): ?>
    <div class="alert alert-<?=h($f['type'])?>"><?=h($f['msg'])?></div>
  <?php endforeach; ?>

  <!-- Barra azioni -->
  <div class="card mb-4">
    <div class="card-body">
      <form class="row gy-2 gx-2 align-items-end" method="get">
        <div class="col-md-4">
          <label class="form-label">Cerca per chiave</label>
          <input type="text" class="form-control" name="q" value="<?=h($q)?>" placeholder="es. API_PAYPAL">
        </div>
        <div class="col-md-2">
          <label class="form-label d-block">&nbsp;</label>
          <button class="btn btn-outline-primary w-100">Cerca</button>
        </div>
        <div class="col-md-6 text-md-end">
          <button class="btn btn-danger" data-bs-toggle="modal" data-bs-target="#rotateAllModal" type="button">Ruota tutti</button>
          <button class="btn btn-success" data-bs-toggle="modal" data-bs-target="#addModal" type="button">Nuovo token</button>
        </div>
      </form>
    </div>
  </div>

  <!-- Tabella token -->
  <div class="card">
    <div class="card-body">
      <div class="table-responsive">
      <table class="table align-middle">
        <thead>
          <tr>
            <th>Chiave</th>
            <th>Valore</th>
            <th>Aggiornato</th>
            <th class="text-end">Azioni</th>
          </tr>
        </thead>
        <tbody>
          <?php if (!$tokens): ?>
            <tr><td colspan="4" class="text-muted">Nessun token.</td></tr>
          <?php endif; ?>
          <?php foreach ($tokens as $row): ?>
            <?php
              $key = $row['tknKey'];
              $val = $row['tknValue'];
              $masked = maskToken($val);
              $time = (new DateTime($row['UpdatedAt']))->format('d/m/Y H:i:s');
            ?>
            <tr>
              <td class="token-mono"><?=h($key)?></td>
              <td>
                <span class="token-mono masked" data-raw="<?=h($val)?>"><?=h($masked)?></span>
                <button class="btn btn-sm btn-outline-secondary ms-2 btn-reveal" type="button">Mostra</button>
                <button class="btn btn-sm btn-outline-secondary ms-1 btn-copy" type="button" data-copy="<?=h($val)?>">Copia</button>
              </td>
              <td><span class="text-muted"><?=h($time)?></span></td>
              <td class="text-end">
                <button class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#editModal" 
                        data-key="<?=h($key)?>" data-value="<?=h($val)?>">Modifica</button>
                <button class="btn btn-sm btn-outline-warning" data-bs-toggle="modal" data-bs-target="#rotateModal"
                        data-key="<?=h($key)?>">Ruota</button>
                <button class="btn btn-sm btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteModal"
                        data-key="<?=h($key)?>">Elimina</button>
              </td>
            </tr>
          <?php endforeach; ?>
        </tbody>
      </table>
      </div>
    </div>
  </div>
</div>

<!-- Modals -->

<!-- Add -->
<div class="modal fade" id="addModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Nuovo token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="add">
        <div class="mb-3">
          <label class="form-label">Chiave (univoca)</label>
          <input class="form-control" name="tknKey" required pattern="[A-Za-z0-9._:-]{3,64}" placeholder="es. API_PAYPAL">
          <div class="form-text">Ammessi: lettere, numeri, . _ : - (3-64 char)</div>
        </div>
        <div class="mb-3">
          <label class="form-label">Modalità creazione</label>
          <select class="form-select" name="createMode" id="createMode">
            <option value="auto" selected>Genera sul server</option>
            <option value="manual">Inserimento manuale</option>
          </select>
        </div>
        <div class="row g-2 mode-auto">
          <div class="col-6">
            <label class="form-label">Bytes</label>
            <input type="number" min="16" step="1" class="form-control" name="bytes" value="<?=TOKEN_BYTES_DEFAULT?>">
            <div class="form-text">16=128bit, 32=256bit…</div>
          </div>
          <div class="col-6">
            <label class="form-label">Encoding</label>
            <select class="form-select" name="encoding">
              <option value="base64url" <?=TOKEN_ENCODING_DEFAULT==='base64url'?'selected':''?>>base64url</option>
              <option value="hex" <?=TOKEN_ENCODING_DEFAULT==='hex'?'selected':''?>>hex</option>
            </select>
          </div>
        </div>
        <div class="mt-3 mode-manual d-none">
          <label class="form-label">Valore (manuale)</label>
          <textarea class="form-control" name="tknValue" rows="2" placeholder="Incolla qui il token"></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button class="btn btn-success">Crea</button>
      </div>
    </form>
  </div>
</div>

<!-- Edit -->
<div class="modal fade" id="editModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Modifica token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="update">
        <div class="mb-2">
          <label class="form-label">Chiave</label>
          <input class="form-control token-mono" name="tknKey" id="editKey" readonly>
        </div>
        <div>
          <label class="form-label">Valore</label>
          <textarea class="form-control token-mono" name="tknValue" id="editValue" rows="3"></textarea>
        </div>
      </div>
      <div class="modal-footer"><button class="btn btn-primary">Salva</button></div>
    </form>
  </div>
</div>

<!-- Rotate -->
<div class="modal fade" id="rotateModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Ruota token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="rotate">
        <input type="hidden" name="tknKey" id="rotateKey">
        <p>Vuoi generare un nuovo valore per <strong class="token-mono" id="rotateKeyLabel"></strong>?</p>
        <div class="row g-2">
          <div class="col-6">
            <label class="form-label">Bytes</label>
            <input type="number" min="16" class="form-control" name="bytes" value="<?=TOKEN_BYTES_DEFAULT?>">
          </div>
          <div class="col-6">
            <label class="form-label">Encoding</label>
            <select class="form-select" name="encoding">
              <option value="base64url">base64url</option>
              <option value="hex">hex</option>
            </select>
          </div>
        </div>
      </div>
      <div class="modal-footer"><button class="btn btn-warning">Ruota</button></div>
    </form>
  </div>
</div>

<!-- Rotate All -->
<div class="modal fade" id="rotateAllModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Ruota tutti i token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="rotate_all">
        <p class="mb-3">Confermi la rotazione di <strong>tutti</strong> i token presenti?</p>
        <div class="row g-2">
          <div class="col-6">
            <label class="form-label">Bytes</label>
            <input type="number" min="16" class="form-control" name="bytes" value="<?=TOKEN_BYTES_DEFAULT?>">
          </div>
          <div class="col-6">
            <label class="form-label">Encoding</label>
            <select class="form-select" name="encoding">
              <option value="base64url">base64url</option>
              <option value="hex">hex</option>
            </select>
          </div>
        </div>
        <div class="form-text mt-2">Suggerimento: prima coordina l’aggiornamento delle app che usano questi token.</div>
      </div>
      <div class="modal-footer"><button class="btn btn-danger">Ruota tutti</button></div>
    </form>
  </div>
</div>

<!-- Delete -->
<div class="modal fade" id="deleteModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <form class="modal-content" method="post">
      <div class="modal-header"><h5 class="modal-title">Elimina token</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body">
        <input type="hidden" name="csrf" value="<?=h($_SESSION['csrf'])?>">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="tknKey" id="deleteKey">
        <p>Confermi l’eliminazione di <strong class="token-mono" id="deleteKeyLabel"></strong>?</p>
      </div>
      <div class="modal-footer"><button class="btn btn-outline-danger">Elimina</button></div>
    </form>
  </div>
</div>

<!-- Bootstrap + helpers -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
(function(){
  // Reveal / Hide
  document.querySelectorAll('.btn-reveal').forEach(btn => {
    btn.addEventListener('click', () => {
      const span = btn.previousElementSibling; // .masked
      const raw = span.getAttribute('data-raw');
      const isMasked = span.classList.contains('masked');
      if (isMasked) {
        span.textContent = raw;
        span.classList.remove('masked');
        btn.textContent = 'Nascondi';
      } else {
        // Ricalcolo maschera lato client (solo cosmetico)
        const tail = raw.slice(-6);
        span.textContent = '•'.repeat(Math.max(0, raw.length - 6)) + tail;
        span.classList.add('masked');
        btn.textContent = 'Mostra';
      }
    });
  });

  // Copy
  document.querySelectorAll('.btn-copy').forEach(btn => {
    btn.addEventListener('click', async () => {
      try {
        await navigator.clipboard.writeText(btn.getAttribute('data-copy') || '');
        btn.textContent = 'Copiato!';
        setTimeout(() => btn.textContent = 'Copia', 1200);
      } catch(e) {
        alert('Copia non riuscita');
      }
    });
  });

  // Switch UI add manual/auto
  const createMode = document.getE
