<?php
declare(strict_types=1);
class Lang
{
    private string $cacheDir;
    private string $defaultLang;
    private array $fallbackChain;
    private string $filePrefix;
    private static array $mem = [];

    public function __construct(string $cacheDir, string $defaultLang = 'it', array $fallbackChain = ['it','en'], string $filePrefix = 'lang-')
    {
        $this->cacheDir = rtrim($cacheDir, '/');
        $this->defaultLang = $defaultLang;
        $this->fallbackChain = $fallbackChain;
        $this->filePrefix = $filePrefix;
    }

    public function t(string $key, int $moduleId = 0, ?string $lang = null): string
    {
        $lang = $lang ?: $this->defaultLang;
        $chain = array_unique(array_filter([$lang, ...$this->fallbackChain, $this->defaultLang]));
        $needle = strtolower(trim($key)) . '|' . (int)$moduleId;

        foreach ($chain as $ln) {
            $map = $this->loadLangMap($ln);
            if (isset($map[$needle])) return $map[$needle];
        }
        foreach ($chain as $ln) {
            $map = $this->loadLangMap($ln);
            $anyMod = strtolower(trim($key)) . '|0';
            if (isset($map[$anyMod])) return $map[$anyMod];
        }
        return '[' . $key . ']';
    }

    private function loadLangMap(string $lang): array
    {
        if (isset(self::$mem[$lang])) return self::$mem[$lang];
        $jsonFile = sprintf('%s/%s%s.json', $this->cacheDir, $this->filePrefix, $lang);
        $xmlFile  = sprintf('%s/%s%s.xml',  $this->cacheDir, $this->filePrefix, $lang);
        $map = [];
        if (is_readable($jsonFile)) {
            $data = json_decode((string)file_get_contents($jsonFile), true);
            if (is_array($data)) {
                foreach ($data as $row) {
                    $k = strtolower(trim($row['chiave'])) . '|' . (int)($row['moduloID'] ?? 0);
                    $map[$k] = (string)$row['valore'];
                }
            }
        } elseif (is_readable($xmlFile)) {
            $xml = simplexml_load_file($xmlFile);
            if ($xml) {
                foreach ($xml->label as $label) {
                    $k = strtolower(trim((string)$label['key'])) . '|' . (int)$label['module'];
                    $map[$k] = (string)$label;
                }
            }
        }
        return self::$mem[$lang] = $map;
    }
}
