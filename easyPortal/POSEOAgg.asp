<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 3

Dim PortaleID
Dim AnagraficaID, TipoAnagrafica
Dim TitoloPred
Dim Titolo, MetaDescr, Keywords, POSlug
Dim SQL, rs, strSQL
Dim conta, i
Dim ParamBack

errore = 0
strSQL = ""

PortaleID = FixNumInt(Request.Form("PortaleID"),0)
If TipoUtente=Redazione Then
	AnagraficaID = FixNumInt(Request("AnagraficaID"),0)
End If
If AnagraficaID = 0 Then AnagraficaID = IDUtente
Titolo = Fixtesto(Request("titolo"))
MetaDescr = Fixtesto(Request("MetaDescr1"))
keywords = Fixtesto(Request("keywords1"))
POSlug = CreaSlug(Request("POSlug"))
ParamBack = Request("Paramback")

Titolo = replace(Titolo,"""","&#8221;")
If keywords<>"" Then 
	keywords = Left(keywords,300)
Else
	keywords = ""
End If
If MetaDescr<>"" Then 
	MetaDescr = RemoveHtmlTag(MetaDescr)
	MetaDescr = Left(MetaDescr,600)
Else
	MetaDescr = ""
End If
If POSlug = "" Then
	POSlug = CreaSlug(Titolo)
Else
	POSlug = CreaSlug(POSlug)
End If
		
'*** backpage
backpage = "/easyPortal/POSEOMod.asp"
If ParamBack<>"" Then
	If Instr(ParamBack,"back=key")>0 Then
		backpage = "/easyTop/SEORiepilogo.asp?mod=1&" & ParamBack 
	Else
		backpage = backpage & "?" & ParamBack
	End If
	backpage = backpage &"&PortaleID=" & PortaleID
Else
	backpage = backpage &"?PortaleID=" & PortaleID
End If

TitoloPagina = EtiKeywords
defaultTitle = cdsn & " - " & TitoloPagina
ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= defaultTitle %></title>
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
'**** verifica dati obbligatori
azione = "verifica"
If PortaleID = 0 Then 
	errorform "Errore tecnico. Per favore torna indietro e prova a ripetere l'invio dei dati", backpage
End If

If errore=0 Then
	'***Aggiorno dati (solo modifica)
	SQL = "UPDATE Portale SET POAzienda='" & Titolo & "'" & _
	", MetaDescr_it='" & MetaDescr & "'" & _
	", keywords_it='" & keywords & "'"& _
	", POSlug='" & POSlug & "'"& _
	" WHERE PortaleID="& PortaleID
'	Response.Write(SQL)
'	Response.End
	Connection.Execute SQL
End If
ConnectionChiudi()


If errore = 0 Then
	Response.Redirect backpage & "&save=1"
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
