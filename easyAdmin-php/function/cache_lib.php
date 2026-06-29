<?php
declare(strict_types=1);

function ensure_dir(string $absDir): void {
    if (!is_dir($absDir)) {
        mkdir($absDir, 0775, true);
    }
    if (!is_writable($absDir)) {
        @chmod($absDir, 0775);
    }
}

function cache_key(array $parts): string {
    return hash('sha256', json_encode($parts, JSON_UNESCAPED_SLASHES));
}

function cache_path(string $cacheDirAbs, string $key, string $ext = 'jpg'): string {
    return rtrim($cacheDirAbs, '/\\') . DIRECTORY_SEPARATOR . $key . '.' . $ext;
}

function cache_is_fresh(string $cacheFile, array $depsAbs, int $ttlSec = 0): bool {
    if (!is_file($cacheFile)) return false;

    $cm = filemtime($cacheFile) ?: 0;
    if ($ttlSec > 0 && (time() - $cm) > $ttlSec) return false;

    foreach ($depsAbs as $dep) {
        if ($dep === '' || !is_file($dep)) continue;
        $dm = filemtime($dep) ?: 0;
        if ($dm > $cm) return false;
    }
    return true;
}

function cache_write_atomic(string $destFile, string $bytes): bool {
    $dir = dirname($destFile);
    ensure_dir($dir);

    $tmp = $destFile . '.tmp.' . bin2hex(random_bytes(6));
    if (file_put_contents($tmp, $bytes, LOCK_EX) === false) return false;

    // rename atomica su stesso filesystem
    return rename($tmp, $destFile);
}

/**
 * Cleanup: limita numero file e size totale (LRU su mtime).
 */
function cache_cleanup(string $cacheDirAbs, int $maxFiles = 2000, int $maxSizeMB = 500): void {
    if (!is_dir($cacheDirAbs)) return;

    $files = glob(rtrim($cacheDirAbs, '/\\') . DIRECTORY_SEPARATOR . '*.*') ?: [];
    if (!$files) return;

    $data = [];
    $total = 0;

    foreach ($files as $f) {
        if (!is_file($f)) continue;
        $sz = filesize($f) ?: 0;
        $mt = filemtime($f) ?: 0;
        $data[] = ['f'=>$f, 'sz'=>$sz, 'mt'=>$mt];
        $total += $sz;
    }

    usort($data, fn($a,$b) => $a['mt'] <=> $b['mt']); // più vecchi prima

    $maxBytes = $maxSizeMB * 1024 * 1024;

    while (count($data) > $maxFiles || $total > $maxBytes) {
        $old = array_shift($data);
        if (!$old) break;
        @unlink($old['f']);
        $total -= $old['sz'];
    }
}
