let arrayCriteri = new Array();
let arrayIncipit = new Array();
let arrTitleDescr = new Array();

let selectedPresetId = 0;
let selectedPresetNome = "";
let selectedCatNome = "";
let selectedCriterioId = 0;
let selectedCriterioNome = "";

let arrayCriteriCat = new Array();
let selectedView = "1";

let contentTitle = "";
let contentDescription = "";

// Termini da evitare nella creazione delle stringhe per Title e Description
let avoidArr = [
  "il",
  "lo",
  "la",
  "l'",
  "i",
  "gli",
  "le",
  "di",
  "del",
  "dello",
  "della",
  "dell'",
  "dei",
  "degli",
  "delle",
  "a",
  "al",
  "allo",
  "alla",
  "all'",
  "ai",
  "agli",
  "alle",
  "da",
  "dal",
  "dallo",
  "dalla",
  "dall'",
  "dai",
  "dagli",
  "dalle",
  "in",
  "nel",
  "nello",
  "nella",
  "nell'",
  "nei",
  "negli",
  "nelle",
  "su",
  "sul",
  "sullo",
  "sulla",
  "sull'",
  "sui",
  "sugli",
  "sulle",
  "con",
  "per",
  "tra",
  "fra",
  "un",
  "uno",
  "una",
  "e"
];

// Inizializzo la lista dei preset e delle pagine vuote al caricamento della pagina
window.addEventListener("load", function () {
  init();
});

function init() {
  loadPreset();
  loadCategorie();

  $("#checkDel" + recursiveType).prop("checked", true);

  // Listener per check multiplo delle pagine vuote
  $("#checkAllSchede").change(function () {
    $(":checkbox.checkEl").not(this).prop("checked", this.checked);
  });

  $("#checkAllSchede").change(function () {
    $(":checkbox.checkEl").not(this).prop("checked", this.checked);
  });

  $("input[type=radio][name=schedeViewOpt]").on("change", function () {
    selectedView = $(this).val();
    $("#checkAllSchede").prop("checked", false);

    if (pageType == "img") buildImgList(arrayCriteriCat, $(this).val());
    else buildCriteriList(arrayCriteriCat, $(this).val());
  });
}

// Creo la lista di preset
function buildPresetList(parsedPreset) {
  var contentPreset = "";

  $("#presetDropdown").empty();

  // Costruzione lista dropdown
  for (i = 0; i < parsedPreset.length; i++) {
    contentPreset +=
      "<li id=" +
      parsedPreset[i].id_preset +
      ' onClick="selectedPreset(' +
      parsedPreset[i].id_preset +
      ')"><a class="dropdown-item" href="#">' +
      parsedPreset[i].nome_preset +
      "</a></li>";
  }

  // Inizializzo la lista dropdown solo se sto caricando la pagina (ed evitare inutili caricamenti)
  $("#presetDropdown").append(contentPreset);
  $("#presetDropdown li a").click(function () {
    selectedPresetNome = $(this).text();
    $("#presetDropdown-label").text($(this).text());
    $("#presetDropdown-label").val($(this).text());
  });
}

// Creo la lista di categorie
function buildCatList(parsedCat) {
  var contentCat = "";
  $("#catDropdown").empty();

  // Costruzione lista dropdown
  let settoreID = "";
  let optgroupOpened = false;
  let strSelected = "";

  contentCat +=
    '<option id="0" onClick=selectedCat()' +
    strSelected +
    ">Visualizza tutti</option>";

  for (i = 0; i < parsedCat.length; i++) {
    strSelected = "";

    console.log(selectedCatCOD);

    if (selectedCatCOD == 0) selectedCatCOD = parsedCat[i].categoriaCOD;
    else console.log("CATCOD ESISTE");

    if (parsedCat[i].categoriaCOD == selectedCatCOD) {
      strSelected = " selected";
    }

    let categoriaCOD = parsedCat[i].categoriaCOD;

    if (
      optgroupOpened == true &&
      settoreID != "" &&
      settoreID != parsedCat[i].settoreID
    ) {
      contentCat += "</optGroup>";
      optgroupOpened = false;
    }

    if (optgroupOpened == false) {
      contentCat += '<optgroup label="' + parsedCat[i].nome_settore + '">';
      optgroupOpened = true;
    }

    contentCat +=
      '<option id="' +
      categoriaCOD +
      '" onClick=selectedCat("' +
      categoriaCOD +
      '")' +
      strSelected +
      ">" +
      parsedCat[i].nome_settore +
      " - " +
      parsedCat[i].nome_categoria +
      " [" +
      parsedCat[i].numEl +
      "]" +
      "</option>";

    settoreID = parsedCat[i].settoreID;

    //if (parsedCat[i].settoreID != settoreID) contentCat += "</optgroup>";
  }

  loadCriteriCat(selectedCatCOD);

  // Inizializzo la lista dropdown solo se sto caricando la pagina (ed evitare inutili caricamenti)
  $("#catDropdown").append(contentCat);
  $("#catDropdown li a").click(function () {
    selectedCatNome = $(this).text();
    $("#catDropdown-label").text($(this).text());
    $("#catDropdown-label").val($(this).text());
  });
}

// Creo la lista di pagine
function buildCriteriList(parsedCriteri = [], status = "1") {
  var contentCriteri = "";
  var icon = "";
  var critClass = "";
  $("#tbody").empty();

  if (status == "2") {
    parsedCriteri = parsedCriteri.filter((criterio) => {
      return criterio.isEmpty == true;
    });
  } else if (status == "3") {
    parsedCriteri = parsedCriteri.filter((criterio) => {
      return criterio.isEmpty == false;
    });
  }

  for (i = 0; i < parsedCriteri.length; i++) {
    if (parsedCriteri[i].isEmpty == true) {
      critClass = "emptyCrit"; // Classe per distinguere le pagine senza criteri Title e Descr all'interno e poterle filtrare
      icon = "<i class='bi bi-archive text-danger'></i>";
    } else if (parsedCriteri[i].isEmpty == false) {
      critClass = "filledCrit"; // Classe per distinguere le pagine con criteri Title e Descr all'interno e poterle filtrare
      icon = "<i class='bi bi-archive-fill text-success'></i>";
    }

    contentCriteri +=
      "<tr  id=" + parsedCriteri[i].ID + " class='" + critClass + "'>";
    contentCriteri +=
      "<td class='row-index text-center'><input type='checkbox' class='checkEl bigCheckbox' id=" +
      parsedCriteri[i].ID +
      ">&nbsp&nbsp&nbsp" +
      icon +
      "</td>";
    contentCriteri +=
      "<td class='row-index text-center'>" + parsedCriteri[i].ID + "</td>";
    contentCriteri +=
      "<td class='row-index '>" + parsedCriteri[i].titolo + "</td>";
    contentCriteri += "</tr>";
  }

  // Inizializzo la lista dropdown solo se sto caricando la pagina (ed evitare inutili caricamenti)
  $("#tbody").append(contentCriteri);
}

// Creo la lista di pagine per immagini
function buildImgList(parsedImgInfo = [], status = "1") {
  var contentImgInfo = "";
  var critClass = "";
  var icon = "";
  $("#tbody").empty();

  if (status == "2") {
    parsedImgInfo = parsedImgInfo.filter((criterio) => {
      return criterio.isEmpty == true;
    });
  } else if (status == "3") {
    parsedImgInfo = parsedImgInfo.filter((criterio) => {
      return criterio.isEmpty == false;
    });
  }

  for (i = 0; i < parsedImgInfo.length; i++) {
    if (parsedImgInfo[i].isEmpty == true) {
      icon = "<i class='bi bi-archive text-danger'></i>";
      critClass = "emptyCrit"; // Classe per distinguere le pagine senza criteri Title e Descr all'interno e poterle filtrare
    } else if (parsedImgInfo[i].isEmpty == false) {
      critClass = "filledCrit"; // Classe per distinguere le pagine con criteri Title e Descr all'interno e poterle filtrare
      icon = "<i class='bi bi-archive-fill text-success'></i>";
    }

    contentImgInfo +=
      "<tr id=" + parsedImgInfo[i].ID + " class='" + critClass + "'>";
    contentImgInfo +=
      "<td class='row-index text-center'><input type='checkbox' class='checkEl bigCheckbox' id=" +
      parsedImgInfo[i].ID +
      ">&nbsp&nbsp&nbsp" +
      icon +
      "</td>";
    // originale Davide
    /*  contentImgInfo +=
      "<td class='row-index text-Rcenter'>" +
      parsedImgInfo[i].pathFoto +
      "</td>"; */

    // modificato da Sergio
    contentImgInfo +=
      "<td class='row-index text-center'>" +
      " <img title='" +
      parsedImgInfo[i].pathFoto +
      "' style='width:80px;height:auto;' class='img-fluid' src='" +
      parsedImgInfo[i].pathFoto +
      "'>" +
      "</td>";

    contentImgInfo +=
      "<td class='row-index text-center small'>" +
      parsedImgInfo[i].ID +
      " (" +
      parsedImgInfo[i].SchedaID +
      ")";
    ("</td>");
    contentImgInfo +=
      "<td class='row-index '>" + parsedImgInfo[i].titolo + "</td>";
    contentImgInfo += "</tr>";
  }

  // Inizializzo la lista dropdown solo se sto caricando la pagina (ed evitare inutili caricamenti)
  $("#tbody").append(contentImgInfo);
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

function loadCategorie() {
  $("#stringa_orig").val("");
  jQuery.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: {
      action: "getCategorie",
      recursiveType: recursiveType,
      pageType: pageType
    },

    statusCode: {
      200: function (data) {
        // Success callback
        var parsedCat = JSON.parse(data).Categorie;

        buildCatList(parsedCat);
      }
    }
  });
}

function loadCriteriCat(categoriaCOD = "000000") {
  let action = "";

  if (pageType == "img") action = "getCriteriImg";
  else action = "getAllCriteri";

  jQuery.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: {
      action: action,
      recursiveType: recursiveType,
      categoriaCOD: categoriaCOD
    },

    statusCode: {
      200: function (data) {
        // Success callback
        var parsedCriteri = JSON.parse(data).Criteri;
        arrayCriteriCat = parsedCriteri;

        if (pageType == "img") buildImgList(parsedCriteri);
        else buildCriteriList(parsedCriteri);
      }
    }
  });
}

// Carica e mostra i criteri e gli incipit a seconda del preset selezionato
function loadCriteri(id_preset) {
  $.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: { action: "getCriteri", presetID: id_preset },
    statusCode: {
      200: function (response) {
        // Success callback
        var parsedCriteri = JSON.parse(response).Criteri;
        var parsedIncipit = JSON.parse(response).Incipit;

        var contentCriteri = "";
        arrayCriteri = parsedCriteri;
        arrayIncipit = parsedIncipit; // Incipit da inserire a inizio della stringa description

        // Cambio l'intestazione della lista assegnando il numero di criteri relativi al preset selezionato
        $("#presetDropdown-label").text(
          $("#presetDropdown-label").val() + " (" + parsedCriteri.length + ")"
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

// Generazione randomica stringhe title e description
function loadRandom(arrItems) {
  let z = 0;

  // Shuffled array

  // Costruzione contenuto con i criteri
  for (y = 0; y < arrItems; y++) {
    let contentDescription = "";
    let contentTitle = "";

    if (arrayIncipit.length > 0) {
      const shuffledIncipit = arrayIncipit.sort(() => 0.5 - Math.random());

      if (z == shuffledIncipit.length - 1) z = 0;

      let incipit = shuffledIncipit[z].incipit; // Prendo gli incipit in maniera ciclica, ho meno probabilità di pescarne 2 o più uguali
      contentDescription = incipit + " | ";

      z++;
    } else {
      console.log("no incipit");
    }

    if (arrayCriteri.length > 0) {
      const shuffledCriteri = arrayCriteri.sort(() => 0.5 - Math.random());

      // Get sub-array of first n elements after shuffled
      let selectedCriteri = shuffledCriteri.slice(0, 9);
      let nRand = 9; // Totale parole da generare randomicamente (3 per il title + 6 per la description), questo mi permette di fare tutto in un for unico da 9 cicli e distinguere il contenuto del title a quello della description a seconda dell'indice (da 0 a 2 per il title e da 3 a 8 per la description)

      // Generazione pezzi stringa title e description
      for (i = 0; i < nRand; i++) {
        let string = selectedCriteri[i].criterio;
        let words = string.split(" ");

        words.forEach((word, index) => {
          if (!avoidArr.includes(word))
            word = word.charAt(0).toUpperCase() + word.slice(1);

          if (index < words.length - 1) word += " ";

          // Tengo conto degli indici per evitare di fare 2 cicli (a 3 inizio a generare la stringa per la description)
          if (i < 3) contentTitle += word;
          else contentDescription += word;
        });

        if (i < nRand - 1) {
          if (i < 2) contentTitle += " | ";
          else if (i > 2) contentDescription += " | ";
        }
      }
    }

    arrTitleDescr[y] = { title: contentTitle, description: contentDescription };
  }
}

function saveData() {
  let selectedSchede = $(".checkEl:checked")
    .map(function () {
      return this.id;
    })
    .get();

  if (selectedSchede.length == 0) {
    alert("Selezionare un criterio per continuare");
  } else if ($("#stringa_orig").val() == "") {
    alert("Selezionare un archivio per continuare");
  } else {
    let action = "";

    if (pageType == "img") action = "saveDataImg";
    else action = "saveData";

    loadRandom(selectedSchede.length);

    let riskOverwrite = false;
    if (selectedView == "1" || selectedView == "3") {
      if (
        confirm(
          "Sei sicuro di voler salvare? Potresti sovrascrivere i dati esistenti"
        )
      ) {
        riskOverwrite = true;
      }
    }

    if (riskOverwrite == true || selectedView == "2")
      $.ajax({
        type: "POST",
        url: "backend/getSetData.php",
        data: {
          action: action,
          selectedSchede: selectedSchede,
          arrTitleDescr: JSON.stringify(arrTitleDescr),
          recursiveType: recursiveType
        },
        statusCode: {
          200: function (response) {
            // Success callback
            let res = JSON.parse(response);

            if (res == true) {
              reloadPage();
              //location.reload();
            } else {
              showErrorMsg();
            }

            $("#loaderIconTermEcc").hide();
          }
        }
      });
  }
}

// Funzione per testing per porre a NULL i valori di title e decription delle pagine
function emptyDb() {
  let selectedSchede = $(".checkEl:checked")
    .map(function () {
      return this.id;
    })
    .get();

  if (selectedSchede.length > 0) {
    if (confirm("Sei sicuro di voler procedere con la cancellazione?")) {
      if (pageType == "img") action = "emptyDbImg";
      else action = "emptyDb";

      let selectedTbl = $(".checkDel:checked")
        .map(function () {
          return this.value;
        })
        .get();

      $.ajax({
        type: "POST",
        url: "backend/getSetData.php",
        data: {
          action: action,
          selectedSchede: selectedSchede,
          selectedTbl: selectedTbl
        },
        statusCode: {
          200: function (response) {
            // Success callback
            let res = JSON.parse(response);

            if (res == true) {
              reloadPage();
              //location.reload();
            } else {
              showErrorMsg();
            }

            $("#loaderIconTermEcc").hide();
          }
        }
      });
    }
  } else {
    alert("Selezionare almeno un elemento");
  }
}

// Imposto l'id del preset corrente e chiamo le funzioni per aggiornare la visualizzazione di criteri, termini ed eccezioni
function selectedPreset(id_preset) {
  selectedPresetId = id_preset;
  loadCriteri(id_preset);
}

function selectedCat(categoriaCOD) {
  selectedCatCOD = categoriaCOD;
  loadCriteriCat(selectedCatCOD);
}

function selectAllPages() {
  $(".checkEl").not(this).prop("checked", this.checked);
}

function reloadPage() {
  let url = activePage + "?recursiveType=" + recursiveType;

  if (pageType == "img") url += "&pageType=img";
  if (selectedCatCOD != 0 && selectedCatCOD != undefined)
    url += "&categoriaCOD=" + selectedCatCOD;

  window.location.href = url;
}

// Controllo campi vuti o con solo spazi
function isEmptyOrSpaces(str) {
  return str === null || str.match(/^ *$/) !== null;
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
