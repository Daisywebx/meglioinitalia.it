<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<% 
If cint(tipoutente)<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
TitoloPagina = "Cancella modello"
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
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
    <%
Dim ModelloID
Dim conferma
Dim SQL, rs
Dim SQL2
Dim item, fixitem

ModelloID = FixNumInt(Request("ModelloID"),0)
VariantiID = FixNumInt(Request("VariantiID"),0)
conferma= FixBoolean(Request("conferma"))

backpage = "ModelloMod.asp?VariantiID=" & VariantiID
If ModelloID = "" Then
	errorForm "<p>Occorre inserire il numero del modello da cancellare<br />", backPage
End If

If errore=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT CatModelli.*, Varianti.VarNome" & LangArea
	SQL = SQL & " FROM CatModelli Left JOIN Varianti ON CatModelli.VariantiID=Varianti.VariantiID"
	SQL = SQL & " WHERE ModelloID= " & ModelloID 
	rs.Open SQL, Connection
	If rs.EOF then
		azione = "verifica"
		errorform "Il modello selezionato non &egrave; presente nell'elenc", backpage
	Else
		If conferma = True AND errore = 0 Then
			SQL2 = "DELETE FROM CatModelli WHERE ModelloID= " & ModelloID 
			Connection.Execute SQL2
			
			SQL2 = "DELETE FROM catschedexmodelli WHERE ModelloID=" & ModelloID 
			Connection.Execute SQL2
		Else
	%>
    <form action="<%= ThisPage %>" method="post" name="cancella" id="cancella">
      <table width="100%" bgcolor="#FFFFFF">
        <tr>
          <td><p class="alert alert-danger"><%= UCASE(rs("VarNome"&LangAreaPred)) %>&nbsp;<b><%= rs("ModelloNome"&LangAreaPred) %></b></p>
            <br><%= msgOperazioneIrreversibile %></p>
            <div align="center">
              <%
	  
	  FOR each item in Request.QueryString
		fixItem =  Request( item ) 
		fixItem = Server.HTMLEncode(fixItem)
	  %>
              <input name="<%=item%>" type="hidden" value="<%= fixItem %>" />
              <%
	  NEXT %>
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button type="button" class="btn btn-light" onClick="window.location.href='<%= backpage %>'"><%= btnAnnulla %></button>
                       
              <button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
            </div></td>
        </tr>
      </table>
    </form>
    <% 		End If '*** CONFERMA
	End If ' rs.EOF
	rs.Close
	Set rs = Nothing
	ConnectionChiudi()
ENd If

If conferma = True AND errore = 0 Then
	Response.Redirect backpage
End If
%>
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
