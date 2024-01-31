<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<% 
ModuloID = 3

Dim keywords
Dim SQL, rs, cong
Dim stile
Dim ccount, rcount
Dim IDportale
Dim nuovaRicerca
Dim rowmax, colmax

nuovaRicerca = True
TitoloPagina = "Cerca in " & CDominio
cong = " WHERE "
keywords = Request("vskeywords")
IDportale = Request("ID")
CategoriaID = Request("IDsub")
stile=""
rcount = 0
ccount = 0
rowmax = 3
colmax = 5
SQL = "SELECT First(Categoria.CatNome1) AS CatNome1, First(Categoria.CategoriaID) AS CategoriaID, Portale.PortaleID, Portale.AnagraficaID, Portale.IDPortaleMappaDett, Portale.POurl, Portale.POemail, Portale.POazienda, Portale.POtipo, Portale.POIco, Portale.POdescr, Portale.POkw, Portale.POind, Portale.POcap, Portale.POcitta, Portale.POprov, Portale.POnaz, Portale.POtel1, Portale.POtel2, Portale.POtel3, Portale.POfax, Portale.POok, Portale.POalder, Portale.POvisibile, First(Settore.Settore) AS Settore "
SQL = SQL & " FROM Settore RIGHT JOIN (Categoria INNER JOIN (Portale INNER JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID) ON Categoria.CategoriaID = PortalexCategoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID "
SQL=SQL & " WHERE POvisibile=True "
cong = " AND "
If CategoriaID <> "" Then
	SQL = SQL & cong & "Categoria.CategoriaID = '" & CategoriaID & "'"
	TitoloPagina = "hai cercato: " & CategoriaID
	nuovaRicerca = False
End If
If keywords <> "" Then
	SQL = SQL & cong & "POdescr LIKE '%" & keywords & "%' OR POazienda LIKE '%" & keywords & "%'"
	TitoloPagina = "hai cercato: " & keywords
	nuovaRicerca = False
End If
If IDportale <> "" Then
	SQL = SQL & cong & "Portale.PortaleID=" & IDportale
	TitoloPagina = "Cerca in " & SezioneTit &": "
	nuovaRicerca = False
End If
SQL = SQL & " GROUP BY Portale.PortaleID, Portale.AnagraficaID, Portale.IDPortaleMappaDett, Portale.POurl, Portale.POemail, Portale.POazienda, Portale.POtipo, Portale.POIco, Portale.POdescr, Portale.POkw, Portale.POind, Portale.POcap, Portale.POcitta, Portale.POprov, Portale.POnaz, Portale.POtel1, Portale.POtel2, Portale.POtel3, Portale.POfax, Portale.POok, Portale.POalder, Portale.POvisibile  "
'SQL = SQL & " ORDER BY POazienda DESC, Settore, CatNome1"
'Response.Write(sql)
TitoloPagina = "Cerca in " & SezioneTit
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" --> 
<title>Cerca sul sito</title>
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
<!-- InstanceBeginEditable name="head" --><!-- InstanceEndEditable -->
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
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If rs.EOF Then
		Response.Write "Non  stato trovato alcun risultato [ <b>" & keywords & "</b> ]<hr>" 
End If
If (keywords="" OR len(keywords)<3) AND (IDportale="" AND CategoriaID="") Then
		Response.Write "Non   stato inserito un criterio di ricerca valido [ <b>" & keywords & "</b> ]<hr>" 
End If
If nuovaRicerca = 999 Then
%>
              <form action="/easyPortal/ePCerca.asp" method="post" name="cerca" id="cerca" onSubmit="onsubmit">
                <table width="400" cellpadding="0" cellspacing="1" id="cerca">
                  <tr> 
                    <td colspan="2">cerca: 
                      <input name="vskeywords" type="text" id="vskeywords" size="30" onfinish="document.cerca.submit()" /> 
                      &nbsp;<span > 
                      <input type="submit" name="Submit" value="ok" />
                      </span></td>
                  </tr>
                  <tr> 
                    <td width="50%"><blockquote> 
                        <label> 
                        <input name="cercaDove" type="radio" value="aziende" checked="checked" />
                        Indirizzi </label>
                        / Link<br />
                        <label> 
                        <input type="radio" name="cercaDove" value="news" />
                        News</label>
                        <label> <br />
                        <input type="radio" name="cercaDove" value="gallery" />
                        Immagini</label>
                      </blockquote></td>
                    <td width="50%"><blockquote> 
                        <label> 
                        <input type="radio" name="cercaDove" value="all" />
                        Tutto</label>
                      </blockquote></td>
                  </tr>
                </table>
              </form>
              <%
End If
If not rs.EOF Then
	%>
              <table width="100%" align="center" cellpadding="2" cellspacing="0" id="inserzioni">
                <% 
	Do while not rs.EOF AND rcount < 100
		rcount = rcount + 1
		if rs("POtipo")>=10 Then
			stile = "class='vip'"
		end if
		CategoriaID = rs("CategoriaID")
	%>
                <tr> 
                  <td <%= stile %>><table width="100%" cellpadding="2" cellspacing="0" id="dati">
                      <tr> 
                        <td><!--#include file="i_dati.asp"--> </td>
                      </tr>
                    </table></td>
                </tr>
                <%
	stile=""			   
	rs.MoveNext
	Loop 
	%>
              </table>
              <% 
	End If 'rs.EOF
	rs.Close
	Set rs = Nothing

	'*************** Gallery
	If ModGallery = True Then
		SQL = "SELECT TOP 15 * FROM Gallery"
		If len(keywords)>1 Then
			SQL = SQL & " WHERE (InSTR(1, eGTxt50, '"& keywords &"', 1)>0 OR InSTR(1, eGkeywords,'"& keywords &"', 1)>0)"
		End If
		SQL = SQL & " ORDER BY eGList,eGTxt50"
		Set rs = Server.CreateObject("ADODB.Recordset")
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		If NOT rs.EOF Then
		%>
              <table width="100%" align="center" cellpadding="1" cellspacing="10">
                <tr> 
                  <td colspan="<%= colmax %>"><p class="TitoloPagina">immagini 
                      - cerca <%= keywords %></p></td>
                </tr>
                <%
	DO WHILE NOT rs.EOF 
		If ccount=0 OR (ccount MOD colmax)=0 Then
			Response.Write "<tr>"
		End If
	%>
                <tr>
                  <td width="20%" valign="baseline" class="didascalia"><a href="/gallery/gallery.asp?SettoreID=<%=rs("SettoreID")%>"><img src="/easyup/gallery/<%= rs("eGfoto") %>" alt="Clicca per vedere la galleria di immagini" /></a><br /> 
                  <% If len(rs("eGTxt50"))>1 Then %> <%= rs("eGTxt50")%> <% Else %> <%= rs("eGkeywords")%> <% End If %> </td>
                <%
			ccount = ccount + 1 
			If ccount = colmax Then 'fine di riga
				Response.Write "</tr>"
				ccount = 0
			End If
		rs.MoveNext
	Loop
	If ccount < colmax AND ccount > 0 AND colmax > 1 Then 'chiudo riga layout a colonne
		Do While Not ccount=colmax
			Response.Write "<td width='100'>&nbsp;</td>"
			ccount = ccount + 1
		Loop
	End If
	Response.write "</TR>" 'Fine elenco catalogo
	%>
              </tr>
              </table>
              <%
	End If 
	Set rs = Nothing
	End If 'ModGallery = True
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
