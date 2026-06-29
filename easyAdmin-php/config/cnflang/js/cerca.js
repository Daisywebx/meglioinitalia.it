let delayTimer, delayTimer2;

(() => {
  if (lang && lang != "") $("#langFiltro").val(lang);
  if (moduloid && moduloid != "") $("#moduloidFiltro").val(moduloid);

  $("#langFiltro").change(function () {
    lang = $("#langFiltro").val();
    filtra();
  });

  $("#moduloidFiltro").change(function () {
    moduloid = $("#moduloidFiltro").val();
    filtra();
  });

  $.ajax({
    url: "/easyAdmin-php/config/cnflang/initcerca.php",
    data: {
      boolFiltro: false,
      pg: currPage,
      searchTerm: currTermine,
      moduloid: moduloid,
      lang: lang,
    },
    type: "POST",

    success: function (data) {
      buildTable(data);

      delayTimer2 = setTimeout(function () {
        $("#tblLangBody").show();
      }, 300);
    },
    error: () => {
      $("#tblLangBody").hide();
    },
  });
})();

function filtra() {
  searchInputVal = $("#cercatermine").val();
  $("#tblLangBody").empty();
  if (!searchInputVal) {
    if ($("#tblLangBody").is(":visible")) $("#tblLangBody").hide();
  } else $("#tblLangBody").hide();

  clearTimeout(delayTimer);
  clearTimeout(delayTimer2);

  delayTimer = setTimeout(function () {
    $.ajax({
      url: "/easyAdmin-php/config/cnflang/initcerca.php",
      data: {
        cercatermine: searchInputVal,
        pg: currPage,
        moduloid: moduloid,
        lang: lang,
        boolFiltro: true,
      },
      type: "POST",

      success: function (data) {
        buildTable(data);

        delayTimer2 = setTimeout(function () {
          $("#tblLangBody").show();
        }, 300);
      },
      error: () => {
        $("#tblLangBody").hide();
      },
    });
  }, 300);
}

function buildTable(data) {
  var contentLista = "";
  var parsedList = JSON.parse(data).Lista;

  console.log(parsedList);

  if(parsedList.length == 0 && currPage > 1) goToPage(1);

  if (parsedList.length > 0) {
    for (i = 0; i < parsedList.length; i++) {
      contentLista +=
        "<tr class='trow'><td>" +
        parsedList[i].id +
        "</td><td>" +
        parsedList[i].chiave +
        "</td><td>" +
        parsedList[i].valore +
        "</td><td>" +
        parsedList[i].moduloid +
        "</td><td>" +
        parsedList[i].lang +
        "</td><td><a href='updateData.php?id=" +
        parsedList[i].id +
        "' class='btn btn-primary'>Edit</a></td><td><a href='deleteData.php?id=" +
        parsedList[i].id +
        "' class='btn btn-danger'>Delete</a></td></tr>";
    }

    // Inizializzo la lista dropdown
    $("#tblLangBody").append(contentLista);

    buildPagination(parsedList[0].numPagine);
  }
}

function buildPagination(numPagine) {
  $("#pagination").empty();

  contentPagination = "";

  if (numPagine > 1) {
    contentPagination +=
      "<nav><ul class='pagination justify-content-center'><li class='page-item disabled' id='nav-prev'> <button id='nav-prev-btn' type='button' class='btn btn-dark btnPagination' onclick='goToPage(" +
      (currPage - 1) +
      ")' tabindex='-1'>Previous</button></li>";

    for (let i = 1; i <= numPagine; i++) {
      contentPagination +=
        "<li class='page-item' id='nav-" +
        i +
        "'><button id='" +
        i +
        "' type='button' class='btn btn-light btnPagination' onclick='goToPage(" +
        i +
        ")' tabindex='-1'>" +
        i +
        "</button></li>";
    }

    contentPagination +=
      "<li class='page-item disabled' id='nav-next'><button id='nav-next-btn' type='button' class='btn btn-dark btnPagination' onclick='goToPage(" +
      (currPage + 1) +
      ")' tabindex='-1'>Next</button></li></ul></nav>";
  }

  $("#pagination").append(contentPagination);

  if (currPage >= numPagine) $("#nav-next-btn").attr("disabled", "disabled");
  else $("#nav-prev").removeAttr("disabled");

  if (currPage <= 1) $("#nav-prev-btn").attr("disabled", "disabled");
  else $("#nav-next").removeAttr("disabled");
}

function goToPage(page) {
  var termine = $("#cercatermine").val();

  var url =
    "/easyAdmin-php/config/cnflang/index.php?pg=" +
    page +
    "&cercatermine=" +
    termine +
    "&moduloid=" +
    moduloid +
    "&lang=" +
    lang;
  window.location = url;
  //liveSearchList(termine)
}
