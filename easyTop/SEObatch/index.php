<?php

require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php';

//$recursiveType = $_GET["recursiveType"];

$recursiveType = intval($Frm::fncVerify($_GET["recursiveType"] ?? null, 1));
$pageType = $Frm::fncVerify($_GET["pageType"] ?? null, "");
$categoriaCOD = $Frm::fncVerify($_GET["categoriaCOD"] ?? null, 0);


if ($recursiveType == 1) $nomeModulo = "easyPAGES";
if ($recursiveType == 2) $nomeModulo = "easySTORE";
if ($recursiveType == 3) $nomeModulo = "easyPORTAL";


if ($pageType == "img") $nomeModulo .= " (immagini)";

// Impostazioni Pagina
$ModuloID = 100;
$modTitolo = "easyTop";
$TitoloPagina = "SEO Batch";
$pageMetaTitle = $CDSN . " " . $etiPdc . ": " . $TitoloPagina;

require_once $pathTemplate . '/inc/AdmTplStart.php';
?>

<div class="container">
  <p style="
          font-size: 18px;
          text-align: center;
          color: white;
          border: 1px solid red;
          background: red;
          border-radius: 15px;
          padding: 10px;
          width: 500px;
          box-shadow: rgb(136 136 136) 0px 3px 10px 0px;
          display: none;
          z-index: 9;
          position: absolute;
          left: 0;
          right: 0;
          top: 10px;
          margin: auto;
        " id="errMsg">
    <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" fill="currentColor" class="bi bi-exclamation-circle-fill" viewBox="0 0 16 16" style="margin-right: 10px">
      <path d="M16 8A8 8 0 1 1 0 8a8 8 0 0 1 16 0zM8 4a.905.905 0 0 0-.9.995l.35 3.507a.552.552 0 0 0 1.1 0l.35-3.507A.905.905 0 0 0 8 4zm.002 6a1 1 0 1 0 0 2 1 1 0 0 0 0-2z" />
    </svg>Errore durante l'operazione
  </p>

  <div class="row mt-3">

    <div class="row">
      <div class="col-sm-2 text-center">
        <div title="Pagine di easyPAGES"><a href="/easyTop/SEObatch/index.php?recursiveType=1" class="btn btn-success">easyPAGES <i class="bi-lg bi-book" aria-hidden="true"></i></a></div>
        <div title="Immagini di easyPAGES"><a class="btn" href="/easyTop/SEObatch/index.php?recursiveType=1&pageType=img&categoriaCOD=0"><i class="bi-lg bi-camera text-success"></a></i></div>
      </div>
      <?
      if (isset($cnfSito["ModStore"]) && $cnfSito["ModStore"] == "True") {
      ?>
        <div class="col-sm-2 text-center">
          <div title="Schede prodotto di easySTORE"><a href="/easyTop/SEObatch/index.php?recursiveType=2" class="btn btn-danger">easySTORE <i class="bi-lg bi-shop" aria-hidden="true"></i></a></div>
          <div title="Immagini di easySTORE"><a class="btn" href="/easyTop/SEObatch/index.php?recursiveType=2&pageType=img&categoriaCOD=0"><i class="bi-lg bi-camera text-danger"></a></i></div>
        </div>
      <?
      }
      if (isset($cnfSito["ModPortale"]) && $cnfSito["ModPortale"] == "True") {
      ?>
        <div class="col-sm-2 text-center">
          <div title="Ospiti di easyPORTAL"><a href="/easyTop/SEObatch/index.php?recursiveType=3" class="btn btn-primary">easyPORTAL <i class="bi-lg bi-puzzle" aria-hidden="true"></i></a></div>
          <div title="Immagini di easyPORTAL"><a class="btn" href="/easyTop/SEObatch/index.php?recursiveType=3&pageType=img&categoriaCOD=0"><i class="bi-lg bi-camera text-primary"></a></i></div>
        </div>
      <?
      }
      if (isset($cnfSito["ModEvents"]) && $cnfSito["ModEvents"] == "True") {
      ?>
        <div class="col-sm-2 text-center">
          <div title="Ospiti di easyPORTAL"><a href="/easyTop/SEObatch/index.php?recursiveType=3" class="btn btn-primary">easyEVENTS <i class="bi-lg bi-puzzle" aria-hidden="true"></i></a></div>
        </div>
      <?
      }
      ?>
      <!--  <div class="col-auto"><a href="/easyTop/SEObatch/index.php?recursiveType=1&pageType=img" class="btn btn-warning text-dark">immagini - easyPAGES</a></div>
      <div class="col-auto"><a href="/easyTop/SEObatch/index.php?recursiveType=2&pageType=img" class="btn btn-warning text-dark">immagini - easySTORE</a></div>
      <div class="col-auto"><a href="/easyTop/SEObatch/index.php?recursiveType=3&pageType=img" class="btn btn-warning text-dark">immagini - easyPORTAL</a></div> -->
    </div>
  </div>
  <div class="row">
    <div class="col text-end">

      <?
      if ($cnfSito['cnfMostraCambioLingue'] == 'True') {

        $rigaLink = "/easyAdmin-php/config/cnflang/changelang.php";

      ?>
        <div class="dropdown">
          <button class="btn btn-light dropdown-toggle" type="button" id="headerLangChange" data-bs-toggle="dropdown" aria-expanded="false">
            <?= $activeLangLabel ?>&nbsp;<img src=<?= "/easyAdmin/common/lang/flag$langArea.png" ?> width="20" alt=<?= $activeLangLabel ?>>
          </button>
          <ul class="dropdown-menu" aria-labelledby="headerLangChange">
            <?php
            foreach ($availableLangs as $key => $lang) {
              $active = "";
              if ($key == $cookieActiveLang)
                $active = "active";
            ?>
              <li>
                <a class="dropdown-item" href=<?= "$rigaLink?lang=$key&bp=" . rawurlencode($backPage) ?>><?= $lang ?></a>
              </li>
            <?php
            }
            ?>
          </ul>
        </div>
      <?php
      }
      ?>
    </div>
  </div>
  <div class="row mb-4">
    <div class="col-sm-5" style="padding-top: 24px">
      <div style="width: 100%; position: relative">
        <div>
          <!-- <label value="iniziale">Stringa originale: </label><br /> -->
          <div class="dropdown">
            <button style="width: 100%" class="btn btn-secondary dropdown-toggle" type="button" id="presetDropdown-label" data-bs-toggle="dropdown" aria-expanded="false">
              <label value="no-preset">Seleziona un Archivio SEO</label>
            </button>
            <ul style="width: 100%; height: 400px; overflow: scroll" class="dropdown-menu" id="presetDropdown"></ul>
          </div>
          <textarea disabled="true" name="stringa_orig" value="" id="stringa_orig" style="
                  white-space: pre-wrap;
                  width: 100%;
                  min-height: 350px;
                  height: 500px;
                  overflow-y: scroll;
                  height: 400px;
                "></textarea>
        </div>
        <!--             <div style="display: flex">
              <div style="margin-left: 20px">
                <img
                  style="height: 40px; display: none"
                  src="./assets/gif/loaderIcon.gif"
                  id="loaderIconPreset"
                />
                <span id="user-availability-status"></span>
              </div>
            </div> -->
      </div>
    </div>

    <div class="col-sm-7" style="padding-top: 24px">
      <div class="table-responsive" style="max-height: 500px; overflow-y: scroll;">
        <table class="table table-striped table-hover table-sm">
          <thead>
            <tr>
              <b>
                <div class="row justify-content-center align-items-center g-2 mb-2">
                  <div class="col">
                    MODULO - <?= $nomeModulo ?>
                  </div>

                  <div class="col text-right m-1">
                    Mostra: &nbsp;
                    <input type="radio" class="btn-check" name="schedeViewOpt" id="checkSchede1" value="1" autocomplete="off" checked>
                    <label class="btn btn-light" for="checkSchede1">Tutti</label>

                    <input type="radio" class="btn-check" name="schedeViewOpt" id="checkSchede2" value="2" autocomplete="off">
                    <label class="btn btn-light" for="checkSchede2">Solo vuoti</label>

                    <input type="radio" class="btn-check" name="schedeViewOpt" id="checkSchede3" value="3" autocomplete="off">
                    <label class="btn btn-light" for="checkSchede3">Solo pieni</label>

                  </div>
                </div>
              </b>
              <select class="form-select" id="catDropdown" aria-label="Default select example">
                <option value="no-preset" selected>Seleziona una categoria</option>
              </select>
              <!--               <button style="width: 100%" class="btn btn-secondary dropdown-toggle" type="button" id="presetDropdown-label" data-bs-toggle="dropdown" aria-expanded="false">
                <label value="no-preset">Seleziona una categoria</label>
              </button>
              <ul style="width: 100%" class="dropdown-menu" id="catDropdown"></ul> -->
            </tr>
            <tr>
              <th class="text-center">
                seleziona tutti <br><input type="checkbox" id="checkAllSchede" class="bigCheckbox">
              </th>
              <?
              if ($pageType == "img") {
              ?>
                <th class="text-center">img</th>
              <?
              }
              ?>
              <th class="text-center">id</th>

              <th>item</th>
            </tr>
          </thead>
          <tbody id="tbody"></tbody>
        </table>
      </div>
    </div>
  </div>
  <button type="button" class="btn btn-success" onclick="saveData()">
    Aggiungi criteri SEO
  </button>

  <?
  $label = "";

  if ($pageType == "img")
    $label = " - img";
  ?>
  <!-- Example split danger button -->
  <div class="btn-group">
    <button type="button" class="btn btn-danger" onclick="emptyDb()">Cancella criteri SEO</button>
    <button type="button" class="btn btn-danger dropdown-toggle dropdown-toggle-split" data-bs-toggle="dropdown" aria-expanded="false">
      <span class="visually-hidden">Toggle Dropdown</span>
    </button>
    <ul class="dropdown-menu">
      <div class="form-check">
        <input class="form-check-input checkDel" type="checkbox" value="1" id="checkDel1" name="checkDel[]">
        <label class="form-check-label" for="checkDelPages">
          easyPAGES<?= $label ?>
        </label>
      </div>
      <div class="form-check">
        <input class="form-check-input checkDel" type="checkbox" value="2" id="checkDel2" name="checkDel[]">
        <label class="form-check-label" for="checkDelStore">
          easySTORE<?= $label ?>
        </label>
      </div>
      <div class="form-check">
        <input class="form-check-input checkDel" type="checkbox" value="3" id="checkDel3" name="checkDel[]">
        <label class="form-check-label" for="checkDelPortal">
          easyPORTAL<?= $label ?>
        </label>
      </div>
    </ul>
  </div>
  <!--   <div class="row" style="margin-top: 50px">
    <div class="col-sm-4 g-0">
      <table class="table" id="tabellaTermini">
        <thead>
          <tr>
            <th class="bg-danger text-white">
              Rimuovere
            </th>
            <th class="bg-danger text-white">
              <span class="float-end" id="btnAddRowTermine">
                <i class="bi bi-plus-lg" onclick="addRowTermine()"></i>
              </span>
            </th>
          </tr>
        </thead>
        <tbody id="tbodyTermini" style="display: block"></tbody>
      </table>
    </div>
    <div class="col-sm-8" style="height: 550px;">

      <label value="iniziale">Tabella eccezioni parole: </label>
      <table class="table table-bordered" id="tabellaEccezioni">
        <thead>
          <tr>
            <th class="bg-success text-white">
              Originale
            </th>
            <th class="bg-success text-white">
              Risultante
            </th>
            <th class="bg-success text-white">
              <span class="float-end" id="btnAddRowEccezione">
                <i class="bi bi-plus-lg" onclick="addRowEccezione()"></i>
              </span>
            </th>
          </tr>
        </thead>
        <tbody id="tbodyEccezioni" style="display: block"></tbody>
      </table>
    </div>
  </div> -->
</div>

<!--[if lt IE 7]>
      <p class="browsehappy">
        You are using an <strong>outdated</strong> browser. Please
        <a href="#">upgrade your browser</a> to improve your experience.
      </p>
    <![endif]-->
</body>
<script>
  var recursiveType = "<?= $recursiveType ?>";
  var pageType = "<?= $pageType ?>";
  var selectedCatCOD = "<?= $categoriaCOD ?>";
  var activePage = "<?= $activePage ?>";
</script>

<script src="populate.js" async defer></script>
<script src="handleTerminiEcc.js" async defer></script>

<?php
require_once $pathTemplate . '/inc/AdmTplEnd-1.php';
require_once $pathTemplate . '/inc/AdmTplEnd-2.php';
?>