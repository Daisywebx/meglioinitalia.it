<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<PortaleinsUtenti Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
TitoloPagina = "PubblicaFoto"  
%>
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= PortaleTitoloIns %></title>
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
<script type="text/javascript">
<!--
function Alder_goToURL() { //v3.0
  var i, args=Alder_goToURL.arguments; document.MM_returnValue = false;
  for (i=0; i<(args.length-1); i+=2) eval(args[i]+".location='"+args[i+1]+"'");
}
//-->
</script>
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
Dim IDfoto
IDfoto = Request("ID") 
%>
<form method="post" action="/easyPortal/inserzioni/InsFotoUp02.asp" enctype="multipart/form-data">
        <table width="100%" cellspacing="0" cellpadding="4" align="center">
          <tr>
            <td><h5>Caratteristiche dell'immagine </h5>
              <ul>
                <li>Formato <b>jpg</b> </li>
                <li>Lunghezza max lato maggiore: <b>250 pixel</b></li>
                <li>Dimensioni massima del file: <b>15-30 Kb</b></li>
                <li>Risoluzione <b>72 - 96 dpi</b>; colori <b>RGB</b>.</li>
                <li>ATTENZIONE: il nome deve comprendere <b>SOLO LETTERE NUMERI  _</b> (underscore). Non sono consentiti segni di interpunzione, spazi, lettere accentate.
                  <p>Foto:
                          <input type="file" name="foto" size="50" />
                  </p>
                    </p>
                </li>
              </ul>            </td>
          </tr>
          <tr> 
            <td > 
              <p > 
                <input type="button" value="Nessuna foto" name="Button" onclick="Alder_goToURL('parent','/easyPortal/inserzioni/ElencoInserzioni.asp');return false" />
&nbsp;
<input name="IDinserzioni" type="hidden" id="IDinserzioni" value="<%= Request("IDinserzioni") %>" />
&nbsp;&nbsp;                
<input type="submit" value="Invia foto" name="SUBMIT" />
              </p>            </td>
          </tr>
        </table>
      </form>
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