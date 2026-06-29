<?php

/**
 * Classe utility per la pulizia di testi con HTML entities
 */
class TextCleaner
{
    /**
     * Pulisce il testo da HTML entities e caratteri problematici
     * 
     * @param string $text Il testo da pulire
     * @param bool $preserveBasicHtml Se true, mantiene tag HTML di base come <strong>, <em>
     * @return string Il testo pulito
     */
    public static function clean($text, $preserveBasicHtml = false)
    {
        if (empty($text)) return $text;

        // Se non vogliamo preservare HTML, rimuovi tutti i tag
        if (!$preserveBasicHtml) {
            $text = strip_tags($text);
        }

        // Decodifica HTML entities standard
        $text = html_entity_decode($text, ENT_QUOTES | ENT_HTML5, 'UTF-8');

        // Mappa delle sostituzioni per HTML entities numeriche comuni
        $replacements = self::getHtmlEntitiesMap();

        // Applica sostituzioni specifiche
        $text = str_replace(array_keys($replacements), array_values($replacements), $text);

        // Rimuovi eventuali HTML entities rimanenti (pattern generale)
        $text = preg_replace('/&#[0-9]{1,7};/', '', $text);
        $text = preg_replace('/&#x[0-9a-f]{1,6};/i', '', $text);

        // Pulisci caratteri di controllo e spazi multipli
        $text = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/', '', $text);
        $text = preg_replace('/\s+/', ' ', $text);

        return trim($text);
    }

    /**
     * Crea uno slug URL-friendly dal testo
     * 
     * @param string $text Il testo da convertire
     * @return string Lo slug generato
     */
    public static function slugify($text)
    {
        // Prima pulisce il testo
        $text = self::clean($text);

        // Converti in minuscolo
        $text = mb_strtolower($text, 'UTF-8');

        // Sostituisci caratteri accentati
        $text = self::removeAccents($text);

        // Rimuovi caratteri non alfanumerici e sostituisci con trattino
        $text = preg_replace('/[^a-z0-9]+/', '-', $text);

        // Rimuovi trattini multipli
        $text = preg_replace('/-+/', '-', $text);

        // Rimuovi trattini iniziali e finali
        $text = trim($text, '-');

        return $text;
    }

    /**
     * Pulisce il testo per l'inserimento sicuro in JSON
     * 
     * @param string $text Il testo da pulire
     * @return string Il testo sicuro per JSON
     */
    public static function jsonSafe($text)
    {
        $text = self::clean($text);

        // Escape caratteri problematici per JSON
        $text = str_replace(['"', '\\', "\n", "\r", "\t"], ['\"', '\\\\', '\\n', '\\r', '\\t'], $text);

        return $text;
    }

    /**
     * Restituisce la mappa delle sostituzioni per HTML entities
     * 
     * @return array La mappa delle sostituzioni
     */
    private static function getHtmlEntitiesMap()
    {
        return [
            // Virgolette
            '&#8221;' => '"',    // Right double quotation mark
            '&#8220;' => '"',    // Left double quotation mark
            '&#8217;' => "'",    // Right single quotation mark - apostrofo
            '&#8216;' => "'",    // Left single quotation mark
            '&#171;'  => '«',    // Left-pointing double angle quotation mark
            '&#187;'  => '»',    // Right-pointing double angle quotation mark
            '&#8249;' => '‹',    // Single left-pointing angle quotation mark
            '&#8250;' => '›',    // Single right-pointing angle quotation mark

            // Punteggiatura
            '&#8230;' => '...',  // Horizontal ellipsis - puntini di sospensione
            '&#8211;' => '-',    // En dash
            '&#8212;' => '—',    // Em dash - lineetta lunga
            '&#8226;' => '•',    // Bullet point

            // Simboli
            '&#8364;' => '€',    // Euro sign
            '&#8482;' => '™',    // Trade mark sign
            '&#174;'  => '®',    // Registered sign
            '&#169;'  => '©',    // Copyright sign
            '&#8470;' => '№',    // Numero sign

            // Frecce
            '&#8594;' => '→',    // Rightwards arrow
            '&#8592;' => '←',    // Leftwards arrow
            '&#8593;' => '↑',    // Upwards arrow
            '&#8595;' => '↓',    // Downwards arrow

            // Matematici
            '&#8734;' => '∞',    // Infinity
            '&#177;'  => '±',    // Plus-minus sign
            '&#215;'  => '×',    // Multiplication sign
            '&#247;'  => '÷',    // Division sign

            // Spazi speciali
            '&#160;'  => ' ',    // Non-breaking space
            '&#8203;' => '',     // Zero width space - rimuovi
            '&#8202;' => ' ',    // Hair space
            '&#8201;' => ' ',    // Thin space
            '&#8194;' => ' ',    // En space
            '&#8195;' => ' ',    // Em space
        ];
    }

    /**
     * Rimuove accenti e caratteri speciali
     * 
     * @param string $text Il testo da processare
     * @return string Il testo senza accenti
     */
    private static function removeAccents($text)
    {
        $replacements = [
            // Caratteri italiani
            'à' => 'a',
            'á' => 'a',
            'â' => 'a',
            'ã' => 'a',
            'ä' => 'a',
            'å' => 'a',
            'è' => 'e',
            'é' => 'e',
            'ê' => 'e',
            'ë' => 'e',
            'ì' => 'i',
            'í' => 'i',
            'î' => 'i',
            'ï' => 'i',
            'ò' => 'o',
            'ó' => 'o',
            'ô' => 'o',
            'õ' => 'o',
            'ö' => 'o',
            'ø' => 'o',
            'ù' => 'u',
            'ú' => 'u',
            'û' => 'u',
            'ü' => 'u',
            'ç' => 'c',
            'ñ' => 'n',

            // Altri caratteri europei comuni
            'ā' => 'a',
            'ă' => 'a',
            'ą' => 'a',
            'ē' => 'e',
            'ĕ' => 'e',
            'ė' => 'e',
            'ę' => 'e',
            'ě' => 'e',
            'ī' => 'i',
            'ĭ' => 'i',
            'į' => 'i',
            'ō' => 'o',
            'ŏ' => 'o',
            'ő' => 'o',
            'ū' => 'u',
            'ŭ' => 'u',
            'ů' => 'u',
            'ű' => 'u',
            'ų' => 'u',
            'ś' => 's',
            'ş' => 's',
            'š' => 's',
            'ť' => 't',
            'ţ' => 't',
            'ź' => 'z',
            'ż' => 'z',
            'ž' => 'z',
        ];

        return strtr($text, $replacements);
    }

    /**
     * Testa se una stringa contiene HTML entities problematiche
     * 
     * @param string $text Il testo da testare
     * @return bool True se contiene entities problematiche
     */
    public static function hasProblematicEntities($text)
    {
        $problematicPatterns = [
            '/&#8[0-9]{3};/',     // Range 8000-8999 (punteggiatura e simboli)
            '/&#[12][0-9]{2};/',  // Range 100-299 (caratteri speciali)
            '/&#160;/',           // Non-breaking space
        ];

        foreach ($problematicPatterns as $pattern) {
            if (preg_match($pattern, $text)) {
                return true;
            }
        }

        return false;
    }

    private static function cleanXSS($param, $defaultParam = "")
    {
        $replaceCount = 0; // Numero di sostituzioni termini vietati. Se > 0 sostituisco il parametro con quello di default

        // Evito determinati termini se il tipo utente è 0
        if (isset($_COOKIE["tipo"])) {
            if ($_COOKIE["tipo"] == "0") {

                // Sostituisco i termini da evitare con una stringa vuota
                if (isset($param)) {
                    preg_replace("(proc|self|environ|@@version|union|cachedyou|select|eval|script|etc|passwd|Pa\$\$w0rD|CreateFolder|Command|GetFoldersAndFiles|Type|CurrentFolder|char|where|information_schema|declare|cursorde|var400|cursor|var4000set|sleep|varchar|nvOpzp|@d|A=0|1=1)", "", $param, -1, $replaceCount);
                }
            }
        }

        // Se il parametro non esiste o è vuoto, oppure conteneva un valore da evitare, lo sostituisco con la stringa default
        if (!isset($param) || empty($param) || $replaceCount > 0) {
            $param = $defaultParam;
        }

        return $param;
    }
}

// Esempio di utilizzo:
/*
$testoProblematico = "Il libro &#8220;Esempio&#8221; con l&#8217;autore Giovanni";
$testoPulito = TextCleaner::clean($testoProblematico);
echo $testoPulito; // Output: Il libro "Esempio" con l'autore Giovanni

$slug = TextCleaner::slugify($testoProblematico);
echo $slug; // Output: il-libro-esempio-con-l-autore-giovanni

$jsonSafe = TextCleaner::jsonSafe($testoProblematico);
echo json_encode(['titolo' => $jsonSafe]); // JSON sicuro
*/