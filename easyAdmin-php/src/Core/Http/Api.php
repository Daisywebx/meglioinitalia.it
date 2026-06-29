<?php

/* 
Per la gestione delle operazioni dell'api è suggerito un approccio ibrido:

Usare le Exception per i disastri tecnici (connessione DB persa, query SQL malformata). Questi sono errori che non dovrebbero succedere e che meritano un rollBack().


Usare i Result Types (o array strutturati) per la logica di business. Se un utente prova a ordinare 10 pezzi ma ne hai solo 5, non è un'eccezione del sistema, è un caso previsto.Questo rende l'API molto più prevedibile e facile da debuggare per chi consuma il JSON nel frontend. Esempoio di Result Type: 

public function updateGiacenza(...): array {
    if ($giacenza < $richiesta) {
        return ['success' => false, 'error' => 'Insufficient stock'];
    }
    // ... logica ...
    return ['success' => true, 'data' => $nuovaGiacenza];
}

*/

namespace App\Core\Http;

use App\Core\Utils\Testing\Logger;

class Api
{

    /**
     * Decodifica la richiesta in json ritornando un array associativo
     */
    public function getRequest(): array
    {
        $json = file_get_contents('php://input');
        return json_decode($json, true);
    }

    /**
     * Invia risposta JSON e termina lo script
     */
    public function response($code, $message, ?Logger $Logger = null)
    {
        if ($Logger) {
            $Logger->response($code, $message);
        }

        http_response_code($code);

        if ($code === 200) {
            echo json_encode($message);
        } else {
            echo json_encode(['errore' => $message]);
        }

        exit;
    }
}
