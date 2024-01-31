<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';

use App\AutoLoader;

$autoloader = new AutoLoader;

$autoloader->ClassLoader("Utility", "AldClDb");
$autoloader->ClassLoader("Utility", "AldClGeneric");
$autoloader->ClassLoader("Utility", "AldClMail");

$Db = new AldClDb($conn);
$GenFunct = new AldClGeneric;
$Mail = new AldClMail;


$action = $_GET["action"];

$from = "Location: " . $_SERVER['HTTP_REFERER'];

define('PWD_REGEX', '/^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[^A-Za-z0-9]).{8,}$/');

switch ($action) {

        // Verifico se il nome utente esiste già
    case "validUserCheck":

        $userToValidate = $_POST["username"];

        $query = "SELECT * FROM anagrafica WHERE Login = '$userToValidate'";
        $data = $Db->php_Alder_getDbData($query);

        /*  
        Versione protetta:
        $query = "SELECT * FROM anagrafica WHERE Login = ?";
        $data = $Db->php_Alder_getDbData_Protected($query, [$userToValidate]); */

        if (isset($data))
            $res = ['res' => 'false', 'msg' => 'Questo nome utente è già stato utilizzato'];
        else
            $res = ['res' => 'true', 'msg' => 'Nome utente disponibile'];

        echo json_encode($res);

        break;

    case "sendReq":

        // Costruzione mail
        $message = "<p>Ciao " . $_POST['username'] . ",</p>
        <p>la tua richiesta di registrazione è andata a buon fine!</p>
        <p>Il nostro team valuterà le informazioni da te inserite e procederà ad avvisarti al momento dell'attivazione dell'account.</p>
        <p>Qui un riepilogo dei dati inseriti:</p>";



        if (!preg_match(PWD_REGEX, $_POST['password'])) {
            header($from . '?error=pwdnotvalid');
            exit();
        } else if (empty($_POST['password']) || empty($_POST['passwordRepeat'])) {
            header($from . '?error=pwdempty');
            exit();
        } else if ($_POST['password'] != $_POST['passwordRepeat']) {
            header($from . '?error=pwdnotsame');
            exit();
        }
        var_dump($message);


        foreach ($_POST as $key => $item) {
            echo $key . '</br>';
            if ($key !== 'note') {
                // Se il campo è vuoto o contiene caratteri non utf-8
                if (!$item || !preg_match('//u', $item)) {
                    //header($from . '?error=fielderr');
                    //exit();
                }
            }
            if ($key !== 'password' && $key !== 'passwordRepeat' && $key !== 'reset-password-submit') {

                if ($key == 'note' && !$item)
                    $item = 'nessuna nota';
                $message .= "<p>" . ucfirst($key) . ": " . $item . "</p>";
            }
        }

        $date = new DateTime('now', new DateTimeZone('Europe/Rome'));
        $date = $date->format('Y-m-d H:i:s');

        $hashedPwd = password_hash($_POST['password'], PASSWORD_DEFAULT); //DA REINSERIRE QUANDO IN PRODUZIONE

        $tokenLogin = bin2hex(random_bytes(8)); // Utilizzato come token per mantenere l'utente loggato



        $query =
            "INSERT into anagrafica (Login, Password, Email, Nome, Cognome, Tel1, Nazione, Citta, Provincia, SitoWeb, Azienda, Attivita, Note, DataIns, TokenLogin) 
            VALUES ('" .
            $GenFunct->php_Alder_MLGCleanText($_POST['username']) . "','" .
            //$GenFunct->php_Alder_MLGCleanText($hashedPwd), DA REINSERIRE QUANDO IN PRODUZIONE
            $hashedPwd . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['email']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['nome']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['cognome']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['cellulare']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['nazione']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['comune']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['provincia']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['sitoWeb']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['azienda']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['settore']) . "','" .
            $GenFunct->php_Alder_MLGCleanText($_POST['note']) . "','" .
            $date . "','" .
            $tokenLogin . "')";

        if ($Db->php_Alder_setDbData($query) == 'true') {

            // Invio email
            if ($Mail->php_Alder_MailSend(
                $_POST['email'],
                "Aldersoft Web Design - MEGLIOINITALIA.IT - Registrazione",
                'info@aldersoft.com',
                'noreply@meglioinitalia.it',
                $message
            ))
                header('Location: success.html');
        }
        break;
}

$Db->php_Alder_closeConnection();
