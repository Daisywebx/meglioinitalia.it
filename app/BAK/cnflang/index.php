<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php'; 
require_once $pathTemplate . '/inc/AdmTplStart.php';

$pagina_corrente = 1;
$cerca = "";
$moduloID = 1;
$Lang = 1;

if (isset($_GET['cercatermine']) && $_GET['cercatermine'] != "") $cerca = $_GET['cercatermine'];
if (isset($_GET['pag']) && $_GET['pag'] != "") $pagina_corrente = $_GET['pag'];
if (isset($_GET['moduloid']) && $_GET['moduloid'] != "") $moduloID = $_GET['moduloid'];
if (isset($_GET['lang']) && $_GET['lang'] != "") $Lang = $_GET['lang'];
?>


<section>
    <div class="container">
        <h3 style="margin: 30px 0;">Aggiunta termini</h3>

        <form action="adddata.php" method="post">
            <div class="row">
                <div class="form-group col-lg-3">
                    <label for="">Chiave</label>
                    <input type="text" name="chiave" id="chiave" class="form-control" required>
                </div>
                <div class="form-group col-lg-3">
                    <label for="">Valore</label>
                    <input type="text" name="valore" id="valore" class="form-control" required>
                </div>
                <div class="form-group  col-lg-2">
                    <label for="">Modulo</label>
                    <select name="moduloid" id="moduloid" class="form-control" required>
                        <option value="">Seleziona un modulo</option>
                        <option value="1">Modulo 1</option>
                        <option value="2">Modulo 2</option>
                        <option value="3">Modulo 3</option>
                        <option value="4">Modulo 4</option>
                        <option value="5">Modulo 5</option>
                    </select>
                </div>
                <div class="form-group  col-lg-2">
                    <label for="">Lingua</label>
                    <select name="lang" id="lang" class="form-control" required>
                        <option value="">Seleziona una lingua</option>
                        <option value="1">Italiano</option>
                        <option value="2">Inglese</option>
                        <option value="3">Francese</option>
                        <option value="4">Tedesco</option>
                        <option value="5">Spagnolo</option>
                        <option value="6">Russo</option>
                    </select>
                </div>
                <div class="form-group col-lg-2" style="display: grid;align-items: flex-end;">
                    <input type="submit" name="submit" id="submit" class="btn btn-primary" value="Aggiungi">
                </div>
            </div>
        </form>
    </div>
</section>
<section style="margin: 50px 0;">
    <div class="container" id="container">
        <h3 style="margin: 30px 0;">Filtro:</h3>
        <div style="width: 100%; text-align: end; display:flex">
            <select name="moduloid" id="moduloidFiltro" class="form-control" style="width: 200px; margin-right: 20px">
                <option value="0">Seleziona un modulo</option>
                <option value="1">Modulo 1</option>
                <option value="2">Modulo 2</option>
                <option value="3">Modulo 3</option>
                <option value="4">Modulo 4</option>
                <option value="5">Modulo 5</option>
            </select>
            <select name="lang" id="langFiltro" class="form-control" style="width: 200px; margin-right: 20px">
                <option value="0">Seleziona una lingua</option>
                <option value="1">Italiano</option>
                <option value="2">Inglese</option>
                <option value="3">Francese</option>
                <option value="4">Tedesco</option>
                <option value="5">Spagnolo</option>
                <option value="6">Russo</option>
            </select>
            <input placeholder="Cerca un termine..." value="<?= $cerca ?>" type="text" name="cercatermine" id="cercatermine" onkeyup="filtra()" class="form-control" style="width:250px; display: initial" autocomplete="off">
        </div>
        <br>
        <table class="table table-dark table-hover " id="tblLang">
            <thead>
                <tr>
                    <th scope="col">Id</th>
                    <th scope="col">Chiave</th>
                    <th scope="col">Valore</th>
                    <th scope="col">ModuloID</th>
                    <th scope="col">Lang</th>
                    <th scope="col">Edit</th>
                    <th scope="col">Delete</th>
                </tr>
            </thead>
            <tbody id="tblLangBody">
            </tbody>
        </table>
        <div id="pagination"></div>
    </div>
</section>



<?php include __DIR__ . '/../template/footer.php'; ?>

<script async defer>
    var currPage = <?php echo $pagina_corrente ?>;
    var currTermine = "<?php echo $cerca ?>";
    var moduloid = <?php echo $moduloID ?>;
    var lang = "<?php echo $Lang ?>";
</script>

<script src="../js/cerca.js" async></script>


</body>