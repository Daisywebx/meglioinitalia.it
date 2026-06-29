<?php

/** @var App\Core\Router $router */

/**
 * --------------------------------------------------------------------------
 * AREA AMMINISTRATIVA (Esempio Multi-Middleware)
 * --------------------------------------------------------------------------
 */
// Supponiamo di avere un middleware 'admin' per controllare i permessi elevati
$router->add('GET', '/admin/dashboard', 'Admin\DashboardController@viewDashboard');
// $router->add('GET', '/admin/dashboard', 'Admin\DashboardController@viewDashboard', ['auth', 'admin']);


/**
 * --------------------------------------------------------------------------
 * ROTTE PUBBLICHE (Senza Middleware)
 * --------------------------------------------------------------------------
 */
//$router->add('GET', '/', 'HomeController@index');
//$router->add('GET', '/login', 'LoginController@showLoginForm');
//$router->add('POST', '/login', 'LoginController@login');
//$router->add('GET', '/logout', 'LoginController@logout');

/**
 * --------------------------------------------------------------------------
 * GESTIONE PRODOTTI (Richiede Autenticazione)
 * --------------------------------------------------------------------------
 */
// Elenco completo prodotti
//$router->add('GET', '/prodotti', 'ProdottoController@index', ['auth']);

// Dettaglio prodotto (Parametro dinamico {id})
//$router->add('GET', '/prodotto/{id}', 'ProdottoController@show', ['auth']);

// Aggiornamento giacenza (Rotta in POST)
//$router->add('POST', '/prodotto/update-giacenza', 'ProdottoController@updateGiacenza', ['auth']);

/**
 * --------------------------------------------------------------------------
 * AREA MAGAZZINO / MOVIMENTI
 * --------------------------------------------------------------------------
 */
// Visualizzazione ordini legati a un prodotto
//$router->add('GET', '/magazzino/ordini/{id}', 'ProdottoController@getProdottiInOrdine', ['auth']);

// Visualizzazione lavorazioni
//$router->add('GET', '/magazzino/lavorazioni/{id}', 'ProdottoController@getProdottiInLavorazione', ['auth']);

