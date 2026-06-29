<?php
declare(strict_types=1);
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../lib/DbPdo.php';

if (!class_exists('DbPdo')) {
    class DbPdo { public PDO $pdo; public function __construct(PDO $pdo) { $this->pdo = $pdo; } }
}

function generateLangFiles(PDO $pdo, string $cacheDir, string $filePrefix = 'lang-'): array {
    if (!is_dir($cacheDir)) mkdir($cacheDir, 0775, true);
    $stmt = $pdo->prepare("SELECT chiave, valore, lang, moduloID FROM cnflang ORDER BY lang, chiave, moduloID");
    $stmt->execute();
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $byLang = [];
    foreach ($rows as $r) {
        $ln = trim($r['lang']);
        $byLang[$ln][] = [
            'chiave'   => $r['chiave'],
            'valore'   => $r['valore'],
            'lang'     => $ln,
            'moduloID' => (int)$r['moduloID'],
        ];
    }
    $written = [];
    foreach ($byLang as $ln => $items) {
        $jsonPath = rtrim($cacheDir,'/') . '/' . $filePrefix . $ln . '.json';
        file_put_contents($jsonPath, json_encode($items, JSON_UNESCAPED_UNICODE|JSON_PRETTY_PRINT));
        $written[] = $jsonPath;

        $xmlPath  = rtrim($cacheDir,'/') . '/' . $filePrefix . $ln . '.xml';
        $xml = new DOMDocument('1.0', 'UTF-8'); $xml->formatOutput = true;
        $root = $xml->createElement('lang'); $root->setAttribute('code', $ln);
        foreach ($items as $it) {
            $label = $xml->createElement('label');
            $label->setAttribute('key', $it['chiave']);
            $label->setAttribute('module', (string)$it['moduloID']);
            $label->appendChild($xml->createTextNode($it['valore']));
            $root->appendChild($label);
        }
        $xml->appendChild($root); $xml->save($xmlPath);
        $written[] = $xmlPath;
    }
    return $written;
}

try {
    $pdo = new PDO("mysql:host={$host};dbname={$dbname};charset=utf8mb4", $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    $files = generateLangFiles($pdo, $langCacheDir, $langFilePrefix);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['ok' => true, 'written' => $files], JSON_UNESCAPED_UNICODE|JSON_PRETTY_PRINT);
} catch (Throwable $e) {
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['ok' => false, 'error' => $e->getMessage()]);
}
