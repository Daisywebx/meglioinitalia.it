<?php

namespace App\Core\Utils\Testing;

/**
 * Classe per gestire i log
 * Registra tutte le azioni
 */
class Logger
{
    private $logFile;
    private $maxLogSize;
    private $clientIP;
    private $requestId;

    public function __construct($logDir = null, $maxLogSize = 10485760) // 10MB default
    {
        // Determina la directory dei log
        if ($logDir === null) {
            $logDir = $_SERVER['DOCUMENT_ROOT'] . '/easyUp/logs/system/';
        }

        // Crea la directory se non esiste
        if (!is_dir($logDir)) {
            mkdir($logDir, 0755, true);
        }

        $this->logFile = $logDir . 'log_' . date('Y') . date('m') . date('d') . '_' . date('H') . date('i') . date('s') . '.json';
        $this->maxLogSize = $maxLogSize;
        $this->clientIP = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
        $this->requestId = uniqid('req_', true);

        // Log dell'inizio della richiesta
        //$this->logRequest();

        // Avvia la pulizia automatica
        $this->cleanOldLogs();
    }

    /**
     * Log della richiesta iniziale
     */
    private function logRequest()
    {
        $requestData = [
            'method' => $_SERVER['REQUEST_METHOD'] ?? 'unknown',
            'uri' => $_SERVER['REQUEST_URI'] ?? 'unknown',
            'user_agent' => $_SERVER['HTTP_USER_AGENT'] ?? 'unknown',
            'params' => $_GET,
            'headers' => $this->getRelevantHeaders()
        ];

        $this->writeLog('REQUEST', 'Nuova richiesta', $requestData);
    }

    /**
     * Log di informazioni generali
     */
    public function info($message, $data = null)
    {
        $this->writeLog('INFO', $message, $data);
    }

    /**
     * Log di warning
     */
    public function warning($message, $data = null)
    {
        $this->writeLog('WARNING', $message, $data);
    }

    /**
     * Log di errori
     */
    public function error($message, $data = null)
    {
        $this->writeLog('ERROR', $message, $data);
    }

    /**
     * Log di errori critici
     */
    public function critical($message, $data = null)
    {
        $this->writeLog('CRITICAL', $message, $data);
    }

    /**
     * Log di debug (solo in development)
     */
    public function debug($message, $data = null)
    {
        $this->writeLog('DEBUG', $message, $data);
    }

    /**
     * Log delle operazioni sul database
     */
    public function database($operation, $query, $params = null, $result = null)
    {
        $data = [
            'operation' => $operation,
            'query' => $query,
            'params' => $params,
            'result_count' => is_array($result) ? count($result) : null
        ];
        $this->writeLog('DATABASE', "Operazione database: $operation", $data);
    }

    /**
     * Log delle operazioni JWT
     */
    public function jwt($action, $details = null)
    {
        $this->writeLog('JWT', "JWT $action", $details);
    }

    /**
     * Log delle operazioni UUID
     */
    public function uuid($action, $uuid = null, $details = null)
    {
        $data = array_merge(['uuid' => $uuid], $details ?? []);
        $this->writeLog('UUID', "UUID $action", $data);
    }

    /**
     * Log della risposta finale
     */
    public function response($httpCode, $responseData = null)
    {
        $data = [
            'http_code' => $httpCode,
            'response_size' => is_string($responseData) ? strlen($responseData) : null,
            'execution_time' => $this->getExecutionTime()
        ];
        $this->writeLog('RESPONSE', "Risposta HTTP $httpCode", $data);
    }

    /**
     * Scrive effettivamente nel file di log
     */
    private function writeLog($level, $message, $data = null)
    {
        // Controlla la dimensione del file e ruota se necessario
        $this->rotateLogIfNeeded();

        $timestamp = date('Y-m-d H:i:s');
        $logEntry = [
            'timestamp' => $timestamp,
            'request_id' => $this->requestId,
            'level' => $level,
            'ip' => $this->clientIP,
            'message' => $message
        ];

        if ($data !== null) {
            $logEntry['data'] = $data;
        }

        $logLine = json_encode($logEntry, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES) . "\n";

        // Usa file_put_contents con LOCK_EX per evitare problemi di concorrenza
        file_put_contents($this->logFile, $logLine, FILE_APPEND | LOCK_EX);

        // Log anche nel system log per errori critici
        if (in_array($level, ['ERROR', 'CRITICAL'])) {
            error_log("$level: $message - IP: {$this->clientIP} - ReqID: {$this->requestId}");
        }
    }

    /**
     * Ottiene gli header rilevanti per il log
     */
    private function getRelevantHeaders()
    {
        $relevantHeaders = ['Authorization', 'Content-Type', 'Accept', 'X-Forwarded-For'];
        $headers = [];

        foreach ($relevantHeaders as $header) {
            $serverKey = 'HTTP_' . strtoupper(str_replace('-', '_', $header));
            if (isset($_SERVER[$serverKey])) {
                // Maschera i token di autorizzazione per sicurezza
                if ($header === 'Authorization') {
                    $headers[$header] = preg_replace('/Bearer\s+(.{10}).*/', 'Bearer $1...', $_SERVER[$serverKey]);
                } else {
                    $headers[$header] = $_SERVER[$serverKey];
                }
            }
        }

        return $headers;
    }

    /**
     * Calcola il tempo di esecuzione dalla creazione dell'oggetto
     */
    private function getExecutionTime()
    {
        static $startTime = null;
        if ($startTime === null) {
            $startTime = microtime(true);
        }
        
        return round((microtime(true) - $startTime) * 1000, 2); // in millisecondi
    }

    /**
     * Ruota il file di log se supera la dimensione massima
     */
    private function rotateLogIfNeeded()
    {
        if (file_exists($this->logFile) && filesize($this->logFile) > $this->maxLogSize) {
            $backupFile = $this->logFile . '.' . date('Y') . date('m') . date('d') . '_' . date('H') . date('i') . date('s') . '.bak';
            rename($this->logFile, $backupFile);

            // Mantieni solo gli ultimi 5 backup
            $this->cleanOldBackups();
        }
    }

    /**
     * Pulisce i backup vecchi
     */
    private function cleanOldBackups()
    {
        $logDir = dirname($this->logFile);
        $baseName = basename($this->logFile);
        $pattern = $logDir . '/' . $baseName . '.*.bak';

        $backups = glob($pattern);
        if (count($backups) > 5) {
            // Ordina per data di modifica e rimuovi i più vecchi
            usort($backups, function ($a, $b) {
                return filemtime($a) - filemtime($b);
            });

            $toDelete = array_slice($backups, 0, count($backups) - 5);
            foreach ($toDelete as $file) {
                unlink($file);
            }
        }
    }

    private function cleanOldLogs()
    {
        $logDir = dirname($this->logFile);
        // Cerca tutti i file che iniziano con 'log_' e finiscono con '.json' o '.bak'
        $pattern = $logDir . '/log_*.{json,bak}';
        $files = glob($pattern, GLOB_BRACE);

        $oneMonthAgo = time() - (30 * 24 * 60 * 60); // 30 giorni in secondi

        foreach ($files as $file) {
            if (is_file($file) && filemtime($file) < $oneMonthAgo) {
                unlink($file);
            }
        }
    }

    /**
     * Ottiene statistiche sui log
     */
    public function getLogStats()
    {
        if (!file_exists($this->logFile)) {
            return null;
        }

        return [
            'file_size' => filesize($this->logFile),
            'file_size_human' => $this->formatBytes(filesize($this->logFile)),
            'last_modified' => date('Y-m-d H:i:s', filemtime($this->logFile)),
            'total_lines' => $this->countLogLines()
        ];
    }

    /**
     * Conta le righe nel file di log
     */
    private function countLogLines()
    {
        $lines = 0;
        $handle = fopen($this->logFile, 'r');
        if ($handle) {
            while (($line = fgets($handle)) !== false) {
                $lines++;
            }
            fclose($handle);
        }
        return $lines;
    }

    /**
     * Formatta i bytes in formato leggibile
     */
    private function formatBytes($bytes, $precision = 2)
    {
        $units = array('B', 'KB', 'MB', 'GB', 'TB');

        for ($i = 0; $bytes > 1024 && $i < count($units) - 1; $i++) {
            $bytes /= 1024;
        }

        return round($bytes, $precision) . ' ' . $units[$i];
    }
}
