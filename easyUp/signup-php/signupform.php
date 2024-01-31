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
  <meta charset="utf-8" />
  <meta http-equiv="X-UA-Compatible" content="IE=edge" />
  <title></title>
  <meta name="description" content="" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <link rel="stylesheet" href="../assets/style.css" />
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.9.1/font/bootstrap-icons.css">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-0evHe/X+R7YkIZDRvuzKMRqM+OrBnVFBL6DOitfPri4tjfHxaWutUpFmBp4vmVor" crossorigin="anonymous">
</head>

<body style="background: #0e5c77">

  <?php
  $error = $_GET['error'];
  ?>
  <!--[if lt IE 7]>
      <p class="browsehappy">
        You are using an <strong>outdated</strong> browser. Please
        <a href="#">upgrade your browser</a> to improve your experience.
      </p>
    <![endif]-->
  <div style="height: 90vh">

    <?php
    $errMessage = "";
    if (isset($error)) {
      if ($error == "fielderr")
        $errMessage = "Errore: ricontrolla i valori inseriti";
      else if ($error == "pwdempty")
        $errMessage = "Errore: password non valida";
      else if ($error == "pwdnotsame")
        $errMessage = "Errore: le due password non corrispondono";
      else if ($error == "pwdnotvalid")
        $errMessage = "Errore: formato della password non accettato";
      else if ($error == "generic")
        $errMessage = "Errore: c'è stato un problema durante la richiesta, ricontrolla i dati e riprova";
    }
    ?>

    <form class="needs-validation" id="signupform" action="signup.php?action=sendReq" method="POST" novalidate style="
          width: 90%;
          margin: 0;
          position: absolute;
          top: 50%;
          left: 50%;
          transform: translate(-50%, -50%);
        ">
      <div style="width: 100%; text-align: center; margin-bottom: 10px">
        <img src="<?= $linkLogo ?>" style="width: 70%; max-width: 400px" />


      </div>
      <div style="          
          padding: 20px;
          padding-top: 10px;
          background: #ffffff;
          border: 1px solid transparent;
          border-radius: 10px;
          height: 75vh;
          overflow: scroll;">
        <h2 style="margin: 0 auto; width: fit-content;">Registrazione</h2>
        <p style="
            width: fit-content;
            margin: 0 auto;
            font-size: 18px;
            text-align: center;
            color: red;
            padding-bottom: 30px;
          " id="errMsg"></p>

        <!-- CREDENZIALI -->
        <h5 style="
            padding-bottom: 5px;
            margin-left: 0;
            width: fit-content;
          ">
          Scegli le tue credenziali
        </h5>
        <div class="mb-3">
          <label for="username" class="form-label">Nome utente</label>
          <input onkeyup="checkAvailability()" type="text" class="form-control" id="username" name="username" placeholder="Inserisci il tuo nome utente..." autocomplete="off" required />
          <span id="user-availability-status">
          </span>
          <div style="text-align: center; margin-top: 20px">
            <img style="height: 20px; display: none" src="./assets/img/LoaderIcon.gif" id="loaderIcon" />
            <span id="user-availability-status"></span>
          </div>
        </div>
        <div class="mb-3">
          <label for="password" class="form-label">Password</label>
          <div class="input-group mb-3">
            <input onkeyup="checkPwd()" type="password" class="form-control" id="password" name="password" placeholder="Inserisci una password..." autocomplete="off" required>
            <span class="input-group-text">
              <i class="bi bi-eye-slash-fill" id="togglePassword" style="cursor: pointer"></i>
            </span>
          </div>
          <!--           <div id="invalid-feedback-password" class="invalid-feedback">
            Password non valida,
            <p> La password deve essere di 8 caratteri o più e deve contenere:</p>
            <p>Almeno una lettera minuscola</p>
            <p>Almeno una lettera maiuscola</p>
            <p>Almeno un numero</p>
            <p>Almeno un carattere speciale tra </br>!@#$%^&*()\-__+. </p>
          </div> -->
          <div class="alert alert-danger invalid-feedback" id="invalid-feedback-password" role="alert" style="margin-top: 15px">
            <h5 class="alert-heading">Password non valida</h5>
            <hr>
            <p>La password deve essere di 8 caratteri o più e deve contenere:</p>
            <ul class="list-group" style="padding-left: 15px;">
              <li class="">Almeno una lettera minuscola</li>
              <li class="">Almeno una lettera maiuscola</li>
              <li class="">Almeno un numero</li>
              <li class="">Almeno un carattere speciale tra ! @ # $ % ^ & * ( ) \ - _ . + </li>
            </ul>

          </div>
        </div>
        <div class=" mb-3">
          <label for="passwordRepeat" class="form-label">Conferma password</label>
          <input onkeyup="checkPwd()" type="password" class="form-control" id="passwordRepeat" name="passwordRepeat" placeholder="Ripeti la password..." autocomplete="off" required />
          <div id="invalid-feedback-passwordRepeat" class="invalid-feedback">
            Le password devono essere uguali
          </div>
        </div>

        <!-- INFO PERSONALI -->
        <h5 style="
            padding-bottom: 5px;
            margin-left: 0;
            width: fit-content;
            padding-top: 40px;
          ">
          Informazioni personali
        </h5>

        <div class="mb-3">
          <label for="nome" class="form-label">Nome</label>
          <input type="text" class="form-control" id="nome" name="nome" placeholder="Inserisci il tuo nome..." autocomplete="off" required />
          <div id="invalid-feedback-nome" class="invalid-feedback">Nome non valido</div>
        </div>
        <div class="mb-3">
          <label for="cognome" class="form-label">Cognome non valido</label>
          <input type="text" class="form-control" id="cognome" name="cognome" placeholder="Inserisci il tuo cognome..." autocomplete="off" required />
          <div id="invalid-feedback-cognome" class="invalid-feedback">
            Cognome non valido
          </div>
        </div>
        <div class="mb-3">
          <label for="password-repeat" class="form-label">Email</label>
          <input type="email" class="form-control" id="email" name="email" placeholder="Inserisci la tua mail..." autocomplete="off" required />
          <div id="invalid-feedback-email" class="invalid-feedback">
            Email non valida
          </div>
        </div>
        <div class="mb-3">
          <label for="nazione" class="form-label">Nazione</label>
          <input type="text" class="form-control" id="nazione" name="nazione" placeholder="Inserisci la tua nazione di nascita..." autocomplete="off" required />
          <div id="invalid-feedback-nazione" class="invalid-feedback">
            Nazione non valida
          </div>
        </div>
        <div class="mb-3">
          <label for="comune" class="form-label">Comune</label>
          <input type="text" class="form-control" id="comune" name="comune" placeholder="Inserisci il tuo comune di nascita..." autocomplete="off" required />
          <div id="invalid-feedback-comune" class="invalid-feedback">
            Comune non valido
          </div>
        </div>
        <div class="mb-3">
          <label for="provincia" class="form-label">Provincia</label>
          <input type="text" class="form-control" id="provincia" name="provincia" placeholder="Inserisci la tua provincia di nascita..." autocomplete="off" required />
          <div id="invalid-feedback-provincia" class="invalid-feedback">
            Provincia non valida
          </div>
        </div>
        <div class="mb-3">
          <label for="cellulare" class="form-label">Cellulare</label>
          <input type="text" class="form-control" id="cellulare" name="cellulare" placeholder="Inserisci il tuo numero di cellulare..." autocomplete="off" required />
          <div id="invalid-feedback-cellulare" class="invalid-feedback">
            Numero di cellulare non valido
          </div>
        </div>

        <!-- INFO AZIENDA -->

        <h5 style="
            padding-bottom: 5px;
            margin-left: 0;
            width: fit-content;
            padding-top: 40px;
          ">
          Informazioni sull'azienda
        </h5>

        <div class="mb-3">
          <label for="azienda" class="form-label">Nome dell'azienda</label>
          <input type="azienda" class="form-control" id="azienda" name="azienda" placeholder="Inserisci il nome della tua azienda..." autocomplete="off" required />
          <div id="invalid-feedback-azienda" class="invalid-feedback">
            Nome azienda non valido
          </div>
        </div>
        <div class="mb-3">
          <label for="sitoWeb" class="form-label">Sito web</label>
          <input type="text" class="form-control" id="sitoWeb" name="sitoWeb" placeholder="Inserisci il sito web dell'azienda..." autocomplete="off" required />
          <div id="invalid-feedback-sitoWeb" class="invalid-feedback">
            Sito web non valido
          </div>
        </div>
        <div class="mb-3">
          <label for="settore" class="form-label">Settore</label>
          <input type="text" class="form-control" id="settore" name="settore" placeholder="Inserisci il settore..." autocomplete="off" required />
          <div id="invalid-feedback-settore" class="invalid-feedback">
            Settore non valido
          </div>
        </div>
        <div class="mb-3">
          <label for="note" class="form-label">Note aggiuntive</label>
          <textarea class="form-control" id="note" name="note" placeholder="Note aggiuntive..." autocomplete="off"></textarea>
          <div id="invalid-feedback-note" class="invalid-feedback">
            Note non valide
          </div>
        </div>
        <input type="hidden" name="reset-password-submit" id="reset-password-submit" value="form-hidden" />

        <button type="submit" class="btn btn-dark" style="width: 100%; margin-top: 30px; height: 50px">
          Registrati
        </button>
      </div>
    </form>
  </div>
  <script type="text/javascript">
    // Variabile condivisibile anche in file esterni
    let client_key = "<?= $recaptchaPublicKey ?>";
    console.log(client_key);
  </script>
  <script src="https://www.google.com/recaptcha/api.js?render=<?= $recaptchaPublicKey ?>"></script>
  <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.5.1/jquery.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/js/bootstrap.bundle.min.js" integrity="sha384-pprn3073KE6tl6bjs2QrFaJGz5/SUsLqktiwsUTF55Jfv3qYSDhgCecCxMW52nD2" crossorigin="anonymous"></script>

  <script src="validators.js"></script>
  <script src="validate.js"></script>
  <script src="liveSearch.js"></script>

  <script>
    const togglePassword = document.querySelector("#togglePassword");
    const password = document.querySelector("#password");
    const passwordRepeat = document.querySelector("#passwordRepeat");

    togglePassword.addEventListener("click", function() {

      // toggle the type attribute
      const type = password.getAttribute("type") === "password" ? "text" : "password";
      password.setAttribute("type", type);
      passwordRepeat.setAttribute("type", type);
      // toggle the eye icon
      this.classList.toggle('bi-eye-slash-fill');
      this.classList.toggle('bi-eye-fill');
    });

    // Gestione messaggi di errore di ritorno
    let errMsg = "<?php echo $errMessage; ?>";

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