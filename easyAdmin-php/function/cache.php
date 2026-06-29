<?php
$cacheDir = $_SERVER['DOCUMENT_ROOT'] . "/easyUp/cache/";
$logDir = $_SERVER['DOCUMENT_ROOT'] . "/easyUp/logs/";
$logFile = $logDir . "cache_cleanup.log";
$maxCacheSizeMB = 50; // Massimo 50MB di cache
$maxCacheFiles = 200; // Massimo 200 immagini in cache

// // **Crea e verifica i permessi delle cartelle**
createDirectory($cacheDir);
createDirectory($logDir);
createLogFile($logFile);

// // **Pulisce la cache con doppio controllo**
//cleanCacheWithLimits($cacheDir, $maxCacheSizeMB, $maxCacheFiles);
// // **Pulisce la cache e registra le eliminazioni**
cleanCacheWithLogging($cacheDir, $maxCacheSizeMB, $maxCacheFiles, $logFile, $maxLogEntries);

function cleanCacheWithLimits($cacheDir, $maxSizeMB = 50, $maxFiles = 200) {
    if (!is_dir($cacheDir)) {
        return; // La cartella non esiste
    }

    $files = glob($cacheDir . "/*.jpg"); // Trova tutti i file cache .jpg
    $totalSize = 0;
    $fileData = [];

    // Calcola lo spazio totale occupato e raccoglie info su file
    foreach ($files as $file) {
        $size = filesize($file);
        $totalSize += $size;
        $fileData[$file] = filemtime($file); // Salva la data di modifica
    }

    $maxSizeBytes = $maxSizeMB * 1024 * 1024; // Converte MB in byte

    // Se superiamo il limite di spazio, elimina file più vecchi
    if ($totalSize > $maxSizeBytes) {
        asort($fileData); // Ordina dal più vecchio al più recente
        foreach ($fileData as $file => $timestamp) {
            unlink($file);
            $totalSize -= filesize($file);
            if ($totalSize <= $maxSizeBytes) {
                break;
            }
        }
    }

    // Se superiamo il limite di numero di file, elimina file più vecchi
    if (count($files) > $maxFiles) {
        asort($fileData); // Ordina di nuovo dal più vecchio
        foreach (array_keys($fileData) as $file) {
            unlink($file);
            if (count(glob($cacheDir . "/*.jpg")) <= $maxFiles) {
                break;
            }
        }
    }
}

function cleanCache($cacheDir, $maxAgeDays = 7) {
    if (!is_dir($cacheDir)) {
        return; // La cartella non esiste
    }

    $files = glob($cacheDir . "/*.jpg"); // Trova tutti i file cache .jpg
    $now = time();
    $maxAgeSeconds = $maxAgeDays * 86400; // Converte giorni in secondi

    foreach ($files as $file) {
        if (filemtime($file) < ($now - $maxAgeSeconds)) {
            unlink($file); // Cancella file se è più vecchio del limite
        }
    }
}
//cleanCache($cacheDir, 7); // Elimina file più vecchi di 7 giorni

function cleanCacheWithLogging($cacheDir, $maxSizeMB = 50, $maxFiles = 200, $logFile = "/easyUp/logs/cache_cleanup.log", $maxLogEntries = 100) {
    if (!is_dir($cacheDir)) {
        return; // La cartella non esiste
    }

    $files = glob($cacheDir . "/*.jpg"); // Trova tutti i file cache .jpg
    $totalSize = 0;
    $fileData = [];

    foreach ($files as $file) {
        $size = filesize($file);
        $totalSize += $size;
        $fileData[$file] = filemtime($file);
    }

    $maxSizeBytes = $maxSizeMB * 1024 * 1024;

    // **Elimina file se supera lo spazio massimo**
    if ($totalSize > $maxSizeBytes) {
        asort($fileData);
        foreach ($fileData as $file => $timestamp) {
            logDeletion($file, $logFile); // Registra eliminazione
            unlink($file);
            $totalSize -= filesize($file);
            if ($totalSize <= $maxSizeBytes) {
                break;
            }
        }
    }

    // **Elimina file se il numero supera il limite**
    if (count($files) > $maxFiles) {
        asort($fileData);
        foreach (array_keys($fileData) as $file) {
            logDeletion($file, $logFile);
            unlink($file);
            if (count(glob($cacheDir . "/*.jpg")) <= $maxFiles) {
                break;
            }
        }
    }

    // **Mantieni il log entro il limite massimo di righe**
    limitLogSize($logFile, $maxLogEntries);
}

// **Funzione per registrare eliminazioni nel log**
function logDeletion($file, $logFile) {
    $logPath = $_SERVER['DOCUMENT_ROOT'] . $logFile;
    $entry = date("Y-m-d H:i:s") . " - Cancellato: " . basename($file) . " (" . round(filesize($file) / 1024, 2) . " KB)\n";
    file_put_contents($logPath, $entry, FILE_APPEND);
}

// **Funzione per limitare la dimensione del log**
function limitLogSize($logFile, $maxEntries) {
    $logPath = $_SERVER['DOCUMENT_ROOT'] . $logFile;
    if (!file_exists($logPath)) {
        return;
    }

    $lines = file($logPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if (count($lines) > $maxEntries) {
        $newLog = array_slice($lines, -$maxEntries); // Mantieni solo le ultime X righe
        file_put_contents($logPath, implode("\n", $newLog) . "\n");
    }
}

function cleanCacheWithAutoDeletion($cacheDir, $maxSizeMB = 50, $maxFiles = 200, $criticalLimitPercent = 90, $logFile = "/logs/cache_cleanup.log", $adminEmail = "admin@tuosito.com") {
    if (!is_dir($cacheDir)) {
        return;
    }

    $files = glob($cacheDir . "/*.jpg");
    $totalSize = 0;
    $fileData = [];

    foreach ($files as $file) {
        $size = filesize($file);
        $totalSize += $size;
        $fileData[$file] = filemtime($file);
    }

    $maxSizeBytes = $maxSizeMB * 1024 * 1024;
    $usagePercent = ($totalSize / $maxSizeBytes) * 100;

    // **Se la cache supera il limite critico, svuota automaticamente**
    if ($usagePercent >= $criticalLimitPercent || count($files) > $maxFiles) {
        notifyAdmin($adminEmail, round($totalSize / (1024 * 1024), 2), $maxSizeMB, count($files), $maxFiles, true); // Notifica urgente
        
        asort($fileData); // Ordina dal più vecchio
        foreach ($fileData as $file => $timestamp) {
            unlink($file);
            logDeletion($file, $logFile);
            if (count(glob($cacheDir . "/*.jpg")) <= $maxFiles && ($totalSize / $maxSizeBytes) * 100 < $criticalLimitPercent) {
                break;
            }
        }
    }
}
//cleanCacheWithNotification($cacheDir, $maxCacheSizeMB, $maxCacheFiles, $logFile, $maxLogEntries, $adminEmail);

function notifyAdmin($email, $cacheSizeMB, $maxSizeMB, $numFiles, $maxFiles) {
    $subject = "⚠️ Avviso: Cache immagini quasi piena!";
    $message = "
    Attenzione! La cache delle immagini sta superando il limite.
    
    Spazio occupato: {$cacheSizeMB} MB su {$maxSizeMB} MB
    Numero di file: {$numFiles} su {$maxFiles}

    Ti consigliamo di svuotare la cache manualmente per evitare problemi di prestazioni.

    Accedi al pannello di gestione: http://tuosito.com/cache_log.php
    ";

    $headers = "From: no-reply@tuosito.com\r\n";
    mail($email, $subject, $message, $headers);
}