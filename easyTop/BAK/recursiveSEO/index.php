<!DOCTYPE html>
<!--[if lt IE 7]>      <html class="no-js lt-ie9 lt-ie8 lt-ie7"> <![endif]-->
<!--[if IE 7]>         <html class="no-js lt-ie9 lt-ie8"> <![endif]-->
<!--[if IE 8]>         <html class="no-js lt-ie9"> <![endif]-->
<!--[if gt IE 8]>      <html class="no-js"> <!--<![endif]-->
<html>
  <head>
    <meta charset="utf-8" />
    <meta http-equiv="X-UA-Compatible" content="IE=edge" />
    <title></title>
    <meta name="description" content="" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="./assets/style.css" />
    <link
      href="https://cdn.jsdelivr.net/npm/bootstrap@5.0.2/dist/css/bootstrap.min.css"
      rel="stylesheet"
      integrity="sha384-EVSTQN3/azprG1Anm3QDgpJLIm9Nao0Yz1ztcQTwFspd3yD65VohhpuuCOmLASjC"
      crossorigin="anonymous"
    />
    <script
      src="https://cdn.jsdelivr.net/npm/bootstrap@5.0.2/dist/js/bootstrap.bundle.min.js"
      integrity="sha384-MrcW6ZMFYlzcLA8Nl+NtUVF0sA7MsXsP1UyJoMp4YLEuNSfAP+JcXn/tWtIaxVXM"
      crossorigin="anonymous"
    ></script>
    <script
      src="https://code.jquery.com/jquery-3.6.0.min.js"
      integrity="sha256-/xUj+3OJU5yExlq6GSYGSHk7tPXikynS7ogEvDej/m4="
      crossorigin="anonymous"
    ></script>
    <!-- use version 0.19.1 -->
    <script
      lang="javascript"
      src="https://cdn.sheetjs.com/xlsx-0.19.1/package/dist/xlsx.full.min.js"
    ></script>
    <link
      rel="stylesheet"
      href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/css/font-awesome.min.css"
    />
  </head>
  <body>
    <div class="container">
      <p
        style="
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
        "
        id="errMsg"
      >
        <svg
          xmlns="http://www.w3.org/2000/svg"
          width="22"
          height="22"
          fill="currentColor"
          class="bi bi-exclamation-circle-fill"
          viewBox="0 0 16 16"
          style="margin-right: 10px"
        >
          <path
            d="M16 8A8 8 0 1 1 0 8a8 8 0 0 1 16 0zM8 4a.905.905 0 0 0-.9.995l.35 3.507a.552.552 0 0 0 1.1 0l.35-3.507A.905.905 0 0 0 8 4zm.002 6a1 1 0 1 0 0 2 1 1 0 0 0 0-2z"
          /></svg
        >Errore durante l'operazione
      </p>

      <div class="row" style="margin-top: 80px">
        <span
          ><a href="/5m/agenda.php">FiveMiles</a> -
          <a href="/easyTop/PresetElenco.asp">easyTOP</a>
        </span>
        <div class="col-sm-7" style="padding-top: 24px">
          <div style="width: 100%; position: relative">
            <div>
              <!-- <label value="iniziale">Stringa originale: </label><br /> -->
              <div class="dropdown">
                <button
                  style="width: 100%"
                  class="btn btn-secondary dropdown-toggle"
                  type="button"
                  id="presetDropdown-label"
                  data-bs-toggle="dropdown"
                  aria-expanded="false"
                >
                  <label value="no-preset">Seleziona un preset</label>
                </button>
                <ul
                  style="width: 100%"
                  class="dropdown-menu"
                  id="presetDropdown"
                ></ul>
              </div>
              <textarea
                disabled="true"
                name="stringa_orig"
                value=""
                id="stringa_orig"
                style="
                  white-space: pre-wrap;
                  width: 100%;
                  min-height: 350px;
                  height: 500px;
                  overflow-y: scroll;
                "
              ></textarea>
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

        <div class="col-sm-5" style="padding-top: 24px">
          <div class="table-responsive">
            <table class="table table-hover">
              <thead>
                <tr>
                  <th colspan="1" class="text-center">seleziona tutti<br><input type="checkbox" id="checkAllPages" class="bigCheckbox"></th>
                  <th colspan="3" class="text-center">Page ID</th>
                  <th colspan="8" class="text-center">Nome pagina</th>
                </tr>
              </thead>
              <tbody id="tbody"></tbody>
            </table>
          </div>
        </div>

<!--         <div class="col-sm-5" style="padding-top: 24px">
          <div class="dropdown">
            <button
              style="width: 100%"
              class="btn btn-primary dropdown-toggle"
              type="button"
              id="emptyCriteriDropdown-label"
              data-bs-toggle="dropdown"
              aria-expanded="false"
            >
              <label value="no-preset">Pagine senza criteri</label>
            </button>
            <ul
              style="width: 100%; max-height: 550px"
              class="dropdown-menu checkbox-menu allow-focus"
              id="emptyCriteriDropdown"
            ></ul>
          </div> -->
          <!--           <div>
            <label value="title-label">Title</label><br />
            <textarea
              name="SchKeywords1"
              id="SchKeywords1"
              style="
                width: 100%;
                min-height: 120px;
                max-height: 200px;
                margin-top: 20px;
                margin-bottom: 20px;
                overflow-y: scroll;
              "
            ></textarea>
            <button
              style="height: 40px"
              type="button"
              class="btn btn-danger"
              onclick="generaTitle()"
            >
              Genera Title
            </button>
          </div>
          <div style="margin-top: 50px">
            <label value="description-label">Description</label><br />
            <textarea
              name="SchMetaDescr1"
              id="SchMetaDescr1"
              style="
                width: 100%;
                min-height: 120px;
                max-height: 200px;
                margin-top: 20px;
                margin-bottom: 20px;
                overflow-y: scroll;
              "
            ></textarea>
            <button
              style="height: 40px"
              type="button"
              class="btn btn-warning"
              onclick="generaDescription()"
            >
              Genera Description
            </button>
          </div> -->
        </div>
        <button
          style="height: 40px; margin-top: 50px; width: 200px"
          type="button"
          class="btn btn-success"
          onclick="saveData()"
        >
          Salva i dati
        </button>
        <button
          style="
            height: 40px;
            margin-top: 50px;
            margin-left: 20px;
            width: 200px;
          "
          type="button"
          class="btn btn-danger"
          onclick="emptyDb()"
        >
          Svuota il DB
        </button>
      </div>
    </div>
    <!--[if lt IE 7]>
      <p class="browsehappy">
        You are using an <strong>outdated</strong> browser. Please
        <a href="#">upgrade your browser</a> to improve your experience.
      </p>
    <![endif]-->
  </body>
  <script src="populate.js" async defer></script>
</html>
