let arrayCriteri = new Array();
let arrayIncipit = new Array();
let arrTitleDescr = new Array();

let selectedPresetId = 0;
let selectedPresetNome = "";
let selectedEmptyCriterioId = 0;
let selectedEmptyCriterioNome = "";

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
  "e",
];

let contentTitle,
  contentDescription = "";

// Inizializzo la lista dei preset e delle pagine vuote al caricamento della pagina
window.addEventListener("load", function () {
  init();
});

function init() {
  loadPreset();
  loadEmptyCriterio();

  // Listener per check multiplo delle pagine vuote
  $("#checkAllPages").change(function () {
    $("input:checkbox").not(this).prop("checked", this.checked);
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

// Creo la lista di pagine vuote
function buildEmptyCriteriList(parsedEmptyCriteri) {
  var contentEmptyCriteri = "";

  $("#tbody").empty();

  for (i = 0; i < parsedEmptyCriteri.length; i++) {
    contentEmptyCriteri += "<tr id=" + parsedEmptyCriteri[i].pageID + ">";
    contentEmptyCriteri +=
      "<td colspan='1' class='row-index text-center'><input type='checkbox' class='checkPagina bigCheckbox' id=" +
      parsedEmptyCriteri[i].pageID +
      "></td>";
    contentEmptyCriteri +=
      "<td colspan='3' class='row-index text-center'><p>" +
      parsedEmptyCriteri[i].pageID +
      "</p></td>";
    contentEmptyCriteri +=
      "<td colspan='8' class='row-index text-center'><p>" +
      parsedEmptyCriteri[i].titolo_it +
      "</p></td>";
    contentEmptyCriteri += "</tr>";
  }

  // Inizializzo la lista dropdown solo se sto caricando la pagina (ed evitare inutili caricamenti)
  $("#tbody").append(contentEmptyCriteri);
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
      },
    },
  });
}

function loadEmptyCriterio() {
  jQuery.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: { action: "getEmptyCriteri" },

    statusCode: {
      200: function (data) {
        // Success callback
        var parsedEmptyCriteri = JSON.parse(data).emptyCriteri;
        buildEmptyCriteriList(parsedEmptyCriteri);
      },
    },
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
        console.log(response);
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
      },
    },
  });
}

function generaTitle() {
  loadRandom("SchKeywords1");
}

function generaDescription() {
  loadRandom("SchMetaDescr1");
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
  let selectedPages = $(".checkPagina:checked")
    .map(function () {
      return this.id;
    })
    .get();

  loadRandom(selectedPages.length);

  $.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: {
      action: "saveData",
      selectedPages: selectedPages,
      arrTitleDescr: JSON.stringify(arrTitleDescr),
    },
    statusCode: {
      200: function (response) {
        console.log("savedata");

        // Success callback
        let res = JSON.parse(response);

        if (res == true) {
          location.reload();
        } else {
          showErrorMsg();
        }

        $("#loaderIconTermEcc").hide();
      },
    },
  });
}

// Funzione per testing per porre a NULL i valori di title e decription delle pagine
function emptyDb() {
  $.ajax({
    type: "POST",
    url: "backend/getSetData.php",
    data: {
      action: "emptyDb",
    },
    statusCode: {
      200: function (response) {
        // Success callback
        let res = JSON.parse(response);

        if (res == true) {
          location.reload();
        } else {
          showErrorMsg();
        }

        $("#loaderIconTermEcc").hide();
      },
    },
  });
}

// Imposto l'id del preset corrente e chiamo le funzioni per aggiornare la visualizzazione di criteri, termini ed eccezioni
function selectedPreset(id_preset) {
  selectedPresetId = id_preset;
  loadCriteri(id_preset);
}

function selectAllPages() {
  $(".checkPagina").not(this).prop("checked", this.checked);
}

/* function selectedEmptyCriterio(id_emptycriterio) {
  selectedEmptyCriterioId = id_emptycriterio;
} */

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
