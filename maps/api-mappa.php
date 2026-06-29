<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');

// =====================================================
// CONFIG
// =====================================================
require_once __DIR__ . '/config/config.php';

$model  = 'gemini-2.5-flash';
$url    = "https://generativelanguage.googleapis.com/v1beta/models/{$model}:generateContent";

$rawInput = file_get_contents('php://input');
$inputData = json_decode($rawInput, true);

$userPrompt = trim((string)($inputData['prompt'] ?? ''));
$regione    = trim((string)($inputData['regione'] ?? 'Toscana'));

if ($userPrompt === '') {
    http_response_code(400);
    echo json_encode(['error' => 'Prompt vuoto'], JSON_UNESCAPED_UNICODE);
    exit;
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