<?php

namespace App\Views\Layout;

use App\Core\Db\DbPdo;

/*

File di gestione dei menu pannello di controllo

Modifiche: aggiunti return type e argument type declarations, migliorati i commenti dei metodi

Ultima modifica: 03/12/2024
Effettuata da: Davide

*/

class MenuAdm
{
    protected $menuContent = ""; // Stringa contenente il contenuto html per il menu
    protected $menuArr = []; // Variabile contenente i valori del menu
    protected $structuredMenuArr = [];
    protected $langArea, $langAreaPred;
    protected $langstr; // Stringa lingua attiva es. it (senza _)
    protected $menuLink = "/easyAdmin/dashboard/index.asp";

    public function __construct()
    {
        global $langArea;
        global $langAreaPred;
        global $activeLangTLD;

        $this->langArea = $langArea;
        $this->langAreaPred = $langAreaPred; // Etichetta lingua predefinita
        $this->langstr = $activeLangTLD; // Etichetta lingua selezionata
    }


    /**
     *  Creazione array sezioni navbar prese dalla tabella "menu"
     * 
     * @param int $menuPos
     * @param int|string $stileMenu Classe da applicare al menu
     * @param int|string $searchLens Da impostare a 0 oppure 1 per attivare l'input di ricerca
     * 
     * */
    public function createMenuArr(
        DbPdo $Db,
        int $menuPos = 2,
        int|string $stileMenu = "",
        int|string $searchLens = "0"
    ): ?string {

        global $cookieActiveLang;
        global $langPred;

        if (!isset($_SESSION["MenuAdm"])) {

            $SQLfiltra = " WHERE MenuVisibile = '1' AND MenuPos = $menuPos";
            $SQLcampi = "MenuLang" . $this->langArea;

            if ($cookieActiveLang !== $langPred)
                $SQLcampi = $SQLcampi . ", " . "MenuLang" . $this->langAreaPred;

            // Menu - Sezioni principali (VARIABILIZZARE PER LINGUA)
            $SQL = "SELECT MenuPos, MenuCOD, $SQLcampi, MenuLink, MenuTarget, MenuStileClass, MenuParent, MenuParent2, MenuID, MenuInc, MenuParam1, MenuParam2, MenuParam3, MenuList FROM menu $SQLfiltra ORDER BY MenuPos, MenuList";

            $this->menuArr = $Db->get($SQL);

            if ($this->menuArr) {
                $this->structuredMenuArr = $this->createStructure($this->menuArr);
            }

            $_SESSION["MenuAdm"] = $this->structuredMenuArr;
        }

        if (isset($_SESSION["MenuAdm"])) {
            $this->structuredMenuArr = $_SESSION["MenuAdm"];
            return $this->buildHorizontalNavbar();
        } else
            return null;
    }


    /** 
     * Creazione navbar orizzontalee le sezioni con il corrispondente tipo di menu 
     */
    public function buildHorizontalNavbar(): string
    {
        $this->menuContent = "<ul class='navbar-nav me-auto mb-2 mb-lg-0'>";

        foreach ($this->structuredMenuArr as $menuItem) {
            //var_dump($menuItem);
            $label = (strlen(trim($menuItem["MenuLang" . $this->langArea])) == 0) ? $menuItem["MenuLang" . $this->langAreaPred] : $menuItem["MenuLang" . $this->langArea];
            // creare variabile rigalink
            // controllo primi 4 caratteri url, se http target blank, a prescindere da target
            // gestire target

            $target = "";
            $rigalink = $menuItem["MenuLink"];

            if (substr($menuItem["MenuLink"], 0, 4) == "http") {
                $target = "_blank";
            } else {
                // Verificare se valori corrispondono a target giusto
                switch ($menuItem["MenuTarget"]) {
                    case '0':
                        $target = "_blank"; // Nuova pagina
                        break;
                    case '1':
                        $target = "_self"; // Ricaricamento stessa pagina
                        break;
                    case '2':
                        $target = "_popup";
                        break;
                }
            }

            // Case dropdown per menu pannello di controllo, nel db il campo MenuInc non è popolato
            $this->menuContent .= "<li class='nav-item dropdown'>";
            if (!isset($menuItem["livelli"])) {
                $this->menuContent .= "<a class='nav-link nav-link1' aria-current='menu' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
            } else if (isset($menuItem["livelli"])) {
                $this->menuContent .= "<a class='nav-link nav-link1 dropdown-toggle' data-bs-toggle='dropdown' aria-current='menu' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
                $this->buildLevels($menuItem["MenuID"], "dropdown-menu");
            }
            $this->menuContent .= "</li>";
        }
        //$this->menuContent .= "<li class='nav-item'><a class='nav-link' href='/easyAdmin/dashboard/index.asp'>Pannello di Controllo</a></li>";
        $this->menuContent .= "</ul>";



        return $this->menuContent;
    }


    /** 
     * Creazione menu dropdown 
     * 
     * @param int|string $menuPos Tipo di menu
     * @param string $styleClass Classe di stili da applicare all'<ul>
     * 
     **/
    public function buildLevels(string $menuID, string $styleClass): void
    {
        /******************** PRIMO LIVELLO ********************/
        $this->menuContent .= "<ul class='liv1 $styleClass'>"; // Apertura <ul> PRIMO livello

        foreach ($this->structuredMenuArr[$menuID]["livelli"] as $menuLiv1) {

            $link = $menuLiv1["MenuLink"];

            $classSubmenu = "";
            $liv2 = false;
            $liv3 = false;

            // Controllo se esiste un secondo livello (nell'array è l'oggetto "livelli" per ogni pagina che contiene sottolivelli)
            if (isset($menuLiv1["livelli"])) {
                $classSubmenu = "class='dropdown-submenu'";
                $liv2 = true;
            }

            $this->menuContent .= "<li $classSubmenu>"; // Apertura <li> PRIMO livello
            $this->menuContent .= "<a class='nav-link' href='" . $link . "'>" . $menuLiv1["MenuLang" . $this->langArea] . "</a>";

            /******************** SECONDO LIVELLO ********************/
            if ($liv2 === true) {
                $this->menuContent .= "<ul class='liv2 $styleClass'>"; // Apertura <ul> SECONDO livello

                foreach ($menuLiv1["livelli"] as $menuLiv2) {
                    $classSubmenu = "";
                    $link = $menuLiv2["MenuLink"];

                    $this->menuContent .= "<li $classSubmenu>"; // Apertura <il> SECONDO livello
                    $this->menuContent .= "<a class='nav-link' href='" . $link . "'>" . $menuLiv2["MenuLang" . $this->langArea] . "</a>";
                    $this->menuContent .= "</li>"; // Chiusura <li> SECONDO livello
                }

                $this->menuContent .= "</ul><!-- fine livello 2 -->"; // Chiusura <ul> SECONDO livello
            } else {
            }
            /********************************************************************************/

            $this->menuContent .= "</li>"; // Chiusura <li> PRIMO livello
        }

        $this->menuContent .= "</ul><!-- fine livello 1 -->"; // Chiusura <ul> PRIMO livello

        /********************************************************************************/
    }



    /**
     * Ricostruisco l'array per i sottolivelli per una più facile gestione
     * 
     * @param array $arr Array dei sottolivelli
     * **/
    private function createStructure(array $arr): array
    {

        $structuredArr = [];
        $parentArr = [];

        foreach ($arr as $key => $el) {
            if ($el["MenuParent"] == "0")
                $parentArr[$el["MenuID"]] = $el;
        }

        foreach ($parentArr as $parent) {
            $parentID = $parent["MenuID"];
            $structuredArr[$parentID] = $parent;
            foreach ($arr as $child) {
                $childID = $child["MenuID"];
                if ($child["MenuParent2"] == "0") {
                    if ($child["MenuParent"] == "0") {
                    } else { // Primo livello
                        if ($child["MenuParent"] == $parentID) {
                            $structuredArr[$parentID]["livelli"][$childID] = $child;
                        }
                    }
                }
            }
            /*             if (isset($structuredArr[$parentID]["livelli"])) {
                            $structuredArr[$parentID]["livelli"] = $this->orderLivelli($structuredArr[$parentID]["livelli"]);
                        } */
        }

        //echo json_encode($structuredArr);
        return $structuredArr;
    }

    protected function orderLivelli($arrLivelli): array
    {
        $arrKeys = array_keys($arrLivelli);

        $size = count($arrKeys) - 1;

        // Ordinamento bubblesort
        for ($i = 0; $i < $size; $i++) {
            for ($j = 0; $j < $size - $i; $j++) {
                $k = $j + 1;
                if ($arrLivelli[$arrKeys[$k]]["MenuList"] < $arrLivelli[$arrKeys[$j]]["MenuList"]) {
                    // Swap elements at indices: $j, $k
                    list($arrLivelli[$arrKeys[$j]], $arrLivelli[$arrKeys[$k]]) = array($arrLivelli[$arrKeys[$k]], $arrLivelli[$arrKeys[$j]]);
                }
            }
        }

        return $arrLivelli;
    }

    /**
     * Get array valori menu Admin
     * @return array
     */
    public function getMenuValues(): ?array
    {
        return $_SESSION["MenuAdm"];
    }

    /**
     * Inizializzo i valori del menu
     * 
     */
    public static function initMenu()
    {
        unset($_SESSION["MenuAdm"]);
    }
}
