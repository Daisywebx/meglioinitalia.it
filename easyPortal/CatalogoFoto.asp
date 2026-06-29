<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
If TipoUtente<30 Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
const fotoadv = False
TitoloPaginaBreve = "Immagini"
bcLiv1 = "Catalogo"
bclink1 = "/easyPortal/AccountCatalogo.asp"

Dim AnagraficaID, PortaleID, PoAzienda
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
SchedaID = FixNumInt(Request("ID"),0)
If SchedaID=0 Then SchedaID = FixNumInt(Request("SchedaID"),0)
FotoGruppoSel = FixNumInt(Request("FotoGruppoSel"),1)
AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)
PortaleID = FixNumInt(Request("PortaleID"),0)
UploadID = SchedaID
strJavascriptOnInit = strJavascriptOnInit & "$( ""#tabs"" ).tabs({ active: "& FotoGruppoSel-1 &" });" 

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
Set rs = Server.CreateObject("ADODB.Recordset")
'****Portale 
SQL = "SELECT PortaleID, PoAzienda FROM Portale"
If PortaleID = 0 Then
	SQL = SQL &  " WHERE AnagraficaID=" & AnagraficaID 
Else
	SQL = SQL &  " WHERE PortaleID=" & PortaleID 
End If
'Response.Write(SQL)
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	errore = errore + 1
	msgErrore = "pagina non trovata"
Else
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
End If
rs.close
TitoloPagina = PoAzienda & " - " & TitoloPagina

If errore=0 Then
	SQL = "SELECT CatSchede.SchedaID, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchFotoM, CatSchede.SchFoto FROM CatSchede"
	SQL = SQL & "  WHERE ANagraficaID="&ANagraficaID &" AND SchedaID=" & SchedaID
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
defaultTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= defaultTitle %></title>
<!-- #EndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- #BeginEditable "head" -->
<style>
/* CSS preimage*/
.preview img {
	width: 120px;
}
</style>
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" --> 
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <div class="tabbox"> 
            <!--include virtual="/easyPortal/menu/TabCatalogo_inc.asp"-->
            <div class="tab-content">
              <% If errore>0 Then  %>
              <div class="msgwarning">
                <p>Scheda non trovata</p>
              </div>
              <% Else %>
              <% 
Dim FotoID, Titolo, Didascalia, FotoSeo
Dim FotoCrop, FotoW, FotoH, FotoClassSpecial 
Dim FotoZoomFile, FotoZoom, FotoZoomW, FotoZoomH 
Dim arrFoto, TotFoto
Dim FotoGruppo, FotoList
Dim ContaCampi
Dim conta
Dim bg
Dim rs2, Sql2
Dim i_foto

ReDim titolo(LangMax)
ReDim didascalia(LangMax)
Redim FotoSeo(LangMax)

'*** Legge dati dal DB 
SQL = "SELECT FotoExtraID, Foto, FotoList, FotoW, FotoH, FotoZoom, FotoZoomW, FotoZoomH, FotoVisibile, FotoGruppo, FotoCrop, FotoClassSpecial"
For i_foto = 1 to LangMax
	If eval("lang"& i_foto)= True Then
		SQL = SQL & " , FotoExtra.FotoT"&suffix(i_foto)&", FotoExtra.FotoD" & suffix(i_foto) & ", FotoSeo" & suffix(i_foto)
	End If
Next
SQL = SQL & " FROM FotoExtra WHERE SchedaID=" & SchedaID
'If StoreSlideGruppiMax>1 Then
'	SQL  = SQL & " AND FotoGruppo="&FotoGruppoSel
'End if
SQL  = SQL & " ORDER BY FotoGruppo, FotoList"
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	azione = "inserisci"
	TotFoto = -1
Else
	azione = "modifica"
	arrFoto = rs.GetRows()
	TotFoto = UBound(arrFoto,2)
End If
rs.Close


'*** INVIO NUOVA IMMAGINE
If TotFoto<9 Then 
	FotoList = 1 
	For i = 0 to TotFoto
		If arrFoto(2,i) = FotoGruppoSel Then
		FotoList = FotoList +1
		End If
	Next	
%>
              <!--#include virtual="/js/jQuery-File-Upload/JFUploadFrm_inc.asp"-->
              
              <% 
End If 'INVIO NUOVA IMMAGINE

If StoreSlideFotoMax>0  Then 
%>
              <!--NAvigazione per gruppi/slide-->
              <div id="tabs">
                <%
'***Mostra foto suddivise per gruppo
'For i_gruppo=1 To StoreSlideGruppiMax
i_gruppo = 1
%>
<div class="clear" id="tabs-<%= i_gruppo %>">
<% If TotFoto>-1 Then %>
<div class="panel panel-default">
<div class="panel-heading">
      <h5 class="panel-title">Immagini pubblicate</h5>
    </div>
<div class="no-table-xs">
  <table align="center" cellpadding="2" cellspacing="1" class="table table-condensed table-bordered table-striped">
    <thead>
      <tr>
        <th class="text-center hidden-xs"><%= etiOrdinamento %></th>
        <th class="text-center"><%= EtiAnteprima %></th>
        <th class="hidden-xs text-center">Upload</th>
        <% If fotoadv = True Then %>
        <th class="text-center hidden-xs"><%= etiRicrea %></th>
        <th class="text-center hidden-xs"><%= etiCrop %></th>
        <% If StoreFotoClassSpecial=True Then %>
        <th class="text-center hidden-xs"><%= etiClassSpecial %></th>
        <% End If %>
        <% End If %>
        <th colspan="3" class="text-center"><%= etiAzioni %></th>
      </tr>
    </thead>
    <%
For i_foto=0 to TotFoto
	'If i_foto>=StoreSlideFotoMax Then Exit For

	'Filtra per Gruppo
	If arrFoto(9,i_foto)= i_gruppo Then 
		fotom = ""
		foto = ""
	'If i_foto<=TotFoto Then 
		FotoID = arrFoto(0,i_foto)
		Foto = arrFoto(1,i_foto)
		FotoList = arrFoto(2,i_foto)
		FotoW = arrFoto(3,i_foto)
		FotoH = arrFoto(4,i_foto)
		FotoZoom = arrFoto(5,i_foto)
		FotoZoomW = arrFoto(6,i_foto)
		FotoZoomH  = arrFoto(7,i_foto)
		FotoGruppo = arrFoto(9,i_foto)
		FotoCrop = arrFoto(10,i_foto)
		FotoClassSpecial= arrFoto(11,i_foto)
		ContaCampi = 11
		For i = 1 to LangMax
			If eval("lang"& i)= True Then
				ContaCampi = ContaCampi + 1
				titolo(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				didascalia(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				FotoSeo(i) = arrFoto(ContaCampi,i_foto)
			End If
		Next
	'End If
	If foto<>"" Then fotom = replace(foto,".","_m.")
	If fotom="" OR IsNull(fotom)  Then
		fotom = NoFotoStore
	Else
		fotom = eSIcoPerc & fotom
	End If
	If IsNull(FotoZoom) Then FotoZoom = 0
	If foto<>"" AND FotoZoom<>"0" Then
		FotoZoomFile = eSImgPerc & "zoom/" & replace(foto,".","_z.")
	Else
		FotoZoomFile = ""
	End If
	foto = eSImgPerc & foto
	If request("FotoID")=cstr(FotoID) Then
		bg = " class=""bg-success"""
	Else
		bg = ""
	End If
	conta = 1

  %>
                        <form action="/easyStore/foto/FotoExtraAgg.asp" method="post" enctype="multipart/form-data" name="FrmFoto<%= i_gruppo %>_<%= FotoList %>" id="FrmFoto<%= i_gruppo %>_<%= FotoList %>">
                          <tr <%= bg %>>
                            <td  class="hidden-xs" align="center" ><input name="FotoList" type="text" id="NewList" value="<%=FotoList%>" size="2" /></td>
                            <td class="td-30 text-center" ><a class="thumbnail" style="margin-bottom: 0px;" href="#" data-toggle="modal" data-title="<%= TitoloPagina %>" data-caption="<%= arrFoto(1,i_foto) %>" data-image="<%= Foto %>" data-image-id="" data-target="#image-gallery"> <img src="<%= fotom %>" style="width:100px;height:auto;" class="img-responsive" /></a>
                              <div id="prev_foto<%= FotoID %>"></div></td>
                            <td class="hidden-xs text-center" ><input name="foto" id="foto<%= FotoID %>" type="file" class="filestyle" data-input="false" data-iconName="fa fa-upload" data-buttonName="btn-default btn-sm" data-buttonText="&nbsp;<%= BtnScegliFile %>&nbsp;"></td>
                            <% If fotoadv = True Then %>
                            <td class="text-center hidden-xs" ><input name="FotoUpd" type="checkbox"  title="Aggiorna tutte le visualizzazioni disponibili dell'immagine" data-toggle="tooltip" id="FotoUpd" value="1"  /></td>
                            <td class="text-center hidden-xs" ><input name="FotoCrop" type="checkbox" id="FotoCrop" value="1" <%= checked(FotoCrop,1)%>  title="Adatta immagine alle proporzioni del contenitore" data-toggle="tooltip">
                              <input name="FotoCropOLD" type="hidden" value="<%= FotoCrop %>"></td>
                            <% If StoreFotoClassSpecial=True Then %>
                            <td class="text-center hidden-xs" ><input name="FotoClassSpecial" type="checkbox" id="FotoClassSpecial" value="1"  title="Attribuisci formattazione all'immagine" data-toggle="tooltip" <%= checked(FotoClassSpecial,1)%> /></td>
                            <% End If %>
                            <% End If	' fotoadv = True  %>
                            <td class="hidden-xs text-center" ><input type="hidden" name="CategoriaID" value="<%= CategoriaID %>" />
                              <input type="hidden" name="FotoID" value="<%= FotoID %>" />
                              <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                              <input type="hidden" name="SchedaID" value="<%= SchedaID %>" />
                              <input type="hidden" name="FotoAlredyUp" value="<%= arrFoto(1,i_foto) %>" />
                              <button class="btn btn-sm btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-toggle="tooltip"><i class="fa fa-refresh"></i><span class="visible-xs">&nbsp;&nbsp;Aggiorna</span></button></td>
                            <td class="text-center td-30"><a class="btn btn-sm btn-default" href="/easyAdmin/media/FotoElabora.asp?SchedaID=<%= SchedaID %>&f=<%= arrFoto(1,i_foto) %>&FotoID=<%= FotoID %>&amp;angle=90&FotoGruppoSel=<%= FotoGruppo %><%= ParamBack %>" title="<%= etiRotate %>&nbsp; 90°" data-toggle="tooltip"><i class="fa fa-repeat" aria-hidden="true"></i> <span class="visible-xs">&nbsp;&nbsp;<%= etiRotate %></span></a></td>
                            <td class="text-center td-30"><a class="btn btn-sm btn-default" title="<%= etiCancella %>" data-toggle="tooltip" href="/easyStore/foto/FotoExtraCanc.asp?confirm=True&ID=<%= SchedaID %>&amp;FotoID=<%= FotoID %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>"><i class="fa fa-trash-o fa-lg rosso"></i> <span class="visible-xs">&nbsp;&nbsp;<%= etiCancella %></span></a></td>
                          </tr>
                        </form>
                        <% 
		End If	'arrFoto(9,i_foto)= i_gruppo
	Next 'TotFoto
	%>
                      </table>
                    </div>
                  </div>
                  <!--panel-->
                  <% End If %>
                </div>
                <!--i_gruppo-->
                <%' Next 'StoreSlideGruppiMax %>
                <% End If 'StoreSlideFotoMax>0 %>
                <div class="clear"></div>
              </div>
              <!-- tabs --> 
              
              <!--Finestra modale gallery-->
              <div class="modal fade" id="image-gallery" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
                <div class="modal-dialog">
                  <div class="modal-content">
                    <div class="modal-header">
                      <button type="button" class="close" data-dismiss="modal"><span aria-hidden="true">×</span><span class="sr-only"><%= BtnChiudi %></span></button>
                      <h4 class="modal-title" id="image-gallery-title"></h4>
                    </div>
                    <div class="modal-body">
                      <div class="text-center"><img id="image-gallery-image" class="img-responsive" style="margin:0 auto;" src=""></div>
                      <div class="text-center" id="image-gallery-caption"></div>
                    </div>
                    <div class="modal-footer">
                      <div class="col-md-2">
                        <button type="button" class="btn btn-sm btn-default" id="show-previous-image"><i class="fa fa-chevron-left"></i> </button>
                      </div>
                      <div class="col-md-8"> </div>
                      <div class="col-md-2">
                        <button type="button" id="show-next-image" class="btn btn-sm btn-default"><i class="fa fa-chevron-right"></i> </button>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <!--modal - fine-->
              
              <% End If 'errore %>
            </div>
          </div>
          <% ConnectionChiudi() %>
          <!-- tabbox --> 
          <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menudx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --> 
  <!--#include virtual="/js/jQuery-File-Upload/JFUploadScript_inc.asp"--> 
  <script>
  $(document).ready(function() {  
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