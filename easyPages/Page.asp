<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 1

Dim arrKeywords, TotKeywords
Dim bolMostraAnteprime, bolMostraGallery
Dim arrNewsID
Dim origID
Dim SQL, rs, selectSQL, cong
Dim strLink
Dim ParamBack 
Dim i	
	
PageID = FixNumInt(Request.QueryString("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
If PageID = 0 Then PageID = Fixnumint(request("newsid"),0)
origID = FixNumInt(Request.QueryString("orig"),0)		'per costruire breadcrumbs corrette

SezioneAttiva = FixNumInt(request("pos"),0)			'selezione del menu
If SezioneAttiva=0 Then SezioneAttiva = FixNumInt(Request("sez"),0)
If SezioneAttiva=0 Then SezioneAttiva = FixNumInt(Request("menu"),0)

ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "pg")
ParamBack = ParamPagina(ParamBack, "col")
ParamBack = ParamPagina(ParamBack, "l")		'lang (si somma nella scrittura dell'Urlrewrite)

'''*** Reindirizza alla Home
If PageID = pagNewsHome Then Response.Redirect(CreaLinkHome(Lang))

'''*** Lettura dati
ConnectionApri()
If PageID>0 OR FixNumInt(Request("rID"),0)>0 Then 
%>
<!--#include virtual="/easyPages/inc/PageDati_inc.asp"-->
<%
	'*** reindirizzamento al link alternativo
	If PageAltLink<>"" Then 
		Response.Redirect PageAltLink
		Response.End
	End If
End If		'PageID>0

'''*** Layout	
If IsNull(PageFrame) OR PageFrame="" Then PageFrame=1		'Pagina standard
If (PageFrame=2 OR PageFrame=3) AND liv<3 Then 
	bolMostraAnteprime = True
Else 
	bolMostraAnteprime = False
End If

If NascondiTitolo = 1 Then MostraTitoloPagina = False
If NascondiMenuSx = 1 Then 
	ContSize = ContSize + MenuSxSize
	MenuSxSize = 0
End If
If NascondiMenuDx = bolTrue Then 
	ContSize = ContSize + MenuDxSize
	MenuDxSize = 0
End If

'''*** Pagina Canonical / reindirizzamento
If PageExist = True Then
	CreaPaginaCanonical(PageID)
	
	
	'''*** Legge i dati per creare le briciole per le pagine subordinate
	'''*** BreadcrumbsPagesMostra è in cnfLayout
	If liv>1 Then
		If origID>0 Then MenuParent = origID
		BreadcrumbsPages_LeggiDati()
	End If
Else
	IndicizzaMotori = "noindex, nofollow"
End If
'''*** Mappa Google
'If PageID=pagMappa OR PageID=pagIndirizzi OR Instr(FileNome,"Map")>0 Then strJavascriptOnInit = strJavascriptOnInit & "initializeMap();return false;"

If Instr(lcase(FileNome),"prenota")>0 Then FrmAttivaLibrerie=True
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= SnippetTitolo %></title>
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
<!--#include virtual="/pagine/inc/metaOG_inc.asp"-->
<% If bolMostraGallery = True AND PageModel=12 Then %>
<link rel="stylesheet" type="text/css" href="/js/masterslider/style/ms-gallery-style.css">
<% End If %>
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" -->

<%  
'Response.Write MostraTopSlider & "//" & cnfTitolohover & "//" & NascondiTitolo & "//" &  MostraTitoloPagina
	
	If PageExist = True AND MostraTopSliderPagina = True Then   'Mostra slider di pagina
	  '***Intestazione
	  MostraGalleryAlt "slidetop", PageID, 2, 0		'5: dissolvenza + dots; 0: Parallax (s con 1 immagine)
	  If MostraTopSlider = False AND cnfTitolohover = True AND NascondiTitolo = 0 Then 'verifica visibilità slider generale
		For i=0 to totGallery
		  If arrGallery(1,i) = 2 Then		'FotoGruppo
			If arrGallery(0,i)>"0" Then TitoloPaginaClass = " class=""titolohover""" 'Conteggio immagini
			Exit For
		  End If
		Next
		Response.Write("<div class="""& cnfStileGriglia &""">")
		TitoloPaginaMostra()
		Response.Write("</div>")
		MostraTitoloPagina = False
	  End If
	End If
	%>
    <!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
          <%
If PageExist = False Then
	Response.Status="301 Moved Permanently"
	Response.AddHeader "Location", "/index.asp"
	Response.End
	
	MostraIconeSocial = "0"
	Response.Write "<div class=""page-cont""><div class=""alert alert-warning""><p>"& MsgPageNotFound &"</p></div></div>"
Else

	If riservato = bolTrue AND TipoUtente < eNUtenteRis Then
		Server.Execute "/easyPages/PaginaRiservata.asp" 
	Else
	  Response.Write("<div class=""row"">")
	  '*** PageGalleryPosiz
	  '0: Pagina a parte
	  '1: Sopra il testo
	  '2: Sotto il testo
	  '3: A sinistra del testo  	
	  '4: A destra del testo		
	  If bolMostraGallery = True AND (PageGalleryPosiz=1 OR PageGalleryPosiz=3) Then 
          Response.Write("<div class=""pages-slidecont "& StileColSidebox &" clearfix"">")
          MostraGallery PageGalleryPosiz,1,PageModel
          Response.Write("</div> <!-- pages-slidecont -->")
        End if
	  
	  '*** INCLUSIONI TOP
	  If FileNome<>"" AND (FilePos=1 OR FilePos=3) AND bolEsisteImg(FileNome)=True Then
		  Response.Write("<div class=""pages-include "& StileColSideFile &" clearfix"">")
		  Server.Execute FileNome
		  Response.Write("</div>")
	  End If

	  '**** TESTO PAGINA
	  
	If PageFrame<>3 AND PageID<>pagContatti Then 'escludo pagine di raccordo e pagina contatti
		Response.Write("<div class="""& StileColCont &"  clearfix""><div class=""page-cont"">")
		'*** Ripetizione del titolo nel corpo della pagina
		'If cnfTitolohover = True AND NascondiTopSlider=False Then Response.Write("<h1 class=""titoloh1"">" & TitoloPagina & "</h1>")
		If opzPageTestoLat = True AND TestoLat<>"" Then
		 	Response.Write("<div class=""sidetext sidetext-right""><div class=""sidetext-content"">")
		  	Response.Write(TestoLat)
		  	Response.Write("</div><!-sidetext-content---></div><!--sidetext-->")
		End If
		Response.Write(PageText)
	If TipoUtente=999 Then
		For i=1 to 3
			If NewsTxt(i)<>"" AND CampoTesto(i)<>""  Then %>
			<div class="row"><%= FncLabelMostra(NewsTxt(i),"CampoTesto") %>
				<div id="CampoTesto<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoTesto(i) %></div>
			</div>
			<% 
			End If 'CampoTesto(i)<>""
		Next
		For i=1 to 3
			  If NewsNum(i)<>"" AND CampoNum(i)<>""  Then %>
          <div class="row"><%= FncLabelMostra(NewsNum(i),"CampoNum"&i) %>
            <div id="CampoNum<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoNum(i) %></div>
          </div>
          <% End If 'CampoNum(i)<>""
		Next
		For i=1 to 3
			If NewsBool(i)<>"" AND CampoBool(i)="1" Then 
			  %>
          <div class="row"><%= FncLabelMostra(NewsBool(i),"CampoBool"&i) %>
            <div id="CampoBool<%= i %>" class="campo <%= FrmColCampo %>"><%= NewsBool(i) %></div>
          </div>
          <!--fullrow-->
          <%
			End If	'CampoBool(i) 	   
		 Next
	End If
		  '**** CAMPI OPZIONALI - Fine
		   
		  '*** Video - Inizio
		  For i=1 to 3
		  	If CampoUrl(i)<>"" AND NewsUrl(i)<>"" Then 
				If NewsUrlType(i) = "video" Then
			  %>
          <div class="embed-responsive embed-responsive-16by9 mb-3">
            <iframe class="embed-responsive-item" src="https://www.youtube.com/embed/<%= EstraiCodiceVideo(PageVideo(i)) %>"  frameborder="0" allow="autoplay; encrypted-media" allowfullscreen></iframe>
          </div>
          <% 
		  Else 
		  	Response.Write(CampoUrl(i))
		  End If 'NewsUrlType(i)
		  %>

          <% If TipoUtente=999 Then %>
          <div class="text-center mb-3"> <a class="fancybox-media btn btn-pill btn-danger" target="_blank" data-fancybox="media-gallery" href="<%= CampoUrl(i) %>" title="Guarda il video"><i class="bi bi-camera-reels"></i> &nbsp;<%= NewsUrl(i) %> - Popup</a> &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; <a class="btn btn-pill btn-info" title="<%= NewsUrl(i) %>" target="_blank" href="/easyAdmin/media/VideoYouTubeBg.asp?pageid=<%= PageID %>&Url=<%= i %>"><i class="bi bi-camera-reels"></i> &nbsp;<%= NewsUrl(i) %> -  Full Screen</a> </div>
          <!-- text-center -->
          <% End If 'TipoUtente=999 %>
          <%
			  End If		'CampoUrl(i)
		  Next 
		  '// Video - Fine
		   %>
          <!--#include virtual="/easyPages/AccordionView_inc.asp"-->
          <%
		  Response.Write("</div><!--//page-cont--></div><!--// StileColCont -->")
		  End If	'PageFrame<>3

		  '''**** INCLUSIONI BOTTOM
		  If bolMostraGallery = True AND (PageGalleryPosiz=2 OR PageGalleryPosiz=4) Then
			Response.Write("<div class=""pages-slidecont "& StileColSidebox &" clearfix"">")
			MostraGallery PageGalleryPosiz,1,PageModel
			Response.Write("</div><!-- pages-slidecont -->")
		  End if

		  '****** Link Gallery in pagina a parte
		  If PageGalleryPosiz=0 AND PageFotoTot>-1 Then
			If PageModel=11	Then	'Tiles Grid (link esterno)
			%>
          <!--<div class="text-center">
			<button type="button" onClick="goToURL('parent','/easyPages/foto/ViewTilesGrid.asp?pageid=<%= PageID %>');return false" class="btn btn-large btn-light"><%= etiGallery %></button>
		  </div>-->
          <% 
		  If PageImg<>"" AND not IsNull(PageImg) Then 
		  	PageIco = EsisteImg(eNImgPerc & "square/"& replace(PageImg,".","_m"))
		  End If
		  %>
          <div id="btn-gallery" class="col-sm-12 text-center"> <a class="btn btn-lg btn-light" href="/easyPages/foto/ViewTilesGrid.asp?pageid=<%= PageID %>"><!--<img src="<%= PageIco %>" alt="View Gallery" style="max-width:300px; height:auto;" class="img-fluid img-circle">--> 
            <span class="bi bi-camera fa-2x"></span> &nbsp;<%= etiGallery %></a> </div>
          <%
			Else   	'**** Gallery in FancyBox (crea json immagini)
			  Response.Write("<div class="""& StileColSideBox &"  clearfix"">")
			  'nOME CONTENITORE, SELEZIONE FotoGruppo
			  MostraGalleryShadowbox "pages-slidecont", 1
			  Response.Write("</div>")
			End If		'Page Model
		  End If		'PageGallerySeparata
		   
	  
	
	  If FileNome<>"" AND (FilePos=2 OR FilePos=4) AND bolEsisteImg(FileNome)=True Then 
		Response.Write("<div class=""pages-include "& StileColSideFile&"  clearfix"">")
		'Response.Write(FileNome)
		'Response.End
		Server.Execute FileNome
		Response.Write("</div><!--/ file-->")
	  End If
	  Response.Write("</div><!--row-->")
	  
	  '**** MEDIA 
	  If MediaTot>0 Then
		MostraVideo(PageID)
		MostraAudio(PageID)
	  End If
	  
	  If opzNewsAllegati>0 AND AllegatiTot>0 Then 
	  %>
          <div id="page-attaches" class="col-sm-12"> 
           <% CreaSezioneAllegati PageID, 1 %></div>
          <% 
	  End If 'opzAllegati 
%>
          <!--'**** RIEPILOGO PAGINE DIPENDENTI --> 
          <!--#include virtual="/easyPages/BoxAnteprima_inc.asp"--> 
          
          <%
	  If opzNewsCommenti=True AND NascondiCommenti=bolFalse Then 	
	  	Server.Execute "/easyUsers/commenti/index.asp"
      End If		'opzNewsCommenti
	  
  End If 'pagina riservata	
End If ' fine verifica se la pagina esiste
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
  <!-- #BeginEditable "fullwidth-bottom" -->
    <% If PageExist = True Then %>
    <!--#include virtual="/easyPages/inc/Modular_inc.asp"-->
    <div class="<%= cnfStileGriglia %>"> 

	<!--CORRELATI -->
	<!--#include virtual="/easyPages/BoxPagesCorr_inc.asp"--> 
	<% 
	If CategoriaCOD<>CategoriaCODNavPred Then %>
	<!--#include virtual="/easyPortal/BoxAziende_inc.asp"-->
	<% End If %>
	<!--include virtual="/easyPages/BoxSchedeCorr_inc.asp"-->

	<div id="page-buttons" class="row"> 
		<div class="<%= MenuSxColumns %>"></div>
		<div class="<%= ContColumns %>">
			<div id="page-buttons" class="row">
				<div class="col-auto"><!--include virtual="/pagine/inc/UserButtons_inc.asp"--> </div>
				<div class="col-auto"><!--include virtual="/pagine/inc/SocialBar_inc.asp"--></div>
			</div>
			<% call ContaVisite(PageID,1) %>
	  </div>
	</div>
		
    </div>
    <% End If ' PageExist %>
    <!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" --><!-- #EndEditable --></div>
</div>
<!--/ pagewrap -->
<!--#include virtual="/pagine/parallax_inc.asp"--> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
  <% If bolMostraAnteprime=True Then 'PAGINAZIONE ANTEPRIME %>
  <script src="/js/jquery-util/jquery.twbsPagination.min.js"></script>
  <% End If %>
 
  <script>
$(document).ready(function(){
<% If bolMostraAnteprime=True Then ' ANTEPRIME e PAGINAZIONE %>
function MostraPagina(strContent, strUrl, nPag) {
	$.ajax({
		type: "GET",
		url: strUrl, 
		data: "{pg:" + nPag + ",json:1,PageID:<%= PageID %>}",
		contentType: "text/html;",
		cache: false,
		success: function (content) {
			$(strContent).html(content);
		},
		error: function () {
			alert("Error");
		}
	});
}
$('.pagination').twbsPagination({
	totalPages: <%= pgTot %>,
	visiblePages: 6,
	prev: '<i class="fas fa-step-backward" aria-hidden="true"></i>',//<%'= etiPrev %>
	next: '<i class="fas fa-step-forward" aria-hidden="true"></i>',//<%'= etiNext %>
	first: '<i class="fas fa-fast-backward" aria-hidden="true"></i>',
	last: '<i class="fas fa-fast-forward" aria-hidden="true"></i>',
	loop: true,
	<% If pgTot<5 Then %>
//	  nextClass: 'hidden',	//'page-item next'
//	  prevClass: 'hidden',	//'page-item prev'
	lastClass: 'hidden',	//'page-item last'
	firstClass: 'hidden', //'page-item first'
	<% End If %>
	onPageClick: function (event, page) {
	MostraPagina("<%= ajxPageCont %>", "<%= ajxPageUrl %>", page);
	}
});
<% If pgTot<2 Then %>
	$(".pagination").hide(); 
<% End If %>
<% End If ' bolMostraAnteprime=True  %>

});//ready


</script>
  <!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->