<?php

// Db config file
// Last edit: 18/07/2022

/* 
    'host' => 'localhost:3306',
    'username' => 'usrmitalia',
    'password' => 'pswmitalia.1140',
    'dbName' => 'mItalia',
    'confTable' => 'cnfgeneral',
*/

$config = require __DIR__ . "/config.php";

$host = 'localhost:3306';
$username = 'usr' . $config['AccessoDB'];
$password = 'psw' . $config['AccessoDB'] . '.' . $config['Ccontratto'];
$dbName = 'mItalia';


// Connessione al db
$conn = mysqli_connect($host, $username, $password, $dbName);

mysqli_set_charset($conn,"utf8mb4");

// Gestione errore di connessione
if ($conn->connect_errno) {
    printf("Connect failed %s\n", $conn->connect_errno);
    exit();
}