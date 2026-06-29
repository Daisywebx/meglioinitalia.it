// Dropzone handler
// Last edit: 20/07/2022

var MaxFilesNumber = 4;

Dropzone.autoDiscover = false;

var uploader = document.querySelector("#uploader");
var newDropzone = new Dropzone(uploader, {
  autoProcessQueue: false, // Disable auto-upload on file drop
  acceptedFiles:
    ".7z,.bmp,.csv,.doc,.docx,.gz,.gzip,.jpeg,.jpg,.webp,.ods,.odt,.pdf,.png,.qt,.ram,.rar,.rtf,.tar,.tgz,.xls,.xlsx,.xml,.zip",
  parallelUploads: MaxFilesNumber, // Number of file uploaded at the same time
  addRemoveLinks: true,
  uploadMultiple: true,
  paramName: "file",
  maxFilesize: 10, // MB
  maxFiles: MaxFilesNumber, // Max nimber of uploadable files
  dictDefaultMessage: "Rilascia i file qui o clicca per selezionare",
  dictMaxFilesExceeded: "File non caricato, numero massimo di file raggiunto.",
  dictRemoveFile: "Rimuovi il file",
  dictInvalidFileType: "Tipo di file non supportato",

  accept: function (file, done) {
    console.log("uploaded");
    done();
  },
  init: function () {
    this.on("success", function (file, response) {
      if (JSON.parse(response) == true) {
        window.location = "./success.php?status=" + response; // Gestire pagina di risposta
      } else if (response == "fileuploaderror") {
        window.location = "./success.php?status=" + response; // Gestire pagina di risposta
      } else if (response == "nofile") {
        newDropzone.removeAllFiles(true);
        window.location = "./success.php?status=" + response; // Gestire pagina di risposta
      }
    });

    this.on("removedfile", function (file) {
      // Remove file from server
      $.ajax({
        url: "removeFromServer.php", // Gestire pagina di risposta
        type: "POST",
        data: { filename: file.name },
        success: function (result) {
          console.log(result); // Risposta file php
        },
        error: function () {
          console.log("error");
        },
      });

      console.log("removed > " + file.name);
    });

    this.on("addedfile", function (file) {
      //console.log("success > " + file.name);
    });
  },
});

function dropzoneFilesCount(event) {
  event.preventDefault();
  event.stopPropagation();
  if (newDropzone.files.length > 0) return true;
  else {
    alert("Errore, inserire i file richiesti");
    event.preventDefault();
    event.stopPropagation();
  }
}

function sendDropzoneFiles() {
  newDropzone.processQueue(); // Upload dei files
}