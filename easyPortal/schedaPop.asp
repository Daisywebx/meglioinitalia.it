<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<% 
'*** Layout
ContSize = ContSize + MenuSxSize + MenuDxSize
MenuSxSize = 0
MenuDxSize = 0
TopPaginaBasso = True 

Dim azienda, AnagraficaID
Dim rs, SQL
Dim pg, PgTot, rowCount, i, nomepg

azienda = Request("azienda")
AnagraficaID = Request("AnagraficaID")
nomepg = "inserzionisti_pop.asp"
SQL = "SELECT AnagraficaID, azienda FROM Anagrafica"
If azienda<>"" Then
	SQL = SQL & " WHERE azienda LIKE'%" & azienda &"%'"
ElseIf AnagraficaID <>"" Then
	SQL = SQL & " WHERE AnagraficaID =" & AnagraficaID
Else
	SQL = SQL & " WHERE AnagraficaID =0"
End If
SQL = SQL & " ORDER BY azienda"
'Response.Write(sql)
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
%>


<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title>Elenco inserzionisti</title>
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
<meta name="Keywords" content="<%= descrpagina %>" />
<meta name="Description" content="<%= descrpagina %>" />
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
        <% If rs.EOF Then %>
        <p> 
          <% If AnagraficaID="" AND azienda="" Then %>
          Cerca per nome oppure per AnagraficaID 
          <% Else %>
          Nessun risultato trovato 
          <% End If %>
        </p>
        <% Else %>
        <% 
			  pg = TRIM( Request( "pg" ) )
If pg = "" THEN 
	pg = 1
End If
rs.PageSize = 100     
rs.AbsolutePage = pg
PgTot=rs.PageCount
			   %>
        <table width="350" border="1" align="center" cellpadding="1" cellspacing="0">
          <tr> 
            <td colspan="2"> 
              <% If PgTot>1  Then %>
              <p >Pagine: 
                <% 
		For i = 1 To PgTot 
		If i <> cINT( pg ) THEN %>
                <a class="menulink" href="/easyPortal/<%= nomepg %>?pg=<%=i%>"><%=i%></a> 
                <% ELSE %>
                <font color="#FF6600" size="+1"><%=i%></font> 
                <% END IF %>
                <% NEXT %>
              </p>
              <% End If %>            </td>
          </tr>
          <tr valign="middle"> 
            <th>ID</th>
            <th>Azienda</th>
          </tr>
          <%
Do While NOT rs.EOF AND rowCount < rs.PageSize
	rowCount = rowCount + 1 
%>
          <tr> 
            <td ><%= rs("AnagraficaID") %></td>
            <td><%=(rs("azienda"))%></td>
          </tr>
          <% 
  rs.MoveNext()
Loop
%>
        </table>
        <% End If %>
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
<%
rs.Close
Set rs = Nothing
%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->

