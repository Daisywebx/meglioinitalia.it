<link rel="stylesheet" href="/js/jQuery-File-Upload/css/jquery.fileupload.css">
<link rel="stylesheet" href="/js/jQuery-File-Upload/css/jquery.fileupload-ui.css">
<noscript>
<link rel="stylesheet" href="/js/jQuery-File-Upload/css/jquery.fileupload-noscript.css">
<link rel="stylesheet" href="/js/jQuery-File-Upload/css/jquery.fileupload-ui-noscript.css">
</noscript>
<!-- azione del form definita da /jQuery-File-Upload/js/main.js-->
<form id="fileupload" method="POST" enctype="multipart/form-data">
  <div class="panel panel-default">
    <div class="panel-heading bg-arancio">
      <h4 class="panel-title">Upload immagini</h4>
    </div>
    <div class="panel-body">
      <p>Inizia l'upload selezionando i file sul tuo PC o trascinandoli all'interno di questo pannello. Ogni singolo file non deve avere un peso superiore a <strong><%= FormatNumber(MaxImgSize/(1024*1024),0) %></strong> MB.<br />
Il tempo di caricamento varia in funzione della velocità della tua connessione internet.</p>
      <div class="row fileupload-buttonbar">
        <div class="col-lg-7"> <span class="btn btn-success fileinput-button"> <i class="fa fa-plus"></i> <span>Seleziona files...</span>
          <input type="file" name="files[]" multiple>
          </span>
          <input name="ModuloID" type="hidden" value="<%= ModuloID %>">
          <input name="UploadID" type="hidden" value="<%= UploadID %>">
          <input name="FotoGruppo" type="hidden" value="<%= FotoGruppoSel %>">
          <button type="submit" class="btn btn-primary start"> <i class="fa fa-upload"></i> <span>Inizia upload</span> </button>
          <button type="reset" class="btn btn-warning cancel"> <i class="fa fa-ban-circle"></i> <span>Interrompi upload</span> </button>
          
          <!-- The global file processing state --> 
          <span class="fileupload-process"></span> </div>
        <!-- The global progress state -->
        <div class="col-lg-5 fileupload-progress fade"> 
          <!-- The global progress bar -->
          <div class="progress progress-striped active" role="progressbar" aria-valuemin="0" aria-valuemax="100">
            <div class="progress-bar progress-bar-success" style="width:0%;"></div>
          </div>
          <!-- The extended global progress state -->
          <div class="progress-extended">&nbsp;</div>
        </div>
      </div>
      <!-- The table listing the files available for upload/download -->
      <table role="presentation" class="table table-striped">
        <tbody class="files">
        </tbody>
      </table>
    </div>
  </div>
</form>
