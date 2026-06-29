<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
TitoloPagina = PortaleTitolo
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
Dim tipoAnag, IDAnag
Dim nomeperc, foto
Dim SQL, rs
Dim i

IDinserzioni = Request("IDinserzioni")
If IDinserzioni ="" Then
	Response.Write "Si &egrave; verificato un errore tecnico. La pagina richiesta non &egrave; disponibile "
End If


SQL = "SELECT p_inserzioni.IDinserzioni, p_inserzioni.AnagraficaID, p_inserzioni.CategoriaID, p_inserzioni.ins_datains, p_inserzioni.ins_datamod, p_inserzioni.ins_prezzo,p_inserzioni.ins_descr, p_inserzioni.ins_txt01, p_inserzioni.ins_txt02, p_inserzioni.ins_txt03, p_inserzioni.ins_num01, p_inserzioni.ins_num02, p_inserzioni.ins_num03, p_inserzioni.ins_foto, Categoria.CatNome1, Settore.SettoreNome1, anagrafica.nome, anagrafica.cognome, anagrafica.azienda, anagrafica.TipoUtente, anagrafica.AnagraficaID"
SQL = SQL & " FROM anagrafica RIGHT JOIN (Settore RIGHT JOIN (p_inserzioni LEFT JOIN Categoria ON p_inserzioni.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID) ON anagrafica.AnagraficaID = p_inserzioni.AnagraficaID WHERE IDinserzioni= "& IDinserzioni 
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

If rs.EOF Then 
	Response.Write "<br />Non ci sono inserzioni presenti"
Else
	IDAnag = rs("AnagraficaID")
	tipoAnag = rs("TipoUtente")
	foto = rs("ins_foto")
	If cint(tipoAnag)>= redazione Then
		nomeperc = "/easyup/inserzioni"
	Else
		nomeperc = "/easyUp/users/" & IDAnag
	End If
	'Response.Write(nomeperc & "\" & foto)
	If len(foto)>1 Then
		foto = nomeperc & "/" & foto
	Else
		foto = "/pagine/home_r4_c2.gif"
	End If
%>
        <table width="100%" cellspacing="0" cellpadding="0">
          <tr> 
            <td><h3><%= rs("CatNome1") %> </h3>
              <img src="<%= foto %>" align="left" hspace="10" /> <p><%= rs("ins_descr") %></p></td>
          </tr>
          <%  For i=1 to 3 %>
          <% If len(rs("ins_txt0"&i))>1 Then %>
          <tr> 
            <td valign="top"><p class="label"><%= p_ltxt(i) %>: <%=rs("ins_txt0"&i) %> 
              </p></td>
          </tr>
          <% End If %>
          <% Next %>
          <%  For i=1 to 3 %>
          <% If len(rs("ins_num0"&i))>1 Then %>
          <tr> 
            <td valign="top"><p class="label"><%= p_lnum(i) %>: <%=rs("ins_num0"&i) %> 
              </p></td>
          </tr>
          <% End If %>
          <% Next %>
          <% If len(rs("ins_prezzo"))>1 Then %>
          <tr> 
            <td valign="top"><p class="label"><%= p_lprezzo %>: <%=Euro(rs("ins_prezzo")) %> 
                 </p></td>
          </tr>
          <% End If %>
          <tr> 
            <td><p class="info"><br />
                Data inserzione: <%= FormatDateTime(rs("ins_datamod"),2)%><br />
                <br />
                Contatta l'inserzionista: <a href="/easyUsers/MailSend.asp?AnagraficaID=<%= rs("AnagraficaID") %>"> 
                <% If len(rs("azienda"))>1 Then %>
                <%=rs("azienda")%> 
                <% Else  %>
                <%=rs("nome")%>&nbsp;<%=rs("cognome")%> 
                <% End If %>
                </a></p></td>
          </tr>
        </table>
        <%
End If
rs.Close
Set rs = Nothing
%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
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
