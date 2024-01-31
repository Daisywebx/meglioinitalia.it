<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';
define('PWD_REGEX', '/^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[^A-Za-z0-9]).{8,}$/');

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Utility", "AldClDb");

$Db = new AldClDb($conn);



if ($_POST["reset-password-submit"] == "form-hidden") {

    $selector = $_POST["selector"];
    $validator = $_POST["validator"];
    $password = $_POST["newPassword"];
    $passwordRepeat = $_POST["newPasswordRepeat"];

    $from = "Location: create-new-password.php?selector=" . $selector . "&validator=" . $validator;

    if (!preg_match(PWD_REGEX, $password)) {
        header($from . "&error=pwdnotvalid");
        exit();
    } else if (empty($password) || empty($passwordRepeat)) {
        header($from . "&error=pwdempty");
        exit();
    } else if ($password != $passwordRepeat) {
        header($from . "&error=pwdnotsame");
        exit();
    }

    $currentDate = date("U");

    /*  
    Versione protetta:   
    // Per ragioni di sicurezza, il placeholder ? dovrebbe essere usato coi dati inseriti dall'utente e mandati al server. In questo caso per il campo pwdResetExpires non è veramente necessario
    $query = "SELECT * FROM pwdreset WHERE pwdResetSelector = ? AND pwdResetExpires >= ?";
    $data = $Db->php_Alder_getDbData_Protected($query, [$selector, $currentDate])[0]; 
    */

    $query = "SELECT * FROM pwdreset WHERE pwdResetSelector = '$selector' AND pwdResetExpires >= $currentDate";


    $data = $Db->php_Alder_getDbData($query);



    if (!isset($data)) {
        echo "sheisse";
        header($from . "&error=generic");
        exit();
    } else {
        $tokenBin = hex2bin($validator);
        $tokenCheck = password_verify($tokenBin, $data["pwdResetToken"]);

        if ($tokenCheck === false) {
            echo "sheisse2";
            header($from . "&error=generic");
            exit();
        } else if ($tokenCheck === true) {

            $tokenUser = $data['pwdResetUser'];

            /*  
            Versione protetta:   
            $query = "SELECT * FROM anagrafica WHERE BINARY(Login) = ?";
            $data = $Db->php_Alder_getDbData_Protected($query, [$tokenUser])[0];
            */

            $query = "SELECT * FROM anagrafica WHERE BINARY(Login) = '$tokenUser'";
            $data = $Db->php_Alder_getDbData($query);

            if (!isset($data)) {
                echo "sheisse3";
                header($from . "&error=generic");
                exit();
            } else {

                $query = "UPDATE anagrafica SET Password = '$newPwdHash' WHERE Login = '$tokenUser'";

                $newPwdHash = password_hash($password, PASSWORD_DEFAULT);

                if ($Db->php_Alder_setDbData($query) == "true") {

                    $query = "DELETE FROM pwdreset WHERE pwdResetUser = '$tokenUser'";

                    if ($Db->php_Alder_setDbData($query) == "true") {

                        header("Location: success.html");
                    } else {
                        echo "sheisse4";
                        header($from . "&error=generic");
                        exit();
                    }
                } else {
                    echo "sheisse5";
                    header($from . "&error=generic");
                    exit();
                }
            }
        }
    }
} else header("Location: create-new-password.php");

$Db->php_Alder_closeConnection();
