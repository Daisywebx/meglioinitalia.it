<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 
ModuloID = 3
TitoloPagina = "Elenco dei banchi per città"

Dim arrRecord, totRecord
Dim SQL, rs
Dim sfoglia
Dim selezione, numcategorie, regione
Dim i



TitoloPagina = ""
regione = ""

SQL = "SELECT DISTINCT(`citta`) AS citta, count(DISTINCT(portaleid) as contabanchi, comuni.lat, comuni.lng, provincie.abbr as prov, regioni.name as Regione FROM ((`portalexgiorni` left JOIN comuni on portalexgiorni.citta=comuni.name) LEFT JOIN provincie on comuni.codice_provincia_istat=provincie.codice_provincia_istat)LEFT JOIN Regioni On provincie.codice_regione_istat=regioni.codice_regione_istat GROUP BY citta"
SQL = SQL & " ORDER BY regioni.name, provincie.abbr "
'Response.Write(sql)

ConnectionApri()

Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	totRecord = ubound(arrRecord, 2)
Else
	totRecord = -1
End If	
rs.close
Set rs = Nothing
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
          <% 
If totRecord = -1 Then 
	Response.Write "non sono state trovati risultati"
Else
%>
          <table class="table table-striped">
            <% 
For i =0 to totRecord
	If regione<>arrRecord(5,i) Then
	  regione = arrRecord(5,i)
	  Response.Write "<tr><td colspan=""2""><strong>"& UCASE(regione) & "</strong></td></tr>"
	End If
	Response.Write "<tr><td>"& arrRecord(0,i) &" (" & arrRecord(4,i) &")</td>"
	Response.Write "<td class=""text-right"">"& arrRecord(1,i) &"</td></tr>"
	Next
%>
          </table>
          <%
End If 'rs.EOF

%>
          <!-- InstanceEndEditable --> </main>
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
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --> <!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->