<?php

namespace App\Middlewares;

/**
 * Classe AuthMiddleware
 * * Intercetta la richiesta e verifica se l'utente ha una sessione valida.
 */
class AuthMiddleware
{
    /**
     * Gestisce il controllo di accesso.
     * * @param callable $next La funzione successiva da chiamare se il controllo passa
     * @return mixed
     */
    public function handle(callable $next)
    {
        // Se l'utente non è loggato, interrompiamo la catena e reindirizziamo
        if (!isset($_SESSION['user_id'])) {
            header('Location: /login?msg=autenticazione_richiesta');
            exit;
        }

        // Controllo superato: passiamo la palla al prossimo middleware o al controller
        return $next();
    }
}