<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Utility", "AldClDb");
$autoloader->ClassLoader("Utility", "AldClMail");

$Db = new AldClDb($conn);
$Mail = new AldClMail;

if (isset($_POST['username'])) {

    $username = $_POST['username'];
    $userEmail = "";

    // Riferimento per invio mail, se non esiste una mail esco e non procedo con le altre operazioni in quanto non posso inviare il link per il recupero
    $query = "SELECT Email FROM anagrafica WHERE BINARY(Login) = '$username'";
    $data = $Db->php_Alder_getDbData($query);

    /*
    Versione protetta:
    $query = "SELECT Email FROM anagrafica WHERE BINARY(Login) = ?";
    $data = $Db->php_Alder_getDbData_Protected($query, [$username])[0];
    */

    if (!isset($data)) {
        echo "false";
        exit();
    } else $userEmail = $data["Email"];


    // Rimozione vecchio token di rimozione password
    $query = "DELETE FROM pwdreset WHERE pwdResetUser = '$username'";


    if ($Db->php_Alder_setDbData($query) == "false") {
        echo "C'è stato un errore.";
        exit();
    }

    $selector = bin2hex(random_bytes(8));
    $token = random_bytes(32);

    $url =  'https://www.meglioinitalia.it/easyUp/forgottenpwd-php/create-new-password.php?selector=' . $selector . '&validator=' . bin2hex($token);
    //$url = 'www.meglioinitalia.it/appMeglioinitalia/forgottenpwd/create-new-password.php?selector=' . $selector . '&validator=' . bin2hex($token);

    $expires = date('U') + 1800;
    $hashedToken = password_hash($token, PASSWORD_DEFAULT);

    // Inserimento nuovo token di rimozione password
    $query = "INSERT INTO pwdreset (pwdResetUser, pwdResetSelector, pwdResetToken, pwdResetExpires) VALUES ('$username', '$selector', '$hashedToken', '$expires')";

    if ($Db->php_Alder_setDbData($query) == "false") {
        echo "Oops, c'è stato un errore.";
        exit();
    }

    // Invio email
    $message = '<p>Abbiamo ricevuto una richiesta di recupero password.</br> Qua sotto troverai il link per il reset, se non hai effettuato tu la richiesta puoi ignorare questa mail.</p></br>';
    $message .= '<a href="' . $url . '">Clicca qui per resettare</a></p>';

    echo $userEmail;

    if ($Mail->php_Alder_MailSend(
        $userEmail,
        "Aldersoft Web Design - MEGLIOINITALIA.IT - Credenziali di accesso all'App",
        'info@aldersoft.com',
        'noreply@meglioinitalia.it',
        $message
    ) == true) echo 'true';
    else echo "sheisse6";
    //Prendo la risposta dall'app e notifico l'utente che una mail è stata inviata

} else echo "false";

$Db->php_Alder_closeConnection();
