<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2 

bcLiv2 = EtiCartellaColori
If lang=1 Then
	TitoloPagina = "Seleziona colori da immagine" 
Else
	TitoloPagina = "Color eyedropper"
End If

Dim cartellaID, coloreID, ColoriDefID
Dim NomeFile, ColAttach
Dim arrColori, TotColori
Dim CartellaNome, CartellaImg
Dim ColoreNome, ColoreCod, ColoreImg, ColList
Dim ColoreZoom, ColorLinkStart,ColorLinkStop
Dim SQL, rs
Dim list
Dim i, i_lang, color_i
Dim Paramback
Dim Tabsel

TabSel = 5

cartellaID  = FixNumInt(request("cartellaID"),0)
coloreID  = FixNumInt(request("coloreID"),0)

If CartellaID>0 Then
	ConnectionApri() 
	Set rs = Server.CreateObject("ADODB.Recordset")
	
	'*** Dati cartella
	SQL = "SELECT CartellaNome" & LangAreaPred &", CartellaImg FROM ColoriCartella WHERE ColoriCartellaID=" & CartellaID
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	If not rs.Eof Then
		CartellaNome = rs("CartellaNome"& LangAreaPred)
		CartellaImg = rs("CartellaImg")
		TitoloPagina = TitoloPagina & ": " & CartellaNome
	End If
	rs.Close

	SQL = "SELECT ColoriDefID, ColFile, ColAttach, ColList, ColCoordRGB, ColCoord, ColCodCliente, ColVisibile"
	For i = 1 to LangMax
	  If eval("lang"& i)= True Then
		SQL = SQL & ", ColNome" &suffix(i)
	  End If
	Next
	SQL = SQL & " FROM ColoriDef WHERE ColoriCartellaID=" & cartellaID & " ORDER BY ColList, ColNome" & LangAreaPred
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	'Response.Write(SQL)
	If not rs.Eof Then
		arrColori = rs.GetRows()
		TotColori = ubound(arrColori, 2)
		ColList = TotColori + 2
	Else
		TotColori = -1
		ColList = 1
	End If
	rs.Close
	Set rs = Nothing 
  	ConnectionChiudi()
Else
	TotColori = -1
End If
If CartellaImg<>"" Then 
	CartellaImg = "/easyUp/colori/" & CartellaImg
End If
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<style>
canvas {
  cursor: pointer;
}
#swatch {
	/* colore selezionato */
	width: 100px;
	height: 100px;
	border: 1px solid #000;
	text-align: center;
	vertical-align: middle;
	line-height: 100px;
	float:left;
	margin:0 15px 15px 0;
}
#jquery-dropper-hover-chip{
	/* preview colore sul cursore */
	border-radius:50%;
	margin:-20px 50px 0 0;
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
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
        <div class="tab-content">
          <div class="row">
            
            <div id="eyedropper-imgcont" class="col-sm-6 clearfix"><% If CartellaImg<>"" Then  %><img class="dropper" src="<%= CartellaImg %>">
              <hr>
              <% End If ' CartellaImg<>"" %>
              <div class="input-group">
                <form class="form-inline" action="CartellaUpdImmagine.asp" method="post" enctype="multipart/form-data" name="InviaImmagini" id="InviaImmagini">
                  <label>Upload nuova immagine</label>
                  <input name="foto" type="file" class="form-control" />
                  <input name="CartellaID" type="hidden" value="<%= CartellaID %>" />
                  <button type="submit" name="submit" class="btn btn-primary"><%= btnInvia %>&nbsp;</button>
                </form>
              </div>
              <!--input-group--> 
              
            </div>
            <div class="col-sm-6">
              <div class="text-right mb-3"><a class="btn btn-light" href="#" data-bs-toggle="modal" data-bs-target="#ModalColorChart" title="<%= etiPreview %>"><i class="fas fa-palette" aria-hidden="true"></i>&nbsp; <%= etiAnteprima %></a>&nbsp;&nbsp;<a href="/easyStore/colori/CartelleColori.asp?CartellaID=<%= CartellaID %>" class="btn btn-light"><i class="fas fa-arrow-left" aria-hidden="true"></i>&nbsp; <%= btnBack %></a></div>
              <% If CartellaID>0 Then %>
              <div class="panel panel-default">
                <div class="panel-heading bg-arancio">
                  <h4 class="panel-title">Aggiungi un nuovo colore nella cartella &nbsp;<%= UCASE(CartellaNome) %></h4>
                </div>
                <div class="panel-body">
                  <form action="/easyStore/colori/ColoreAgg.asp" method="post" <% If opzColoreTipo>=1 Then %>enctype="multipart/form-data"<% End If %> name="NuovoColDef" id="NuovoColDef">
                    <div id="swatch"></div>
                    <p>
                      <% If lang=1 Then %>
                      1 - Seleziona nell'immagine accanto il colore da aggiungere:
                      <%  Else %>
                      Please pick the color to be added:
                      <% End If %>
                      <br>
                      Hex
                      #
                      <input id="ColCoord" name="ColCoord" type="text" value=""  size="8" />
                      <br>
                      <br>
                      <% If TotColori>=0 Then %>Ultimo colore inserito: <strong><%= arrcolori(6,TotColori) %> &nbsp;<%= arrcolori(8,TotColori) %></strong> <% End If %></p>
                    <table class="table table-bordered" id="TblNuovoColore">
                      <tr>
                        
                          <th>2 - <%= etiColoreNome %>&nbsp; <%= FncIconRequired%></th>
                         <% If MostraColoreCod = True Then %>
                        <th><%= etiCodice %></th>
                        <% End If %>
                        <th width="120"><%= etiOrdinamento %>
                          <div class="float-end"><%= FncIconHelp("Ordinamento manuale. <br>Modificare solo se si desidera un ordinamento diverso da quello predefinito (alfabetico x nome)") %></div></th>
                      </tr>
                      <tr>
                       
                                                <td align="left"><% For i=1 to LangMax
				If Eval("lang"&i)=True Then %>
                          <% If ModMultiLingua=True Then %>
                          <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="16" height="14" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" align="texttop" />
                          <% End If %>
                          <input name="ColNome<%= i %>" class="form-control" type="text" size="26" />
                          <br />
                          <% End If
                Next %></td>
                     <% If MostraColoreCod = True Then %>
                        <td align="center"><span class="text-center">
                          <input name="ColCodCliente" class="form-control" type="text" <% If list<>0 AND list<>9999  Then %>value="<%= list %>"<% End If %>
 size="4" />
                          </span></td>
                        <% End If %>

                      <td align="center"><input name="ColList" type="text" id="ColList" size="2" value="<%= ColList %>"></td>
                      </tr>
                    </table>
                    <div class="text-center">
                      <input type="hidden" name="CartellaID" value="<%= CartellaID %>" />
                      <input type="hidden" name="ReturnPage" value="eyedropper" />
                      <button class="btn btn-primary" type="submit"><i class="fas fa-plus" aria-hidden="true"></i>&nbsp; <%= EtiInserisci %></button>
                    </div>
                  </form>
                </div>
              </div>
              <% End If 'CartellaID>0 %>
            </div>
          </div>
          <!--row--> 
        </div>
        <!--tab-content--> </div>
      <!--tabbox--> 

      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" --><% CreaModalColorChart("ModalColorChart") %><!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->
<%
If CartellaImg<>"" Then 
%>
<script src="/easyStore/colori/js/jquery.dropper.js"></script> 
<script>
$(document).ready(function(){
	$('.dropper').dropper({
	  clickCallback: function(color) {
		$('#swatch').css('background-color','#'+color.rgbhex).text(color.rgbhex);
		$('#ColCoord').val(color.rgbhex); 
	  } 
	});
	 
});
//function handleDropper() {
//  $('.dropper').dropper({
//	clickCallback: function(color) {
//	  $('#swatch').css('background-color','#'+color.rgbhex).text(color.rgbhex);
//	  $('#ColCoord').val(color.rgbhex); 
//	} 
//  });
//}
//strJavascriptOnInit = strJavascriptOnInit & "handleDropper();"&vbcrlf	
</script>
<% End If %>
<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
