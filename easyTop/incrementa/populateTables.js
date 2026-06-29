let arrayCriteri = new Array(); // Per averlo come riferimento al download del CSV
let arrayEccezioni = new Array();
let arrayEccezioniNew = new Array();
let arrayTermini = new Array();
let arrayTerminiNew = new Array();

let arrDelTermini = new Array();
let arrDelEccezioni = new Array();

let newTermineId = 0;
let newEccezioneId = 0;

let selectedPresetId = 0;
let selectedPresetNome = "";

var delayTimer;

// Inizializzo la lista dei preset al caricamento della pagina
window.addEventListener("load", function () {
  loadPreset();
});

function buildPresetList(parsedPreset) {
  var contentPreset = "";

  $("#presetDropdown").empty();

  contentPreset +=
    "<li id='' onClick='addPreset()'><a class='dropdown-item' href='#'><b>Aggiungi un Archivio SEO</b></a></li>";

  // Costruzione lista dropdown
  for (i = 0; i < parsedPreset.length; i++) {
    contentPreset +=
      "<li id=" +
      parsedPreset[i].id_preset +
      ' onClick="selectedPreset(' +
      parsedPreset[i].id_preset +
      ')"><a class="dropdown-item" href="#">' +
      parsedPreset[i].nome_preset;
    ("</a></li>");
  }

  // Inizializzo la lista dropdown solo se sto caricando la pagina (ed evitare inutili caricamenti)
  $("#presetDropdown").append(contentPreset);
  $("#presetDropdown li a").click(function () {
    selectedPresetNome = $(this).text();
    $("#dropdownMenuButton1").text($(this).text());
    $("#dropdownMenuButton1").val($(this).text());
  });
}

// Costruzione tabella dei termini
function buildTableTermini(parsedTermini) {
  var contentTermini = "";

  // Svuoto gli elementi così da poter fare il prepend in seguito ed evitare che si accumulino
  $("#tbodyTermini").empty();
  // Costruzione tabella termini
  for (i = 0; i < parsedTermini.length; i++) {
    contentTermini +=
      "<tr id='termine_" +
      parsedTermini[i].id_termine +
      "'><td><input class='form-control form-control-sm' type='text' value='" +
      parsedTermini[i].termine +
      "'readonly /></div><td><button type='button' class='btn p-1' id=btnDelTerm_" +
      parsedTermini[i].id_termine +
      "><i class='bi bi-trash text-danger' onClick=deleteItem('termine'," +
      parsedTermini[i].id_termine +
      ")></i></button></td></td></tr>";
  }

  $("#tbodyTermini").prepend(contentTermini);
}

// Costruzione tabella delle eccezioni
function buildTableEccezioni(parsedEccezioni) {
  var contentEccezioni = "";

  // Svuoto gli elementi così da poter fare il prepend in seguito ed evitare che si accumulino
  $("#tbodyEccezioni").empty();

  // Costruzione tabella eccezioni
  for (i = 0; i < parsedEccezioni.length; i++) {
    contentEccezioni +=
      "<tr id='eccezione_" +
      parsedEccezioni[i].id_eccezione +
      "'><td><input class='form-control form-control-sm eccezione me-1' type='text' value='" +
      parsedEccezioni[i].eccezione +
      "' readonly/></td>";

    contentEccezioni +=
      "<td><input class='form-control form-control-sm eccezioneRes' type='text' value='" +
      parsedEccezioni[i].res_eccezione +
      "' readonly/></td><td><button type='button' class='btn p-1' id=btnDelEcc_" +
      parsedEccezioni[i].id_eccezione +
      "><i class='bi bi-trash text-danger' onClick=deleteItem('eccezione'," +
      parsedEccezioni[i].id_eccezione +
      ")></i></button></td></tr>";
  }

  $("#tbodyEccezioni").prepend(contentEccezioni);
}

function filterAndUpload() {
  $("#loaderIconPreset").show();
  if (selectedPresetId !== 0) {
    /*     if (!confirm("Sei sicuro di voler caricare i criteri inseriti?")) {
      e.preventDefault();
    } */
    clearTimeout(delayTimer); // Timer per evitare spam di richieste

    delayTimer = setTimeout(function () {
      let stringaCriteri = document.getElementById("stringa_mod").value;
      let arrStr = [];

      if (stringaCriteri == "") {
        $("#loaderIconPreset").hide();
        alert("Aggiungere dei criteri da caricare");
      } else {
        // Separo i critei con gli a capo
        stringaCriteri.split("\n").map((a) => {
          if (a !== "") arrStr.push(a);
        });

        // Faccio passare i criteri attraverso filtro.php per il controllo termini ed eccezioni e il conseguente upload
        $.ajax({
          type: "POST",
          url: "/easyTop/incrementa/backend/filtro.php",
          data: {
            arrStringhe: JSON.stringify(arrStr),
            action: "addCriteri",
            presetID: selectedPresetId
          },

          statusCode: {
            200: function (response) {
              document.getElementById("stringa_mod").value = "";
              $("#loaderIconPreset").hide();

              let res = JSON.parse(response);

              if (res == true) {
                loadCriteri(selectedPresetId);
              } else {
                showErrorMsg();
              }
            },
            error: () => {
              $("#loaderIconPreset").hide();
            }
          }
        });
      }
    }, 500);
  } else {
    $("#loaderIconPreset").hide();
    alert("Seleziona un Archivio SEO");
  }
}

function addPreset() {
  let nomePreset = prompt("Nome dell'Archivio SEO", "");

  if (nomePreset != null) {
    if (!isEmptyOrSpaces(nomePreset)) {
      $("#loaderIconTermEcc").show();
      $.ajax({
        type: "POST",
        url: "backend/filtro.php",
        data: {
          action: "addPreset",
          presetNome: nomePreset,
          presetID: selectedPresetId
        },
        statusCode: {
          200: function (response) {
            $("#loaderIconTermEcc").hide();

            let res = JSON.parse(response);

            if (res == true) {
              location.reload();
            } else {
              showErrorMsg();
            }
          },
          error: () => {
            $("#loaderIconTermEcc").hide();
          }
        }
      });
    } else {
      selectedPresetId = 0;
      alert("Inserire un nome valido!");
    }
  }
}

function duplicatePreset() {
  if (selectedPresetId !== 0) {
    let nomePresetCopia = prompt("Nome del preset", "");

    if (nomePresetCopia != null) {
      if (!isEmptyOrSpaces(nomePresetCopia)) {
        $("#loaderIconTermEcc").show();
        $.ajax({
          type: "POST",
          url: "backend/filtro.php",
          data: {
            action: "duplicatePreset",
            copiaPresetNome: nomePresetCopia,
            presetID: selectedPresetId
          },
          statusCode: {
            200: function (response) {
              $("#loaderIconTermEcc").hide();

              let res = JSON.parse(response);

              if (res == true) {
                location.reload();
              } else {
                showErrorMsg();
              }
            },
            error: () => {
              $("#loaderIconTermEcc").hide();
            }
          }
        });
      } else {
        selectedPresetId = 0;
        alert("Inserire un nome valido!");
      }
    }
  } else {
    alert("Selezionare un preset");
  }
}

function deletePreset() {
  if (selectedPresetId !== 0) {
    if (
      confirm(
        'Sei sicuro di voler eliminare il preset "' + selectedPresetNome + '"?'
      ) == true
    ) {
      $("#loaderIconTermEcc").show();

      $.ajax({
        type: "POST",
        url: "backend/getSetData.php",
        data: {
          action: "removePreset",
          presetID: selectedPresetId
        },
        statusCode: {
          200: function (response) {
            $("#loaderIconTermEcc").hide();

            let res = JSON.parse(response);

            if (res == true) {
              location.reload();
            } else {
              showErrorMsg();
            }
          },
          error: () => {
            $("#loaderIconTermEcc").hide();
          }
        }
      });
    } else {
      $("#loaderIconTermEcc").hide();
    }
  } else {
    alert("Selezionare un preset");
  }
}

// Caricamento nuovi termini ed eccezioni
function addTerminiEccezioni() {
  $("#loaderIconTermEcc").show();
  if (selectedPresetId !== 0) {
    /*     if (!confirm("Sei sicuro di voler aggiornare i dati?")) {
      e.preventDefault();
    } */
    clearTimeout(delayTimer);

    delayTimer = setTimeout(function () {
      var termini = document.getElementsByClassName("termine"); //Termini già esistenti, da passare per essere aggiornati
      var allPresetCheck = document.getElementById("allPresetCheck").checked; // Check per applicazione delle modifiche a tutti i preset

      // Costruzione array termini
      if (termini.length > 0) {
        for (let t of termini) {
          if (!isEmptyOrSpaces(t.value)) {
            let myObj_termine = {
              termine: t.value
            };
            arrayTermini.push(myObj_termine);
          }
        }
      }

      // Costruzione array eccezioni
      $("#tbodyEccezioni tr").each(function () {
        let eccezione = $(this).find(".eccezione");
        let resEccezione = $(this).find(".eccezioneRes");

        if (
          !isEmptyOrSpaces(eccezione[0].value) &&
          !isEmptyOrSpaces(resEccezione[0].value)
        ) {
          let myObj_eccezione = {
            eccezione: $(this).find(".eccezione")[0].value,
            eccezioneRes: $(this).find(".eccezioneRes")[0].value
          };

          arrayEccezioni.push(myObj_eccezione);
        }
      });

      if (
        arrayTermini.length == 0 &&
        arrayEccezioni.length == 0 &&
        arrDelTermini.length == 0 &&
        arrDelEccezioni.length == 0
      ) {
        $("#loaderIconTermEcc").hide();
        alert("Aggiungere un nuovo termine o una nuova eccezione");
      } else {
        var data = {
          terminiEccezioni: JSON.stringify([
            { arrayTermini: JSON.stringify(arrayTermini) },
            { arrayEccezioni: JSON.stringify(arrayEccezioni) },
            { arrayTerminiDel: JSON.stringify(arrDelTermini) },
            { arrayEccezioniDel: JSON.stringify(arrDelEccezioni) }
          ]),
          presetID: selectedPresetId
        };

        // Aggiungo i termini e le eccezioni al db
        $.ajax({
          type: "POST",
          url: "backend/handleTerminiEccezioni.php",
          data: data,
          dataType: "JSON",
          statusCode: {
            200: function (response) {
              arrayTermini = [];
              arrayEccezioni = [];
              arrDelTermini = [];
              arrDelEccezioni = [];

              let res = JSON.parse(response);

              // Filtro i preset esistenti con i nuovi termini ed eccezioni
              if (res == true) {
                $.ajax({
                  type: "POST",
                  url: "backend/filtro.php",
                  data: {
                    action: "addTerminiEccezioni",
                    allPresetCheck: allPresetCheck,
                    presetID: selectedPresetId
                  },
                  statusCode: {
                    200: function (response) {
                      let res = JSON.parse(response);

                      if (res == true) {
                        loadCriteri(selectedPresetId);
                      } else {
                        showErrorMsg();
                      }

                      loadTerminiEccezioni();
                    },
                    error: () => {
                      $("#loaderIconTermEcc").hide();
                    }
                  }
                });
              } else {
                showErrorMsg();
              }
            },
            error: () => {
              $("#loaderIconTermEcc").hide();
            }
          }
        });
      }
    }, 500);
  } else {
    $("#loaderIconTermEcc").hide();
    alert("Selezionare un preset");
  }
}

// Aggiunta riga per nuovo termine
function addRowTermine() {
  var contentTermini = "";

  contentTermini =
    "<tr id='newTermine_" +
    newTermineId +
    "'><td><input class='termine form-control form-control-sm me-1' type='text' value=''></td><td><button type='button' id='btnDelTerm_" +
    newTermineId +
    "' class='btn p-1'><i class='bi bi-trash text-danger' onClick=deleteItem('newTermine'," +
    newTermineId +
    ")></i></button></td></tr>";

  $("#tbodyTermini").prepend(contentTermini);
  newTermineId++;
}

// Aggiunta riga per nuova eccezione
function addRowEccezione() {
  var contentEccezioni = "";

  contentEccezioni +=
    "<tr id='newEccezione_" +
    newEccezioneId +
    "' ><td><input class='form-control form-control-sm eccezione me-1' type='text' value=''/></td>";

  contentEccezioni +=
    "<td><input class='form-control form-control-sm eccezioneRes me-1' id='' type='text' value=''/></td> <td><button type='button' id='btnDelEcc_" +
    newEccezioneId +
    "' class='btn p-1'><i class='bi bi-trash text-danger' onClick=deleteItem('newEccezione'," +
    newEccezioneId +
    ")></i></button></td></tr>";

  $("#tbodyEccezioni").prepend(contentEccezioni);
  newEccezioneId++;
}

// Gestione memorizzazione dei termini e delle eccezioni da cancellare, vengono nascosti dalla visualizzazione
function deleteItem(itemType, id) {
  switch (itemType) {
    // Termini già esistenti
    case "termine":
      var termineDel = document.getElementById("termine_" + id);
      termineDel.classList.add("termineDel");
      document.getElementById("termine_" + id).style.display = "none";

      arrDelTermini.push(id);

      break;

    // Termini nuovi
    case "newTermine":
      document.getElementById("newTermine_" + id).remove();
      break;

    // Eccezioni già esistenti
    case "eccezione":
      var termineDel = document.getElementById("eccezione_" + id);
      termineDel.classList.add("eccezioneDel");
      document.getElementById("eccezione_" + id).style.display = "none";

      arrDelEccezioni.push(id);

      break;

    // Eccezioni nuove
    case "newEccezione":
      document.getElementById("newEccezione_" + id).remove();
      break;
  }
}

function loadPreset() {
  $("#stringa_orig").val("");
  jQuery.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: { action: "getPreset" },

    statusCode: {
      200: function (data) {
        // Success callback
        var parsedPreset = JSON.parse(data).Preset;
        buildPresetList(parsedPreset);
      }
    }
  });
}

// Carica e mostra i criteri a seconda del preset selezionato
function loadCriteri(id_preset) {
  // Chiamata a getData per ottenere i criteri del preset
  $.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: { action: "getCriteri", presetID: id_preset },
    statusCode: {
      200: function (response) {
        // Success callback
        var parsedCriteri = JSON.parse(response).Criteri;
        var contentCriteri = "";
        arrayCriteri = parsedCriteri;
        // Cambio l'intestazione della lista assegnando il numero di criteri relativi al preset selezionato
        $("#dropdownMenuButton1").text(
          $("#dropdownMenuButton1").val() + " (" + parsedCriteri.length + ")"
        );

        // Costruzione contenuto con i criteri
        for (i = 0; i < parsedCriteri.length; i++) {
          contentCriteri += parsedCriteri[i].criterio;

          if (i < parsedCriteri.length - 1) contentCriteri += "\n";
        }

        // Aggiorno la visualizzazione dei criteri
        $("#stringa_orig").val(contentCriteri);
        $("#loaderIconTermEcc").hide();
      }
    }
  });
}

// Carico termini ed eccezioni relativi al preset selezionato
function loadTerminiEccezioni() {
  $.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: { action: "getTerminiEccezioni", presetID: selectedPresetId },
    statusCode: {
      200: function (data) {
        var parsedTermini = JSON.parse(data).Termini;
        var parsedEccezioni = JSON.parse(data).Eccezioni;
        var FiltroPresetID = JSON.parse(data).FiltroPresetID;
        var FiltroPresetNome = JSON.parse(data).FiltroPresetNome;

        if (FiltroPresetID != 0) {
          $("#btnAddRowTermine").hide();
          $("#btnAddRowEccezione").hide();
          $("#saveFiltersBtn").hide();

          $("#FiltroPresetNome").text("filtri da " + FiltroPresetNome);
        } else {
          $("#btnAddRowTermine").show();
          $("#btnAddRowEccezione").show();
          $("#saveFiltersBtn").show();

          $("#FiltroPresetNome").text("");
        }

        buildTableTermini(parsedTermini);
        buildTableEccezioni(parsedEccezioni);

        $("#loaderIconTermEcc").hide();
      }
    }
  });
}

// Imposto l'id del preset corrente e chiamo le funzioni per aggiornare la visualizzazione di criteri, termini ed eccezioni
function selectedPreset(id_preset) {
  selectedPresetId = id_preset;
  loadCriteri(id_preset);
  loadTerminiEccezioni(id_preset);
}

function reset() {}

// Controllo campi vuti o con solo spazi
function isEmptyOrSpaces(str) {
  return str === null || str.match(/^ *$/) !== null;
}

// Download dei file in formati differenti
function download(fileType) {
  // Costruzione data per il nome del file
  var date = new Date();

  let year = date.getFullYear();
  let month = date.getMonth() + 1;
  let day = date.getDate();

  let hh = date.getHours();
  let mm = date.getMinutes();
  let ss = date.getSeconds();

  if (month < 10) month = "0" + month;
  if (day < 10) day = "0" + day;
  if (hh < 10) hh = "0" + hh;
  if (mm < 10) mm = "0" + mm;
  if (ss < 10) ss = "0" + ss;

  var current_dateTime =
    year.toString() +
    month.toString() +
    day.toString() +
    "_" +
    hh.toString() +
    mm.toString() +
    ss.toString();

  let presetNome =
    current_dateTime +
    "_" +
    selectedPresetNome.toLowerCase().replace(/ /g, "_");

  presetNome = presetNome.replace(/ /g, "_");

  // Creazione array di oggetti
  if (arrayCriteri.length > 0 && selectedPresetId !== 0) {
    const rows = [];

    if (arrayCriteri.length > 1) {
      arrayCriteri.forEach((c) => {
        rows.push({ ID: c.id_criterio, "": "", criterio_SEO: c.criterio });
      });
    }

    switch (fileType) {
      case "csv":
        // Aggiungo questa riga per avere nomi di colonna in csv, non lo faccio in xlsx in quanto vengono presi in automatico dalle chiavi del primo elemento
        rows.unshift({ id: "ID", spazio: "", criterio: "criterio_SEO" });

        // Vreo la stringa separata da pipeline
        let csvContent =
          "data:text/csv;charset=utf-8," +
          rows.map((e) => Object.values(e).join("|")).join("\n");

        var encodedUri = encodeURI(csvContent);

        var link = document.createElement("a");
        link.setAttribute("href", encodedUri);
        link.setAttribute("download", presetNome + ".csv");
        document.body.appendChild(link); // Required for Firefox

        link.click();

        break;

      case "xls":
        let sheetName = selectedPresetNome;

        // Taglio il nome del foglio, excel non accetto nomi di foglio > 31 caratteri
        if (sheetName.length > 31) {
          sheetName = sheetName.slice(0, 31);
        }

        const worksheet = XLSX.utils.json_to_sheet(rows);
        const workbook = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(workbook, worksheet, sheetName);

        XLSX.writeFile(workbook, presetNome + ".xlsx", {
          compression: true
        });

        break;
    }
  } else alert("Selezionare un preset da scaricare");
}

// Costruire switch per errore
function showErrorMsg() {
  //let errMsg = "Errore durante la richiesta.";

  //if (errMsg != "") {
  //$("#errMsg").html(errMsg);
  $("#errMsg").show();

  setTimeout(() => {
    $("#errMsg").hide();
    //$("#errMsg").empty();
  }, 4000);
}
