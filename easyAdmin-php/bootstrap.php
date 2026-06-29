<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

header('Content-Type: text/html; charset=utf-8');
date_default_timezone_set('Europe/Rome');

ini_set('sendmail_from', 'notifiche@aldersoft.com'); // Impostazione costanti php.ini

require_once $_SERVER['DOCUMENT_ROOT'] . '/vendor/autoload.php';

use App\Core\Config\ConfigHandler;
use App\Core\Http\Cookie;
use App\Core\Db\DatabaseManager;

// Definisci una base comune per non ripeterti
define('DS', DIRECTORY_SEPARATOR);
$basePath = rtrim($_SERVER['DOCUMENT_ROOT'], DS) . DS;

define('PATH_SYS_FILE',    $basePath . 'easyAdmin-php' . DS);
define('PATH_CONFIG_FILE', $basePath . 'easyUp' . DS . 'config' . DS);
define('PATH_TEMPLATE',    $basePath . 'easyAdmin-php' . DS . 'dashboard' . DS); 
define('PATH_PUB_TEMPLATE', $basePath . 'pagine-php' . DS);

require_once PATH_SYS_FILE . 'function/html.php';
require_once PATH_SYS_FILE . 'function/linkbuilder.php';
require_once PATH_SYS_FILE . 'cookieSession.php';

$Cnf = ConfigHandler::getInstance(); // Prima inizializzazione della classe di configurazione e dei relativi file, che se non esistono verranno creati come template vuoti. Tutte le variabili di configurazione possono essere prese tramite classe, che di default prende da cnfSito oppure dal file di configurazione definito come terzo argomento del metodo. Es:
// echo $Cnf->get('vCDSN', 'pippo.com'); // direttamente da cnfSito.php
// echo $Cnf->get('HeaderLogoMail', 'logotop.png', cnfFileName: 'cnfLayout'); // da cnfLayout.php
$Cookie = Cookie::getInstance();

// DB
/* Inizializzazione della connessione principale, per usarla: */
DatabaseManager::addConnection(
    'main',
    $Cnf->get('AccessoDB', ''),
    $Cnf->get('Ccontratto', '0'),
    true
);

DatabaseManager::addConnection('fivemiles', "fivemiles", 1);
// $Db = DatabaseManager::getInstance();
// $Db2 = DatabaseManager::getInstance('fivemiles'); */

require_once PATH_SYS_FILE . 'config/cnfBasics.php'; // Sessione attiva
//require_once $pathSysfile . 'function/fncLayout.php'; // Funzioni generali

// Pagina attiva
$activePage = $_SERVER['PHP_SELF'];

$backPage = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
if (isset($_SERVER['QUERY_STRING']) && $_SERVER['QUERY_STRING'] != '') {
    $backPage .= '?' . $_SERVER['QUERY_STRING'];
}
