<?php
require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php');
require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\dbConn.php');

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Helpers", "AldClConfigHandler");

$config = new AldClConfigHandler($conn); // Istanza della classe Cnf per la gestione dei file di configurazione


if (isset($_POST['submit'])) {

    $chiave = $_POST['chiave'];
    $valore = $_POST['valore'];
    $moduloid = $_POST['moduloid'];
    $lang = $_POST['lang'];

    if ($chiave != "" && $valore != "" && $moduloid != "" && $lang != "") {
        $sql = "INSERT INTO cnflang (`chiave`, `valore`, `moduloID`, `Lang`) VALUES ('$chiave', '$valore', $moduloid, $lang)";
        if (mysqli_query($conn, $sql)) {
            if ($config->php_Alder_fetchConfigFromDB("cnflang", $lang))
                header("location: index.php");
        } else {
            echo "Something went wrong. Please try again later.";
        }
    } else {
        echo "Name, Class and Marks cannot be empty!";
    }
}
