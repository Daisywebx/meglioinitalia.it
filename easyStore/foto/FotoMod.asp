<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If %>
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
ModuloID = 2
bcLiv2 = etiGallery


Dim UploadID		'serve per l'upload
Dim SchedaID, SchNome
Dim fotom, foto
Dim FotoGruppoSel, i_gruppo
Dim SliderSize, SliderW, SliderH
Dim SQL, rs
Dim ParamBack
Dim Tabsel
Dim i, i_slide

TabSel = 4
SchedaID = Request("ID")
If SchedaID="" OR IsNull(SchedaID) Then SchedaID = Request("SchedaID")
FotoGruppoSel = FixNumInt(Request.QueryString("FotoGruppo"),1)
'strJavascriptOnInit = strJavascriptOnInit & "$( ""#tabs"" ).tabs({ active: "& FotoGruppoSel-1 &" });" 

ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
ParamBack = ParamPagina(ParamBack, "FotoGruppo")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")
BackPage =  StoreElencoBack & "?" & ParamBack
If SchedaID="" OR IsNull(SchedaID) Then errore= errore + 1
UploadID = SchedaID

ConnectionApri()
If errore=0 Then
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT CatSchede.SchedaID, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchFotoM, CatSchede.SchFoto FROM CatSchede"
	SQL = SQL & "  WHERE SchedaID=" & SchedaID
	'Response.Write(sql & "--------<br>")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		SchNome = rs("SchCod") & "  " & rs("SchNome" & LangAreaPred)
		foto = rs("SchFoto")
		fotom = rs("SchFotom")
		If (foto="" OR IsNull(foto)) AND fotom<>"" Then 
			foto = "/easyUp/store/" & Replace(fotom, "_m.", ".")
		End If
		fotom = BoxIcoPerc & fotom
	End If
	rs.Close
End If
TitoloPagina = "Immagini - " & SchNome
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<style>
/* CSS preimage*/
.prev_container {
	/*overflow: auto;*/
	width: 120px;
	text-align: center;
}
.prev_thumb {
	width: 120px;
	height: 80px;
	margin: 0 auto;
}
</style>
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <% If errore>0 Then  %>
          <div class="alert alert-warning">
            <p>Scheda non trovata</p>
          </div>
          <% Else %>
          <div class="row">
            <div class="col-sm-8">
              <p>Questa pagina gestisce l'inserimento e la visualizzazione delle immagini per la scheda <strong><%= SchNome %></strong>. Le immagini saranno visualizzate seconto il layout selezionato (animato o statico) per un massimo di <strong><%= StoreSlideFotoMax %> immagini per slide</strong>
                <% If StoreSlideGruppiMax>1 Then %>
                e sono suddivise in <strong><%= StoreSlideGruppiMax %> slides o gruppi</strong> indipendenti:
                <ul><% 
			For i_slide=1 to StoreSlideGruppiMax 
				SliderSize = eval("opzStoreSliderSize" & i_slide)
				SliderW = eval("Slider"& SliderSize & "W")
				SliderH = eval("Slider"& SliderSize & "H") 
				%>
                <li><%= eval("opzStoreSliderEti" & i_slide ) %> (<strong><%= SliderW %></strong> x <strong><%= SliderH %></strong>)</li>
                <% next %>
                </ul>
                <% End If %>
                <p>L'immagine varra automaticamente ridimensionata, se necessario ma sarrà comunque possibile correggere manualmente l'adattamento automatico.
                <% If AdvUploadIco = False Then %>
                L'<strong>icona verrà creata automaticamente</strong>
                <% End If %>
              </p>
            </div>
            <div class="col-sm-4 text-center mb-3">
              <% If FotoExtraIcoAuto=True AND StoreSlideFotoMax>0 Then %>
              <% If bolEsisteImg(fotom) Then %>
              <a href="<%= Foto %>" title="Immagine visibile al pubblico" data-bs-toggle="tooltip" data-lightbox="gallery" target="_blank"><img src="<%= EsisteImg(fotom) %>" style="max-width:120px" class="img-thumbnail" /></a> <br />
              <%= etiPreview %>&nbsp;<%= etiIcona %> <br>
             
              <button class="btn btn-sm btn-danger" title="<%= etiCancella %> icona anteprima" data-bs-toggle="tooltip" onClick="window.location.href='/easyStore/foto/FotoCanc.asp?ModuloID=<%= ModuloID %>&ID=<%= SchedaID %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>';return false;"><i class="fas fa-times"></i> <%= etiCancella %></button>&nbsp;&nbsp;&nbsp;<button class="btn btn-sm btn-info" title="Aggiorna icona di Categoria" data-bs-toggle="tooltip" onClick="window.location.href='/easyAdmin/categorie/CategoriaIcoUpd.asp?SchedaID=<%= SchedaID %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>';return false;"><i class="fas fa-sitemap"></i> <%= etiIcona %> &nbsp;<%= etiCategoria %></button>
              <% Else  %>
              <img src="/easyUp/nofoto.jpg" data.toggle="tooltip" title="Nessuna icona di anteprima disponibile. L'icona verrà creata automaticamente inviando la prima immagine" width="80"  />
              <% End If 'Not IsNull(fotom)  %>
              <% End If 'FotoExtraIcoAuto=True %>
            </div>
          </div>
          <%
'*** Icona Scheda manuale 0 no photo gallery 
		If FotoExtraIcoAuto=False OR StoreSlideFotoMax=0 Then %>
          <form action="/easyStore/foto/FotoAgg.asp" method="post" enctype="multipart/form-data" name="StoreUpload" id="StoreUpload">
            <div class="panel panel-default">
              <div class="panel-heading bg-arancio">
                <h4 class="panel-title"><%= etiIcona %>&nbsp;<%= etiPreview %></h4>
              </div>
              <table class="table table-sm table-bordered">
                <tr>
                  <td width="120" rowspan="2" class="text-center" ><% If bolEsisteImg(fotom) Then %>
                    <a href="<%= Foto %>" title="Immagine visibile al pubblico" data-bs-toggle="tooltip" data-lightbox="gallery" target="_blank"><img src="<%= fotom %>" class="img-fluid" style="max-width:100px;"></a> <br /><span class="helptext piccolo"><%= fotom %></span> <br />
                     <button type="button" class="btn btn-info btn-sm" title=" <%= EtiCropImage %>" data-bs-toggle="tooltip" onClick="window.location.href='/<%= modTitolo %>/Foto/FotoCrop.asp?UploadID=<%= SchedaID %>&FotoGruppoSel=0&ModuloID=<%= ModuloID %><%= Paramback %>'"><i class="bi bi-crop"></i></button>
                    &nbsp; &nbsp;
                    <button class="btn btn-sm btn-danger" title="<%= etiCancella %>" data-bs-toggle="tooltip" onClick="window.location.href='/easyStore/foto/FotoCanc.asp?ModuloID=<%= ModuloID %>&ID=<%= SchedaID %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>';return false;"><i class="fas fa-times"></i></button>
                    <% Else  %>
                    <img src="/easyUp/nofoto.jpg" alt="Nessuna foto inviata" width="100"  />
                    <% End If %></td>
                  <td ><%= etiIcona %>&nbsp;<%= etiPreview %> <%= FncIconHelp("ATTENZIONE! Questa immagine verrà usata esclusivamente come icona della scheda e NON COMPARIRA' nella scheda di dettaglio.<ul><li>Se l'icona non viene inviata, l'<strong>icona verrà creata automaticamente a partire dalla foto disponibile</strong>. </li><li>Se viene inviata solo l'icona, <strong>sostituirà l'icona preesistente</strong> senza sostituire l'immagine nella scheda.</li></ul>") %></td>
                  <td ><input name="IcoUp" type="file" id="IcoUp" size="50" /></td>
                  <td><input type="hidden" name="SchedaID" value="<%= SchedaID %>" />
                    <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                    <button type="submit" class="btn btn-primary"><i class="bi bi-cloud-upload"></i> &nbsp;<%= EtiInviaImg %></button></td>
                </tr>
               
<!--                <tr>
                  <td ><%= EtiFoto %> Scheda <%= FncIconHelp(MsgHelpImg) %> <% 'Silvia 2018-06-15 NON Ricordo a cosa diamine serve!!!!!  %></td>
                  <td ><input name="FotoUp" type="file" id="FotoUp" size="50" /></td>
                  <td class="text-right"></td>
                </tr>-->
              </table>
            </div>
          </form>
          <% End If ' StoreSlideFotoMax//FotoExtraIcoAuto   %>
          
          <!--#include virtual="/easyStore/Foto/FotoExtraMod.asp"-->
          <% End If 'errore %>
        </div>
      </div>
      <% ConnectionChiudi() %>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --> 
<script src="/js/jquery-util/jquery.preimage.js"></script> 
<script>
  $(document).ready(function() {  
	//Anteprima upload
	$('.filestyle').preimage();
  
	// ICONA APERTA / CHIUSA PER COLLAPSE RIGA
	$('[data-bs-toggle="collapse"]').on('click',function(){
	  var objectID = $(this).attr("data-bs-target");
	  var rigaID = $(this).attr("data-rigaID");	
	  var btnClassOpen = "#BtnRow_" + rigaID + " .fa.fa-minus";
	  var btnClassClose = "#BtnRow_" + rigaID + " .fa.fa-plus";		//$("#my_id .my_class")
	  
	  $(objectID).on('shown.bs.collapse', function () {
		 $(btnClassClose).removeClass("fa-plus").addClass("fa-minus");
	  });
	  $(objectID).on('hidden.bs.collapse', function () {
		 $(btnClassOpen).removeClass("fa-minus").addClass("fa-plus");
	  });
	
	}); 
	
    var url = document.location.toString();
    if (url.match('#')) {
        $('#tabs a[href=#' + url.split('#')[1] + ']').tab('show');
    }

// //Gallery
    loadGallery(true, 'a.thumbnail, a.linkfoto');

    //This function disables buttons when needed
    function disableButtons(counter_max, counter_current){
        $('#show-previous-image, #show-next-image').show();
        if(counter_max == counter_current){
            $('#show-next-image').hide();
        } else if (counter_current == 1){
            $('#show-previous-image').hide();
        }
    }

    /**
     *
     * @param setIDs        Sets IDs when DOM is loaded. If using a PHP counter, set to false.
     * @param setClickAttr  Sets the attribute for the click handler.
     */

    function loadGallery(setIDs, setClickAttr){
        var current_image,
            selector,
            counter = 0;

        $('#show-next-image, #show-previous-image').click(function(){
            if($(this).attr('id') == 'show-previous-image'){
                current_image--;
            } else {
                current_image++;
            }

            selector = $('[data-image-id="' + current_image + '"]');
            updateGallery(selector);
        });

        function updateGallery(selector) {
            var $sel = selector;
            current_image = $sel.data('image-id');
            $('#image-gallery-caption').text($sel.data('caption'));
            $('#image-gallery-title').text($sel.data('title'));
            $('#image-gallery-image').attr('src', $sel.data('image'));
            disableButtons(counter, $sel.data('image-id'));
        }

        if(setIDs == true){
            $('[data-image-id]').each(function(){
                counter++;
                $(this).attr('data-image-id',counter);
            });
        }
        $(setClickAttr).on('click',function(){
            updateGallery($(this));
        });
    }


});
</script> 
<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>