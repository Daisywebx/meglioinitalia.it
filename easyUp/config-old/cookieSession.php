
<?php
session_start();

// IMPOSTAZIONI DI BASE
//setlocale(LC_MONETARY,"it_IT"); // valuta euro
date_default_timezone_set('Europe/Rome');

$activePage = basename($_SERVER['PHP_SELF'], ".php");

//********** COOKIE BASE  */
$strUser = $_COOKIE["user"];
$arrUser = explode("&", $strUser);

for ($i = 0; $i < count($arrUser); $i++) {
    $tmp = $arrUser[$i];

    if (substr($tmp, 0, 3) == "ID=") {
        setcookie("utenteID", str_replace("ID=", "", $arrUser[$i]), time() + 24 * 3600, "/"); /* expire in 24 hour */
    }
    if (substr($tmp, 0, 5) == "nick=") {
        setcookie("utenteNome", str_replace("nick=", "", $arrUser[$i]), time() + 24 * 3600, "/"); /* expire in 24 hour */
    }
    if (substr($tmp, 0, 5) == "tipo=") {
        setcookie("utenteTipo", str_replace("tipo=", "", $arrUser[$i]), time() + 24 * 3600, "/"); /* expire in 24 hour */
    }
    if (substr($tmp, 0, 4) == "cod=") {
        setcookie("utenteCod", str_replace("cod=", "", $arrUser[$i]), time() + 24 * 3600, "/"); /* expire in 24 hour */
    }
}

$cookieUtenteID = $_COOKIE["utenteID"];
$cookieUtenteNome = $_COOKIE["utenteNome"];
$cookieUtenteTipo = $_COOKIE["utenteTipo"];
$cookieUtenteCod = $_COOKIE["utenteCod"];

?> 
