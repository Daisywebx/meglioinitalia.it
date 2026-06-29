<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Preset SEO - "

Dim IncipitID, PresetID, AnagraficaID
Dim IncipitTesto, IncipitLang
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim pg, AdmPaging, strLink
Dim ordina, conta
Dim i, rowCount, bg
Dim Paramback

BackPage = "/easyTop/IncipitElenco.asp"

IncipitID = FixNumInt(request("IncipitID"),0)
PresetID = FixNumInt(request("PresetID"),0)
IncipitTesto = FixTesto(request("IncipitTesto"))
AnagraficaID = FixNumInt(request("IncipitID"),IDUtente)
IncipitLang = FixNumInt(request("IncipitLang"),LangPred)

If IncipitID = 0 Then 
	azione = "inserisci"
Else
	If request("canc") = "1" Then
		azione = "cancella"
	Else
		azione = "modifica"
	End If
End If
If TipoUtente=100 Then AnagraficaID = 0
If IncipitTesto="" AND (azione = "inserisci" OR azione = "modifica") Then
	msgErrore = "Non è stato inserito il testo dell'incipit"
	errore = errore + 1
End If

If PresetID>-1 Then response.Cookies("Adm-SEOPreset") = PresetID
ConnectionApri()
If azione = "inserisci" AND errore = 0 Then
	SQL = "INSERT INTO `seo_incipit`(`PresetID`, `IncipitTesto`, `IncipitLang`, `AnagraficaID`) VALUES ("& PresetID &",'"& IncipitTesto &"', "& IncipitLang &",  "& AnagraficaID&") "
	Connection.Execute SQL
	
	SQL = "SELECT LAST_INSERT_ID() as Last"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	IncipitID  = rs("Last")
	rs.close
	Set rs = Nothing
End If

If azione = "modifica" AND errore = 0 Then
	SQL = "UPDATE `seo_incipit` SET `PresetID`="& PresetID &", `IncipitTesto`='"& IncipitTesto &"',`IncipitLang`="& IncipitLang &",`AnagraficaID`= "& AnagraficaID&" WHERE IncipitID=" & IncipitID
	Connection.Execute SQL
End If

If azione = "cancella" Then
  SQL = "DELETE FROM `seo_incipit` WHERE IncipitID=" & IncipitID
  Connection.Execute SQL
End If
ConnectionChiudi()
If err>0 AND msgErrore="" Then msgErrore = err.description

BackPage = BackPage & "?IncipitID=" & IncipitID & "&PresetID=" & PresetID
TitoloPagina = TitoloPagina & UCASE(Azione)
pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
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
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" --><% 
If Err OR errore>0 Then
	RiepilogoErrori()
Else
	Response.Redirect backPage 
End If  ''errore>0 
%>
<!-- InstanceEndEditable --> </div>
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
