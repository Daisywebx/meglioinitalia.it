<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
If TipoUtente<Redazione Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina
TitoloPagina = "Elenco allegati"

Dim NewsTitolo, NewsAnteprima, NewsAnteprimaIco
Dim NewsVisibile, MenuParent, MenuParent2
Dim SQL, rs
Dim strLink
Dim ParamBack
Dim i	
Dim TabSel

TabSel = 7

PageID = FixNumInt(Request("PageID"),0)
ParamBack = ParamPagina(Request.QueryString, "PageID")
Paramback = ParamPagina(Paramback,"DocumentoID")
Paramback = ParamPagina(Paramback,"UploadID")
Paramback = ParamPagina(Paramback,"ID")
Paramback = ParamPagina(Paramback,"t")
Paramback = ParamPagina(Paramback,"ModuloID")
Paramback = ParamPagina(Paramback,"visibilita")
Paramback = ParamPagina(Paramback,"liv")
Paramback = ParamPagina(Paramback,"VediAdmin")

ConnectionApri()
NewsInfo(PageID) '''*** Informazioni generali pagina
backpage = ThisPage() & "?pageid=" & PageID

TitoloPagina = "<em>"& TitoloPagina &"</em>: " & NewsTitolo
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<link rel="stylesheet" type="text/css" href="/js/dropzone/basic.min.css">
<link rel="stylesheet" type="text/css" href="/js/dropzone/dropzone.min.css">
<style>
.form-floating{
  min-height:100px;
}
</style>
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" --> <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <% If PageID=0 or errore>0 Then %>
        <div class="alert alert-warning">
          <p>Nessun PageID selezionato o PageID non valido: la pagina potrebbe essere stata rimossa.</p>
        </div>
        <% Else %>
        <!--#include virtual="/easyAdmin/upload/DropFileInvia_inc.asp"-->
        <% End If %>
      </div>
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->
<script src="/js/dropzone/dropzone.min.js"></script> 
<script>
Dropzone.options.myAwesomeDropzone = {
  paramName: "file", // The name that will be used to transfer the file
  dictDefaultMessage: "<%= msgDropDefault %>",
  dictInvalidFileType: "<%= msgInvalidFileType %>",
  addRemoveLinks: true,
  acceptedFiles: "image/*,application/pdf,.doc,.docx,.xls,.xlsx,.csv,.tsv,.ppt,.pptx,.pages,.odt,.rtf,.txt,.zip,.rar",
  //uploadMultiple: true,
  maxFilesize: <%= MaxImgSize/1024/1024 %>, // MB
  maxFiles: 10,
  maxfilesexceeded: function(file) {
    this.removeAllFiles();
    this.addFile(file);
  },
  init: function(){
    //var th = this;
    this.on('error', function(file, errorMessage) {
      if (errorMessage.indexOf('Error 500') !== -1) {
        var errorDisplay = document.querySelectorAll('[data-dz-errormessage]');
        errorDisplay[errorDisplay.length - 1].innerHTML = 'Errore 500: errore nello script';
      }
    });
    // this.on("successmultiple", function (file) {
    //       alert("All files have uploaded ");
    // });
    this.on('queuecomplete', function(){
      location.reload();
    })
  },
};
</script> 
<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>