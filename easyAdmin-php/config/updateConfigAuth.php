<?php

/* 
Pagina che si apre al momento della prima creazione del file di configurazione

Last edit: Silvia 20/08/2024
*/

use App\Core\Config\ConfigHandler;

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/bootstrap.php';
require_once PATH_SYS_FILE . "dashboard/dashboard_init.php";

$f = (isset($_GET["f"])) ? $_GET["f"] : "cnfSito";
$back = (isset($_GET["back"])) ? $_GET["back"] : "%2Feasyadmin%2Fconfig%2Fcnfsitomod%2Easp";

$Cnf = ConfigHandler::getInstance();

if (isset($Cnf->configFiles[$f]) && !empty($Cnf->configFiles[$f])) {
    header("Location: /easyAdmin-php/config/updateConfig.php?f=" . $f . "&back=" . $back);
    die;
}

?>
<!doctype html>
<html lang="it">

<head>
    <title>Auth Configurazione</title>
    <!-- Required meta tags -->
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no" />

    <!-- Bootstrap icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.9.1/font/bootstrap-icons.css">

    <!-- Bootstrap CSS v5.2.1 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet"
        integrity="sha384-T3c6CoIi6uLrA9TneNEoa7RxnatzjcDSCmG1MXxSR1GAsXEV/Dwwykc2MPK8M2HN" crossorigin="anonymous" />
</head>

<body>
    <header>
        <!-- place navbar here -->
        <nav class="navbar navbar-expand-sm navbar-light bg-light">
            <div class="container">
                <img id="header-logo" src="/pagine/sfondi/LogoTop.png" style="height:56px;" class="img-fluid"
                    alt="Aldersoft Web Design">
            </div>
        </nav>
    </header>

    <main>
        <div class="container mt-5">
            <h2>Creazione file di configurazione</h2>
            <p>Questa pagina appare alla <b>prima</b> inizializzazione dei file di configurazione php.
                Inserisci i dati della connessione al db per poter procedere con la creazione del file</p>
            <br>
            <form action="updateConfig.php?f=<?= $f ?>&back=<?= $back ?>" method="post">
                <div class="mb-3">
                    <label for="dbname" class="form-label">Nome del DB</label>
                    <input type="dbname" class="form-control" id="dbname" name="dbname" required>
                </div>
                <div class="mb-3">
                    <label for="numcontratto" class="form-label">Numero del contratto</label>
                    <input type="numcontratto" class="form-control" id="numcontratto" name="numcontratto" required>
                </div>

                <input type="hidden" value="1" name="init">
                <input type="hidden" value="<?= $f ?>" name="f">
                <input type="hidden" value="<?= $back ?>" name="back">

                <button type="submit" class="btn btn-primary mt-4">Aggiorna file</button>
            </form>
        </div>
    </main>

    <footer>
        <!-- place footer here -->
    </footer>

    <!-- Bootstrap JavaScript Libraries -->
    <script src="https://cdn.jsdelivr.net/npm/@popperjs/core@2.11.8/dist/umd/popper.min.js"
        integrity="sha384-I7E8VVD/ismYTF4hNIPjVp/Zjvgyol6VFvRkX/vR+Vc4jQkC+hVqc2pM8ODewa9r"
        crossorigin="anonymous"></script>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.min.js"
        integrity="sha384-BBtl+eGJRgqQAUMxJ7pMwbEyER4l1g+O15P+16Ep7Q9Q+zqX6gSbd85u4mG4QzX+"
        crossorigin="anonymous"></script>

    <script>
        const togglePassword = document.querySelector("#togglePassword");
        const password = document.querySelector("#password");

        togglePassword.addEventListener("click", function() {

            // toggle the type attribute
            const type = password.getAttribute("type") === "password" ? "text" : "password";
            password.setAttribute("type", type);
            // toggle the eye icon
            this.classList.toggle('bi-eye-slash-fill');
            this.classList.toggle('bi-eye-fill');
        });
    </script>
</body>

</html>