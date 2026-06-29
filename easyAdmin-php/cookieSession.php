<?php

use App\Core\Config\ConfigHandler;
use App\Core\Http\Cookie;

$Cookie = Cookie::getInstance();
$Cnf = ConfigHandler::getInstance();

$arrValuesCookie = [];

// Verifico se il cookie non esiste
if (!isset($_COOKIE[$Cookie::USER_KEY])) {
    echo "Inizializzo il cookie";
    // Preparo i dati di default (Guest/Ospite)
    $defaultUserData = [
        'nick' => '',    // Vuoto è meglio di 'null' testuale
        'img'  => '',
        'ID'   => '0',   // '0' identifica l'utente non loggato
        'tipo' => '0',
        'cod'  => '',
        'lang' => $Cnf->get('langPred', default: '1'),
        'pdc'  => '0'
    ];

    // Imposto il cookie (scadenza 24h di default nella tua funzione set)
    $Cookie->set($Cookie::USER_KEY, $defaultUserData);
}

// Imposto la lingua predefinita se necessario
$activeLangTLD = ($Cookie->get('lang') == '1') ? "it" : $Cookie->get('lang', '1');

// Gestione immagine profilo
$iconaProfilo = '<svg width="36" height="36" viewBox="0 0 36 36" xmlns="http://www.w3.org/2000/svg">
  <!-- Sfondo bianco con bordo sottile -->
  <circle cx="18" cy="18" r="16" stroke="black" stroke-width="1" fill="white" />

  <!-- Testa -->
  <circle cx="18" cy="12" r="6" stroke="black" stroke-width="1" fill="white" />

  <!-- Corpo stilizzato -->
  <path d="M10,28 C10,22 26,22 26,28" stroke="black" stroke-width="1" fill="white"/>
</svg>';

$immagineProfilo = ($Cookie->get('img') === "") ? $iconaProfilo : $Cookie->get('img');
