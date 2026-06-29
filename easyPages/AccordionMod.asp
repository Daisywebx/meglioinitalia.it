<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = FixNumInt(Request("ModuloID"),1)
bcLiv2 = etiGestione & " " & lPagina

Dim TblRifID, UploadID		'serve per l'upload
Dim Titolo
Dim fotom, foto
Dim FotoGruppoSel, i_gruppo
Dim SliderSize, SliderW, SliderH
Dim SQL, rs
Dim ParamBack
Dim Tabsel
Dim i, i_slide

TabSel = 90
UploadID = FixNumInt(Request("ID"),0)
If UploadID = 0 Then UploadID = Request("PageID")
If UploadID = 0 Then UploadID = Request("SchedaID")
If UploadID = 0 Then UploadID = Request("EventiID")
If UploadID = 0 Then UploadID = Request("ID")
FotoGruppoSel = FixNumInt(Request("FotoGruppo"),1)
'strJavascriptOnInit = strJavascriptOnInit & "$( ""#tabs"" ).tabs({ active: "& FotoGruppoSel-1 &" });" 

If ModuloID = 1 Then 
	PageID = UploadID
	TblRifID = "PageID"
End If
If ModuloID = 2 Then
	SchedaID = UploadID
	TblRifID = "SchedaID"
End If
If ModuloID = 6 Then 
	EventiID = UploadID
	TblRifID = "EventiID"
End If

ParamBack = ParamPagina(Request.QueryString, TblRifID)
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "ModuloID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
ParamBack = ParamPagina(ParamBack, "FotoGruppo")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")
BackPage = "/easyPages/AccordionMod.asp?" & ParamBack
If eval(UploadID) = 0 Then errore= errore + 1

ConnectionApri()
If errore=0 Then
	
	SELECT CASE ModuloID
	Case 1
	SQL = "SELECT Titolo"& LangAreaPred &" as titolo, CategoriaID FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID WHERE Pages.PageID=" & UploadID
	
	Case 2
	SQL = "SELECT CONCAT_WS('_', CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &") as titolo, CategoriaID FROM CatSchede WHERE SchedaID=" & UploadID
	
	Case 6
	SQL = "SELECT EventiTitolo"& LangAreaPred &" as titolo, CategoriaID FROM Eventi WHERE EventiID=" & UploadID
	END SELECT
'	Response.Write(sql & "--------<br>")
'	Response.End
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		Titolo = rs("titolo")
		CategoriaID = rs("CategoriaID")
	End If
	rs.Close
End If
TitoloPagina = "Accordion - " & Titolo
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
            <p>Pagina o scheda non trovata</p>
          </div>
          <% Else %>
          
          <!--#include virtual="/easyPages/AccordionMod_inc.asp"-->
          <% End If 'errore %>
          </div><!--// tab-content-->
      </div><!-- // tabbox-->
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