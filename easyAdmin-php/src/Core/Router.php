<?php

namespace App\Core;

/**
 * Classe Router - non utilizzata al momento, una possibile gestione è all'interno della cartella easyAdmin-php/routing-test
 * Gestisce il routing dell'applicazione con supporto a Middleware, 
 * Dependency Injection e Caching.
 */

class Router
{
    /** @var array Mappa delle rotte registrate */
    protected array $routes = [];

    /** @var string Percorso assoluto al file di cache */
    protected string $cacheFile;

    /** @var array Mappa degli alias per i Middleware */
    protected array $middlewareMap = [
        'auth' => \App\Middlewares\AuthMiddleware::class,
    ];

    /**
     * @param Container $container Istanza del DIC per risolvere i Controller
     * @param bool $useCache Se vero, tenta di caricare le rotte dalla cache
     */
    public function __construct(protected Container $container, protected bool $useCache = true)
    {
        // Dichiarazione e inizializzazione del percorso cache
        $this->cacheFile = __DIR__ . '/../../storage/cache/routes.php';

        if ($this->useCache && file_exists($this->cacheFile)) {
            $this->routes = require $this->cacheFile;
        }
    }

    /**
     * Registra una rotta nel sistema.
     * * @param string $method GET, POST, etc.
     * @param string $uri Percorso (es. /prodotti o /prodotto/{id})
     * @param string $handler Formato "Controller@Metodo"
     * @param array $middlewares Array di chiavi (es. ['auth'])
     */
    public function add(string $method, string $uri, string $handler, array $middlewares = []): void
    {
        // Se la cache è attiva e il file esiste, saltiamo la registrazione manuale
        // perché le rotte sono già state caricate nel costruttore.
        if ($this->useCache && file_exists($this->cacheFile)) {
            return;
        }

        // Converte i parametri dinamici {slug} in gruppi catturabili Regex
        $routeRegex = preg_replace('/\{[a-zA-Z]+\}/', '([a-zA-Z0-9_-]+)', $uri);

        $this->routes[strtoupper($method)][$routeRegex] = [
            'handler' => $handler,
            'middlewares' => $middlewares
        ];
    }

    /**
     * Salva l'array delle rotte correnti su un file fisico.
     * Utilizza var_export per generare codice PHP valido e performante.
     */
    public function saveCache(): void
    {
        if (!$this->useCache) {
            return;
        }

        // Assicurati che la cartella esista
        $dir = dirname($this->cacheFile);
        if (!is_dir($dir)) {
            mkdir($dir, 0755, true);
        }

        $content = "<?php\n\n// File generato automaticamente - " . date('Y-m-d H:i:s') . "\n";
        $content .= "return " . var_export($this->routes, true) . ";";

        file_put_contents($this->cacheFile, $content);
    }

    /**
     * Cerca una corrispondenza per la richiesta ed esegue la catena.
     */
    public function dispatch(string $uri, string $method)
    {
        $method = strtoupper($method);
        
        if (isset($this->routes[$method])) {
            foreach ($this->routes[$method] as $route => $config) {
                if (preg_match('#^' . $route . '$#', $uri, $matches)) {
                    array_shift($matches); // Rimuove il match completo
                    return $this->runMiddlewareChain($config['middlewares'], $config['handler'], $matches);
                }
            }
        }

        throw new \Exception("Pagina non trovata", 404);
    }

    /**
     * Implementa il pattern "Onion" per i middleware.
     */
    protected function runMiddlewareChain(array $middlewares, string $handler, array $params)
    {
        // L'ultimo elemento della catena è l'esecuzione del Controller
        $next = function () use ($handler, $params) {
            [$controller, $method] = explode('@', $handler);
            $controllerClass = "App\\Controllers\\" . $controller;

            // Il Container risolve il Controller e le sue dipendenze
            $instance = $this->container->get($controllerClass);

            return call_user_func_array([$instance, $method], $params);
        };

        // Avvolge l'azione nei middleware (dall'ultimo al primo)
        foreach (array_reverse($middlewares) as $mKey) {
            if (isset($this->middlewareMap[$mKey])) {
                $mClass = $this->middlewareMap[$mKey];
                $next = function () use ($mClass, $next) {
                    return (new $mClass())->handle($next);
                };
            }
        }

        return $next();
    }
}
