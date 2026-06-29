<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyUsers/inc/UtentePDCLayout_inc.asp"-->
<% 
If TipoUtente = 0 OR ModUsers = False Then
	Response.Redirect "/entra"
End If

ModuloID = 5
TitoloPagina = btncancella
ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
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
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
<!--#include virtual="/easyUsers/inc/breadcrumbs_inc.asp"-->

<%
Dim fs, fileimg
Dim titolo, foto, anteprima
Dim conferma, stringa
Dim item, fixItem
Dim SQL, rs
Dim i

azione = "cancella"
If conferma="True" Then
	BackPage = "/easyUsers/UtentePdc.asp?" & Request.Form
	stringa = "PageID=" & PageID & "&"
	BackPage = replace(BackPage,"&conferma=True","")
	BackPage = replace(BackPage,stringa,"")
Else
	backpage = "/easyUsers/UtentePdc.asp?" & Request.QueryString
End If

PageID= Request("PageID")
conferma= FixBoolean(Request("conferma"))
If PageID = "" Then
	errorForm "<p>Occorre inserire il numero della pagina da cancellare<br />", backPage
End If
SQL = "SELECT foto1, Titolo"& LangAreaPred &", Anteprima"& LangAreaPred &" FROM Pages WHERE PageID= " & PageID
SQL = SQL & " AND AnagraficaID=" & IDutente

Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

If rs.EOF then
	azione = "modifica"
	errorform "la pagina selezionata non &egrave; presente nell'elenco oppure non sei autorizzato alla cancellazione della pagina scelta.", backpage
Else
	titolo = rs("titolo"& LangAreaPred)
	foto =	rs("foto1")
	anteprima = rs("anteprima"& LangAreaPred)
End If
rs.close


If errore=0 Then
	If conferma = True Then
'		Set fs = Server.CreateObject("Scripting.FileSystemObject")
'		'*** cancello immagini associate
'		fileimg = rs("foto1")
'		'If fileimg<>"" Then
''			fileimg = Server.MapPath(eGImgPerc & fileimg)
''			If fs.FileExists(fileimg) Then
''				fs.DeleteFile fileimg
''			End If
''			fileimg = left(fileimg,len(fileimg)-4) & "_m" & right(fileimg,4) 'miniatura
''			If fs.FileExists(fileimg) Then
''				fs.DeleteFile fileimg
''			End If
''		End If
'		'*** cancello immagini associate
'		Set fs = Nothing
		SQL = "DELETE "& strcanc&" FROM Pages WHERE PageID= " & PageID
		SQL = SQL & " AND AnagraficaID=" & IDutente
		rs.Open SQL, Connection
		'Response.Write(SQL)
	Else
%>
        <form action="<%= ThisPage %>" method="post" name="cancella" id="cancella">
          <p class="text-center mb-3"><%= msgAvvisoCanc %><b><%= titolo %></b> (PageID <%= PageID %>)&nbsp;&nbsp;&nbsp;<br />
            <%= anteprima %>
           <%= msgOperazioneIrreversibile %><br />
            <br /></p>
          <div align="center">
            <%
  
  FOR each item in Request.QueryString
  	fixItem =  Request( item ) 
	fixItem = Server.HTMLEncode(fixItem)
  %>
            <input name="<%=item%>" type="hidden" value="<%= fixItem %>" />
            <%
  NEXT %>
            <input type="hidden" name="conferma" value="<%= True %>" />
            &nbsp;
            <button type="button" class="btn btn-light" onClick="window.location.href='<%= backpage %>'"><%= btnBack %></button>
                     
            <button class="btn btn-danger" type="submit"><%= BtnCancella %></button>
          </div>
        </form>
        <% End If '*** CONFERMA
End If ' rs.EOF

Set rs = Nothing
%>
        <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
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
ConnectionChiudi()
If conferma = True AND errore = 0 Then
	Response.Redirect backpage
End If
%>