<?php

namespace App\Core\Http;

class Csrf
{
    public static function token()
    {
        if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(16));
        return $_SESSION['csrf'];
    }
    public static function assert($t)
    {
        if (empty($_SESSION['csrf']) || !hash_equals($_SESSION['csrf'], $t)) {
            http_response_code(419);
            exit('csrf not valid');
        }
    }

    public static function csrf_token()
    {
        return Csrf::token();
    }
    
    public static function assert_csrf($t)
    {
        return Csrf::assert($t);
    }
}
