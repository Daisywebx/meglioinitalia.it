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
Dim SliderSize, SliderW, SliderH
Dim FotoGruppoSel, i_gruppo
Dim SQL, rs
Dim ParamBack
Dim Tabsel
Dim i

TabSel = 4
SchedaID = Request("ID")
If SchedaID="" OR IsNull(SchedaID) Then SchedaID = Request("SchedaID")
CategoriaID = Request("CategoriaID")
VariantiID = Request("VariantiID")
FotoGruppoSel = FixdatiInput(Request("FotoGruppoSel"))

If FotoGruppoSel="" OR IsNull(FotoGruppoSel) Then FotoGruppoSel=1
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")
BackPage =  "/easyStore/foto/FotoMod.asp?SchedaID="& SchedaID & ParamBack
If SchedaID="" OR IsNull(SchedaID) Then errore= errore + 1
UploadID = SchedaID

'***Dimensioni Slider
SliderSize = eval("opzStoreSliderSize" & FotoGruppoSel)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 


ConnectionApri()
If errore=0 Then
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT CatSchede.SchedaID, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.CategoriaID, CatSchede.SchFotoM, CatSchede.SchFoto, Categoria.CatNome" & LangAreaPred
	SQL = SQL & " FROM CatSchede LEFT JOIN Categoria ON Categoria.CategoriaID = CatSchede.CategoriaID"
	SQL = SQL & "  WHERE SchedaID=" & SchedaID
	'Response.Write(sql & "--------<br>")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		SchNome = rs("SchCod") & "  " & rs("SchNome" & LangAreaPred)
		CategoriaID = rs("CategoriaID")
		CategoriaNome = rs("CatNome"& LangAreaPred)
		foto = rs("SchFoto")
		fotom = rs("SchFotom")
		If (foto="" OR IsNull(foto)) AND fotom<>"" Then 
			foto = "/easyUp/store/" & Replace(fotom, "_m.", ".")
		End If
		fotom = BoxIcoPerc & fotom
	End If
	rs.Close
End If
set rs = Nothing
ConnectionChiudi()
 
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
.img-thumbnail{margin:2px;}
.preview img{
	max-width:100px;
	height:auto;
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
          <% Else %><div class="float-end"> <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"> <i class="fas fa-arrow-left"></i> <span><%= btnBack %></span> </button></div>
          <p>Questa pagina gestisce l'upload multiplo delle immagini per la scheda <strong><%= SchNome %></strong>.
            <% If StoreSlideGruppiMax>1 Then %>
            <br>
            Stai inviando le immagini per lo slide <strong><%= eval("opzStoreSliderEti"& FotoGruppoSel) %> </strong>.
            <% End If %>
            <!-- <br>
            La foto nel riquadro è <strong><%= SliderW %>*<%= SliderH %>px</strong>; lo zoom massimo è <strong><%= MaxZoomW %>*<%= MaxZoomH %></strong>px. Sono previste un massimo di <strong><%= StoreSlideFotoMax %> immagini per slide.</strong>--> 
            <br>
            Le immagini saranno automaticamente ridimensionate quando necesssario </p>
          
          <!--'*** INVIO Multiplo --> 
          
          <!--#include virtual="/js/jQuery-File-Upload/JFUploadFrm_inc.asp"-->
          
          <% End If 'errore %>
        </div>
        <!-- tab-content --> 
      </div>
      <!--tabbox--> 
      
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
<!-- #BeginEditable "scripting" --><!--#include virtual="/js/jQuery-File-Upload/JFUploadScript_inc.asp"--><!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>