<?php
declare(strict_types=1);

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

header('Content-Type: application/json; charset=utf-8');

// =====================================================
// CONFIG
// =====================================================
require_once __DIR__ . '/config/config.php';

const MII_MAPS_PROMPT_MAX_CHARS = 800;
const MII_MAPS_RAW_BODY_MAX_BYTES = 20000;
const MII_MAPS_RATE_WINDOW_SECONDS = 600;
const MII_MAPS_RATE_LIMIT_IP = 10;
const MII_MAPS_RATE_LIMIT_SESSION = 6;

function mapsJsonError(int $statusCode, string $message, array $extra = []): void
{
    http_response_code($statusCode);
    echo json_encode(array_merge(['error' => $message], $extra), JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

function mapsStringLength(string $value): int
{
    return function_exists('mb_strlen') ? mb_strlen($value, 'UTF-8') : strlen($value);
}

function mapsClientIp(): string
{
    return (string)($_SERVER['REMOTE_ADDR'] ?? 'unknown');
}

function mapsRateLimitDir(): string
{
    return rtrim(sys_get_temp_dir(), DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'meglioinitalia-maps-rate-limit';
}

function mapsEnforceRateLimit(string $scope, string $identifier, int $limit, int $windowSeconds): void
{
    $dir = mapsRateLimitDir();

    if (!is_dir($dir) && !mkdir($dir, 0755, true) && !is_dir($dir)) {
        mapsJsonError(503, 'Rate limit non disponibile');
    }

    $file = $dir . '/' . hash('sha256', $scope . ':' . $identifier) . '.json';
    $now = time();
    $fp = fopen($file, 'c+');

    if ($fp === false) {
        mapsJsonError(503, 'Rate limit non disponibile');
    }

    $retryAfter = null;

    try {
        if (!flock($fp, LOCK_EX)) {
            mapsJsonError(503, 'Rate limit non disponibile');
        }

        $contents = stream_get_contents($fp);
        $timestamps = json_decode($contents !== false ? $contents : '', true);
        $timestamps = is_array($timestamps) ? $timestamps : [];
        $timestamps = array_values(array_filter($timestamps, static function ($timestamp) use ($now, $windowSeconds): bool {
            return is_int($timestamp) && $timestamp > ($now - $windowSeconds);
        }));

        if (count($timestamps) >= $limit) {
            $oldest = min($timestamps);
            $retryAfter = max(1, ($oldest + $windowSeconds) - $now);
        } else {
            $timestamps[] = $now;
            rewind($fp);
            ftruncate($fp, 0);
            fwrite($fp, json_encode($timestamps));
            fflush($fp);
        }
    } finally {
        flock($fp, LOCK_UN);
        fclose($fp);
    }

    if ($retryAfter !== null) {
        header('Retry-After: ' . $retryAfter);
        mapsJsonError(429, 'Troppe richieste. Riprova tra qualche minuto.', [
            'retry_after' => $retryAfter,
        ]);
    }
}

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    header('Allow: POST');
    mapsJsonError(405, 'Metodo non consentito');
}

$csrfToken = (string)($_SERVER['HTTP_X_CSRF_TOKEN'] ?? '');
$sessionToken = (string)($_SESSION['maps_csrf_token'] ?? '');

if ($csrfToken === '' || $sessionToken === '' || !hash_equals($sessionToken, $csrfToken)) {
    mapsJsonError(419, 'Sessione non valida. Ricarica la pagina e riprova.');
}

mapsEnforceRateLimit('ip', mapsClientIp(), MII_MAPS_RATE_LIMIT_IP, MII_MAPS_RATE_WINDOW_SECONDS);
mapsEnforceRateLimit('session', session_id(), MII_MAPS_RATE_LIMIT_SESSION, MII_MAPS_RATE_WINDOW_SECONDS);

$model  = 'gemini-2.5-flash';
$url    = "https://generativelanguage.googleapis.com/v1beta/models/{$model}:generateContent";

$rawInput = file_get_contents('php://input');

if ($rawInput === false) {
    mapsJsonError(400, 'Richiesta non leggibile');
}

if (strlen($rawInput) > MII_MAPS_RAW_BODY_MAX_BYTES) {
    mapsJsonError(413, 'Richiesta troppo grande');
}

$inputData = json_decode($rawInput, true);

if (!is_array($inputData)) {
    mapsJsonError(400, 'JSON non valido');
}

$userPrompt = trim((string)($inputData['prompt'] ?? ''));
$regione    = trim(substr((string)($inputData['regione'] ?? 'Toscana'), 0, 80));

if ($userPrompt === '') {
    mapsJsonError(400, 'Prompt vuoto');
}

if (mapsStringLength($userPrompt) > MII_MAPS_PROMPT_MAX_CHARS) {
    mapsJsonError(422, 'Prompt troppo lungo', [
        'max_chars' => MII_MAPS_PROMPT_MAX_CHARS,
    ]);
}

$systemInstruction = <<<TXT
Sei un assistente turistico esperto della regione {$regione}.
Quando serve usa Google Search per trovare luoghi reali.
Rispondi SOLO con un oggetto JSON valido, senza testo extra, senza markdown.

Formato richiesto:
{
  "descrizione_generale": "string",
  "itinerario": [
    {
      "nome": "string",
      "descrizione": "string",
      "lat": 0.0,
      "lng": 0.0
    }
  ]
}
TXT;

$payload = [
    'systemInstruction' => [
        'parts' => [
            ['text' => $systemInstruction]
        ]
    ],
    'contents' => [
        [
            'parts' => [
                ['text' => "Crea un itinerario turistico in {$regione} per questa richiesta: {$userPrompt}"]
            ]
        ]
    ],
    'tools' => [
        [
            'google_search' => (object)[]
        ]
    ],
    'generationConfig' => [
        'temperature' => 0.2
    ]
];

$ch = curl_init($url);
curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_POST => true,
    CURLOPT_POSTFIELDS => json_encode($payload, JSON_UNESCAPED_UNICODE),
    CURLOPT_HTTPHEADER => [
        'Content-Type: application/json',
        'x-goog-api-key: ' . $apiKey
    ],
    CURLOPT_TIMEOUT => 60
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curlErr  = curl_error($ch);
curl_close($ch);

$decoded = json_decode((string)$response, true);

if ($response === false || $curlErr) {
    http_response_code(500);
    echo json_encode([
        'error' => 'Errore cURL',
        'details' => $curlErr
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

if ($httpCode !== 200) {
    http_response_code($httpCode ?: 500);
    echo json_encode([
        'error' => 'Errore API Google',
        'http_code' => $httpCode,
        'google_error_code' => $decoded['error']['code'] ?? null,
        'google_error_status' => $decoded['error']['status'] ?? null,
        'google_error_message' => $decoded['error']['message'] ?? null,
        'raw_response' => $decoded ?: $response
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

$aiText = $decoded['candidates'][0]['content']['parts'][0]['text'] ?? '';

if (!is_string($aiText) || trim($aiText) === '') {
    http_response_code(500);
    echo json_encode([
        'error' => 'Risposta del modello vuota',
        'raw_response' => $decoded
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

// pulizia opzionale se il modello restituisce ```json ... ```
$clean = trim($aiText);
$clean = preg_replace('/^```json\s*/i', '', $clean);
$clean = preg_replace('/^```\s*/', '', $clean);
$clean = preg_replace('/\s*```$/', '', $clean);

$final = json_decode($clean, true);

if (!is_array($final)) {
    http_response_code(500);
    echo json_encode([
        'error' => 'Il modello non ha restituito JSON valido',
        'raw_text' => $aiText
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

echo json_encode($final, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
