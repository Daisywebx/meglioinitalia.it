/* 
File di gestinoe Parole Chiave/Titoli in easyPages

Modifiche:
Data: 26/07/2024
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
let delayTimer, delayTimer2;

presetID = 0;

// Gestione btn Genera SEO
function getAllValues(lingua, id = 0) {
  getValues("", "Title", lingua, "Keywords", id);
  getValues("", "Description", lingua, "MetaDescr", id);
}

// Chiamo questa funzione al click di un opzione nella lista dei preset e riempo i campi title e description solo se sono tutti vuoti
function getAllValuesEmpty(lingua, id = 0) {
  var emptyFields = true;

  for (i = 1; i <= 3; i++) {
    let val = $("#Keywords" + i + "_" + lingua).val();

    if (val != "") {
      emptyFields = false;
    }
  }
  if (emptyFields == true) {
    for (i = 1; i <= 6; i++) {
      let val = $("#MetaDescr" + i + "_" + lingua).val();
      if (val != "") {
        emptyFields = false;
      }
    }

    if (emptyFields == true) {
      getValues("", "Title", lingua, "Keywords", id);
      getValues("", "Description", lingua, "MetaDescr", id);
    }
  }

  /*   if (emptyFields == false) {
    alert(
      "Impossibile completare l'operazione, c'è già qualche campo popolato."
    );
  } */
}

function getValues(text = "", type, lingua, nomeCampo, id = 0) {
  console.log("ciao");
  if (text == "") {
    var quantity, length;

    if (getCookie("presetID_" + lingua))
      presetID = getCookie("presetID_" + lingua);

    if (presetID == 0) {
      alert("Seleziona un archivio prima di continuare");
    } else {
      if (type == "Title") {
        quantity = 4;
        length = 100;
      } else if (type == "Description") {
        quantity = 7;
        length = 250;
      }

      let data = {
        length: length,
        lang: lingua,
        qty: quantity, //numero stringhe seo
        presetID: presetID,
        action: "getCriteri"
      };

      $.ajax({
        url: "/easyTop/assets/livesearch.php",
        type: "POST",
        data: data,
        success: function (result) {
          populateFields(result, lingua, nomeCampo, id, type);
        },
        error: function () {
          $("p#SEOesito1_" + nomeCampo).text(
            "Si è verificato un errore nella generazione della stringa!"
          );
        }
      });
    }
  } else {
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
        if (i == 1) {
          if ($("#Keywords1_" + lingua).val() == "" || splitted.length == 0) {
            $("#Keywords1_" + lingua).val(
              splitted[i - 1].trimStart().trimEnd()
            );
          }
        } else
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

function createSwapList(lingua, pid) {
  document.cookie = "presetID_" + lingua + "=" + pid;

  presetID = pid;

  var presetNome = $("#" + presetID).text();
  $("#cerca_" + lingua).val(presetNome);

  $("#SEOpreset_" + lingua).empty();
  if ($("#SEOpreset_" + lingua).is(":visible"))
    $("#SEOpreset_" + lingua).hide();

  //var presetID = $("#SEOpreset_" + lingua).val();
  var contentCriteri = "";
  var resCriteri;

  $("#listCriteriSwap_" + lingua).empty();

  if (presetID != 0) {
    let data = {
      length: 999999,
      lang: lingua,
      //imposto la lingua a italiano per non avereproblemi col pescaggio (non ci sono termini nelle altre lingue) ma è corretta la riga sotto
      //lang: lingua,
      qty: 999999, //numero stringhe seo, limite alto (non dovrebbe esserci) in quanto devo prendere tutti i criteri
      presetID: presetID,
      action: "getCriteri"
    };

    $.ajax({
      url: "/easyTop/assets/livesearch.php",
      type: "POST",
      data: data,
      success: function (result) {
        resCriteri = result.split("|").sort();
        let lengthCriteri = resCriteri.length;
        for (let i = 0; i < resCriteri.length; i++) {
          contentCriteri =
            '<input type="text" value="' +
            resCriteri[i].trimStart().trimEnd() +
            '" name="criterioSwap"' +
            i +
            ' id="criterioSwap"' +
            i +
            ' class="form-control"  draggable="true" ondragstart="drag(event)" style="margin-bottom: 5px; height: 25px; font-size:13px; cursor: pointer; border-radius: 0;" readonly>';

          $("#listCriteriSwap_" + lingua).append(contentCriteri);
        }

        let currOptTxt = $("#SEOpreset_" + lingua + " option:selected").attr(
          "name"
        );
        $("#SEOpreset_" + lingua + " option:selected").text(
          currOptTxt + " (" + lengthCriteri + ")"
        );
      },
      error: function () {
        console.log("Errore nella creazione della lista!");
      }
    });
  }
}

function buildSnippet(lingua) {
  //var strTitle = $("#titolo" + lingua).val();
  var strTitle = "";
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
          //strTitle += " | ";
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

  if(strDescr == "") strDescr = descrDefault // Se non ho nessun campo description, poolo lo snippet con la description di default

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

function initSortable(lang) {
  $("#tbody-sortable1_lang" + lang).sortable({
    distance: 5,
    delay: 100,
    opacity: 0.6,
    cursor: "grabbing",
    update: function (event, ui) {
      buildSnippet(linguaAttiva);
    }
  });
  $("#tbody-sortable2_lang" + lang).sortable({
    distance: 5,
    delay: 100,
    opacity: 0.6,
    cursor: "grabbing",
    update: function (event, ui) {
      buildSnippet(linguaAttiva);
    }
  });
}

function getPresetNome(preid) {
  let data = {
    searchItem: "",
    presetID: preid,
    action: "getPreset"
  };

  $.ajax({
    url: "/easyTop/assets/livesearch.php",
    data: data,
    type: "POST",

    success: function (data) {
      var contentLista = "";
      var parsedList = JSON.parse(data).List;

      if (parsedList.length > 0) {
        for (i = 0; i < parsedList.length; i++) {
          contentLista +=
            "<li id=" +
            parsedList[i].PresetID +
            " onClick='createSwapList(" +
            lingua +
            ", this.id)'><a class='dropdown-item' style='padding: 10px; white-space: normal !important; border-bottom: 0.5px solid #e8e8e8;border-top: 0.5px solid #e8e8e8;'>" +
            parsedList[i].PresetNome +
            "</a></li>";
        }

        // Inizializzo la lista dropdown
        $("#SEOpreset_" + lingua).append(contentLista);
        delayTimer2 = setTimeout(function () {
          $("#SEOpreset_" + lingua).show();
        }, 300);
      }
    },
    error: () => {
      $("#listaLiveDropdown").hide();
    }
  });
}

function liveSearchList(id, lingua, preid = 0) {
  const searchInputVal = $("#" + id).val();

  $("#SEOpreset_" + lingua).empty();
  if (!searchInputVal) {
    if ($("#SEOpreset_" + lingua).is(":visible"))
      $("#SEOpreset_" + lingua).hide();
  } else $("#SEOpreset_" + lingua).hide();

  if (!searchInputVal || searchInputVal == "") {
    presetID = 0;
    document.cookie = "presetID_" + lingua + "=" + presetID;
  }

  clearTimeout(delayTimer);
  clearTimeout(delayTimer2);

  let data = {
    searchItem: searchInputVal,
    presetID: preid,
    lang: lingua,
    action: "getPreset"
  };

  delayTimer = setTimeout(function () {
    $.ajax({
      url: "/easyTop/assets/livesearch.php",
      data: data,
      type: "POST",

      success: function (data) {
        var contentLista = "";
        var parsedList = JSON.parse(data).List;

        if (parsedList.length > 0) {
          if (preid != 0) {
            let presetNome;

            for (i = 0; i < parsedList.length; i++) {
              presetNome = parsedList[i].PresetNome;
            }

            $("#" + id).val(presetNome);
          } else if (preid == 0 || !preid) {
            for (i = 0; i < parsedList.length; i++) {
              contentLista +=
                "<li id=" +
                parsedList[i].PresetID +
                " onClick='createSwapList(" +
                lingua +
                ", this.id)'><a class='dropdown-item' style='padding: 10px; white-space: normal !important; border-bottom: 0.5px solid #e8e8e8;border-top: 0.5px solid #e8e8e8;'>" +
                parsedList[i].PresetNome +
                "</a></li>";
            }

            // Inizializzo la lista dropdown
            $("#SEOpreset_" + lingua).append(contentLista);
            delayTimer2 = setTimeout(function () {
              $("#SEOpreset_" + lingua).show();
            }, 300);

            if (!searchInputVal) {
              $("#listCriteriSwap_" + lingua).empty();
            }
          }
        }
      },
      error: () => {
        $("#listaLiveDropdown").hide();
      }
    });

    if (!searchInputVal) {
      presetID = 0;
    }
  }, 200);
}

function initSearchList(id, lingua, preid = 0) {
  const searchInputVal = $("#" + id).val();

  $("#SEOpreset_" + lingua).empty();
  if (!searchInputVal) {
    if ($("#SEOpreset_" + lingua).is(":visible"))
      $("#SEOpreset_" + lingua).hide();
  } else $("#SEOpreset_" + lingua).hide();

  let data = {
    searchItem: searchInputVal,
    presetID: preid,
    lang: lingua,
    action: "getPreset"
  };

  $.ajax({
    url: "/easyTop/assets/livesearch.php",
    data: data,
    type: "POST",

    success: function (data) {
      var contentLista = "";
      var parsedList = JSON.parse(data).List;

      if (parsedList.length > 0) {
        if (preid != 0) {
          let presetNome;

          for (i = 0; i < parsedList.length; i++) {
            presetNome = parsedList[i].PresetNome;
          }

          $("#" + id).val(presetNome);
        } else if (preid == 0 || !preid) {
          for (i = 0; i < parsedList.length; i++) {
            contentLista +=
              "<li id=" +
              parsedList[i].PresetID +
              " onClick='createSwapList(" +
              lingua +
              ", this.id)'><a class='dropdown-item' style='padding: 10px; white-space: normal !important; border-bottom: 0.5px solid #e8e8e8;border-top: 0.5px solid #e8e8e8;'>" +
              parsedList[i].PresetNome +
              "</a></li>";
          }

          // Inizializzo la lista dropdown
          $("#SEOpreset_" + lingua).append(contentLista);
          delayTimer2 = setTimeout(function () {
            $("#SEOpreset_" + lingua).show();
          }, 300);

          if (!searchInputVal) {
            $("#listCriteriSwap_" + lingua).empty();
          }
        }
      }
    },
    error: () => {
      $("#listaLiveDropdown").hide();
    }
  });

  if (!searchInputVal) {
    presetID = 0;
  }
}

function getCookie(name) {
  function escape(s) {
    return s.replace(/([.*+?\^$(){}|\[\]\/\\])/g, "\\$1");
  }
  var match = document.cookie.match(
    RegExp("(?:^|;\\s*)" + escape(name) + "=([^;]*)")
  );
  return match ? match[1] : null;
}
