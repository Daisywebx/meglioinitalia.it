<?php

namespace App\Core;

/**
 * Classe View
 * Gestisce il rendering dinamico con supporto per Layout differenziati.
 */
class View
{

    protected static array $scripts = [];

    /**
     * Registra un file JS esterno o interno per poter caricare script js custom. Da usare nei controller come View::addScript('/js/prodotti/edit-gestione.js'); prima del render
     */
    public static function addScript(string $src): void
    {
        // Evitiamo duplicati se la stessa libreria viene chiamata più volte
        if (!in_array($src, self::$scripts)) {
            self::$scripts[] = $src;
        }
    }

    /**
     * Genera i tag <script> per il layout
     */
    public static function renderScripts(): string
    {
        $html = "";
        foreach (self::$scripts as $src) {
            $html .= "<script src=\"{$src}\"></script>\n";
        }
        return $html;
    }

    /**
     * Rende una vista all'interno di un layout specifico.
     * * @param string $view Percorso della vista (es. 'backoffice/prodotti/index')
     * @param string $titoloPagina Titolo della pagina visualizzata
     * @param array $data Dati da passare alla vista
     * @param string $layout Nome del layout da usare (default: 'public')
     */
    public static function render(string $view, string $titoloPagina = '', array $data = [], string $layout = 'public'): void
    {

        $titoloPagina = $titoloPagina;

        // Trasforma l'array in variabili locali
        extract($data);

        // 1. Catturiamo l'output della vista specifica (il "cuore" della pagina)
        $viewFile = __DIR__ . "/../../views/$layout/{$view}.php";

        if (!file_exists($viewFile)) {
            throw new \Exception("Vista non trovata: {$view}");
        }

        ob_start();

        require $viewFile;

        $content = ob_get_clean();

        // 2. Carichiamo il layout scelto che "inietta" la variabile $content
        $layoutFile = __DIR__ . "/../../views/{$layout}/layout.php";

        if (!file_exists($layoutFile)) {
            throw new \Exception("Layout non trovato: /views/{$layout}/layout.php");
        }

        require $layoutFile;
    }


    /**
     * Esegue il rendering di una piccola componente riutilizzabile.
     * * @param string $component Nome del file nella cartella views/components
     * @param $data Dati da passare alla componente
     * @return void
     */
    public static function component(string $component, $data): void
    {
        if (is_object($data)) {
            // Se è un oggetto, creiamo la variabile $context
            $context = $data;
        } elseif (is_array($data)) {
            // Se è un array, estraiamo le chiavi come variabili ($titolo, $items, ecc.)
            extract($data);
        }

        $file = __DIR__ . "/../../views/components/{$component}.php";

        if (!file_exists($file)) {
            throw new \Exception("Componente non trovata:/../../views/components/{$component}.php");
        }

        require $file;
    }
}
