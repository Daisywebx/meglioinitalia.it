<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<PortaleInsUtenti Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
TitoloPagina="Modifica/Aggiorna Inserzioni"
%>
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" --> 
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" --> 
      <% 
Dim IDinserzioni
Dim txt(3), num(3)
Dim descr, foto, prezzo
Dim SQL, rs
Dim i

IDinserzioni= Request("IDinserzioni")
CategoriaID = request("CategoriaID")
descr = request("descr")
prezzo = request("prezzo")
For i = 1 to 3
	txt(i) = request("txt0" & i)
	num(i) = request("num0" & i)
Next
backpage = "insModifica.asp"

'*** verifica dati
azione = "verifica"
If CategoriaID="" Then
	errorform "Non è stato scelto il settore dell'inserzione", backpage
End If
If descr="" Then
	errorform "Non  è stato inserito il testo dell'inserzione", backpage
End If
If prezzo="" Then
	prezzo=Null
Else
	If IsNumeric(prezzo)=False Then
		errorform "Indicare solo il prezzo in cifre", backpage
	End If
End If
If IDinserzioni="" Then
	azione = "inserisci"
Else
	azione = "modifica"
End If

SQL = "SELECT * FROM PortaleInserzioni"
If azione="modifica" Then
	SQL = SQL & " WHERE InserzioniID=" & IDinserzioni
	If TipoUtente<Redazione Then
		SQL = SQL & " AND AnagraficaID="  & IDutente
	End If
End If 'modifica
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If azione="inserisci" Then
	rs.AddNew
	rs("PIdatains") = Now()
	rs("AnagraficaID") = IDutente
Else
	If rs.EOF Then
		errorform "Non è stata trovata l'inserzione", backpage
	End If
End If
rs("PIdatamod") = Now()
rs("CategoriaID") = CategoriaID
rs("PIdescr") = Trim(descr)
rs("PIprezzo") = prezzo
For i = 1 to 3
	If txt(i)<>"" Then
		rs("PItxt" & i) = txt(i)
	End If
	If num(i)<>"" Then
		If IsNumeric(num(i)) Then
			rs("PInum" & i) = num(i)
		End If
	End If
Next
rs.update
IDInserzioni = rs("InserzioniID")
rs.close
Set rs = Nothing 

If azione="inserisci" AND errore=0 Then
	Response.Redirect "InsFotoUp01.asp?IDInserzioni="& IDInserzioni
Else
	Response.Redirect UserPage '"ElencoInserzioni.asp"
End If
%>
      <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menudx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
