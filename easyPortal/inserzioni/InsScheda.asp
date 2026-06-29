<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
Dim IDinserzioni
Dim tipoAnag, IDAnag
Dim nomeperc, foto
Dim SQL, rs
Dim i

IDinserzioni = Request("ID")
backpage= ""
If IDinserzioni ="" Then
	azione = "verifica"
	errorform "Si &egrave; verificato un errore tecnico. La pagina richiesta non &egrave; disponibile ",backpage
End If

SQL = "SELECT Portaleinserzioni.InserzioniID, Portaleinserzioni.AnagraficaID, Portaleinserzioni.CategoriaID, Portaleinserzioni.PIdatains, Portaleinserzioni.PIdatamod, Portaleinserzioni.PIprezzo,Portaleinserzioni.PIdescr, Portaleinserzioni.PItxt1, Portaleinserzioni.PItxt2, Portaleinserzioni.PItxt3, Portaleinserzioni.PInum1, Portaleinserzioni.PInum2, Portaleinserzioni.PInum3, Portaleinserzioni.PIfoto, Categoria.CatNome1, Settore.SettoreNome1, anagrafica.nome, anagrafica.cognome, anagrafica.azienda, anagrafica.TipoUtente, anagrafica.AnagraficaID"
SQL = SQL & " FROM anagrafica RIGHT JOIN (Settore RIGHT JOIN (Portaleinserzioni LEFT JOIN Categoria ON Portaleinserzioni.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID) ON anagrafica.AnagraficaID = Portaleinserzioni.AnagraficaID WHERE InserzioniID= "& IDinserzioni 
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

If rs.EOF Then 
	Response.Write "<br />Non ci sono inserzioni presenti"
Else
	IDAnag = rs("AnagraficaID")
	tipoAnag = rs("TipoUtente")
	If IsNull(rs("PIfoto")) Then
		foto = ""
	Else
		foto = rs("PIfoto")
		If IDinserzioni<95 Then
			nomeperc = "/easyUp/users/"
		Else
			If cint(tipoAnag)>= redazione Then
				nomeperc = "/easyup/inserzioni"
			Else
				nomeperc = "/easyUp/users/" & IDAnag
			End If
		End If
		'Response.Write(nomeperc & "/" & foto)
		If len(foto)>1 Then
			foto = nomeperc & "/" & foto
		Else
			foto = "/pagine/spacer.gif"
		End If
	End If
TitoloPagina = PortaleTitoloIns
%>
<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" --> 
<title><%= TitoloPagina %></title>
<script type="text/javascript">
function AdattaImg(pathFile){
	var MyImg=new Image()
	MyImg.src=pathFile
	if ( MyImg.width>450){ 
	img.width= 450
	return false;
}
}
</script>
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
        <% If foto<>"" Then %>
        <div align="center"><img src="<%= foto %>" hspace="10" /> </div>
        <% End If %>
        <table width="100%" cellspacing="0" cellpadding="0">
          <tr> 
            <td valign="top" width="100"><p class="label">Cerco/Offro</p></td>
            <td><p><%= rs("PIdescr") %></p></td>
          </tr>
          <%  For i=1 to 3 %>
          <% If len(rs("PItxt"&i))>1 Then %>
          <tr> 
            <td valign="top"><p class="label"><%= Portaleltxt(i) %></p></td>
            <td> <%=rs("PItxt"&i) %> </td>
          </tr>
          <% End If %>
          <% Next %>
          <%  For i=1 to 3 %>
          <% If len(rs("PInum"&i))>1 Then %>
          <tr> 
            <td valign="top"><p class="label"><%= Portalelnum(i) %></p></td>
            <td> <%=rs("PInum"&i) %> </td>
          </tr>
          <% End If %>
          <% Next %>
          <% If len(rs("PIprezzo"))>1 Then %>
          <tr> 
            <td valign="top"><p class="label"><%= Portalelprezzo %></p></td>
            <td> <%=Euro(rs("PIprezzo")) %>  </td>
          </tr>
          <% End If %>
          <tr> 
            <td></td>
            <td> 
              <% If IsNull(rs("PIdatamod"))=False Then %>
              <p class="info"><br />
                Data inserzione: <%= FormatDateTime(rs("PIdatamod"),2)%><br />
                <br />
                <% End If %>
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
