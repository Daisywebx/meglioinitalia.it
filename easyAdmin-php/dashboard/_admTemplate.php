<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
// IMPOSTAZIONI DASHBOARD X ADMIN
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

use App\Core\Db\DatabaseManager;

//echo $Cnf->get('vCDSN', 'pippo.com'); // direttamente da cnfSito.php

//INIZIALIZZAZIONE DB PRINCIPALE
// METODO 1 - Restituisce oggetto DbPdo (wrapper)
$Db = DatabaseManager::getInstance(); // Default = principale

// METODO 2 - Restituisce PDO vero e proprio
// consigliato per script generati da AI
try {
    $db = DatabaseManager::getInstance();  // restituisce un oggetto DbPdo (wrapper)
    $pdo = $db->getPdo();   //restituisce l’oggetto PDO nativo.
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['error' => 'DB connection error']);
    exit;
}

// TEMPLATE - start
require_once PATH_TEMPLATE . 'inc/AdmTplStart.php';
?>
<!-- INIZIO CONTENUTO -->
<div class="container">
    <?php

    //echo basename($_SERVER['PHP_SELF']).PHP_EOL;
    //echo dirname(basename($_SERVER['PHP_SELF'])).PHP_EOL;
    //echo pathinfo(basename($_SERVER['PHP_SELF'])).PHP_EOL;
    $sql = "SELECT * FROM anagrafica WHERE AnagraficaID = :id";
    $utente = $Db->getDbRow($sql, ['id' => 2]); // metodo del wrapper

    echo '<pre>';
    print_r($utente);
    echo '</pre>';

    // Oppure, se la variabile contiene un array associativo, accedi ai singoli valori
    echo 'Nome: ' . $utente['Nome'] . '<br>';
    echo 'Cognome: ' . $utente['Cognome'] . '<br>';

    // Per dump completo
    var_dump($utente);


    $sql = "SELECT Cognome, Nome FROM Anagrafica ORDER BY Cognome";
    $result = $Db->get($sql);



    $Db->closeDbPdo();

    ?>
    ....
</div>
<!-- FINE CONTENUTO -->
<?php
// TEMPLATE - end
require_once PATH_TEMPLATE . 'inc/AdmTplEnd-1.php';
require_once PATH_TEMPLATE . 'inc/AdmTplEnd-2.php';
?>