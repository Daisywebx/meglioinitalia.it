<?php
require_once $_SERVER['DOCUMENT_ROOT'] . '/easyAdmin-php/init.php';
require_once $pathSysfile . "dashboard/dashboard_init.php";
require_once $pathSysfile . 'dbConn.php';

//valori defaultdeleteItemBtn
$ModuloID = 100;
$modTitolo = "easyTop";
$TitoloPagina = "Incrementa Archivi SEO";
$pageMetaTitle = $CDSN . " " . $etiPdc . ": " . $TitoloPagina;

require_once $pathTemplate . '/inc/AdmTplStart.php';
?>
<div class="container">
  <p id="errMsg" class="d-none">
    <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" fill="currentColor" class="bi bi-exclamation-circle-fill" viewBox="0 0 16 16" style="margin-right: 10px">
      <path d="M16 8A8 8 0 1 1 0 8a8 8 0 0 1 16 0zM8 4a.905.905 0 0 0-.9.995l.35 3.507a.552.552 0 0 0 1.1 0l.35-3.507A.905.905 0 0 0 8 4zm.002 6a1 1 0 1 0 0 2 1 1 0 0 0 0-2z" />
    </svg>Errore durante l'operazione
  </p>
  <!-- Menu applicazione SEO batch -->

  <div style="width: 100%; text-align: right;">
    <p class="p-2 my-auto" id="FiltroPresetNome" style="font-size: 13px;"></p>
    <div class="row">
      <div class="col-sm-4">
        <div>
          <div>
            <!-- <label value="iniziale">Stringa originale: </label><br /> -->
            <div class="dropdown d-grid">
              <button class="btn btn-secondary dropdown-toggle" type="button" id="dropdownMenuButton1" data-bs-toggle="dropdown" aria-expanded="false">
                <label value="no-preset">Seleziona <?= $cnfLang["etiSEOArchivio"] ?></label>
              </button>
              <ul style="width: 100%; max-height: 500px; overflow: scroll" class="dropdown-menu" aria-labelledby="dropdownMenuButton1" id="presetDropdown"></ul>
            </div>
            <textarea disabled="true" name="stringa_orig" value="" id="stringa_orig" style="
                  white-space: pre-wrap;
                  width: 100%;
                  min-height: 250px;
                  max-height: 450px;
                  overflow-y: scroll;
                "></textarea>
          </div>
          <br />
          <div>
            <label value="modificata">Nuovi criteri da inserire in <?= $cnfLang["etiSEOArchivio"] ?> </label><br />
            <textarea name="stringa_mod" id="stringa_mod" style="
                  width: 100%;
                  min-height: 250px;
                  max-height: 450px;
                  margin-top: 20px;
                  margin-bottom: 20px;
                  overflow-y: scroll;
                "></textarea>
          </div>
          <!--             <button
              style="height: 40px"
              type="button"
              class="btn btn-dark"
              onclick="downloadCSV()"
            >
              Scarica CSV
            </button> -->
        </div>
      </div>

      <div class="col-sm-8">
        <div class="row">
          <div class="col-sm-4">
            <table class="table table-bordered justify-content-center" id="tabellaTermini">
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
              <tbody id="tbodyTermini"></tbody>
            </table>
          </div>
          <div class="col-sm-8" style="height: 550px;">
            <!-- <label value="iniziale">Tabella eccezioni parole: </label> -->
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
              <tbody id="tbodyEccezioni"></tbody>
            </table>
          </div>
        </div>
        <!--           <div style="width: 100%; position: relative">
            <button
              style="color: #ffffff; position: absolute; right: 0"
              class="btn btn-info"
              type="button"
              onclick="addTerminiEccezioni()"
            >
              Salva modifiche
            </button>
          </div> -->
        <div style="width: 100%; position: relative; display: flex" id="saveFiltersBtn">
          <div style="margin-left: auto; margin-right: 0; display: flex">
            <div style="margin-right: 20px">
              <img style="height: 40px; display: none" src="./assets/gif/loaderIcon.gif" id="loaderIconTermEcc" />
              <span id="user-availability-status"></span>
            </div>
            <button style="color: #ffffff; height: 40px" class="btn btn-primary" type="button" onclick="addTerminiEccezioni()">
              Applica i filtri
            </button>

            <div class="form-check" style="position: absolute; right: 0; top: 50px">
              <input class="input_icrementa" class="form-check-input" type="checkbox" id="allPresetCheck" name="allPresetCheck" style="height: 20px; margin-right: 10px" />
              <label class="form-check-label small" for="allPresetCheck">
                Applica i filtri a tutti gli <?= $cnfLang["etiSEOArchivio"] ?>
              </label>
            </div>
          </div>
        </div>
      </div>

    </div>
    <div class="row" style="text-align: start;">
      <div class="col-sm-4">
        <button type="button" class="btn btn-success me-1 mb-2" onclick="filterAndUpload()">
          <i class="bi bi-plus-square"></i> Aggiungi i nuovi criteri SEO
        </button>
      </div>
      <div class="col-sm-8">
        <div style="margin-left: 20px">
          <img style="height: 40px; display: none" src="../assets/gif/loaderIcon.gif" id="loaderIconPreset" />
          <span id="user-availability-status"></span>
        </div>
        <button type="button" class="btn btn-info" onclick="duplicatePreset()">
          <i class="bi bi-files"></i> Duplica <?= $cnfLang["etiSEOArchivio"] ?>
        </button>
        <? if ($cookieUtenteTipo == 100) {
        ?>
          <button type="button" class="btn btn-danger" onclick="deletePreset()">
            <i class="bi bi-trash"></i> Elimina <?= $cnfLang["etiSEOArchivio"] ?>
          </button>
        <?
        }
        ?>
        <div class="dropdown" style="margin-top: 5px">
          <button class="btn btn-dark dropdown-toggle mb-2" type="button" id="dropdownDownload" data-bs-toggle="dropdown" aria-expanded="false">
            <i class="bi bi-cloud-download"></i> Download
          </button>
          <ul class="dropdown-menu" aria-labelledby="dropdownMenuButton">
            <li onclick="download('xls')">
              <a class="dropdown-item" href="#">Formato XLSX</a>
            </li>
            <li onclick="download('csv')">
              <a class="dropdown-item" href="#">Formato CSV</a>
            </li>
          </ul>
        </div>
      </div>
    </div>
  </div>
  <?php
  require_once $pathTemplate . '/inc/AdmTplEnd-1.php';
  ?>
  <script src="/easyTop/incrementa/populateTables.js" async defer></script>
  <script src="https://cdn.sheetjs.com/xlsx-0.19.1/package/dist/xlsx.full.min.js"></script>
  <?php
  require_once $pathTemplate . '/inc/AdmTplEnd-2.php';
  ?>