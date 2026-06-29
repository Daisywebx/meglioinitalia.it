<?php

namespace App\Core\Config;

use App\Core\Http\FileHandler;
use App\Core\Db\DbPdo;
use App\Core\Http\Cookie; // Per prendere il file di configurazione lingua legato alla lingua impostata
use Exception;

class ConfigHandler extends FileHandler
{

    private static ?ConfigHandler $instance = null; // Per logica Singleton

    // Percorsi per file di configurazione PHP
    protected $basePathPHP = '/easyUp/config/';
    protected $basePathBackupPHP = '/easyUp/config/backup/';

    // Percorsi per file di configurazione ASP
    protected $basePathASP =  '/easyUp/config/asp/';
    protected $basePathBackupASP = '/easyUp/config/asp/backup/';

    protected array $configFilesPath = [
        'php' => [], // File di configurazione per php
        'asp' => []  // File di configurazione per asp
    ];

    public array $configFiles = [];

    protected $configFileNameArr = [
        'cnfSito',
        'cnfLayout',
        'cnfLang1',
        'cnfLang2',
        'cnfLang3',
        'cnfLang4',
        'cnfLang5',
        'cnfLang6',
    ];

    // 1. Costruttore PRIVATO: impedisce "new ConfigHandler()" dall'esterno
    private function __construct()
    {
        // Qui puoi chiamare la tua logica di inizializzazione
        $this->init();
    }

    // 2. Metodo statico per ottenere l'unica istanza
    public static function getInstance(): ConfigHandler
    {
        if (self::$instance === null) {
            self::$instance = new self();
        }

        return self::$instance;
    }

    // Impedisci la clonazione dell'oggetto
    private function __clone() {}

    // Impedisci la deserializzazione
    public function __wakeup()
    {
        throw new \Exception("Cannot unserialize a singleton.");
    }


    /** 
     * Inizializzo il template dei file di configurazione, i file vengono creati solamente se non esistono. Quelli esistenti non vengono sovrascritti 
     */
    private function init()
    {

        // Viene eseguito un caricamento per sessione, per non effettuare operazioni inutili ad ogni caricamento di pagina
        if (isset($_SESSION['config_verified']) && $_SESSION['config_verified'] === true) {
            $this->load();
            return;
        }

        foreach ($this->configFileNameArr as $fileName) {
            $types = [
                'php' => [
                    'main' => $this->basePathPHP . $fileName . ".php",
                    'back' => $this->basePathBackupPHP . $fileName . "_back.php",
                    'template' => $this->getPhpTemplate()
                ],
                'asp' => [
                    'main' => $this->basePathASP . $fileName . ".asp", // Corretto in .asp
                    'back' => $this->basePathBackupASP . $fileName . "_back.asp",
                    'template' => $this->getAspTemplate()
                ]
            ];

            foreach ($types as $ext => $config) {
                $this->configFilesPath[$ext][] = $config['main'];
                $this->configFilesPath[$ext][] = $config['back'];

                if (!$this->fileExists($config['main'])) {
                    $this->createFile($config['main'], $config['template'], true);
                }

                if (!$this->fileExists($config['back'])) {
                    $this->createFile($config['back'], $config['template'], true);
                }
            }
        }

        $_SESSION['config_verified'] = true;

        $this->load();
    }

    /**
     * Caricamento dei valori dei file di configurazione nell'array $configFiles
     */
    private function load()
    {
        foreach ($this->configFileNameArr as $fileName) {
            // Costruisco il percorso completo
            $path = $_SERVER['DOCUMENT_ROOT'] . $this->basePathPHP . $fileName . ".php";

            /* 
            Quando l'utente ricarica la pagina, la sessione è già impostata. Il codice salta tutto il blocco di creazione e va dritto al load(). In questo scenario, non hai la certezza assoluta che i file esistano ancora (magari qualcuno li ha cancellati manualmente dal server un secondo prima). Senza il if (file_exists) qua sotto, il require darebbe un Fatal Error, bloccando l'intero sito.
            */
            if (file_exists($path)) {
                // Eseguo il require e salvo il risultato
                $data = require $path;

                // Verifico che il file restituisca effettivamente un array (es: return [...];)
                $this->configFiles[$fileName] = is_array($data) ? $data : [];
            } else {
                // Se il file manca nonostante i controlli, inizializzo a vuoto per evitare errori "Undefined index"
                $this->configFiles[$fileName] = [];

                // Opzionale: se il file manca ma la sessione diceva di sì, resetto la sessione
                unset($_SESSION['config_verified']);
            }
        }
    }

    /**
     * Get di un valore da file di configurazione
     *
     * @param  mixed $value
     * @param  mixed $cnfFileName
     * 
     * @return mixed
     */
    public function get(string $value = "", mixed $default = "", string $cnfFileName = "cnfSito"): mixed
    {
        if ($cnfFileName === "cnfLang") {
            $lang = Cookie::getInstance()->get('lang', 1);
            $cnfFileName .= $lang;
        }

        return $this->configFiles[$cnfFileName][$value] ?? $default;
    }


    /**
     * Retrieving valori di configurazione a seconda del tipo 
     * 
     * @return bool
     */
    public function fetchConfValues(DbPdo $Db, string $configTable = "cnfSito", int $lang = 1): bool
    {
        switch ($configTable) {

            case "cnfSito":
                $query = "SELECT * FROM cnfgeneral WHERE tipo='conf' ORDER BY moduloID, chiave";
                $result = $Db->get($query, []);

                if ($result) {
                    if (!$this->generateConfigFilePHP($result)) return false; // Generazione cnfsito per PHP
                    if (!$this->generateConfigFileASP($result)) return false; // Generazione cnfsito per ASP
                }

                break;

            case "cnfLang":
                $query = "SELECT * FROM $configTable WHERE lang = $lang  ORDER BY moduloID, chiave";
                $result = $Db->get($query, []);

                if ($result) {
                    if ($this->generateLangFilePHP($result, $lang) == false) {
                        return false;
                    } // Generazione cnflang per PHP
                    if ($this->generateLangFileASP($result, $lang) == false) {
                        return false;
                    }  // Generazione cnflang per ASP
                }

                break;

            case "cnfLayout":
                $query = "SELECT * FROM cnfgeneral WHERE tipo='layout' ORDER BY moduloID, chiave";
                $result = $Db->get($query, []);

                if ($result) {
                    if (!$this->generateLayoutFilePHP($result)) return false; // Generazione cnflayout per PHP
                    if (!$this->generateLayoutFileASP($result)) return false; // Generazione cnflayout per ASP
                }

                break;
        }
        return true;
    }


    /**
     * POPOLAMENTO FILE ESISTENTE di configurazione generale in PHP
     * 
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     */
    private function generateConfigFilePHP(array $data): bool
    {
        $configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\cnfSito.php';

        //BACKUP - verifica esistenza file (prima esecuzione)
        if (file_exists($configFilePath)) {
            $configFileBackupPath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\backup\cnfSito_back.php';
            if (!copy($configFilePath, $configFileBackupPath)) {
                throw new Exception("Errore nella creazione del file di backup per $configFilePath");
            }
        } else throw new Exception("File $configFilePath non esistente");

        return $this->buildTemplatePHP($data, $configFilePath);
    }


    /**
     * POPOLAMENTO FILE ESISTENTE file di configurazione lingue in PHP
     * 
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     */
    private function generateLangFilePHP(array $data, int $lang): bool
    {
        $configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\cnfLang' . $lang . '.php';

        // Creo le copie di backup
        if (file_exists($configFilePath)) {
            $configFileBackupPath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\backup\cnfLang' . $lang . '_back.php';
            if (!copy($configFilePath, $configFileBackupPath)) {
                throw new Exception("Errore nella creazione del file di backup per $configFilePath");
                echo "ERR 185";
            }
        } else {
            echo "ERR 188";
            throw new Exception("File $configFilePath non esistente");
        }

        return $this->buildTemplatePHP($data, $configFilePath);
    }


    /**
     * POPOLAMENTO FILE ESISTENTE file di configurazione layout in PHP
     * 
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     */
    private function generateLayoutFilePHP(array $data): bool
    {
        $configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\cnfLayout.php';
        //BACKUP - verifica esistenza file (prima esecuzione)
        if (file_exists($configFilePath)) {
            $configFileBackupPath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\backup\cnfLayout_back.php';
            if (!copy($configFilePath, $configFileBackupPath)) {
                throw new Exception("Errore nella creazione del file di backup per $configFilePath");
            }
        } else throw new Exception("File $configFilePath non esistente");

        return $this->buildTemplatePHP($data, $configFilePath);
    }


    /** 
     * Funzione per la creazione del template di tipo chiave => valore
     * 
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     * @param $configFilePath Percorso del file in cui salvare il contenuto
     * 
     * @return bool
     */
    private function buildTemplatePHP(array $data, string $configFilePath): bool
    {
        $start_template = '<?php'  . PHP_EOL; // PHP_EOL: End Of Line
        $start_template .= 'return [' . PHP_EOL;
        $end_template = "];";

        $arrConfig = array();

        $config_template = "";

        // Creo un array per ogni tipo di variabile configurazione
        foreach ($data as $val) {
            $arrConfig[$val['chiave']] = $val['valore'];
        }

        $config_template = $start_template . $this->buildTemplateValuesPHP($arrConfig) . $end_template;

        if (!file_put_contents($configFilePath, $config_template)) {
            return false;
        } else {
            return true;
        }
    }


    /** 
     * Funzione ausiliaria per la creazione del contenuto del template in forma di array associativo chiave => valore
     * @param array $arrayCnf Array associativo contenente i valori di configurazione
     * 
     * @return string $layout
     */
    private function buildTemplateValuesPHP($arrayCnf): string
    {
        $layout = "";
        $index = 0;

        if (count($arrayCnf) > 0) {
            foreach ($arrayCnf as $key => $val) {
                $layout .= "'" . $key . "' => '" . $val . "'";
                $layout .= ($index == count($arrayCnf) - 1) ?  PHP_EOL : "," . PHP_EOL;
                $index++;
            }
        }

        return $layout;
    }



    // --------------------------------- Creazione file di configurazione ASP ---------------------------------


    /**
     * POPOLAMENTO FILE ESISTENTE di configurazione generale in ASP
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     */
    private function generateConfigFileASP(array $data): bool
    {
        $configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\asp\cnfSito.asp';
        //BACKUP - verifica esistenza file (prima esecuzione)
        if (file_exists($configFilePath)) {
            $configFileBackupPath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\asp\backup\cnfSito_back.asp';
            if (!copy($configFilePath, $configFileBackupPath)) {
                throw new Exception("Errore nella creazione del file di backup per $configFilePath");
            }
        } else throw new Exception("File $configFilePath non esistente");

        return $this->buildTemplateASP($data, $configFilePath);
    }


    /**
     * POPOLAMENTO FILE ESISTENTE file di configurazione lingue in ASP
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     */
    private function generateLangFileASP(array $data, int $lang): bool
    {
        $configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\asp\cnfLang' . $lang . '.asp';

        // Creo le copie di backup
        if (file_exists($configFilePath)) {
            $configFileBackupPath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\asp\backup\cnfLang' . $lang . '_back.asp';
            if (!copy($configFilePath, $configFileBackupPath)) {
                throw new Exception("Errore nella creazione del file di backup per $configFilePath");
            }
        } else throw new Exception("File $configFilePath non esistente");

        return $this->buildTemplateASP($data, $configFilePath);
    }


    /**
     * POPOLAMENTO FILE ESISTENTE file di configurazione layout in ASP
     * 
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     */
    private function generateLayoutFileASP(array $data): bool
    {
        $configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\asp\cnfLayout.asp';
        //BACKUP - verifica esistenza file (prima esecuzione)
        if (file_exists($configFilePath)) {
            $configFileBackupPath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\asp\backup\cnfLayout_back.asp';
            if (!copy($configFilePath, $configFileBackupPath)) {
                throw new Exception("Errore nella creazione del file di backup per $configFilePath");
            }
        } else throw new Exception("File $configFilePath non esistente");

        return $this->buildTemplateASP($data, $configFilePath);
    }


    /** 
     * Funzione per la creazione del template di tipo chiave => valore
     * @param array $data Array associativo contenente i valori di configurazione come key => value 
     * @param $configFilePath Percorso del file in cui salvare il contenuto
     * 
     * @return bool
     */
    public function buildTemplateASP($data, $configFilePath): bool
    {
        $start_template = '<%'  . PHP_EOL; // PHP_EOL: End Of Line
        $end_template = "%>";

        $arrConfig = array();

        $config_template = "";

        // Creo un array per ogni tipo di variabile configurazione
        foreach ($data as $val) {
            $arrConfig[$val['chiave']] = $val['valore'];
        }

        $config_template = $start_template . $this->buildTemplateValuesASP($arrConfig) . $end_template;

        if (!file_put_contents($configFilePath, $config_template)) {
            return false;
        } else {
            return true;
        }
    }


    /** 
     * Funzione ausiliaria per la creazione del template di tipo chiave => valore
     * 
     * @return string $layout
     * */
    private function buildTemplateValuesASP($arrayCnf): string
    {
        $layout = "";
        $index = 0;

        if (count($arrayCnf) > 0) {
            foreach ($arrayCnf as $key => $val) {
                $layout .= "Const " . $key . " = '" . $val . "'";
                $layout .= PHP_EOL;
                $index++;
            }
        }

        return $layout;
    }

    private function getPhpTemplate(array $config = []): string
    {
        // Template vuoto per i file di configurazione PHP
        $start_templatePHP = '<?php'  . PHP_EOL; // PHP_EOL: End Of Line
        $start_templatePHP .= 'return [' . PHP_EOL;
        $end_templatePHP = "];";
        return $start_templatePHP . $end_templatePHP;
    }

    private function getAspTemplate(array $config = []): string
    {
        // Template vuoto per i file di configirazione ASP
        $start_templateASP = '<%'  . PHP_EOL; // PHP_EOL: End Of Line
        $end_templateASP = "%>";
        return $start_templateASP . $end_templateASP;
    }
}
