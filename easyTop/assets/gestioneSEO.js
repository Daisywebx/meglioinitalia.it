/* 
File di gestinoe Parole Chiave/Titoli in easyPages

Modifiche:
Data: 08/11/2023
Da: Davide
*/

/* var k = 0;
var i = 0; */
var row;
var content = ""; // Contenuto criteri, popolato sia per Title che per Description
var initializedTitle,
  initializedDescription = false; // Passa a true se i campi title e description sono stati popolati da valori iniziali

let dragindex = 0;
let clone = "";

function getValues(text = "", type, lingua, nomeCampo, id = 0) {
  if (text == "") {
    var quantity, length, presetID;
    presetID = $("#SEOpreset_" + lingua).val();

    if (presetID == "0") {
      alert("Seleziona un archivio prima di continuare");
    } else {
      if (type == "Title") {
        quantity = 3;
        length = 100;
      } else if (type == "Description") {
        quantity = 7;
        length = 250;
      }

      let data = {
        length: length,
        lang: lingua,
        qty: quantity, //numero stringhe seo
        presetID: presetID
      };

      $.ajax({
        url: "/easyTop/SeoGen_ajx.asp",
        type: "POST",
        data: data,
        success: function (result) {
          populateFields(result, lingua, nomeCampo, id, type);
          console.log(result);
        },
        error: function () {
          $("p#SEOesito1_" + nomeCampo).text(
            "Si è verificato un errore nella generazione della stringa!"
          );
        }
      });
    }
  } else {
    console.log("init");
    populateFields(text, lingua, nomeCampo, id, type);
  }
}

function populateFields(content, lingua, nomeCampo, id = 0, type) {
  let splitted = content.split("|");

  if (id != 0) {
    if (type == "Description" && id != "99") {
      // Se non è l'incipit prendo il valore alla posizione 1 e non 0
      $("#" + nomeCampo + id + "_" + lingua).val(
        splitted[1].trimStart().trimEnd()
      );
    } else if (type == "Title" || id == "99") {
      $("#" + nomeCampo + id + "_" + lingua).val(
        splitted[0].trimStart().trimEnd()
      );
    }
  } else {
    if (type == "Description") {
      for (i = 1; i < splitted.length; i++) {
        $("#" + nomeCampo + i + "_" + lingua).val(
          splitted[i].trimStart().trimEnd()
        );
      }
      $("#" + nomeCampo + "99" + "_" + lingua).val(
        splitted[0].trimStart().trimEnd()
      );
    } else {
      for (i = 1; i <= splitted.length; i++) {
        $("#" + nomeCampo + i + "_" + lingua).val(
          splitted[i - 1].trimStart().trimEnd()
        );
      }
    }
  }

  buildSnippet(lingua);
}

function removeValue(lingua, nomeCampo, id) {
  $("#" + nomeCampo + id + "_" + lingua).val("");
  buildSnippet(lingua);
}

function createSwapList(lingua) {
  var presetID = $("#SEOpreset_" + lingua).val();
  var contentCriteri = "";
  var resCriteri;

  $("#listCriteriSwap_" + lingua).empty();

  if (presetID != 0) {
    let data = {
      length: 999999,
      lang: 0,
      // imposto la lingua a italiano per non avereproblemi col pescaggio (non ci sono termini nelle altre lingue) ma è corretta la riga sotto
      //lang: lingua,
      qty: 999999, //numero stringhe seo, limite alto (non dovrebbe esserci) in quanto devo prendere tutti i criteri
      presetID: presetID
    };

    $.ajax({
      url: "/easyTop/SeoGen_ajx.asp",
      type: "POST",
      data: data,
      success: function (result) {
        resCriteri = result.split("|").sort();
        let lengthCriteri = resCriteri.length;
        for (let i = 0; i < resCriteri.length; i++) {
          contentCriteri =
            '<input type="text" value="' +
            resCriteri[i].trimStart().trimEnd() +
            '" name="citerioSwap"' +
            i +
            ' id="citerioSwap"' +
            i +
            ' class="form-control"  draggable="true" ondragstart="drag(event)" style="margin-bottom: 5px; height: 25px; font-size:13px; cursor: pointer; border-radius: 0;" readonly>';

          $("#listCriteriSwap_" + lingua).append(contentCriteri);
        }

        let currOptTxt = $("#SEOpreset_" + lingua + " option:selected").text();
        $("#SEOpreset_" + lingua + " option:selected").text(
          currOptTxt + " (" + lengthCriteri + ")"
        );
        console.log(currOptTxt);
      },
      error: function () {
        console.log("Errore nella creazione della lista!");
      }
    });
  }
}

function buildSnippet(lingua) {
  var strTitle = $("#titolo" + lingua).val();
  var strDescr = "";

  var titleFields = $(".titleInput" + lingua);
  var descrFields = $(".descrInput" + lingua);

  var init = false;

  for (const [key, value] of Object.keys(titleFields)) {
    if (key < titleFields.length) {
      let id = titleFields[key].id.replace("Div" + lingua, "");
      let val = $("#" + id + lingua).val();

      if (val != "") {
        if (key == 0 || init == false) {
          strTitle += " | ";
          init = true;
        } else if (key < titleFields.length) {
          strTitle += " | ";
        }

        strTitle += val;
      }
    }
  }

  init = false;

  for (const [key, value] of Object.keys(descrFields)) {
    if (key < descrFields.length) {
      let id = descrFields[key].id.replace("Div" + lingua, "");
      let val = $("#" + id + lingua).val();

      if (val != "") {
        if (init == false) {
          init = true;
        } else if (key < descrFields.length && init == true) {
          strDescr += " | ";
        }
        strDescr += val;
      }
    }
  }

  $("#snippetTitle_" + lingua).text(strTitle);
  $("#snippetDescr_" + lingua).text(strDescr);
}

function drag(e) {
  e.dataTransfer.setData("text", e.target.value);
}

function allowDrop(e) {
  e.preventDefault();
}

function drop(e, lingua) {
  e.preventDefault();
  let data = e.dataTransfer.getData("text");

  $("#" + e.target.id).val(data);

  buildSnippet(lingua);
}

$(function () {
  $("#tbody-sortable1").sortable({
    distance: 5,
    delay: 100,
    opacity: 0.6,
    cursor: "grabbing",
    update: function (event, ui) {
      buildSnippet(linguaAttiva);
    }
  });
  $("#tbody-sortable2").sortable({
    distance: 5,
    delay: 100,
    opacity: 0.6,
    cursor: "grabbing",
    update: function (event, ui) {
      buildSnippet(linguaAttiva);
    }
  });
});
