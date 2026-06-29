<?php

namespace App\Services\Seo;

use App\Repositories\Seo\SeoRepo;
use App\Core\Config\ConfigHandler;

class SeoService
{
    protected ConfigHandler $Cnf;

    protected $criteriResModuli = []; // Presenza criterio per moduli

    public $moduli = [
        'ModPages' => 'easyPages',
        'ModStore' => 'easyStore',
        'ModPortale' => 'easyPortal',
        'ModEvents' => 'easyEvents'
    ];

    public $langs = [
        'lang1' => '_it',
        /*         'lang2' => '_en',
        'lang3' => '_fr',
        'lang4' => '_de',
        'lang5' => '_es',
        'lang6' => '_ru', */
    ];

    public $activeModuli = []; // Moduli attivi nel sito
    public $activeLangs = []; // Suffissi lingue attive nel sito

    public function __construct(protected SeoRepo $SeoRepo)
    {
        $this->Cnf = ConfigHandler::getInstance();
        $this->checkModuli();
        $this->checkLangs();
    }

    private function checkModuli()
    {
        $this->activeModuli = array_filter($this->moduli, fn($eti, $modulo) => $modulo === 'ModPages' || strtolower($this->Cnf->get($modulo)) === 'true', ARRAY_FILTER_USE_BOTH);
    }

    private function checkLangs()
    {
        $this->activeLangs = array_filter($this->langs, fn($eti, $lang) => strtolower($this->Cnf->get($lang)) === 'true', ARRAY_FILTER_USE_BOTH);
    }

    public function searchCriterioInTitleDescr(string $criterio): array
    {
        // 1. Unica chiamata al DB per TUTTI i moduli e TUTTE le lingue
        $rawResults = $this->SeoRepo->searchAllModulesUnionTitleDescr(
            $this->activeModuli,
            $this->activeLangs,
            $criterio
        );

        // 2. Reset dello stato (opzionale, dipende se vuoi accumulare i dati)
        $this->criteriResModuli = [];

        // 3. Organizziamo i dati piatti nel formato che ti serve
        foreach ($rawResults as $row) {
            $modulo = $row['modulo_nome'];
            $langIndex = $this->getLangIndex($row['lingua_codice']);

            // Strutturiamo l'array finale come l'avevi originariamente
            if (!isset($this->criteriResModuli[$modulo][$langIndex])) {
                $this->criteriResModuli[$modulo][$langIndex] = [];
            }

            $this->criteriResModuli[$modulo][$langIndex][] = [
                'record_id' => $row['record_id'],
                'title' => $row['titolo_res'],
                'description' => $row['descr_res']
            ];
        }

        return $this->criteriResModuli;
    }

    /**
     * Cerca il criterio nei contenuti e restituisce una mappa degli ID trovati
     */
    public function getMapContentIds(string $criterio): array
    {
        // 1. Chiamata al repository per ottenere i risultati piatti (modulo, lingua, id)
        $rawContentResults = $this->SeoRepo->searchAllModulesUnionContent(
            $this->activeModuli,
            $this->activeLangs,
            $criterio
        );

        $map = [];

        // 2. Organizziamo i dati in una mappa per accesso rapido: [modulo][langIndex][] = id
        foreach ($rawContentResults as $row) {
            $modulo = $row['modulo_nome'];
            $langIndex = $this->getLangIndex($row['lingua_codice']);

            if (!isset($map[$modulo][$langIndex])) {
                $map[$modulo][$langIndex] = [];
            }

            // Memorizziamo solo l'ID per risparmiare memoria
            $map[$modulo][$langIndex][] = $row['record_id'];
        }

        return $map;
    }

    public function getUrlViewModulo(string $moduloNome, int $id, string $lang = 'it')
    {
        $Cnf = \App\Core\Config\ConfigHandler::getInstance();
        $isAdmin = \App\Core\Http\Cookie::getInstance()->get('ID', 0);

        $urlBase =  'http' . (($Cnf->get('ModHttpsAttivo') === 'true') ? 's' : '') . '://www.' . $Cnf->get('vCDSN');
        $moduloEti = $this->moduli[$moduloNome];

        $pageModulo = match ($moduloNome) {
            'ModStore' => 'SchedeVedi.asp?SchedaID=' . $id,
            'ModPages' => 'Page.asp?PageID=' . $id,
            'ModPortale' => 'Scheda.asp?SchedaID=' . $id,
            'ModEvents' => ''
        };

        $pageModulo .= ($isAdmin !== 0) ? '&admin=1' : '';

        return $urlBase . '/' . $moduloEti . '/' . $pageModulo;
    }

    private function getLangIndex(string $lang)
    {
        return match ($lang) {
            'lang1' => 1,
            'lang2' => 2,
            'lang3' => 3,
            'lang4' => 4,
            'lang5' => 5,
            'lang6' => 6,
            default => 1
        };
    }

    public function getLangName(int $index)
    {
        return match ($index) {
            1 => "Italiano",
            2 => "Inglese",
            3 => "Francese",
            4 => "Tedesco",
            5 => "Spagnolo",
            6 => "Russo",
            default => "Italiano"
        };
    }
}
