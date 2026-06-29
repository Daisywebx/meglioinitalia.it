<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<PortaleInsUtenti Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
TitoloPagina="Cancella Inserzioni"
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
Dim IDInserzioni
Dim conferma, confermaImg
Dim SQL, rs
Dim fs, filetxt, fileimg
Dim i

azione = "cancella"
BackPage = "ElencoInserzioni.asp"
IDInserzioni= Request("ID")
conferma= Cbool(Request("conferma"))
confermaImg= Cbool(Request("confermaImg"))
If IDInserzioni = "" Then
	errorForm "<p>Occorre inserire il numero della pagina da cancellare<br />", backPage
End If
SQL = "SELECT * FROM PortaleInserzioni WHERE InserzioniID= " & IDInserzioni
If cint(TipoUtente)<90 Then
	SQL = SQL & " AND AnagraficaID=" & IDutente
End If
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

If rs.EOF then
	azione = "modifica"
	errorform "la pagina selezionata non &egrave; presente nell'elenco oppure non sei autorizzato alla cancellazione dell'inserzione selezionata.", backpage
Else
	If conferma = True AND errore = 0 Then
		rs.Delete
	Else
%>
      <form action="/easyPortal/inserzioni/InsCancella.asp" method="post" name="cancella" id="cancella">
        <table width="100%" bgcolor="#FFFFFF">
          <tr> 
            <td> <p class="evidenza">stai per cancellare la seguente inserzione:</p>
              <hr />
              <p ><b><%=rs("PIdescr")%></b> (IDInserzioni <%= rs("InserzioniID") %>)               </p>
              <hr /> 
              <p class="evidenza">Sei sicuro di volere procedere?<br />
                L'azione non pu essere annullata.</p>
              <div > 
                <input type="hidden" name="ID" value="<%= rs("InserzioniID") %>" />
                <input type="hidden" name="conferma" value="<%= True %>" />
                &nbsp; 
                <input type="button" value="Non cancellare" onclick="window.location.href='<%= backpage %>'" />
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; 
                <input type="submit" value="Cancella" />
              </div></td>
          </tr>
        </table>
      </form>
	  <% End If '*** CONFERMA
End If ' rs.EOF
rs.Close
Set rs = Nothing
%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"--><% If conferma = True AND errore = 0 Then
	'Response.Redirect "ElencoInserzioni.asp"
	Response.Redirect UserPage
End If

%>            <!-- #EndEditable --> </main>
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
