<?php

namespace App\Core\Http;

/**
 * Classe Request
 * * Gestisce l'accesso alle variabili di input HTTP ($_GET, $_POST, $_SERVER).
 * Fornisce metodi per il recupero sicuro dei dati e la protezione base da attacchi XSS.
 */

class Request
{
    /**
     * Recupera un valore dall'array superglobale $_GET.
     * * @param string $key La chiave del parametro richiesto.
     * @param mixed $default Valore restituito se la chiave non esiste (default: null).
     * @param bool $clean Se true, applica la sanificazione XSS al valore.
     * @return mixed Il valore recuperato, sanificato o il valore di default.
     */
    public static function get(string $key, $default = null, bool $clean = false)
    {
        $value = $_GET[$key] ?? $default;
        return ($clean && is_string($value)) ? self::sanitize($value) : $value;
    }

    /**
     * Recupera un valore dall'array superglobale $_POST.
     * * @param string $key La chiave del parametro richiesto.
     * @param mixed $default Valore restituito se la chiave non esiste (default: null).
     * @param bool $clean Se true, applica la sanificazione XSS al valore.
     * @return mixed Il valore recuperato, sanificato o il valore di default.
     */
    public static function post(string $key, $default = null, bool $clean = false)
    {
        $value = $_POST[$key] ?? $default;
        return ($clean && is_string($value)) ? self::sanitize($value) : $value;
    }

    /**
     * Restituisce l'intero array $_POST, opzionalmente sanificato.
     * * @param bool $clean Se true, cicla l'array e sanifica ogni stringa presente.
     * @return array L'array dei dati POST.
     */
    public static function allPost(bool $clean = true): array
    {
        if (!$clean) {
            return $_POST;
        }

        return array_map(function($value) {
            return is_string($value) ? self::sanitize($value) : $value;
        }, $_POST);
    }

    /**
     * Pulisce una stringa per prevenire attacchi XSS e rimuovere spazi superflui.
     * * Converte i caratteri speciali in entità HTML (es. < diventa &lt;),
     * impedendo l'esecuzione di script malevoli nel browser.
     * * @param string $data La stringa grezza da sanificare.
     * @return string La stringa pulita.
     */
    public static function sanitize(string $data): string
    {
        $data = trim($data);
        $data = stripslashes($data);
        return htmlspecialchars($data, ENT_QUOTES, 'UTF-8');
    }

    /**
     * Restituisce il metodo HTTP della richiesta corrente (GET, POST, ecc.).
     * * @return string Il metodo in maiuscolo (default: GET).
     */
    public static function method(): string
    {
        return strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
    }

    /**
     * Verifica se il metodo della richiesta corrisponde a quello specificato.
     * * @param string $method Il metodo da controllare (es. 'POST').
     * @return bool True se i metodi corrispondono, altrimenti false.
     */
    public static function isMethod(string $method): bool
    {
        return self::method() === strtoupper($method);
    }

    /**
     * Determina se la richiesta corrente è una chiamata AJAX.
     * * Verifica la presenza dell'header HTTP_X_REQUESTED_WITH inviato 
     * dalla maggior parte delle librerie JavaScript (jQuery, Axios).
     * * @return bool True se la richiesta è AJAX.
     */
    public static function isAjax(): bool
    {
        return isset($_SERVER['HTTP_X_REQUESTED_WITH']) && 
               strtolower($_SERVER['HTTP_X_REQUESTED_WITH']) === 'xmlhttprequest';
    }
}