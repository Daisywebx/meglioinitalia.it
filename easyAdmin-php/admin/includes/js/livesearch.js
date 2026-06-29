/*

Ultima modifica: 03-01-2025 Davide

Ricerca live con autosuggest 
*/

var timeout = null;
var searchResults = [];

var selectedVal = {
  ProdCod: "",
  ProdNome_it: "",
  ProdCodEAN: ""
}; // Elemento selezionato dalla lista dei risultati della ricerca con autosuggest

var addedVal = []; // Array contenente gli id degli elementi già aggiunti per evitare duplicazioni

$("#resList").hide();

/* window.onload(() =>{
}); */

function livesearch(type) {
  $("#resList").empty();
  $("#resList").hide();

  if (timeout !== null) {
    clearTimeout(timeout);
  }
  timeout = setTimeout(function () {
    searchVal(type);
  }, 400);
}

function searchVal(type) {
  $("#alert-search").hide();

  var data = {};

  switch (type) {
    case "cod":
      var item = document.getElementById("codSearch").value;

      data = {
        type: type,
        term: item
      };

      break;

    case "descr":
      var item = document.getElementById("descrSearch").value;

      data = {
        type: type,
        term: item
      };

      break;

    case "ean":
      var item = document.getElementById("eanSearch").value;

      data = {
        type: type,
        term: item
      };

      break;
  }

  if (data.term != "") {

    $.ajax({
      url: "/gestione-magazzino/includes/livesearch-new/search.php",
      type: "post",
      data: data,

      success: (res) => {
        if (JSON.parse(res) !== null) {
          if (type == "ean") {
            let parsedres = JSON.parse(res);
            let prodid = parsedres[0].ProdottoID;

            if (parsedres != null) {
              searchResults = parsedres;
              if (inserimentoAutomatico == 0) {
                buildList(res);
              } else {
                setRowData(prodid);
                $("#mainSearchForm").submit();
              }
            }
          } else {
            buildList(res);
          }
        } else {
          $("#alert-search").show();
          setTimeout(() => {
            $("#alert-search").hide();
          }, 3000);
        }
      },

      error: function (xhr, status, error) {
        // there was an error
      }
    });
  }
}

function buildList(res) {
  var parsedres = JSON.parse(res);
  var contentList = "";

  if (parsedres.length > 0) {
    searchResults = parsedres;
    parsedres.forEach((element) => {
      let etiValidita = "";
      let dateParse = "";

      if (element.ProdData3 == "0000-00-00 00:00:00") {
        etiValidita = "<span class='text-success'>In corso di validità</span>";
      } else {
        dateParse = Date.parse(element.ProdData3);
        let dateToday = new Date();

        if (dateParse < dateToday) {
          etiValidita = "<span class='text-danger'>Non più valida</span>";
        } else if (dateParse > dateToday) {
          etiValidita =
            "<span class='text-success'>In corso di validità</span>";
        }
      }

      contentList +=
        "<button type='button' onclick='setRowData(" +
        element.ProdottoID +
        ")' class='list-group-item list-group-item-action'>" +
        element.ProdCod + " - " + element.ProdNome_it + " - " + element.ProdCodEAN +
        "</button>";
    });

    $("#resList").append(contentList);
    $("#resList").show();
  } else {
  }
}

// Imposto i valori dei campi di ricerca a seconda dell'opzione selezionata dalla lista dei risultati della ricerca con autosuggest
function setRowData(prodID) {
  $("#resList").hide();

  if (searchResults.length > 0) {
    selectedVal = searchResults.find(
      (value) => parseInt(value.ProdottoID) == parseInt(prodID)
    );

    $("#prodidSearch").val(selectedVal.ProdottoID);
    $("#codSearch").val(selectedVal.ProdCod);
    $("#descrSearch").val(selectedVal.ProdNome_it);
    $("#eanSearch").val(selectedVal.ProdCodEAN);
  }
}
