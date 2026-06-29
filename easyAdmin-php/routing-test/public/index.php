<?php

use App\Core\Container;
use App\Core\Router;

// 1. Caricamento del bootstrap
// Usiamo __DIR__ per sicurezza sui percorsi relativi
require_once __DIR__ . '/../bootstrap.php';

session_start();

// 2. Inizializzazione Core
$container = new Container();
// Passiamo 'false' per rigenerare le rotte in sviluppo
$router = new Router($container, false);

// 3. Gestione Cache Rotte
if (!file_exists(__DIR__ . '/../storage/cache/routes.php')) {
    require_once __DIR__ . '/../routes/web.php';
    $router->saveCache();
}

try {
    // 4. Recupero e Pulizia dell'URI
    $uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

    /**
     * IMPORTANTE: Rimuoviamo il prefisso della sottocartella.
     * Se l'utente chiama /easyAdmin-php/prodotti, il router deve vedere solo /prodotti
     */
    $basePath = '/easyAdmin-php';

    // Rimuoviamo il basepath dall'inizio dell'URI se presente
    if (strpos($uri, $basePath) === 0) {
        $uri = substr($uri, strlen($basePath));
    }

    // Pulizia ulteriore per gestire la sottocartella 'public' se esposta
    if (strpos($uri, '/public') === 0) {
        $uri = substr($uri, 7);
    }

    // Assicuriamoci che l'URI inizi sempre con / e non sia vuoto
    $uri = '/' . ltrim($uri, '/');

    // 5. Dispatch della rotta corretta
    $router->dispatch($uri, $_SERVER['REQUEST_METHOD']);
} catch (\Exception $e) {
    // Gestione errori (es. 404)
    http_response_code($e->getCode() ?: 500);
    echo "Spiacenti, si è verificato un errore: " . $e->getMessage();
}
