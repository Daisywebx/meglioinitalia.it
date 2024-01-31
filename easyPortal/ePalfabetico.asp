<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" --> 
<title><%= titolosito %></title>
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
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" --><% 
Dim SQL, rs
Dim sfoglia
Dim iniz
Dim pg, PgTot, rowcount
Dim i

iniz = request("iniz")
If iniz="" Then
	iniz = "A"
End If
sfoglia = ThisPage & "?iniz=" & iniz 
sottotitolo = "&sub1=Indice alfabetico&sub2=+" & iniz
%>
	  <div><object classid="clsid:D27CDB6E-AE6D-11cf-96B8-444553540000" codebase="http://download.macromedia.com/pub/shockwave/cabs/flash/swflash.cab#version=8,0,0,0" width="600" height="22">
	<param name="movie" value="/flash/sottotitolo.swf" />
	<param name="quality" value="high" />
	<param name="FlashVars" value="<%= Sottotitolo %>&DimFont=22&posIn1=5&yPos=-4&vel=2&fine=ok" />
	<embed src="/flash/sottotitolo.swf" width="600" height="22" quality="high" pluginspage="http://www.macromedia.com/go/getflashplayer" type="application/x-shockwave-flash" flashvars="<%= Sottotitolo %>&DimFont=22&posIn1=5&yPos=-4&vel=2&fine=ok"></embed> 
  </object>
</div>
	  <table width="100%" align="center" cellpadding="4" cellspacing="0" bordercolor="#FFFFFF" bgcolor="#E2E2E2" id="alfabetico">
            <tr>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=A">A</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=B">B</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=C">C</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=D">D</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=E">E</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=F">F</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=G">G</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=H">H</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=I">I</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=J">J</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=K">K</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=L">L</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=M">M</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=N">N</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=O">O</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=P">P</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=Q">Q</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=R">R</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=S">S</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=T">T</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=U">U</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=V">V</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=W">W</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=X">X</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=Y">Y</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=Z">Z</a></td>
            </tr>
      </table>
	  
<%
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT Portale.PortaleID, Portale.AnagraficaID, Portale.POazienda, Categoria.CategoriaID, Categoria.CatNome1, Settore.Settore"
SQL = SQL & " FROM Settore RIGHT JOIN ((Portale LEFT JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID) LEFT JOIN Categoria ON PortalexCategoria.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID"
SQL = SQL & " WHERE Portale.POvisibile=True"
SQL = SQL & " AND left(POazienda, 1)='" & iniz & "'"
SQL = SQL & " ORDER BY Portale.POAzienda"
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If rs.EOF Then
	Response.Write "non sono state trovati nominativi"
Else
	pg = TRIM( Request( "pg" ) )
	If pg = "" THEN 
		pg = 1
	End If
	rs.PageSize = 20     		' n articoli per ogni pagina
	rs.AbsolutePage = pg        ' pagina corrente di visualizzazione
	PgTot=rs.PageCount
	 %>
	 <!-- paginazione -->
	  <div class="paginaz"><%= rs.recordcount %> risultati: 
		<% If pg > 1 Then  %>
		&lt;&lt;&nbsp;<a href="<%= sfoglia %>&amp;pg=<%= pg-1 %>">indietro</a> 
		&nbsp;&nbsp; 
		<% End If ' pg > 1 %>
		<%
		For i = 1 To PgTot 
			If i <> cINT( pg ) THEN %>
		<a href="<%= sfoglia %>&amp;pg=<%=i%>"><%=i%></a> 
		<% ELSE %>
		<b>[ <%=i%> ]</b> 
		<% END IF %>
		<% NEXT %>
	  <% If cint(pg) < cint(PgTot) Then  %>
	  <a href="<%= sfoglia %>&amp;pg=<%= pg+1 %>">avanti</a>&nbsp;&gt;&gt; 
	  <% End If %> </div>
	  <!-- paginazione --> <ul>
		<%
	 DO WHILE Not rs.EOF
	 	Response.Write("<li><a href=""index.asp?ID="&rs("PortaleID")&""">"& rs("POAzienda") & "</a><br />" & rs("SettoreNome1") & " - " & rs("CatNome1") & "</li>")
	
		rs.MoveNext
	Loop
End If
%>
	  </ul>
	  <%
rs.Close
Set rs = Nothing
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
