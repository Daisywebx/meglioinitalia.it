<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<% 
If cint(tipoutente)<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 2
TitoloPagina = "Aggiorna modello"

Dim ModelloID, tipo
Dim ModelloNome
Dim SQL, rs

VariantiID = FixNumInt(Request("VariantiID"),0)
ModelloID = FixNumInt(Request("ModelloID"),0)
ModelloNome = Trim(Request.Form("ModelloNome"))
tipo = Request("tipo")

backpage = "ModelloMod.asp?VariantiID=" & VariantiID

'*** verifica dati
If ModelloNome="" Then 
	errorform "Si è verificato un errore tecnico, siete pregati di riprovare", backpage
Else
	ModelloNome = FixTesto(ModelloNome)
	ModelloNome = left(ModelloNome, 50)
End If

If ModelloID=0 Then
	azione = "inserisci"
Else
	azione = "modifica"
End If

ConnectionApri()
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
'SQL = "SELECT * FROM CatModelli"
If azione="inserisci" Then
	SQL = "INSERT INTO CatModelli (VariantiID,ModelloNome"& LangAreaPred &",tipo) VALUES ("
	SQL = SQL & VariantiID					'VariantiID
	SQL = SQL & ",'" & ModelloNome & "'" 	'ModelloNome
	SQL = SQL & ",'" & tipo & "')"		'tipo
Else
	SQL = "UPDATE CatModelli SET "
	SQL = SQL & " VariantiID=" & VariantiID
	SQL = SQL & ", ModelloNome"& LangAreaPred &"='" & ModelloNome & "'" 
	SQL = SQL & ", tipo='" & tipo  & "'"
	SQL = SQL & " WHERE ModelloID=" & ModelloID 
End If
'Response.Write(SQL)
'Response.End
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, connection, adOpenKeyset, adLockOptimistic 

If azione="inserisci" Then
	SQL = "SELECT MAX(ModelloID) as ModelloID FROM CatModelli"
	rs.Open SQL, connection, adOpenKeyset, adLockOptimistic 
	ModelloID = rs("ModelloID")
End If

Set rs = Nothing
ConnectionChiudi()

If VariantiID>0 Then Session("SessionxModelli") = VariantiID
If errore=0 Then Response.Redirect backpage & "&IDmodificato=" & ModelloID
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
