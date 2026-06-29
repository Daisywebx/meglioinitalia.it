<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 3
TitoloPagina = "Rimuovi prodotto dalla Categoria"
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<% If cnfAttivaResponsive=1 Then %>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<% End If %>
<meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<meta name="robots" content="noindex, nofollow">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<!--#include virtual="/easyAdmin/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="no-js">
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore <a href="http://browsehappy.com/">aggiorna il tuo browser</a> per avere un'esperienza di navigazione migliore.</p><![endif]-->
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/inc/AdmMenu_inc.asp" -->
  
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
    <%
Dim PortaleID
Dim CancID
Dim SQL, rs
Dim conferma
Dim ParamBack
Dim i
Dim item
Dim TotDati

i = 0
azione = "verifica"

CancID = Trim(Request("cid"))
PortaleID  = Trim(Request("PortaleID"))
conferma = Trim(Request("conferma"))
backpage = "/easyPortal/AdmSchedaMod.asp?ID=" & PortaleID
ParamBack = Request("ParamBack")
If ParamBack<>"" Then backpage = backpage &  ParamBack
ParamBack = Request("ParamBack")
If ParamBack<>"" Then backpage = backpage &  ParamBack

If PortaleID="" OR IsNull(PortaleID) Then
	errorform "Non è stata indicata la scheda", backpage
End If

ConnectionApri()
If PortaleID<>"" Then
	suffix(langpred) = "_" & l(langPred)
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT SubCatNome" & suffix(langpred) &", CatNome" & suffix(langpred) 
	SQL = SQL & " FROM (PortalexCategoria  LEFT JOIN Categoria ON PortalexCategoria.CategoriaID=Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN SottoCategoria ON PortalexCategoria.SubcatID=SottoCategoria.SubcatID"
	SQL = SQL & " WHERE PortalexCategoria.ID=" & CancID 
	'Response.Write(SQl)
	'Response.End
	rs.Open SQL, Connection
	If rs.EOF then	
		TotDati = -1
		errorform "La categoria selezionata non è stata trovata", backpage
	Else
		CategoriaNome = rs("CatNome" & suffix(langpred))
	End If
	rs.close
	Set rs = Nothing
End If

If errore=0 Then
	If conferma = "True" Then
		SQL = "DELETE  FROM PortalexCategoria WHERE ID=" & cancID & " AND PortaleID=" & PortaleID
		Connection.Execute SQL
	Else 'conferma = False
%>
    <form action="<%= ThisPage() %>" method="post" name="cancella" id="cancella">
      <div class="msgerror">
        <p>Stai per rimuovere il cliente selezionato dalla categoria: <br />
<strong><%= CategoriaNome %></strong>
          <br />
          Sei sicuro di volere procedere? </p>
        <div class="ui-widget">
          <div class="ui-state-error ui-corner-all" style="padding: 0 .7em;">
            <span class="ui-icon ui-icon-alert" style="float: left; margin-right: 0.3em;"></span> <strong>ATTENZIONE!</strong> L'azione non può essere annullata.
          </div>
        </div>
        <div align="center"><br />

          <input type="hidden" name="ParamBack" value="<%= Request.Form("ParamBack") %>" />
          <input type="hidden" name="PortaleID" value="<%= PortaleID %>" />
          <input type="hidden" name="cid" value="<%= CategoriaID %>" />
          <input type="hidden" name="conferma" value="True" />
          <button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-primary"><%= btnAnnulla %></button>
          <button type="submit" class="btn btn-primary"><%= BtnCancella %></button>
        </div>
      </div>
    </form>
    <% 
	End If '*** CONFERMA
End If 'errore=0
ConnectionChiudi()
	
If errore = 0 AND Conferma="True" Then
	Response.Redirect backpage
End If
%>
    <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap-->

<div class="overlay"></div>
<!--#include virtual="/easyAdmin/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>

