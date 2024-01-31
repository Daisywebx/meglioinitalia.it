<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php';

use App\Helpers\AldClConfigHandler as Cnf;

$cnf = new Cnf; // Istanza della classe Cnf per la gestione dei file di configurazione

$configFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\config.php';
$layoutFilePath = $_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\layout.php';

$cnf->php_Alder_loadConfigFile($configFilePath);

// Valori di configurazione generale
$recaptchaPublicKey =  $cnf->php_Alder_getConfigValue("recaptcha_public_key");
$domain = $cnf->php_Alder_getConfigValue('vCDSN');
$modHttps = $cnf->php_Alder_getConfigValue('ModHttpsAttivo');
$protocol = ($modHttps == 'True') ? 'https://www.' : 'http://www.';

// Valori di configurazione layout
$cnf->php_Alder_loadConfigFile($layoutFilePath);
$logo = $cnf->php_Alder_getConfigValue('HeaderLogoMail');

$linkLogo = $protocol . $domain . '/Pagine/Sfondi/' . $logo;
?>

<!DOCTYPE html>
<!--[if lt IE 7]>      <html class="no-js lt-ie9 lt-ie8 lt-ie7"> <![endif]-->
<!--[if IE 7]>         <html class="no-js lt-ie9 lt-ie8"> <![endif]-->
<!--[if IE 8]>         <html class="no-js lt-ie9"> <![endif]-->
<!--[if gt IE 8]>      <html class="no-js"> <!--<![endif]-->
<html>

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <title></title>
    <meta name="description" content="">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="../assets/style.css">
</head>

<body style="background: #0e5c77">

    <!--[if lt IE 7]>
        <p class="browsehappy">You are using an <strong>outdated</strong> browser. Please <a href="#">upgrade your browser</a> to improve your experience.</p>
    <![endif]-->

    <?php
    $selector = $_GET['selector'];
    $validator = $_GET['validator'];
    $error = $_GET['error'];

    if (empty($selector) || empty($validator)) {
    ?>
        <div style="width: 90%;  margin: 0;position: absolute;  top: 50%;  left: 50%;  transform: translate(-50%, -50%);  padding: 20px; background: #ffffff;border: 1px solid transparent; border-radius: 10px;">
            <h2 style="padding-bottom: 30px; margin:0 auto; width: fit-content; color: red; font-weight: bold">Errore</h2>
            <p style="width: fit-content;margin: 0 auto; font-size: 18px; text-align: center;" for="">Errore nella validazione della richiesta, prova ad effettuarne una nuova.</p>
        </div>
        <?php

    } else {
        // Verifico che i valori siano esadecimali per evitare che si giochi con l'url e con i token in esso
        if (ctype_xdigit($selector) !== false && ctype_xdigit($validator) !== false) {
            $errMessage = "";
            if (isset($error)) {
                if ($error == "pwdnotvalid")
                    $errMessage = "Errore: la password inserita non rispetta il formato richiesto";
                else if ($error == "pwdempty")
                    $errMessage = "Errore: password non valida";
                else if ($error == "pwdnotsame")
                    $errMessage = "Errore: le due password non corrispondono";
                else if ($error == "generic")
                    $errMessage = "Errore: c'è stato un problema durante la richiesta";
            }
        ?>
            <div style="width:100%; text-align: center; margin-top: 50px; margin-bottom: 50px;">
                <img src="<?= $linkLogo ?>" style="width:70%; max-width: 400px">
            </div>

            <form class="needs-validation" id="resetpwdform" action="reset-password.php" method="POST" novalidate style="width: 90%; margin:0; position: absolute; top:50%; left: 50%; transform: translate(-50%, -50%); padding: 20px; padding-bottom: 40px; padding-top: 30px; background: #ffffff; border: 1px solid transparent; border-radius: 10px;">
                <h3 style="padding-bottom: 30px; margin:0 auto; width: fit-content;">Recupero password</h3>
                <p style="width: fit-content; margin: 0 auto; font-size: 18px; text-align: center; color: red; padding-bottom:30px;" id="errMsg"></p>

                <div class="mb-3">
                    <label for="password" class="form-label">Nuova password</label>
                    <input type="password" class="form-control" id="newPassword" name="newPassword" placeholder="Inserisci una nuova password..." autocomplete="off" required>
                    <div id="invalid-feedback-newPwd" class="invalid-feedback">
                        Password non valida,
                        <p> La password deve essere di 8 caratteri o più e deve contenere:</p>
                        <p>Almeno una lettera minuscola</p>
                        <p>Almeno una lettera maiuscola</p>
                        <p>Almeno un numero</p>
                        <p>Almeno un carattere speciale tra </br>!@#$%^&*()\-__+. </p>
                    </div>
                </div>
                <div class="mb-3">
                    <label for="password-repeat" class="form-label">Conferma password</label>
                    <input type="password" class="form-control" id="newPasswordRepeat" name="newPasswordRepeat" placeholder="Ripeti la nuova password..." autocomplete="off" required>
                    <div id="invalid-feedback-newPwdRepeat" class="invalid-feedback">
                        Le password devono essere uguali
                    </div>
                </div>

                <button type="submit" class="btn btn-dark" style="width: 100%; margin-top: 30px; height:50px">Resetta la password</button>

                <input type="hidden" name="reset-password-submit" id="reset-password-submit" value="form-hidden">
                <input type="hidden" name="selector" value="<?= $selector; ?>">
                <input type="hidden" name="validator" value="<?= $validator; ?>">
            </form>
    <?php
        }
    }
    ?>

    <script type="text/javascript">
        // Variabile condivisibile anche in file esterni
        let client_key = "<?= $recaptchaPublicKey ?>";
    </script>
    <script src="https://www.google.com/recaptcha/api.js?render=<?= $recaptchaPublicKey ?>"></script>

    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.5.1/jquery.min.js"></script>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-0evHe/X+R7YkIZDRvuzKMRqM+OrBnVFBL6DOitfPri4tjfHxaWutUpFmBp4vmVor" crossorigin="anonymous">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/js/bootstrap.bundle.min.js" integrity="sha384-pprn3073KE6tl6bjs2QrFaJGz5/SUsLqktiwsUTF55Jfv3qYSDhgCecCxMW52nD2" crossorigin="anonymous"></script>

    <script src="validators.js"></script>
    <script src="validate.js"></script>

    <script>
        let errMsg = "<?= $errMessage; ?>";

        if (errMsg != "") {
            $("#errMsg").html(errMsg);
            $("#errMsg").show();

            setTimeout(() => {
                $("#errMsg").hide();
                $("#errMsg").empty();
            }, 7000);
        }
    </script>
</body>

</html>


<!-- 
    https://meglioinitalia.it/appmeglioinitalia/forgottenpwd/create-new-password.php?validator=123&selector=456&newpwd=empty 
-->