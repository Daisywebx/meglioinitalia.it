<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcliv2 = "Proprietà avanzate"
TitoloPagina = etiInserisci & " / " & etiModifica 

CONST ComposizImg = False	'per eventuali icone - da finire

Dim ComposizioneID
Dim ComposizioneIDsel 	' segnala se sono state effettuate delle modifiche alla lista
Dim CompImg, CompGruppo, CompList
Dim arrRecord, TotRecord
Dim SQL, rs
Dim rowcount, bg
Dim i
Dim Conta
Dim bolCancella
Dim Tabsel

TabSel = 2
bolCancella = True

ComposizioneIDsel = FixNumInt(Request("ID"),0)
CategoriaCOD = Request("CategoriaCOD")
CompGruppo = FixNumInt(Request("CompGruppo"),0)
If CompGruppo = 0 Then CompGruppo = FixNumInt(Request("g"),0)

TabSel = TabSel & "." & CompGruppo
TitoloPagina = TitoloPagina & " " & arrComposizGruppo(CompGruppo)
'If CategoriaCOD="" Then CategoriaCOD = Request.Cookies("store")("CategoriaCOD")
'If CategoriaCOD<>"" Then Response.Cookies("store")("CategoriaCOD") = CategoriaCOD
'If CategoriaCOD<>"" Then CategoriaCOD = Left(CategoriaCOD,3)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'**** Ripristina ord. alfabetico
If request("ord")="abc" Then
	SQL = "UPDATE catcomposizione SET Complist=9999 WHERE (ModuloID=0 OR ModuloID=" & ModuloID& ") AND CompGruppo=" & CompGruppo
	Connection.Execute SQL
End If

'Conteggio Composiz Presenti
SQL = "SELECT DISTINCT(ComposizioneID) AS ID, Count(ComposizioneID) AS NumDuplicati"
SQL = SQL & " FROM CatSchede"		' & modTab
SQL = SQL & " GROUP BY ComposizioneID"
'Response.Write(SQL & "///<br />")
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close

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
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
        <div class="tab-content">
          <div class="h_title1"><%= btnAdd %> &nbsp;<%= arrComposizGruppo(CompGruppo) %></div>

          <form action="/easyStore/composiz/ComposizAgg.asp" method="post"  <% If ComposizImg=True Then %>enctype="multipart/form-data" <% End If %> name="Nuovo" id="Nuovo">
            <table width="100%" cellspacing="1" cellpadding="4" align="center" class="table table-bordered">
              <tr>
                <th><%= etiOrdina %></th>
                <th><%= arrComposizGruppo(CompGruppo) %> </th>
                <% If ComposizImg=True Then %>
                <th>Immagine/Logo</th>
                <% End If %>
                <th>&nbsp;</th>
              </tr>
              <tr>
                <td><input type="text" name="CompList" size="4" /></td>
                <td><%
		  	For i = 1 to LangMax
				If eval("lang"& i)= True Then 
					 If ModLingue>1 Then %>
                  <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" align="texttop" />
                  <% End If %>
                  <input name="Composizione<%= i %>" type="text" id="Composizione<%= i %>" class="form-control multilang" />
                  <br />
                  <% End If 
		  Next %></td>
                <% If ComposizImg=True Then %>
                <td><input name="CompImg" type="file" id="CompImg" class="form-control multilang" /></td>
                <% End If %>
                <td align="right"><input type="hidden" name="CompGruppo" value="<%= CompGruppo %>" />
                  <button class="btn btn-primary" type="submit"><i class="fas fa-plus" aria-hidden="true"></i> <%= BtnAdd %></button></td>
              </tr>
            </table>
          </form>
          <br />
          <%
'*** Seleziono composizioni create
SQL = "SELECT * FROM CatComposizione WHERE CompGruppo="& CompGruppo
'*** Attivare se suddivisi per categoria (da completare)
'SQL = SQL & "  AND CategoriaCOD="& CategoriaCOD
SQL = SQL & " ORDER BY CompList, Composizione" & suffix(LangPred)
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 

If not rs.EOF Then
%>
          <div class="h_title3"><%= etiElenco %> &nbsp;<%= arrComposizGruppo(CompGruppo)%></div>
          <table width="100%" align="center" cellpadding="4" cellspacing="1" class="table table-striped">
            <tr>
              <th width="20">ID</th>
              <th width="20"><%= etiOrdinamento %></th>
              <% If ComposizImg = True  Then %>
              <th width="20">Logo</th>
              <% End If %>
              <th><%= arrComposizGruppo(CompGruppo) %> <a href="<%= ThisPage %>?g=<%= CompGruppo %>&ord=abc')" class="btn btn-light"><i class="bi bi-sort-alpha-down"></i></a></th>
              <% If ComposizImg=True Then %>
              <th>Immagine/Logo</th>
              <% End If %>
              <th width="30" align="center"  nowrap="nowrap">Tot</th>
              <th width="30" align="center" ><%= BtnModifica %></th>
              <th width="30" align="center" ><%= BtnCancella %></th>
            </tr>
            <%
Do While Not rs.EOF
	rowcount = rowcount + 1
	CategoriaCOD = rs("CategoriaCOD")
	ComposizioneID = rs("ComposizioneID")
	CompGruppo = rs("CompGruppo")
	CompList = rs("CompList")
	CompImg = rs("CompImg")
	
	If CompImg<>"" Then 
		CompImg = "/easyUp/logo/" & rs("CompImg")
	Else
		CompImg = "/easyAdmin/common/images/spacer.gif"
	End If
	If CompList="9999" Then CompList=""
	If ComposizioneIDsel=ComposizioneID Then
		bg = "bg3"
	Else
		If (rowcount MOD 2)<> 0 Then ' colore righe alternate
			bg = "bg1"
		Else
			bg =" bg2"
		End If
	End If 	
%>
            <form action="/easyStore/composiz/ComposizAgg.asp" method="post" <% If ComposizImg=True Then %>enctype="multipart/form-data" <% End If %> name="FrmComposiz<%= ComposizioneID %>" id="FrmComposiz<%= ComposizioneID %>">
              <tr>
                <td align="right"><%= ComposizioneID %></td>
                <td align="center"  class="<%= bg%>"><input name="CompList" type="text" id="CompList" value="<%= CompList %>" size="2" /></td>
                <% If ComposizImg=True Then %>
                <td  class="<%= bg%>"><img src="<%= CompImg %>" /></td>
                <% End If %>
                <td  class="<%= bg%>"><%
	  For i = 1 to LangMax
		If eval("lang"& i)= True Then 
			If ModMultiLingua = True Then %>
                  <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>"/>
                  <% End If %>
                  <input name="Composizione<%= i %>" type="text" id="Composizione<%= i %>" value="<%= rs("Composizione"&suffix(i)) %>" class="form-control multilang" />
                  <br>
                  <% End If %>
                  <% Next %></td>
                <% If ComposizImg=True Then %>
                <td  class="<%= bg%>"><input name="CompImg" type="file" class="form-control multilang" value="<%= rs("CompImg") %>" ></td>
                <% End If %>
                <td width="30" align="center" class="<%= bg%>"><% If TotRecord>=0 Then %>
                  <strong><%= Conteggio(ComposizioneID, arrRecord) %></strong>
                  <% End If %>
                  &nbsp;</td>
                <td width="30" align="center" class="<%= bg%>"><input type="hidden" name="ComposizioneID" value="<%= rs("ComposizioneID") %>" />
                  <input type="hidden" name="CompGruppo" value="<%= rs("CompGruppo") %>" />
                  <button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                <td width="30" align="center" class="<%= bg%>"><% If BolCancella = True Then %>
                  <a class="btn btn-sm btn-danger" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="/easyStore/composiz/ComposizCanc.asp?ComposizioneID=<%= ComposizioneID %>&amp;g=<%= CompGruppo %>"><i class="fas fa-trash fa-lg bianco"></i></a>
                  <% Else %>
                  <a class="btn btn-sm btn-light" title="Cancellazione non consentita" data-bs-toggle="tooltip" href=""><i class="fas fa-trash fa-lg grigio"></i></a>
                  <% End If %>
                  
                  
                  
                  
                  </td>
              </tr>
            </form>
            <% 
	i = i + 1
	rs.MoveNext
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
        <!-- content --> 
      </div>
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
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
