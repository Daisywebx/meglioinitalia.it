<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<!--#include virtual="/easyAdmin/media/arrSceltaSlider_inc.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 1
bcLiv2 = etiImmagini	'serve per i breadcrumbs
bclink = "/easyPages/FotoMod.asp"

TitoloPagina = "Configura animazione immagini"

Dim AnimazNome
Dim TitoloNews
'Dim FotoGruppo, FotoList
'Dim FotoID, Titolo, didascalia, FotoSeo
'Dim FotoZoomFile, FotoZoom, FotoZoomW, FotoZoomH
'Dim FotoCrop, FotoW, FotoH
'Dim FotoVisibile
'Dim ContaCampi
Dim conta
Dim ParamBack
'Dim gruppo_i
Dim SQL, rs
'Dim bg
Dim i
Dim PageGallery
Dim TabSel
'Dim nomeTbl

Tabsel = 4

PageID = request("PageID")
If PageID="" Then PageID = request("ID")
ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "FotoID")
'If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale
BackPage = "/easyPages/Foto/FotoMod.asp?" & ParamBack

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")


Set rs = Nothing
ConnectionChiudi()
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
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <form name="form1" method="post" action="../../easyPages/foto/ThisPage">
          Nota: ogni foto gruppo deve avere la sua animazione (dove lo memorizzo?).
          Dimensioni predef da config ma modificabili (per gruppo??? per animazione??)bottone per tornare a elenco foto. Creare nel DB i campi: AnimazNome, PrimaFotoAttiva, Prima foto Action (c'è già in foto extra: da usare), AnimazNavAuto (correggere AnimazNav)
            <table class="table table-striped" width="100%" cellspacing="0" cellpadding="0">
              <tr>
                <th>Nome dell'animazione</th>
                <td><input name="AnimazNome" type="text" value="<%= AnimazNome %>" size="30">&nbsp;</td>
                <td>&nbsp;</td>
              </tr>
              <tr>
                <th>Dimensioni</th>
                <td>Larghezza: <input name="AnimazW" type="text" value="<%= AnimazW %>" size="6">
                &nbsp;&nbsp;&nbsp;&nbsp; Altezza: <input name="AnimazH" type="text" value="<%= AnimazH %>" size="6"></td>
                <td>&nbsp;</td>
              </tr>
              <tr>
                <th>Libreria JS</th>
                <td><select name="AnimazJS" id="PageGallery">
                    <% For i=1 To Ubound(arrAnimaz,2) 
						If arrAnimaz(1,i)<>"" Then
						%>
                    <option value="<%= arrAnimaz(0,i) %>" <%= selected(arrAnimaz(0,i), PageGallery) %>><%= arrAnimaz(1,i) %></option>
                    <% 
						End If
					Next %>
                  </select></td>
                <td>&nbsp;solo per aldersoft</td>
              </tr>
              <tr>
                <th>Tipo di animazione</th>
                <td><select name="AnimazTipo" id="AnimazTipo">
                  <option value="1">Fading</option>
                  <option value="2">Spostamento orizzontale</option>
                </select></td>
                <td>&nbsp;</td>
              </tr>
              <tr>
                <th rowspan="2">Prima immagine grande</th>
                <td><p>
                  <label>
                    <input type="radio" name="PrimaFotoAttiva" value="radio" id="PrimaFotoAttiva_0">
                    No foto grande: solo icone</label>
                 
                </p></td>
                <td><p><br>
                </p></td>
              </tr>
              <tr>
                <td><label>
                  <input type="radio" name="PrimaFotoAttiva" value="radio" id="PrimaFotoAttiva_1">
                Prima foto grande</label></td>
                <td><label>
                  <input type="radio" name="AnimazNav" value="0" id="AnimazNav_0">
                  Immagine statica</label>
                  <br>
                  <label>
                    <input type="radio" name="AnimazNav" value="1" id="AnimazNav_1">
                    Frecce</label>
                  <br>
                  <label>
                    <input type="radio" name="AnimazNav" value="2" id="AnimazNav_2">
                Pager (pallini)<br>
                <br>
                  <input type="Checkbox" name="AnimazNavAuto" value="1" id="AnimazNavAuto">
Avanzamento automatico</label></td>
              </tr>
              <tr>
              <th>Azioni sulla foto grande</th><td><p>
                <label>
                  <input type="radio" name="PrimaFotoAction" value="0" id="PrimaFotoAction_0">
                  Nessuna</label>
                <br>
                <label>
                  <input type="radio" name="PrimaFotoAction" value="1" id="PrimaFotoAction_1">
                  Shadowbox</label>
                <br>
                <label>
                  <input type="radio" name="PrimaFotoAction" value="2" id="PrimaFotoAction_2">
                  Zoom sovrapposto (Overlay)</label>
                <br>
                <label>
                  <input type="radio" name="PrimaFotoAction" value="3" id="PrimaFotoAction_3">
                  Zoom adiacente</label>
                <br>
              </p></td><td></td></tr>
              <tr>
                <th rowspan="2">Carosello miniature</th>
                <td><p>
                    <label>
                      <input type="radio" name="CaroselloAttiva" value="0" id="CaroselloAttiva_0">
                      Nessun carosello</label>
                  </p></td>
                <td>&nbsp;</td>
              </tr>
              <tr>
                <td ><label>
                    <input type="radio" name="CaroselloAttiva" value="1" id="CaroselloAttiva_1">
                    Carosello miniature</label></td>
                <td><p><strong>Orientamento:</strong></p>
                  <p>
                    <label>
                      <input type="radio" name="CaroselloDirez" value="0" id="CaroselloDirez_0">
                      Orizzontale</label>
                    <br>
                    <label>
                      <input type="radio" name="CaroselloDirez" value="1" id="CaroselloDirez_1">
                      Verticale</label>
                    <br>
                  </p>
                  <p><strong>Navigazione:</strong></p>
                  <p>
                    <label>
                      <input type="radio" name="CaroselloNaz" value="0" id="CaroselloNaz_0">
                      Icone affiancate</label>
                    <br>
                    <label>
                      <input type="radio" name="CaroselloNaz" value="1" id="CaroselloNaz_1">
                      Avanzamento automatico</label>
                    <br>
                    <label>
                      <input name="CaroselloNaz" type="radio" id="CaroselloNaz_2" value="2" checked="CHECKED">
                      Frecce</label>
                    <br>
                    <label>
                      <input type="radio" name="CaroselloNaz" value="3" id="CaroselloNaz_3">
                      Pager (pallini)</label>
                    <br>
                    <label>
                      <input type="radio" name="CaroselloNaz" value="4" id="CaroselloNaz_4">
                      Pager &quot;a blocchi</label>
                    &quot; <br>
                  </p></td>
              </tr>
              <tr>
                <td colspan="3" class="text-center"><input name="PageID" type="hidden" id="PageID" value="<%= PageID %>" />
                  <input name="ParamBack" type="hidden" id="ParamBack" value="<%= ParamBack %>" />
                  <button type="submit" class="btn btn-primary"><%= btnsubmit %></button></td>
              </tr>
            </table>
          </form>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
