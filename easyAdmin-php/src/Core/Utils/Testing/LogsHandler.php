<?php

namespace App\Core\Utils\Testing;

class LogsHandler
{
    public $baseDir;
    public $relCat;
    public $currentPath;

    public function __construct($customRelCat = null)
    {
        $this->baseDir = rtrim($_SERVER['DOCUMENT_ROOT'], '/\\') . "/easyUp/logs";
        $this->baseDir = str_replace('\\', '/', $this->baseDir);

        // Ora la categoria può essere passata esternamente, 
        // rendendo la classe testabile e indipendente dai parametri URL
        $this->relCat = $customRelCat ?? (isset($_GET['cat']) ? trim($_GET['cat'], '/\\') : '');
        $this->currentPath = $this->relCat ? $this->baseDir . '/' . $this->relCat : $this->baseDir;
    }

    public function getFolderTree($dir = null)
    {
        $dir = $dir ?? $this->baseDir;
        $tree = [];
        if (!is_dir($dir)) return $tree;

        $items = array_diff(scandir($dir), ['.', '..']);
        foreach ($items as $item) {
            $fullPath = $dir . '/' . $item;
            if (is_dir($fullPath)) {
                $relative = ltrim(str_replace($this->baseDir, '', $fullPath), '/\\');
                $tree[] = [
                    'name' => $item,
                    'path' => $relative,
                    'subs' => $this->getFolderTree($fullPath)
                ];
            }
        }
        return $tree;
    }

    public function fetchLogs($fromDate = null, $toDate = null)
    {
        $results = [];
        if (!is_dir($this->currentPath)) return $results;

        $files = array_diff(scandir($this->currentPath), ['.', '..']);
        foreach ($files as $file) {
            $filePath = $this->currentPath . '/' . $file;
            if (is_dir($filePath)) continue;

            $content = file_get_contents($filePath);
            $lines = explode("\n", $content);
            foreach ($lines as $line) {
                $data = json_decode(trim($line), true);
                if ($data) {
                    $logDate = substr($data['timestamp'], 0, 10);
                    if ($fromDate && $logDate < $fromDate) continue;
                    if ($toDate && $logDate > $toDate) continue;
                    $data['_filename'] = $file;
                    $results[] = $data;
                }
            }
        }

        usort($results, function ($a, $b) {
            return strcmp($b['timestamp'] ?? '', $a['timestamp'] ?? '');
        });

        return $results;
    }

    
    public function renderTree($tree, $currentRel)
    {
        foreach ($tree as $node) {
            $active = ($currentRel === $node['path']) ? 'active' : '';
            echo "<li class='folder-item'><a href='?cat=" . urlencode($node['path']) . "' style='margin-bottom: 2px; margin-left: 4px;' class='folder-link $active'>📁 " . htmlspecialchars($node['name']) . "</a>";
            if (!empty($node['subs'])) {
                echo "<ul class='folder-list' style='margin-left:15px; border-left: 1px solid #334155;'>";
                $this->renderTree($node['subs'], $currentRel);
                echo "</ul>";
            }
            echo "</li>";
        }
    }
}
