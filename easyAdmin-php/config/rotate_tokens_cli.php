#!/usr/bin/env php
<?php
declare(strict_types=1);

// Script solo CLI. Consente:

// --mode=all (default) ruota tutti

// --mode=expired ruota solo i token scaduti (ExpiresAt <= NOW())

// --mode=key --key=CHIAVE ruota solo quella chiave
// Opzioni: --bytes=32, --encoding=base64url|hex, --extend-days=90 (aggiorna/impone nuova scadenza).

// # Ogni notte alle 02:30: ruota SOLO i token scaduti, imponendo nuova scadenza 90 giorni
// 30 2 * * * /usr/bin/php /var/www/html/easyAdmin-php/tools/rotate_tokens_cli.php --mode=expired --extend-days=90 >> /var/log/rotate_tokens.log 2>&1

// # Ogni 1° del mese alle 03:10: ruota tutti
// 10 3 1 * * /usr/bin/php /var/www/html/easyAdmin-php/tools/rotate_tokens_cli.php --mode=all --extend-days=90 --bytes=32 --encoding=base64url >> /var/log/rotate_tokens.log 2>&1

// # On demand: ruota una singola chiave
// php /path/rotate_tokens_cli.php --mode=key --key=API_PAYPAL --extend-days=180


// ====== CONFIG (mantieni coerente con admin_tokens.php) ======
const DB_HOST = 'localhost';
const DB_NAME = 'nome_database';
const DB_USER = 'utente_db';
const DB_PASS = 'password_db';
const DB_CHARSET = 'utf8mb4';

const TOKEN_BYTES_DEFAULT     = 32;
const TOKEN_ENCODING_DEFAULT  = 'base64url';
const DEFAULT_EXPIRES_DAYS    = 90;

if (php_sapi_name() !== 'cli') {
    fwrite(STDERR, "Questo script va eseguito da CLI.\n");
    exit(1);
}

// ----- Argomenti
$opts = getopt('', ['mode::','key::','bytes::','encoding::','extend-days::','help::']);
if (isset($opts['help'])) {
    echo "Uso:\n";
    echo "  php rotate_tokens_cli.php [--mode=all|expired|key] [--key=CHIAVE] [--bytes=32] [--encoding=base64url|hex] [--extend-days=90]\n";
    exit(0);
}
$mode       = $opts['mode'] ?? 'all';
$key        = $opts['key']  ?? '';
$bytes      = isset($opts['bytes']) ? max(16, (int)$opts['bytes']) : TOKEN_BYTES_DEFAULT;
$encoding   = in_array(($opts['encoding'] ?? TOKEN_ENCODING_DEFAULT), ['hex','base64url'], true) ? $opts['encoding'] : TOKEN_ENCODING_DEFAULT;
$extendDays = isset($opts['extend-days']) ? max(0, (int)$opts['extend-days']) : DEFAULT_EXPIRES_DAYS;

// ----- PDO
$dsn = 'mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset='.DB_CHARSET;
$pdo = new PDO($dsn, DB_USER, DB_PASS, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES => false,
]);

function genToken(int $bytes, string $encoding): string {
    $raw = random_bytes($bytes);
    if ($encoding === 'hex') return bin2hex($raw);
    return rtrim(strtr(base64_encode($raw), '+/', '-_'), '=');
}

function nowRome(): DateTime {
    return new DateTime('now', new DateTimeZone('Europe/Rome'));
}

// ----- Selezione target
switch ($mode) {
    case 'all':
        $keys = $pdo->query('SELECT tknKey FROM cnftoken')->fetchAll(PDO::FETCH_COLUMN);
        break;
    case 'expired':
        $keysStmt = $pdo->query('SELECT tknKey FROM cnftoken WHERE ExpiresAt IS NOT NULL AND ExpiresAt <= NOW()');
        $keys = $keysStmt->fetchAll(PDO::FETCH_COLUMN);
        break;
    case 'key':
        if ($key === '') { fwrite(STDERR, "--mode=key richiede --key=CHIAVE\n"); exit(2); }
        $keys = [$key];
        break;
    default:
        fwrite(STDERR, "Valore --mode non valido: $mode\n"); exit(2);
}

if (!$keys) {
    echo "Nessun token da ruotare per il criterio scelto.\n";
    exit(0);
}

// ----- Rotazione
$pdo->beginTransaction();
$rotated = 0;
foreach ($keys as $k) {
    $value = genToken($bytes, $encoding);
    if ($extendDays > 0) {
        $newExp = nowRome()->modify("+$extendDays days")->format('Y-m-d H:i:s');
        $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ?, ExpiresAt = ? WHERE tknKey = ?');
        $stmt->execute([$value, $newExp, $k]);
    } else {
        $stmt = $pdo->prepare('UPDATE cnftoken SET tknValue = ? WHERE tknKey = ?');
        $stmt->execute([$value, $k]);
    }
    $rotated += $stmt->rowCount();
}
$pdo->commit();

echo "Rotazione completata. Token aggiornati: {$rotated}\n";
echo "Modalità: {$mode}".($mode==='key'?" ({$key})":'')."\n";
echo "Bytes: {$bytes}, Encoding: {$encoding}, ExtendDays: {$extendDays}\n";
