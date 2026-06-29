<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncMappe.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = FixNumInt(Request("ModuloID"),2)


Dim IDmodificato
Dim bg, rowCount
Dim SQL, rs, JoinSQL
Dim TotMappa
Dim arrRecord, TotRecord
Dim ContaInUso
Dim i
Dim TabSel
Dim paramback

TabSel = 6

rowCount = 0
ContaInUso = 0
IDmodificato = Request("ID")

JoinSQL = "MappaElenco Left JOIN ((MappaCoord LEFT JOIN TblRelazioni ON MappaCoord.MappaCoordID = TblRelazioni.MappaCoordID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) ON MappaElenco.MappaElencoID = MappaCoord.MappaElencoID"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'***Conta mappe
SQL = "SELECT count(MappaElencoID) as contamappa FROM MappaElenco"
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If rs.EOF Then
	TotMappa  = 0
Else
	TotMappa  = cint(rs("contamappa"))
End If
rs.close

'***Mappe in uso
SQL = "SELECT MappaElenco.MappaElencoID, MappaElenco.MappaNome"& LangArea &", count(MappaCoord.MappaCoordID) as conta FROM " & JoinSQL
SQL = SQL & " WHERE TblRelazioni.SchedaID>0"
SQL = SQL & " GROUP BY MappaElenco.MappaElencoID"
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close

TitoloPagina = etiElenco & " " & etiMappe
pageMetaTitle = CDSN & " "& etiPDC&": " & EtiEditor
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" --><!-- #EndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
        <div class="tab-content">
          <div class="h_title1">Nuova Mappa</div>
          <form action="/easyMap/MappaElencoAgg.asp" method="post" name="NuovaZonaMappa" id="NuovaZonaMappa">
            <table class="table table-sfondo">
              <tr align="center">
                <th>Nome Mappa</th>
                <% If cnfMapScripting = 2 Then 'Flash %>
                <th>Nome File</th>
                <th>Nome Img</th>
                <th>Width</th>
                <th>Height</th>
                <% Else 'Google %>
                <th>Start Lat</th>
                <th>Start Lng</th>
                <th>Visualizzazione</th>
                <th>Start Zoom</th>
                <% End If %>
                <th>&nbsp;</th>
              </tr>
              <tr align="center">
                <td><input class="form-control" name="MappaNome<%= LangAreaPred %>" type="text" id="MappaNome<%= LangAreaPred %>" size="20" /></td>
                <% If cnfMapScripting = 2 Then 'Flash %>
                <td><input class="form-control" name="MappaFile" type="text" id="MappaFile" size="30" /></td>
                <td><input class="form-control" name="MappaImg" type="text" id="MappaImg" size="20" /></td>
                <td><input class="form-control" name="MappaW" type="text" id="MappaW" size="6" /></td>
                <td><input class="form-control" name="MappaH" type="text" id="MappaH" size="6" /></td>
                <% Else 'Google %>
                <td><input class="form-control" name="StartLat" type="text" id="StartLat" size="20" /></td>
                <td><input class="form-control" name="StartLng" type="text" id="StartLng" size="20" /></td>
                <td><select name="Mappastile">
                    <option value="ROADMAP">ROADMAP </option>
                    <option value="SATELLITE" >SATELLITE </option>
                    <option value="HYBRID">HYBRID </option>
                    <option value="TERRAIN" selected="selected">TERRAIN</option>
                  </select></td>
                <td><select name="StartZoom">
                    <% For i= 1 to 20 %>
                    <option value="<%= i %>" <%= selected(i,6) %>><%= i %></option>
                    <% Next %>
                  </select></td>
                <% End If %>
                <td><input class="form-control" type="hidden" name="MappaElencoID" value="<%= MappaElencoID %>" />
                  <input class="form-control"  type="hidden" name="ModuloID" id="ModuloID" value="<%= ModuloID %>" />
                  <button class="btn btn-primary" type="submit"><%= BtnInserisci %></button></td>
              </tr>
            </table>
          </form>
          <%
'***** Inizia elenco mappe presenti
SQL = "SELECT `MappaElencoID`, `MappaNome"& LangAreaPred &"`, `MappaList`"
If cnfMapScripting = 2 Then 'Flash
	SQL = SQL & ", `MappaFile`, `MappaW`, `MappaH`, `MappaImg`"
Else 'Google
	SQL = SQL & ", `StartLat`, `StartLng`, `MappaStile`, `StartZoom`"
End If
SQL = SQL & " FROM MappaElenco"
SQL = SQL & " ORDER BY MappaList, MappaNome"& LangArea
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If rs.EOF Then
	Response.Write("<div class=""alert alert-warning""><p>Nessuna mappa impostata!</p></div>")
Else
%>
          <br />
          <div class="h_title3">Elenco mappe disponibili</div>
          <table align="center" cellpadding="2" cellspacing="1" class="table table-striped">
            <tr align="center">
              <th>ID</th>
              <th> Ordina</th>
              <th>Mappa</th>
              <%  If cnfMapScripting = 2 Then 'Flash %>
              <th>Nome File</th>
              <th>Nome Img</th>
              <th>Width</th>
              <th>Height</th>
              <% Else 'Google %>
              <th>Start Lat</th>
              <th>Start Lng</th>
              <th>Visualizzazione</th>
              <th nowrap>Start Zoom</th>
              <th nowrap class="text-right">In uso</th>
              <% End If %>
              <% If opzMapAree = True Then %>
              <th nowrap="nowrap"><%= etiZona %></th>
              <% End If %>
              <th colspan="2"><%= etiAzioni %></th>
            </tr>
            <%
	Do While Not rs.EOF
		rowCount = rowCount+1
		MappaElencoID = rs("MappaElencoID")
		If cstr(IDmodificato) = cstr(MappaElencoID) Then
			bg = " class=""bg3"""
		Else
			bg = ""
		End If 
		'*** ContaInUso
		ContaInUso = 0
		For i=0 to TotRecord
			If arrRecord(0,i)=MappaElencoID Then
				ContaInUso = cdbl(arrRecord(2,i))
				Exit for
			End If
		Next
%>
            <form action="/easyMap/MappaElencoAgg.asp" method="post" name="modulo<%= MappaElencoID %>" id="modulo<%= MappaElencoID %>">
              <tr <%= bg%>>
                <td ><%= MappaElencoID %></td>
                <td nowrap="nowrap" ><% If rowCount>1 Then %>
                  <a href="/easyMap/MappaOrdina.asp?list=<%= rowCount-1 %>&amp;MappaElencoID=<%= MappaElencoID %>"><span class="fas fa-arrow-up page-liv1"></span></a>
                  <% End If %>
                  &nbsp;
                  <% If rowCount<TotMappa Then %>
                  <a href="/easyMap/MappaOrdina.asp?list=<%= rowCount+1 %>&amp;MappaElencoID=<%= MappaElencoID %>"><span class="fas fa-arrow-down page-liv1"></span></a>
                  <% End If %></td>
                <td ><input class="form-control" name="MappaNome<%= LangAreaPred %>" type="text" id="MappaNome<%= LangAreaPred %>" value="<%= rs("MappaNome" & LangAreaPred) %>" size="30" /></td>
                <% If cnfMapScripting = 2 Then 'Flash %>
                <td ><input class="form-control" name="MappaFile" type="text" id="MappaFile" value="<%= rs("MappaFile") %>" size="30" /></td>
                <td ><input class="form-control" name="MappaImg" type="text" id="MappaImg"  value="<%= rs("MappaImg") %>" size="20" /></td>
                <td ><input class="form-control" name="MappaW" type="text" id="MappaW" value="<%= rs("MappaW") %>" size="6" /></td>
                <td ><input class="form-control" name="MappaH" type="text" id="MappaH" value="<%= rs("MappaH") %>" size="6" /></td>
                <% Else 'Google %>
                <td ><input class="form-control" name="StartLat" type="text" id="StartLat" value="<%= rs("StartLat") %>" size="14" /></td>
                <td ><input class="form-control" name="StartLng" type="text" id="StartLng" value="<%= rs("StartLng") %>" size="14" /></td>
                <td ><select name="Mappastile">
                    <option value="ROADMAP" <%= selected("ROADMAP",rs("MappaStile")) %>>ROADMAP </option>
                    <option value="SATELLITE" <%= selected("SATELLITE",rs("MappaStile")) %>>SATELLITE </option>
                    <option value="HYBRID" <%= selected("HYBRID",rs("MappaStile")) %>>HYBRID </option>
                    <option value="TERRAIN" <%= selected("TERRAIN",rs("MappaStile")) %>>TERRAIN</option>
                  </select></td>
                <td ><select name="StartZoom">
                    <% For i= 1 to 20 %>
                    <option value="<%= i %>" <%= selected(i,rs("StartZoom")) %>><%= i %></option>
                    <% Next %>
                  </select></td>
                <td class="text-right"><%= ContaInUso %></td>
                <% End If %>
                <% If opzMapAree = True Then %>
                <td class="text-center"><button title="<%= etiZona %>" data-bs-toggle="tooltip" type="button" class="btn btn-sm btn-light" onClick="goToURL('parent','/easyMap/MappaAreeMod.asp?ModuloID=<%= ModuloID %>&MappaElencoID=<%= MappaElencoID %>');return false"><i class="fas fa-sitemap fa-2x link-dark"></i></button></td>
                <% End If %>
                <td class="text-center"><input class="form-control" type="hidden" name="MappaElencoID" value="<%= MappaElencoID %>" />
                  <input class="form-control" type="hidden" name="ModuloID" value="<%= ModuloID %>" />
                  <button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                <td class="text-center"><% If ContaInUso=0 Then %>
                  <a data-bs-toggle="tooltip" title="<%= eticancella %>" href="/easyMap/MappaElencoCanc.asp?MappaElencoID=<%= MappaElencoID%>&amp;ModuloID=<%= ModuloID %>"><i class="bi bi-trash3 fa-lg text-danger"></i> </a>
                  <% Else %>
                  <a data-bs-toggle="tooltip" title="Cancellazione disabilitata - <%'= MsgHelpCancella %>" href="#"><i class="fas fa-trash-alt fa-lg grigio"></i></a>
                  <% End If %></td>
              </tr>
            </form>
            <% 
	rs.movenext
	Loop 
	%>
          </table>
          <% 
End If 'rs.EOF
rs.Close
Set rs = Nothing 
ConnectionChiudi()
  %>
        </div>
        <!--tabcontent--></div>
      <!--tabbox--> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate -->
</html>
