<?php
namespace App\View\Components;

use App\Core\Db\DbPdo;

/*

File di gestione degli slider immagine

Modifiche: aggiunti return type e argument type declarations, migliorati i commenti dei metodi

Ultima modifica: 24/10/2024
Effettuata da: Davide

*/


class Slider
{

    protected $sliderContent = ""; // Variabile contenente lo slider html
    protected $sliderArr = array(); // Variabile contenente i valori delle immagini (immagine, titolo, descrizione ecc.)
    protected $langArea, $langAreaPred;

    /**
     * @param DbPdo|null $Db
     * @param string $langArea Etichetta lingua selezionata
     * @param string $langAreaPred Etichetta lingua predefinita
     **/
    public function __construct(
        protected ?DbPdo $Db = null,
        string $langArea,
        string $langAreaPred
    ) {
        $this->langArea = $langArea;
        $this->langAreaPred = $langAreaPred;
    }


    /** 
     * Creazione BOOTSTRAP CAROUSEL
     * 
     * @link https://getbootstrap.com/docs/5.3/components/carousel/
     * 
     **/
    public function buildCarouselBS(): string
    {
        // Carousel solo se ho più di una immagine
        if (sizeof($this->sliderArr) > 1) {

            // APERTURA CAROUSEL
            $this->sliderContent .= "<div id='carouselExampleControls' class='carousel slide' data-bs-ride='carousel'>";

            // Carousel indicators
            $this->sliderContent .= "<div class='carousel-indicators'>";
            for ($i = 0; $i < sizeof($this->sliderArr); $i++) {
                $active = ($i == 0) ? ' active' : '';
                $current = ($i == 0) ? ' true' : '';
                $this->sliderContent .= "<button type='button' data-bs-target='#carouselExampleControls' data-bs-slide-to='$i' class='$active' aria-current='$current' aria-label='Slide $i'></button>";
            }
            $this->sliderContent .= "</div>";


            // Carousel inner
            $this->sliderContent .= "<div class='carousel-inner' style='background: #eef1f4'>";
            foreach ($this->sliderArr as $key => $img) {
                $active = ($key == 0) ? ' active' : '';
                $this->sliderContent .= "<div class='carousel-item$active'>";
                $this->sliderContent .= "<img src='$img' class='d-block w-100' style='height: 400px; object-fit:contain' alt=''>";
                $this->sliderContent .= "</div>";
            }
            $this->sliderContent .= "</div>";

            // Button - control prev
            $this->sliderContent .= "<button class='carousel-control-prev' type='button' data-bs-target='#carouselExampleControls' data-bs-slide='prev'>";
            $this->sliderContent .= "<span class='carousel-control-prev-icon' aria-hidden='true'></span>";
            $this->sliderContent .= "<span class='visually-hidden'>Previous</span>";
            $this->sliderContent .= "</button>";

            // Button - control next
            $this->sliderContent .= "<button class='carousel-control-next' type='button' data-bs-target='#carouselExampleControls' data-bs-slide='next'>";
            $this->sliderContent .= "<span class='carousel-control-next-icon' aria-hidden='true'></span>";
            $this->sliderContent .= "<span class='visually-hidden'>Next</span>";
            $this->sliderContent .= "</button>";

            // CHIUSURA CAROUSEL
            $this->sliderContent .= "</div>";
        } else {
            // Gestire la visualizzazione di una sola immagine
            $this->sliderContent .= "<img src='" . $this->sliderArr[0] . "' class='d-block w-100' style='height: 400px; object-fit:contain' alt=''>";
        }

        return $this->sliderContent;
    }


    /** 
     * Creazione OWL CAROUSEL
     * 
     * @param string $filtroSQL Filtro aggiuntivo per il pescaggio delle immagini slider (es. WHERE PageID = 1)
     * @param int $fotoGruppo Distinguo la sezione alla quale appartiene il carousel (1-pagina, 2-testata)
     * @param int $stileCarosello Stile del carosello quindi distinguo la classe (guardare la funzione per distinguere le diverse tipologie)
     * 
     **/
    public function buildOwlCarousel(string $filtroSQL = "", int $fotoGruppo, int $stileCarosello = 1): string
    {
        $this->sliderArr = $this->createStructure($filtroSQL);

        $gruppo = "";
        $carouselClass = "";
        $imgPath = "";

        global $moduloid;

        switch ($moduloid) {
            case 1:
                // Owl carousel - SEZIONE PAGINA
                $imgPath = "/easyUp/image/";
                break;
            case 2:
                // Owl carousel - SEZIONE TESTATA
                $imgPath = "/easyUp/store/";
                break;
            case 3:
                // Owl carousel - SEZIONE TESTATA
                $imgPath = "/easyUp/portal/";
                break;
            case 6:
                // Owl carousel - SEZIONE TESTATA
                $imgPath = "/easyUp/events/";
                break;
        }

        switch ($fotoGruppo) {
            case 1:
                // Owl carousel - SEZIONE PAGINA
                $gruppo = "pagina";
                break;
            case 2:
                // Owl carousel - SEZIONE TESTATA
                $gruppo = "testata";
                break;
        }

        switch ($stileCarosello) {
            case 1:
                // Owl carousel - STD
                $carouselClass = "owl-carousel-fade";
                break;
            case 2:
                // Owl carousel - FADE
                $carouselClass = "owl-carousel-std";
                break;
            case 3:
                // Owl carousel - EVID1
                $carouselClass = "owl-evid1";
                break;
            case 4:
                // Owl carousel - AUTOWIDTH
                $carouselClass = "owl-carousel-autowidth";
                break;
        }


        // APERTURA OWL CAROUSEL
        $this->sliderContent .= "<div class='owl-carousel $carouselClass owl-theme'>";

        foreach ($this->sliderArr[$gruppo] as $key => $foto) {
            $active = ($key == 0) ? ' active' : '';
            $this->sliderContent .= "<div class='item$active'>";
            $this->sliderContent .= "<img src='" . $imgPath . $foto["Foto"] . "' class='d-block w-100' style='height: 400px; object-fit:contain' alt=''>";

            // Didascalia
            $this->buildDidascalia(
                $foto["FotoT" . $this->langArea],
                $foto["FotoSubT" . $this->langArea],
                $foto["FotoD" . $this->langArea]
            );

            $this->sliderContent .= "</div>";
        }

        // CHIUSURA OWL CAROUSEL
        $this->sliderContent .= "</div>";


        return $this->sliderContent;
    }


    /** 
     * Creazione DIDASCALIA
     * 
     * @param string $title Titolo della didascalia
     * @param string $subtitle Sottotitolo della didascalia
     * @param string $description Description della didascalia
     * 
     **/
     public function buildDidascalia(
        ?string $title,
        ?string $subtitle,
        ?string $description
    ): void {
        // Normalizzazione
        $title       = trim((string) $title);
        $subtitle    = trim((string) $subtitle);
        $description = trim((string) $description);

        // Se non c’è nulla da mostrare, esci
        if ($title === '' && $subtitle === '' && $description === '') {
            return;
        }

        $this->sliderContent .= "<div class='didascalia didascalia-sm'>";
        $this->sliderContent .= "<div class='bg-testo'>";

        if ($title !== '') {
            $this->sliderContent .= "<h3>";
            $this->sliderContent .= htmlspecialchars($title, ENT_QUOTES, 'UTF-8');

            if ($subtitle !== '') {
                $this->sliderContent .=
                    "<span class='sottotitolo'>" .
                    htmlspecialchars($subtitle, ENT_QUOTES, 'UTF-8') .
                    "</span>";
            }

            $this->sliderContent .= "</h3>";
        } elseif ($subtitle !== '') {
            // fallback semantico se manca il titolo
            $this->sliderContent .=
                "<h5 class='sottotitolo'>" .
                htmlspecialchars($subtitle, ENT_QUOTES, 'UTF-8') .
                "</h5>";
        }

        if ($description !== '') {
            $this->sliderContent .=
                "<p>" . htmlspecialchars($description, ENT_QUOTES, 'UTF-8') . "</p>";
        }

        $this->sliderContent .= "</div>";
        $this->sliderContent .= "</div>";
    }


    /**
     * Ricostruisco l'array per le immagini dello slider distinguendole per gruppo (pagina, testata ecc.)
     * 
     * @param string $filtroSQL Filtro aggiuntivo per il pescaggio delle immagini slider (es. WHERE PageID = 1)
     **/
    public function createStructure(string $filtroSQL): array
    {
        $this->sliderContent = "";

        // Il nuovo array conterrà le sezioni "pagina" e "testata" con i rispettivi elementi
        $structuredArr["pagina"] = [];
        $structuredArr["testata"] = [];

        // Query per retrieving delle foto
        $querySlider = "SELECT FotoExtraID, Foto, FotoList, FotoW, FotoH, FotoZoom, FotoZoomW, FotoZoomH, FotoVisibile, FotoGruppo, FotoCrop, FotoURL, FotoURLTarget, FotoClassSpecial, FotoTxt1, FotoTxt2, FotoTxt3";
        $querySlider .= ", FotoExtra.FotoT" . $this->langArea . ", FotoExtra.FotoSubT" . $this->langArea . ", FotoExtra.FotoD" . $this->langArea . ", FotoSeo" . $this->langArea . ", FotoVisibile" . $this->langArea;
        $querySlider .= " FROM FotoExtra " . $filtroSQL;
        $querySlider .= " ORDER BY FotoGruppo, FotoList";

        $res = $this->Db->get($querySlider);

        // Popolo $structuredArr inserendo in "pagine" le foto con FotoExtra=1 e in "testata" le foto con FotoExtra=2
        if (isset($res)) {
            foreach ($res as $foto) {
                if ($foto["FotoGruppo"] == "1")
                    array_push($structuredArr["pagina"], $foto);
                else if ($foto["FotoGruppo"] == "2")
                    array_push($structuredArr["testata"], $foto);
            }
        }
        // var_dump(json_encode($structuredArr));

        return $structuredArr;
    }
}
