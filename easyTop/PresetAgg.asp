<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
'*** REV Silvia 2020-12-16
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Archivio SEO - "

Dim PresetID, AnagraficaID
Dim PresetIDsel, PresetNome, PresetLang, PresetList, filtropreset
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim pg, AdmPaging, strLink
Dim ordina, conta
Dim Paramback
Dim i, rowCount, bg
Dim conferma

BackPage = "/easyTop/PresetElenco.asp"

PresetID = FixNumInt(request("PresetID"),0)  'devo filtrare eventuali cookies
PresetNome = FixTesto(request("PresetNome"))
AnagraficaID = FixNumInt(request("AnagraficaID"),IDUtente)
PresetLang = FixNumInt(request("PresetLang"),LangPred)
PresetList = FixNumInt(request("PresetList"),9999)
conferma = Request("conferma")
filtropreset = FixNumInt(Request("filtropreset"),0)
If PresetID = 0 OR request("azione")="inserisci" Then 
	azione = "inserisci"
	PresetID = 0		'attenzione! non pulire questa riga
Else
	If request("canc") = "1" OR (TipoUtente = 100 AND request("canc") = "9") Then
		azione = "cancella"
	Else
		azione = "modifica"
	End If
End If
If TipoUtente=100 Then AnagraficaID = 0
If PresetNome="" AND (azione = "inserisci" OR azione = "modifica") Then
	msgErrore = "Non è stato inserito il nome del nuovo Archivio SEO"
	errore = errore + 1
End If
'Response.Write(PresetID & "<br>")
'Response.Write(azione)
'Response.End

ConnectionApri()
If azione = "inserisci" AND errore = 0 Then
	SQL = "INSERT INTO `seo_preset`(`PresetNome`, `PresetList`, `PresetLang`, `AnagraficaID`) VALUES ('"& PresetNome &"', "& PresetList &", "& PresetLang &",  "& AnagraficaID&") "
	Connection.Execute SQL
	
	SQL = "SELECT LAST_INSERT_ID() as Last"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	PresetID  = rs("Last")
	rs.close
	Set rs = Nothing
End If

If azione = "modifica" AND errore = 0 Then
	SQL = "UPDATE `seo_preset` SET `PresetNome`='"& PresetNome &"',filtropreset='"& filtropreset &"',`PresetList`="& PresetList &",`PresetLang`="& PresetLang &",`AnagraficaID`= "& AnagraficaID&" WHERE PresetID=" & PresetID
	Connection.Execute SQL
End If

If azione = "cancella" Then
	'*** Verifica preset = 0
	If TipoUtente = 100 AND request("canc") = "9" AND conferma = "True" Then 
		conta = 0
	Else
	  SQL = "SELECT COUNT(CriterioID) as conta FROM seo_criteri WHERE PresetID=" & PresetID
	  Set rs = Server.CreateObject("ADODB.Recordset")
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  conta  = clng(rs("conta"))
	  rs.close
	  Set rs = Nothing
	End If
	If conta=0 OR conferma = "True" Then
	  SQL = "DELETE FROM `seo_criteri` WHERE PresetID=" & PresetID
	  Connection.Execute SQL
	  SQL = "DELETE FROM `seo_incipit` WHERE PresetID=" & PresetID
	  Connection.Execute SQL
	 ' Response.Write(SQL)
	  SQL = "DELETE FROM `seo_preset` WHERE PresetID=" & PresetID
	  Connection.Execute SQL
	  'Response.Write(SQL)
	Else
		errore = errore + 1
		msgErrore = "Non è possibile cancellare l'Archivio SEO poichè non è vuoto"
	End If
End If
ConnectionChiudi()
If err>0 AND msgErrore="" Then msgErrore = err.description

BackPage = BackPage & "?PresetID=" & PresetID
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
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <% 
If Err OR errore>0 Then
	If TipoUtente=100 Then
%>
      <form action="<%= ThisPage %>" method="post" name="cancella" id="cancella">
        <div class="alert alert-warning">
          <p>Stai per <strong>cancellare l'Archivio SEO <%= PresetNome %></strong> che contiene <strong><%= conta %></strong> criteri SEO<br><br /><%= msgOperazioneIrreversibile %> <br /><br />
            Verranno cancellati tutti i criteri SEO e le Description dell'Archivio SEO <strong><%= PresetNome %></strong></p>
        </div>
        <div align="center"><br>
          <input type="hidden" name="PresetID" value="<%= PresetID%>" />
           <input type="hidden" name="canc" value="9" />
          <input type="hidden" name="ParamBack" value="<%= ParamBack%>" />
          <input type="hidden" name="conferma" value="True" />
          <button type="button" class="btn btn-light" onClick="window.location.href='<%= BackPage %>'"><%= btnBack %></button>
          &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
          <button type="submit" class="btn btn-danger"><%= etiCancella %></button>
        </div>
      </form>
      <%
	Else	'TipoUtente 
		RiepilogoErrori()
	End If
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
