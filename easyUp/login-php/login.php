<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Utility", "AldClDb");
$autoloader->ClassLoader("Utility", "AldClCookie");

$Cookie = new AldClCookie;
$Db = new AldClDb($conn);

$username = $_POST["username"];
$password = $_POST["password"];
$rememberMe = json_decode($_POST["rememberMe"]);


$from = "Location: loginForm.php";

$query = "SELECT * FROM anagrafica WHERE BINARY(Login) = ?";

$data = $Db->php_Alder_getDbData_Protected($query, [$username])[0];

if (isset($data)) {

    $hashedPwd = $data["Password"];
    $arrValuesCookie = array();

    $arrValuesCookie['nick'] = $data['Nome'] . " " . $data['Cognome'];
    $arrValuesCookie['img'] = $data['ImmagineProfilo'];
    $arrValuesCookie['ID'] = $data['AnagraficaID'];
    $arrValuesCookie['tipo'] = $data['TipoUtente'];
    $arrValuesCookie['cod'] = $data['UserCode'];
    $arrValuesCookie['lang'] = '1'; // Temporaneo
    $arrValuesCookie['pdc'] = '1'; // Temporaneo
    $arrValuesCookie['STU'] = '0'; // Temporaneo
    $expires = 6 * 30 * 24 * 3600; // 6 mesi

    // Verifico che la password inserita e quella nel db corrispondano
    if (password_verify($password, $hashedPwd) === false)
        header($from . '?error=pwdusernotvalid');
/*     else {
        if (isset($rememberMe) && $rememberMe === true) {
            if ($Cookie->php_Alder_setNewCookie($arrValuesCookie, $expires) === false)
                die("Errore nella creazione del cookie");
            else echo "Cookie impostati";
            //echo $Cookie->php_Alder_getCookieValue();
        } else {
            $Cookie->php_Alder_removeCookie();
        }
        //header('Location: success.html');
    } */
} else {
    header($from . '?error=nouser');
}

$Db->php_Alder_closeConnection();

exit();
