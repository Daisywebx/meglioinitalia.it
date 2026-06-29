<?php

namespace App\Repositories\Seo;

use App\Core\Db\DatabaseManager;
use App\Core\Db\DbPdo;

class SeoRepo
{
    protected DbPdo $Db;

    protected $tblConfSeoModuli = [
        'ModPages' => [
            'tbl' => 'pages',
            'id' => 'PageID'
        ],
        'ModStore' => [
            'tbl' => 'catschede',
            'id' => 'SchedaID'
        ],
        'ModPortale' => [
            'tbl' => 'portale',
            'id' => 'PortaleID'
        ],
        'ModEvents' => [
            'tbl' => 'eventi',
            'id' => 'EventiID'
        ],
    ];

    protected $campiTitleDescrModuli = [
        'title' => [
            'ModPages' => 'Keywords',
            'ModStore' => 'SchKeywords',
            'ModPortale' => '',
            'ModEvents' => 'EventiKeywords'
        ],
        'description' => [
            'ModPages' => 'MetaDescr',
            'ModStore' => 'SchMetaDescr',
            'ModPortale' => '',
            'ModEvents' => 'EventiMetaDescr'
        ]
    ];

    // Aggiungi questo array alla classe
    protected $campiContentModuli = [
        'ModPages'  => ['Titolo', 'SottoTitolo', 'Occhiello', 'Testo', 'Anteprima', 'UrlRewrite'],
        'ModStore'  => ['SchNome', 'SchAnteprima', 'SchDescr'],
        'ModEvents' => ['EventiTitolo', 'EventiDescr', 'EventiNote', 'EventiAnteprima', 'EventiUrlRewrite'],
        'ModPortale' => ['PoAzienda', 'PoDescr'],
    ];

    protected $campiProdottiContent = ['ProdNome'];

    public function __construct()
    {
        $this->Db = DatabaseManager::getInstance();
    }


    /**
     * Cerca il criterio esclusivamente nei campi di contenuto
     */
    public function searchAllModulesUnionContent(array $activeModuli, array $activeLangs, string $criterio): array
    {
        $queries = [];
        $params = [];
        $i = 0;

        foreach ($activeModuli as $modulo => $eti) {
            if (!isset($this->tblConfSeoModuli[$modulo])) continue;

            $idField   = $this->tblConfSeoModuli[$modulo]['id'];
            $tableName = $this->tblConfSeoModuli[$modulo]['tbl'];

            foreach ($activeLangs as $lang => $langEti) {
                if (!isset($this->campiContentModuli[$modulo])) continue;

                // 1. Campi base della tabella principale
                $contentFields = [];
                foreach ($this->campiContentModuli[$modulo] as $fieldPrefix) {
                    $fieldName = ($modulo === 'ModPortale') ? $fieldPrefix : $fieldPrefix . $langEti;
                    $contentFields[] = "IFNULL(t.$fieldName, '')";
                }

                // 2. Gestione Speciale ModStore -> catprodotti
                $joinClause = "";
                if ($modulo === 'ModStore') {
                    foreach ($this->campiProdottiContent as $fieldPrPrefix) {
                        $fieldNamePr = $fieldPrPrefix . $langEti;
                        $contentFields[] = "IFNULL(p.$fieldNamePr, '')";
                    }
                    // Ogni prodotto è collegato tramite SchedaID
                    $joinClause = " LEFT JOIN catprodotti p ON t.SchedaID = p.SchedaID ";
                }

                $concatContent = "CONCAT_WS(' ', " . implode(', ', $contentFields) . ")";
                $paramName = "c" . $i;

                // Nota l'alias 't' per la tabella principale per evitare ambiguità con la join
                $queries[] = "SELECT 
                            '$modulo' AS modulo_nome, 
                            '$lang' AS lingua_codice, 
                            t.$idField AS record_id
                          FROM $tableName t
                          $joinClause
                          WHERE ($concatContent LIKE CONCAT('%', :$paramName, '%'))";

                $params[$paramName] = $criterio;
                $i++;
            }
        }

        if (empty($queries)) return [];



        // Usiamo DISTINCT perché la join con i prodotti potrebbe generare duplicati 
        // se più prodotti della stessa scheda contengono il criterio
        $finalQuery = implode(" UNION ALL ", $queries);
        
        $res = $this->Db->get($finalQuery, $params) ?? [];

        // Se vuoi evitare record duplicati a causa della JOIN:
        return array_map("unserialize", array_unique(array_map("serialize", $res)));
    }


    public function searchAllModulesUnionTitleDescr(array $activeModuli, array $activeLangs, string $criterio): array
    {
        $queries = [];
        $params = [];
        $i = 0;

        foreach ($activeModuli as $modulo => $eti) {
            // Salta se mancano le configurazioni necessarie
            if ($this->campiTitleDescrModuli['title'][$modulo] === '' || $this->campiTitleDescrModuli['description'][$modulo] === '') {
                continue;
            }

            $idField = $this->tblConfSeoModuli[$modulo]['id'];
            $tableName = $this->tblConfSeoModuli[$modulo]['tbl'];

            foreach ($activeLangs as $lang => $langEti) {
                $fieldTitle = $this->campiTitleDescrModuli['title'][$modulo] . $langEti;
                $fieldDescription = $this->campiTitleDescrModuli['description'][$modulo] . $langEti;

                $paramName = "c" . $i;

                $queries[] = "SELECT 
                            '$modulo' AS modulo_nome, 
                            '$lang' AS lingua_codice, 
                            $idField AS record_id, 
                            $fieldTitle AS titolo_res, 
                            $fieldDescription AS descr_res 
                          FROM $tableName 
                          WHERE ($fieldTitle LIKE CONCAT('%', :$paramName, '%') 
                             OR $fieldDescription LIKE CONCAT('%', :$paramName, '%'))";

                $params[$paramName] = $criterio;
                $i++;
            }
        }

        if (empty($queries)) return [];

        $finalQuery = implode(" UNION ALL ", $queries);

        // Prova a forzare un return array vuoto se il Db ritorna false/null
        $res = $this->Db->get($finalQuery, $params);
        return is_array($res) ? $res : [];
    }
}
