<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->

<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 1

MostraTitoloPagina = False
ContSize = MenuSxSize + MenuDxSize + ContSize
MenuSxSize = 0
MenuDxSize = 0

Dim fotoTipo
Dim SelectSQL, JoinSQL, SQL, rs, cong
Dim arrFiltri, totFiltri
Dim bolMostraGallery
Dim i

PageID = FixNumInt(Request.QueryString("PageID"),0)
ConnectionApri()
If PageID>0 Then 
	Set rs = Server.CreateObject("ADODB.Recordset")
%>
<!--#include virtual="/easyPages/inc/PageDati_inc.asp"-->
<%
	Set rs = Nothing
	CreaPaginaCanonical(PageID)
	
	BackPage = CreaLinkNews(TitoloPagina, PageID,lang)
	GalleryCreaSQL "PageID=" & PageID, "RAND()", PageID
Else
	TitoloPagina = etiGallery
End If		'PageID<>""

'	If opzEgVarianti=True Then
'	  '*** elenco filtri attivi
'	  SQL = "SELECT (Gallery.VariantiID) AS FiltroID, Varianti.VarNome"& LangAreaPred &", Varianti.VarImg, count(Gallery.VariantiID)" & JoinSQL & SelectSQL
'	  SQL = SQL & " AND Gallery.VariantiID>0"
'	  SQL = SQL & " AND Varianti.VarVisibile=" & strTrue
'	  SQL = SQL & " GROUP BY Gallery.VariantiID"
'	  If BaseDatiSito = "MSAccess" Then
'		 SQL = SQL  & ", Varianti.VarNome"& LangAreaPred &", Varianti.VarImg"
'	  End If
'	  SQL = SQL  & " ORDER BY Varianti.VarList, Varianti.VarNome" &LangAreaPred
'  '	Response.Write(SQL)
'  '	Response.End
'	  rs.Open SQL, Connection, adOpenStatic, adLockOptimistic 
'	  IF rs.EOF THEN
'		  totFiltri = -1
'	  Else
'		  arrFiltri = rs.GetRows()
'		  totFiltri = cdbl(UBOUND(arrFiltri, 2))
'	  End If
'	  rs.Close
'	End If

'***** Dati generali pagina - da completare per SEO
GalleryLeggiDati(0)
pageMetaTitle = defaultStartTitle & " " & Titolopagina & " " & etiGallery
PageIco = foto
%>

<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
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
<link rel="stylesheet" type="text/css" href="/js/Final-Tiles-Grid/css/finaltilesgallery.css">
<link rel="stylesheet" type="text/css" href="/js/Final-Tiles-Grid/css/lightbox.min.css">
<!--#include virtual="/pagine/inc/metaOG_inc.asp"-->
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
          <div class="text-right mb-3">
            <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><i class="fas fa-arrow-left"></i> &nbsp;<%= btnBack %></button>
          </div>
          <div id="gallery" class="final-tiles-gallery effect-dezoom effect-fade-out caption-bottom caption-bg">
            <% If TipoUtente=999 Then %>
            <div class="ftg-filters">
              <form  class="form-inline" id="FrmCerca" name="FrmCerca" action="<%= ThisPage %>" >
                <div class="panel panel-default">
                  <div class="panel-body">
                    <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
                    <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
                    
                    <% If opzEgVarianti=True AND totFiltri>=0 Then %>
                    &nbsp;&nbsp;&nbsp; <a href="#ftg-set-ftgall">All</a>
                    <% For i=0 to TotFiltri %>
                    &nbsp;<a href="#ftg-set-filter-<%= arrFiltri(0,i) %>"><%= arrFiltri(1,i) %></a>&nbsp;
                    <% Next %>
                    <% End If %>
                  </div>
                </div>
                <!--panel-->
              </form>
            </div>
            <%  
		 
		 SET rs = Nothing
		  %>
            <% End If %>
            <div class="ftg-items" >
              <%
			  For i=0 To TotFoto 
			  	GalleryLeggiDati(i)
				FotoTipo = 0
	
				If fotoTipo=1 Then	'VIDEO
				 %>
              <div class="tile" data-ftg-keep-aspect-ratio="true">
                <iframe width="560" height="315" src="<%= VideoUrl %>" frameborder="0" allowfullscreen="" class="item"></iframe>
              </div>
              <% 
				Else
					If FotoW>600 Then
						foto = "/easyAdmin/upload/ViewImage.asp?crop=0&amp;f=" & foto & "&amp;w="& cint(FotoW*0.4) &"&amp;h=" & cint(FotoH*0.4)
					End If
	
				%>
              <div class="tile"><a class="tile-inner" data-title="<%= FotoTitolo %>&nbsp;<%= FotoDidascalia %>"  data-lightbox="gallery" href="<%= fotoZoomSrc %>"> <img class="item" src="data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7" alt="<%= FotoSEO %>" data-src="<%= foto %>" />
                <% If FotoTitolo<>"" Then %>
                <span class="title"><%=FotoTitolo %></span>
                <% End If %>
                <% If FotoDidascalia<>"" Then %>
                <span class="subtitle"><%= FotoDidascalia %></span>
                <% End If %>
                </a></div>
              <!--tile-->
              <% End If %>
              <% Next %>
            </div>
            <!--ftg-items--> 
          </div>
          <!--gallery--> 
          
          <!-- InstanceEndEditable --> </main>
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
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --> 
  <script src="/js/Final-Tiles-Grid/js/jquery.finaltilesgallery.js"></script> 
  <script src="/js/Final-Tiles-Grid/js/lightbox.min.js"></script> 
  <script>
	 $(function () {
		        //see reference for customisations: http://final-tiles-gallery.com/index.html#get-started
		        $(".final-tiles-gallery").finalTilesGallery({
		        	//layout: 'columns',
		        	//gridSize: 200
					//minTileWidth:	200
					gridsize: 50
		        });
	        });	           
</script> 
  <!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>