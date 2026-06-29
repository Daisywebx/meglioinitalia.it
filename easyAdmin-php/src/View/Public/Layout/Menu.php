<?php

namespace App\Views\Layout;

use App\Core\Db\DbPdo;
/*

File di gestione dei menu

Modifiche: aggiunti return type e argument type declarations, migliorati i commenti dei metodi

Ultima modifica: 24/10/2024
Effettuata da: Davide

*/

class Menu
{
    protected $menuContent = ""; // Stringa contenente il contenuto html per il menu
    protected $menuHeaderArr = array(); // Variabile contenente i valori del menu
    protected $menuLivArr = array(); // Variabile contenente i valori del menu
    protected $langArea, $langAreaPred;
    protected $langstr; // Stringa lingua attiva es. "it" (senza _)
    protected $pageLink = "/easypages/page.asp";

    public function __construct(protected DbPdo $Db)
    {
        global $langArea;
        global $langAreaPred;
        global $activeLangTLD;

        $this->langArea = $langArea; // Etichetta lingua selezionata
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
        int $menuPos = 2,
        string $stileMenu = "",
        string $searchLens = "0"
    ): string {

        global $cookieActiveLang;
        global $langPred;

        $SQLfiltra = " WHERE MenuVisibile = '1' AND MenuPos = $menuPos";
        $SQLcampi = "MenuLang" . $this->langArea;

        if ($cookieActiveLang !== $langPred)
            $SQLcampi = $SQLcampi . ", " . "MenuLang" . $this->langAreaPred;

        // Menu - Sezioni principali (VARIABILIZZARE PER LINGUA)
        $SQL = "SELECT MenuPos, $SQLcampi, MenuLink, MenuTarget, MenuStileClass, MenuParent, MenuParent2, MenuID, MenuInc, MenuParam1, MenuParam2, MenuParam3 FROM menu $SQLfiltra ORDER BY MenuPos, MenuList";

        //echo $SQL;

        $this->menuHeaderArr = $this->Db->get($SQL);


        return $this->buildHorizontalNavbar();
    }


    /** 
     * Creazione navbar orizzontalee le sezioni con il corrispondente tipo di menu 
     */
    public function buildHorizontalNavbar(): string
    {
        $this->menuContent = "<ul class='navbar-nav me-auto mb-2 mb-lg-0'>";

        if ($this->menuHeaderArr != null) {
            foreach ($this->menuHeaderArr as $menuItem) {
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

                switch ($menuItem["MenuInc"]) {
                    case 75:
                        // MenuGallery - dropdown
                        $this->menuContent .= "<li class='nav-item dropdown'>";
                        $this->menuContent .= "<a class='nav-link nav-link1   data-bs-toggle='dropdown' ' aria-current='page' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
                        $this->buildDropdownMenu(5, 3, "dropdown-menu");
                        $this->menuContent .= "</li>";
                        break;
                    case 80:
                        // MenuMerch
                        break;
                    case 90:
                        break;

                    case 94:
                        // MenuEvents
                        break;
                    case 95:
                        // MegaMenu 3 colonne
                        $this->menuContent .= "<li class='nav-item dropdown dropdown-fullwidth'>";
                        $this->menuContent .= "<a class='nav-link nav-link1' aria-current='page' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
                        $this->buildMegaMenu($menuItem["MenuInc"]);
                        $this->menuContent .= "</li>";
                        break;
                    case 96:
                        // MegaMenu Elenco (full width)
                        $this->menuContent .= "<li class='nav-item dropdown dropdown-fullwidth'>";
                        $this->menuContent .= "<a class='nav-link nav-link1' aria-current='page' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
                        $this->buildMegaMenu($menuItem["MenuInc"]);
                        $this->menuContent .= "</li>";
                        break;
                    case 97:
                        // MegaMenu Icone
                        $this->menuContent .= "<li class='nav-item dropdown dropdown-fullwidth'>";
                        $this->menuContent .= "<a class='nav-link nav-link1' aria-current='page' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
                        $this->buildMegaMenu($menuItem["MenuInc"]);
                        $this->menuContent .= "</li>";
                        break;
                    case 98:
                        // MenuStoreSchede
                        break;
                    case 99:
                        // MenuStoreArr
                        break;

                    default:
                        // ******* Temp per dropdown
                        $this->menuContent .= "<li class='nav-item dropdown'>";
                        $this->menuContent .= "<a class='nav-link nav-link1' aria-current='page' href='" . $rigalink . "' target='" . $target . "'>$label</a>";
                        // **************************

                        // MenuNews
                        $this->buildDropdownMenu(5, 3, "dropdown-menu");
                        $this->menuContent .= "</li>";
                }
            }
        }
        $this->menuContent .= "</ul>";


        return $this->menuContent;
    }


    /** 
     * Creazione Mega Menu
     * 
     * @param string $type Filtro pre distinguere il tipo di megamenu (a elenco, a 3 colonne ecc.)
     **/
    private function buildMegaMenu(int $type): void
    {
        // APERTURA MEGAMENU
        $this->menuContent .= "<ul class='liv1 dropdown-menu'>";
        $this->menuContent .= "<li>";
        $this->menuContent .= "<div class='mega-menu-content flex-container'>";
        $this->menuContent .= "<div class='megamenu-fisso'>";
        $this->menuContent .= "<div class='row'>";

        /* 
        Distinzione tra megamenu:
        95 - megamenu a 3 colonne
        96 - megamenu a elenco
        97 - megamenu a icone
        */
        if ($type == 95) {
            $this->buildMegaMenu_Icone(5); // Megamenu a ICONE
            //$this->buildMegaMenuBlocco1_3Cols(5); // Megamenu a 3 COLONNE
            //$this->buildMegaMenuBlocco2(); // Blocco immagini
        } else if ($type == 96) {
            $this->buildMegaMenuBlocco1_Elenco(5); // Megamenu a ELENCO
            $this->buildMegaMenuBlocco2(); // Blocco immagini
        } else if ($type == 97) {
            $this->buildMegaMenu_Icone(5); // Megamenu a 3 COLONNE
        }

        // CHIUSURA MEGAMENU
        $this->menuContent .= "</div>";
        $this->menuContent .= "</div>";
        $this->menuContent .= "</div><!-- mega-menu content -->";
        $this->menuContent .= "</li>";
        $this->menuContent .= "</ul><!-- menu dropdown -->";
    }


    /** 
     * Creazione Mega menu a 3 COPLONNE - blocco primo (niente terzo livello nei megamenu)
     * 
     * @param int|string $menuPos Tipo di menu
     **/
    private function buildMegaMenuBlocco1_3Cols(string $menuPos): void
    {
        $SQLfiltra = "WHERE MenuPos = $menuPos AND Visibile = '1'";

        // Megamenu - Sottolivelli (VARIABILIZZARE PER LINGUA)
        $SQL = "SELECT PageID, MenuTit" . $this->langArea . ", PageCod FROM pages $SQLfiltra ORDER BY PageCod ASC";
        $megamenuArr = $this->Db->get($SQL);

        if (isset($megamenuArr) && count($megamenuArr) > 0) {

            // Ristrutturo l'array per i sottolivelli
            $this->menuLivArr = $this->createStructure($megamenuArr);

            $this->menuContent .= "<div class='col-md-7'>";
            $this->menuContent .= "<div class='row'>";

            /******************** PRIMO LIVELLO ********************/
            foreach ($this->menuLivArr as $menuLiv1) {
                $this->menuContent .= "<div class='col-sm-4'>";
                $this->menuContent .= "<ul class='list-unstyled'>";
                $this->menuContent .= "<li><b>" . $menuLiv1["info"]["MenuTit" . $this->langArea] . "</b></li>";

                /******************** SECONDO LIVELLO ********************/
                if (isset($menuLiv1["livelli"])) {
                    foreach ($menuLiv1["livelli"] as $menuLiv2) {
                        $this->menuContent .= "<li class='light'>";
                        $this->menuContent .= "<a href='$this->pageLink?pageid=" . $menuLiv2["info"]["PageID"] . "'>" . $menuLiv2["info"]["MenuTit" . $this->langArea] . "</a>";
                        $this->menuContent .= "</li>";
                    }
                }

                $this->menuContent .= "</ul>";
                $this->menuContent .= "</div>";
            }

            $this->menuContent .= "</div><!-- row -->";
            $this->menuContent .= "</div><!-- col -->";
        }
    }


    /** 
     * Creazione Mega menu a elenco - blocco primo (niente terzo livello nei megamenu)
     * 
     * @param int|string $menuPos Tipo di menu
     **/
    private function buildMegaMenuBlocco1_Elenco(string $menuPos): void
    {

        $SQLfiltra = "WHERE MenuPos = $menuPos AND Visibile = '1'";

        // Megamenu - Sottolivelli (VARIABILIZZARE PER LINGUA)
        $SQL = "SELECT PageID, MenuTit" . $this->langArea . ", PageCod FROM pages $SQLfiltra ORDER BY PageCod ASC";
        $megamenuArr = $this->Db->get($SQL);

        if (isset($megamenuArr) && count($megamenuArr) > 0) {

            // Ristrutturo l'array per i sottolivelli
            $this->menuLivArr = $this->createStructure($megamenuArr);

            $this->menuContent .= "<div class='col-md-7'>";
            $this->menuContent .= "<div class='row'>";

            /******************** PRIMO LIVELLO ********************/
            foreach ($this->menuLivArr as $menuLiv1) {
                $this->menuContent .= "<div class='col-sm-3'>";
                $this->menuContent .= "<ul class='list-unstyled'>";
                $this->menuContent .= "<li><b>" . $menuLiv1["info"]["MenuTit" . $this->langArea] . "</b></li>";

                /******************** SECONDO LIVELLO ********************/
                if (isset($menuLiv1["livelli"])) {
                    foreach ($menuLiv1["livelli"] as $menuLiv2) {
                        $this->menuContent .= "<li class='light'>";
                        $this->menuContent .= "<a href='$this->pageLink?pageid=" . $menuLiv2["info"]["PageID"] . "'>" . $menuLiv2["info"]["MenuTit" . $this->langArea] . "</a>";
                        $this->menuContent .= "</li>";
                    }
                }

                $this->menuContent .= "</ul>";
                $this->menuContent .= "</div>";
            }

            $this->menuContent .= "</div><!-- row -->";
            $this->menuContent .= "</div><!-- col -->";
        }
    }


    /** 
     * Creazione Mega menu a icone (niente terzo livello nei megamenu)
     * 
     * @param int|string $menuPos Tipo di menu
     **/
    private function buildMegaMenu_Icone(string $menuPos): void
    {
        $query = "SELECT Pages.PageID, Pages.foto1, MenuTit_it, SottoTitolo_it, Occhiello_it, anteprima_it, URLRewrite_it, Pages.LinkAlternativo, Pages.AnteprimaStile, Pages.AnteprimaIco, Pages.DataInizio, Pages.DataFine, Pages.DataPubblicazione, Pages.MenuPos, Pages.riservato, Pages.Url1, CatNome_it, SettoreNome_it, SettoreCOD FROM Settore RIGHT JOIN (((Pages LEFT JOIN Anagrafica ON Pages.AnagraficaID = Anagrafica.AnagraficaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID WHERE visibile='1' AND Lang_it='1' AND Pages.MenuLiv=1 AND Categoria.CategoriaCOD='022'";

        $data = $this->Db->get($query);

        if (isset($data) && count($data) > 0) {

            foreach ($data as $d) {
                $imglink = $this->Layout->creaLinkPages($d["PageID"], $this->langstr, $d["URLRewrite_" . $this->langstr]);

                // Costruzione percorso file, aggiunta di _m prima dell'estensione per la miniatura
                $ext = pathinfo($d["foto1"], PATHINFO_EXTENSION);
                $filename = pathinfo($d["foto1"], PATHINFO_FILENAME);

                $filepath = $filename . "_m." . $ext;

                $this->menuContent .= "<div class='col-md-auto col-12 text-start text-md-center'>";
                $this->menuContent .= "<a href='" . $imglink . "'>";
                $this->menuContent .= "<img class='img-thumbnail rounded d-none d-md-block' src='/easyUp/image/square/" . $filepath . "' alt='" . $d["MenuTit_" . $this->langstr] . "' style='max-width:120px;'>" . $d["MenuTit_" . $this->langstr] . "</a>";
                $this->menuContent .= "</div>";
            }
        }
    }

    /** 
     * Creazione Mega menu 2 - blocco optional (es. sezione ecommerce in megamenu di acquadibiella.it)
     **/
    private function buildMegaMenuBlocco2(): void
    {
        $SQLfiltra = "WHERE Visibile = '1' AND Evid1 = 1 OR Evid2 = 2 OR Evid3 = 1";

        // Megamenu - Immagini con titolo e descrizione (VARIABILIZZARE PER LINGUA)
        $SQL = "SELECT PageID, PageCod, MenuTit" . $this->langArea . ", Anteprima" . $this->langArea . ", Foto1, Evid1, Evid1_list, Evid2, Evid2_List, Evid3, Evid3_List FROM pages $SQLfiltra ORDER BY Evid1 DESC LIMIT 2";
        $megamenuArrImg = $this->Db->get($SQL);

        if (isset($megamenuArrImg) && count($megamenuArrImg) > 0) {
            $this->menuLivArr = $this->createStructure($megamenuArrImg);

            $this->menuContent .= "<div class='col-md-5 text-center'>";
            $this->menuContent .= "<div class='row'>";

            foreach ($this->menuLivArr as $menuLiv1) {

                $this->menuContent .= "<div class='col-md-4'>";
                $this->menuContent .= "<div class='box'>";

                $this->menuContent .= "<img class='img-fluid' src='/easyUp/image/" . $menuLiv1["info"]["Foto1"] . "'>";
                $this->menuContent .= "<div class='boxtitolo'>" . $menuLiv1["info"]["MenuTit" . $this->langArea] . "</div>";
                $this->menuContent .= "<p style='  overflow: hidden; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical;'>" . $menuLiv1["info"]["Anteprima" . $this->langArea] . "</p>";

                $this->menuContent .= "</div>";
                $this->menuContent .= "</div>";
            }

            $this->menuContent .= "</div><!-- row -->";
            $this->menuContent .= "</div><!-- col -->";
        }
    }

    /** 
     * Creazione menu dropdown 
     * 
     * @param int|string $menuPos Tipo di menu
     * @param int $livelli Numero livelli del dropdown
     * @param string $styleClass Classe di stili da applicare all'<ul>
     * 
     **/
    public function buildDropdownMenu(string $menuPos, int $livelli, string $styleClass): string
    {
        $SQLfiltra = "WHERE MenuPos = $menuPos";
        // Dropdown - Sottolivelli (VARIABILIZZARE PER LINGUA)
        $SQL = "SELECT PageID, MenuTit" . $this->langArea . ", PageCod FROM pages $SQLfiltra ORDER BY PageCod ASC";

        $dropdownArr = $this->Db->get($SQL);

        if (isset($dropdownArr) && count($dropdownArr) > 0) {

            // Ristrutturo l'array per i sottolivelli
            $this->menuLivArr = $this->createStructure($dropdownArr);


            /******************** PRIMO LIVELLO ********************/
            $this->menuContent .= "<ul class='liv1 $styleClass'>"; // Apertura <ul> PRIMO livello

            foreach ($this->menuLivArr as $menuLiv1) {

                $link = $this->Layout->creaLinkPages($menuLiv1["info"]["PageID"], $this->langstr, $menuLiv1["info"]["MenuTit" . $this->langArea]); // Costruzione link pagina tramite funzione 

                $classSubmenu = "";
                $liv2 = false;
                $liv3 = false;

                // Controllo se esiste un secondo livello (nell'array è l'oggetto "livelli" per ogni pagina che contiene sottolivelli)
                if (isset($menuLiv1["livelli"]) && $livelli > 1) {
                    $classSubmenu = "class='dropdown-submenu'";
                    $liv2 = true;
                }

                $this->menuContent .= "<li $classSubmenu>"; // Apertura <li> PRIMO livello
                $this->menuContent .= "<a class='nav-link' href='" . $link . "'>" . $menuLiv1["info"]["MenuTit" . $this->langArea] . "</a>";

                /******************** SECONDO LIVELLO ********************/
                if ($liv2 === true) {

                    $this->menuContent .= "<ul class='liv2 $styleClass'>"; // Apertura <ul> SECONDO livello

                    foreach ($menuLiv1["livelli"] as $menuLiv2) {
                        $classSubmenu = "";

                        // Controllo se esiste un terzo livello
                        if (isset($menuLiv2["livelli"]) && $livelli > 2) {
                            $classSubmenu = "class='dropdown-submenu'";
                            $liv3 = true;
                        }

                        $this->menuContent .= "<li $classSubmenu>"; // Apertura <il> SECONDO livello
                        $this->menuContent .= "<a class='nav-link' href='$this->pageLink?pageid=" . $menuLiv2["info"]["PageID"] . "'>" . $menuLiv2["info"]["MenuTit" . $this->langArea] . "</a>";

                        /******************** TERZO LIVELLO ********************/
                        if ($liv3 === true) {

                            if (isset($menuLiv2["livelli"])) {

                                $this->menuContent .= "<ul class='liv3 $styleClass'>"; // Apertura <ul> TERZO livello

                                foreach ($menuLiv2["livelli"] as $menuLiv3) {
                                    $this->menuContent .= "<li>"; // Apertura <li> TERZO livello
                                    $this->menuContent .= "<a class='nav-link' href='$this->pageLink?pageid=" . $menuLiv3["info"]["PageID"] . "'>" . $menuLiv3["info"]["MenuTit" . $this->langArea] . "</a>";
                                    $this->menuContent .= "</li>"; // Chiusura <li> TERZO livello
                                }
                                $this->menuContent .= "</ul><!-- fine livello 3 -->"; // Chiusura <ul> TERZO livello

                            }
                        } else {
                        }
                        /********************************************************************************/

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
        return $this->menuContent;
    }


    /**
     * Ricostruisco l'array per i sottolivelli per una più facile gestione
     * 
     * @param array $arr dei sottolivelli
     * **/
    private function createStructure(array $arr): array
    {
        $structuredArr = array();

        //var_dump(json_encode($this->menuLivArr));

        foreach ($arr as $menuItem) {

            // Splitto PageCod (numero di 9 cifre) per ottenere i numeri identificativi di primo, secondo e terzo livello (es. 502002001 ---> liv1:502  liv2:002  liv3:001)
            $pageCod = $menuItem["PageCod"];

            $liv1 = substr($pageCod, 0, 3);
            $liv2 = substr($pageCod, 3, 3);
            $liv3 = (strlen($pageCod) > 6) ? substr($pageCod, 6, 3) : "000";

            if (!isset($liv1) || $liv1 == "")
                $liv1 = "000";
            if (!isset($liv2) || $liv2 == "")
                $liv2 = "000";
            if (!isset($liv3) || $liv3 == "")
                $liv3 = "000";

            if ($liv3 == "000") {
                if ($liv2 == "000") {
                    if ($liv1 == "000") {
                    } else
                        $structuredArr[$liv1]["info"] = $menuItem;
                } else
                    $structuredArr[$liv1]["livelli"][$liv2]["info"] = $menuItem;
            } else
                $structuredArr[$liv1]["livelli"][$liv2]["livelli"][$liv3]["info"] = $menuItem;
        }

        //var_dump(json_encode($structuredArr));
        //var_dump($structuredArr);

        return $structuredArr;

        /* Esempio: L'array viene ristrutturato secondo il seguente modello:
        
        {
            "502":{                                 -> PageCod PRIMO livello
                "info":{                            -> Info su elemento di PRIMO livello
                    "PageID":"234",
                    "MenuTit_it":"A_test_liv1",
                    "PageCod":"502000000"
                },
                "livelli":{                         -> Elementi di SECONDO livello relativi al PageCod 502 (se non ci sono elementi di secondo livello, non esiste alcun array "livelli")
                    "001":{                         -> PageCod SECONDO livello
                        "info":{                    -> Info su elemento di SECONDO livello
                        "PageID":"239",
                        "MenuTit_it":"A_test_liv2",
                        "PageCod":"502001000"
                        }
                    },
                    "002":{                         -> PageCod SECONDO livello
                        "info":{                    -> Info su elemento di SECONDO livello
                        "PageID":"240",             
                        "MenuTit_it":"B_test_liv2",
                        "PageCod":"502002000"
                        },
                        "livelli":{                 -> Elementi di TERZO livello relativi al PageCod 002 (se non ci sono elementi di secondo livello, non esiste alcun array "livelli")
                            "001":{                 -> PageCod TERZO livello
                                "info":{            -> Info su elemento di TERZO livello
                                    "PageID":"242",
                                    "MenuTit_it":"A_test_liv3",
                                    "PageCod":"502002001"
                                }
                            },
                            "002":{                  -> PageCod TERZO livello
                                "info":{             -> Info su elemento di TERZO livello
                                    "PageID":"243",
                                    "MenuTit_it":"B_test_liv3",
                                    "PageCod":"502002002"
                                }
                            }
                        }
                    }
                }
            }
        }
        
        */
    }


    /**
     * Get array valori menu
     * @return array
     */
    public function getMenuValues(): ?array
    {
        return $this->menuLivArr;
    }
}
