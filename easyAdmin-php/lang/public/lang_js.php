<?php
declare(strict_types=1);
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../lib/Lang.php';

$lang = preg_replace('/[^a-zA-Z0-9_-]/','', $_GET['lang'] ?? $defaultLang);
$keys = isset($_GET['keys']) ? explode(',', $_GET['keys']) : [];
$moduleId = isset($_GET['moduloID']) ? (int)$_GET['moduloID'] : 0;

$lng = new Lang($langCacheDir, $defaultLang, $fallbackChain, $langFilePrefix);

$result = [];
if ($keys) {
    foreach ($keys as $k) {
        $k = trim($k);
        if ($k !== '') $result[$k] = $lng->t($k, $moduleId, $lang);
    }
} else {
    $jsonFile = sprintf('%s/%s%s.json', $langCacheDir, $langFilePrefix, $lang);
    if (is_readable($jsonFile)) {
        $arr = json_decode((string)file_get_contents($jsonFile), true) ?: [];
        foreach ($arr as $row) $result[$row['chiave']] = $row['valore'];
    }
}

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: public, max-age=3600');
echo json_encode($result, JSON_UNESCAPED_UNICODE);
