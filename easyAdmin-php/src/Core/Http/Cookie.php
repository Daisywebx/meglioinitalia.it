<?php

namespace App\Core\Http;

class Cookie
{
    private static ?Cookie $instance = null;

    private string $encryptionKey = "Alder99_Cambiami_In_Produzione"; // Almeno 16 caratteri
    private const CIPHER = 'aes-256-cbc'; // Più sicuro di aes-128-cfb

    public const USER_KEY = "user";

    private function __construct() {}


    public static function getInstance(): Cookie
    {
        if (self::$instance === null) {
            self::$instance = new self;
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
     * Imposta un cookie criptato.
     */
    public function set(string $name, array $data, int $expires = 24 * 3600): bool
    {
        // Trasformiamo l'array in stringa query-style
        $plainText = http_build_query($data);

        // Crittografia
        //$encryptedData = $this->encrypt($plainText);

        // Per salvare i dati crittografati, devo sostituire $plainText con $encryptedData
        return setrawcookie($name, $plainText, [
            'expires'  => time() + $expires,
            'path'     => '/',
            'secure'   => $this->isSecure(),
            'httponly' => true,
            'samesite' => 'Strict'
        ]);
    }


    /**
     * Recupera un valore specifico da un cookie (decriptandolo automaticamente).
     * 
     * @param string $subKey La chiave interna (es. 'ID', 'nick')
     * @param string $mainKey La chiave del cookie (default: 'user')
     * @param mixed $default Valore da restituire se la chiave non esiste o è vuota
     * @return mixed
     */
    public function get(string $subKey, mixed $default = "", string $mainKey = self::USER_KEY): mixed
    {
        $allValues = $this->getAll($mainKey);

        // Se la chiave non esiste nell'array decriptato
        if (!isset($allValues[$subKey])) {
            return $default;
        }

        // Se la chiave esiste ma è una stringa vuota (es. nick=)
        if ($allValues[$subKey] === "") {
            return $default;
        }

        return $allValues[$subKey];
    }


    /**
     * Recupera tutti i valori di un cookie e li decripta.
     */
    public function getAll(string $mainKey = self::USER_KEY): array
    {
        if (!isset($_COOKIE[$mainKey]) || empty($_COOKIE[$mainKey])) {
            return [];
        }

        /* 
        // Bloco per abilitare la gestione del cookie crittografato, decommentare e rumuovere il parse_str($_COOKIE[$mainKey], $output); sottostante
        
        $decrypted = $this->decrypt($_COOKIE[$mainKey]);
        if (!$decrypted) {
            return [];
        } 

        parse_str($decrypted, $output);
        */
        
        parse_str($_COOKIE[$mainKey], $output); // Per la gestione del cookie non crittografato, decommentare il blocco sopra ed eliminare questa riga per ripristinare la versione con crittografia

        return is_array($output) ? $output : [];
    }

    /**
     * Rimuove un cookie.
     */
    public function remove(string $name): bool
    {
        if (isset($_COOKIE[$name])) {
            unset($_COOKIE[$name]);
            return setrawcookie($name, '', [
                'expires' => time() - 3600,
                'path'    => '/',
                'secure'  => $this->isSecure(),
                'httponly' => true,
                'samesite' => 'Strict'
            ]);
        }
        return false;
    }

    // --- SISTEMA DI CRITTOGRAFIA AVANZATO ---

    private function encrypt(string $data): string
    {
        $ivLength = openssl_cipher_iv_length(self::CIPHER);
        $iv = openssl_random_pseudo_bytes($ivLength);

        $encrypted = openssl_encrypt($data, self::CIPHER, $this->encryptionKey, 0, $iv);

        // Uniamo IV e dati criptati (base64 per renderli trasportabili via cookie)
        return base64_encode($iv . $encrypted);
    }

    private function decrypt(string $data): ?string
    {
        $data = base64_decode($data);
        $ivLength = openssl_cipher_iv_length(self::CIPHER);

        $iv = substr($data, 0, $ivLength);
        $encrypted = substr($data, $ivLength);

        $decrypted = openssl_decrypt($encrypted, self::CIPHER, $this->encryptionKey, 0, $iv);
        return $decrypted ?: null;
    }

    private function isSecure(): bool
    {
        if (isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on') return true;
        if (isset($_SERVER['SERVER_PORT']) && $_SERVER['SERVER_PORT'] == 443) return true;
        return false;
    }
}
