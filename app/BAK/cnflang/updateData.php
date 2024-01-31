<?php
require_once($_SERVER['DOCUMENT_ROOT'] . '\easyUp\config\init.php');

include __DIR__ . '/../template/header.php'; // Importo tutto dall'header

use App\AutoLoader;

$autoloader = new AutoLoader;
$autoloader->ClassLoader("Helpers", "AldClConfigHandler");

$config = new AldClConfigHandler($conn); // Istanza della classe Cnf per la gestione dei file di configurazione

$id = $_GET["id"];

if (isset($_POST["chiave"]) && isset($_POST["valore"]) && isset($_POST["modulo"]) && isset($_POST["lang"])) {
    $chiave = $_POST['chiave'];
    $valore = $_POST['valore'];
    $moduloid = $_POST['modulo'];
    $lang = $_POST['lang'];
    $sql = "UPDATE cnflang SET `chiave`= '$chiave', `valore`= '$valore', `moduloID`= $moduloid, `Lang`= $lang  WHERE ID = " . $id;

    echo $sql;
    if (mysqli_query($conn, $sql)) {
        if ($config->php_Alder_fetchConfigFromDB("cnflang", $lang))
            header("location: index.php");
    } else {
        echo "Something went wrong. Please try again later.";
    }
}
?>

<section>
    <h1 style="text-align: center;margin: 50px 0;">Modifica il termine</h1>
    <div class="container">
        <?php

        $sql_query = "SELECT * FROM cnflang WHERE id = " . $id;

        if ($result = $conn->query($sql_query)) {

            while ($row = $result->fetch_assoc()) {
                $chiave = $row['chiave'];
                $valore = $row['valore'];
                $moduloid = $row['moduloID'];
                $lang = $row['Lang'];
        ?>
                <form action="updatedata.php?id=<?php echo $id; ?>" method="post">
                    <div class="row">
                        <div class="form-group col-lg-3">
                            <label for="">Chiave</label>
                            <input type="text" name="chiave" id="chiave" class="form-control" value="<?php echo $chiave ?>" required>
                        </div>

                        <div class="form-group col-lg-3">
                            <label for="">Valore</label>
                            <input type="text" name="valore" id="valore" class="form-control" value="<?php echo $valore ?>" required>
                        </div>

                        <div class="form-group  col-lg-2">
                            <label for="">Modulo</label>
                            <select name="modulo" id="modulo" class="form-control" required>
                                <option value="">Seleziona un modulo</option>
                                <option value="1" <?php if ($moduloid == "1") {
                                                        echo "Selected";
                                                    } ?>>Modulo 1</option>
                                <option value="2" <?php if ($moduloid == "2") {
                                                        echo "Selected";
                                                    } ?>>Modulo 2</option>
                                <option value="3" <?php if ($moduloid == "3") {
                                                        echo "Selected";
                                                    } ?>>Modulo 3</option>
                                <option value="4" <?php if ($moduloid == "4") {
                                                        echo "Selected";
                                                    } ?>>Modulo 4</option>
                                <option value="5" <?php if ($moduloid == "5") {
                                                        echo "Selected";
                                                    } ?>>Modulo 5</option>
                            </select>
                        </div>
                        <div class="form-group  col-lg-2">
                            <label for="">Lingua</label>
                            <select name="lang" id="lang" class="form-control" required>
                                <option value="">Seleziona una lingua</option>
                                <option value="1" <?php if ($lang == "1") {
                                                        echo "Selected";
                                                    } ?>>Italiano</option>
                                <option value="2" <?php if ($lang == "2") {
                                                        echo "Selected";
                                                    } ?>>Inglese</option>
                                <option value="3" <?php if ($lang == "3") {
                                                        echo "Selected";
                                                    } ?>>Francese</option>
                                <option value="4" <?php if ($lang == "4") {
                                                        echo "Selected";
                                                    } ?>>Tedesco</option>
                                <option value="5" <?php if ($lang == "5") {
                                                        echo "Selected";
                                                    } ?>>Spagnolo</option>
                                <option value="6" <?php if ($lang == "6") {
                                                        echo "Selected";
                                                    } ?>>Russo</option>
                            </select>
                        </div>

                        <div class="form-group col-lg-2" style="display: grid;align-items:  flex-end;">
                            <input type="submit" name="submit" id="submit" class="btn btn-primary" value="Aggiorna">
                        </div>
                    </div>
                </form>
        <?php
            }
        }
        ?>
    </div>
</section>
</body>

</html>