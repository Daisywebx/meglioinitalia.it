<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 1
MostraTitoloPagina = False

FUNCTION ConvertiSec(valore)
	On error resume next
	Dim ore, minuti, secondi
	Dim totSecondi, intSecondi
	
	If valore<>"" Then
	  totSecondi = replace(valore,"#t=","")
	  totSecondi = replace(totSecondi,"s","")
	  ore = clng(totSecondi) \ 3600
	  intSecondi = totSecondi MOD 3600
	  minuti = intSecondi \ 60
	  secondi = intSecondi MOD 60
	  ConvertiSec = ore & ":" & minuti & ":" & secondi
	Else
		ConvertiSec = ""
	End If
	If err Then ConvertiSec = ""
END Function

Dim arrKeywords, TotKeywords
Dim bolMostraAnteprime, bolMostraGallery
Dim arrNewsID
Dim arrMedia,totMedia
Dim MediaID	
Dim MediaIco, Titolo, Didascalia, MediaSEO, MediaURL, MediaURLParam, MediaData
Dim MediaGruppo, MediaList
Dim tempo, StartingTime
Dim CodiceVideo, arrTmp
Dim MediaHit, MediaHitMobile
Dim PageHitTotali
Dim stileIco
Dim i_media
Dim origID
Dim SQL, rs
Dim selectSQL, cong
Dim strLink
Dim ParamBack 
Dim i	
	
PageID = FixNumInt(Request.QueryString("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
origID = FixNumInt(Request.QueryString("orig"),0)		'per costruire breadcrumbs corrette
StartingTime = request("t")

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
If PageID>0 Then 
%>
<!--#include virtual="/easyPages/inc/PageDati_inc.asp"-->
<%
	If CategoriaCOD = CategoriaCODNavPred Then PageAltLink = "/easyPages/Page.asp?pageid=" & PageID
	'*** reindirizzamento al link alternativo
	If PageAltLink<>"" Then 
		Response.Redirect PageAltLink
		Response.End
	End If
End If		'PageID>0

PageHitTotali = PageHit + PageHitMobile


'''*** Layout	
If IsNull(PageFrame) OR PageFrame="" Then PageFrame=1		'Pagina standard
If (PageFrame=2 OR PageFrame=3) AND liv<3 Then 
	bolMostraAnteprime = True
Else 
	bolMostraAnteprime = False
End If
If NascondiTitolo = bolTrue Then MostraTitoloPagina = False
If NascondiMenuSx = bolTrue Then 
	ContSize = ContSize + MenuSxSize
	MenuSxSize = 0
End If
If NascondiMenuDx = bolTrue Then 
	ContSize = ContSize + MenuDxSize
	MenuDxSize = 0
End If

'''*** Pagina Canonical / reindirizzamento
If PageExist = True Then
	'CreaPaginaCanonical(PageID)
	'''*** Legge i dati per creare le briciole per le pagine subordinate
	'''*** BreadcrumbsPagesMostra è in cnfLayout
	If liv>1 Then
		If origID>0 Then MenuParent = origID
		BreadcrumbsPages_LeggiDati()
	End If
End If


'**** VIDEO
SQL = "SELECT MediaID, MediaIco, MediaUrl, MediaUrlParam, MediaGruppo, tblMedia.MediaT"&suffix(lang)&", tblMedia.MediaD" & suffix(lang) & ", MediaSeo" & suffix(lang) & ", 	MediaHit, MediaHitMobile"
If lang<>LangPred Then
	SQL = SQL & " , tblMedia.MediaT"&suffix(LangPred)&", tblMedia.MediaD" & suffix(LangPred) & ", MediaSeo" & suffix(LangPred)
End If
SQL = SQL & " FROM tblMedia WHERE MediaVisibile='1' AND MediaTipo=0 AND PageID=" & PageID
SQL  = SQL & " ORDER BY MediaGruppo, MediaList"
'Response.Write(SQL)
'Response.End
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	totMedia = -1
Else
	arrMedia = rs.GetRows()
	totMedia = cdbl(UBound(arrMedia,2))
End If
rs.Close  

''*** Hit x video - da pensare
'If TipoUtente<Redazione AND MediaID>0 Then
'	If IsNull(MediaHit) OR MediaHit="" Then MediaHit = 0
'	If IsNull(MediaHitMobile) OR MediaHitMobile="" Then MediaHitMobile = 0
'	If Request.Cookies("Pages")("ID" & PageID)<>"True" Then 
'	  If RilevaMobile = True Then
'		  MediaHitMobile = cdbl(MediaHitMobile) + 1
'	  Else
'		  MediaHit = cdbl(MediaHit) + 1
'	  End If
'	  Response.Cookies("Pages")("ID" & PageID) = "True"
'	  Sqlcnt = "UPDATE Pages SET"
'	  If RilevaMobile = True Then
'		Sqlcnt = Sqlcnt & " hitMobile=" & MediaHitMobile
'	  Else
'		Sqlcnt = Sqlcnt & " hit=" & MediaHit
'	  End If
'	  Sqlcnt = Sqlcnt & " WHERE PageID=" & PageID
'	  Connection.Execute Sqlcnt
'	End If
'End If 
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
	If PageExist = True Then
	  '***Intestazione
	  MostraGalleryAlt "slidetop", PageID, 2, 5		'dissolvenza + dots
	  If NascondiTopSlider=True AND cnfTitolohover = True AND NascondiTitolo=0 Then 
		TitoloPaginaClass = " class=""titolohover"""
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
	MostraIconeSocial = "0"
	Response.Write "<div class=""page-cont""><div class=""alert alert-warning""><p>"& MsgPageNotFound &"</p></div></div>"
Else

	If riservato = bolTrue AND TipoUtente < eNUtenteRis Then
		Server.Execute "/easyPages/PaginaRiservata.asp" 
	Else
	'**** VIDEO
	If totMedia>-1 Then
	  i_media = 0
	  MediaURL = arrMedia(2,i_media)
	  MediaURLParam = arrMedia(3,i_media)
	  CodiceVideo = EstraiCodiceVideo(MediaURL)
	  If instr(MediaURL,"vimeo")>0 Then		
		  MediaURL = "https://player.vimeo.com/video/" & CodiceVideo
		  stileIco = "video"
	  Else
		  MediaURL = "https://youtu.be/" & CodiceVideo
		  stileIco = "youtube"
	  End If
	  If arrMedia(1,i_media)<>"" Then
		  MediaIco = "/easyUp/video/" & arrMedia(1,i_media)
	  Else
		  MediaIco = MostraIconaVideo("/easyUp/noFoto.jpg", MediaURL)
	  End If
	  Titolo = arrMedia(5,i_media)
	  MediaSEO = arrMedia(7,i_media)
	  If Titolo="" AND lang<>LangPred Then Titolo = arrMedia(10,i_media)
	  If MediaSEO="" AND lang<>LangPred Then MediaSEO = arrMedia(12,i_media)
	  If MediaSEO<>"" Then MediaSEO = " alt="""& MediaSEO &""" "
	  If PageDataPub<>"" Then MediaData = Day(PageDataPub) & " " & Capitalize(MonthName(Month(PageDataPub))) & " " & Year(PageDataPub)
	  Response.Write("<div class=""page-cont"">")
	 
	  If totMedia>0 Then
	  	Response.Write("<div class=""row"">")
	  	Response.Write("<div class=""col-sm-9"">")
	  End If
%>
          <article class="box video-lg">
            <% If StartingTime<>"" Then %>
            <div align="center" class="embed-responsive embed-responsive-16by9">
              <iframe class="embed-responsive-item" src="<%= MediaURL %><%= MediaURLParam %>?autoplay=1#t=<%= StartingTime %>"  frameborder="0" webkitallowfullscreen mozallowfullscreen allowfullscreen></iframe>
            </div>
            <% Else %>
            <div class="boxico"><img src="<%= MediaIco %>" <%= MediaSEO %> class="img-fluid <%= stileIco %>"><a class="fancybox-media" target="_blank" data-fancybox="media-gallery" href="<%= MediaURL %><%= MediaURLParam %>" title="<%= Titolo %>"></a></div>
            <div class="boxcontent"><a class="fancybox-media" target="_blank" data-fancybox="media-gallery" href="<%= MediaURL %><%= MediaURLParam %>" title="<%= Titolo %>">
              <div class="categoria cat-<%= UCASE(CategoriaCOD) %>"><%= CategoriaNome %> </div>
              <h3 class="boxtitolo"><%= PageTitolo %></h3>
              </a> </div>
            <% End If %>
          </article>
          <%  
	End If  'totMedia>-1
	 
	Response.Write("<div class=""sottotitolo"">" & sottotitolo & "</div>")  
	'**** TESTO PAGINA
	Response.Write(PageText)
	'*** Canpi di dettaglio
	If PageDataPub<>"" Then %>
          <div class="row fullrow"><%= FncLabelMostra(etiDataPub,"CampoData") %>
            <div id="CampoData" class="campo <%= FrmColCampo %>"><%= MediaData %></div>
          </div>
          <!--fullrow-->
          <%
	End If 'i=2
	For i=1 to UBOUND(NewsTxt)
		If NewsTxt(i)<>"" AND CampoTesto(i)<>""  Then %>
          <div class="row fullrow"><%= FncLabelMostra(NewsTxt(i),"CampoTesto") %>
            <div id="CampoTesto<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoTesto(i) %></div>
          </div>
          <!--fullrow-->
          <% End If 'CampoTesto(i)<>"" %>
          <% 
 
	Next
	If PageHitTotali>0 Then
	 %>
          <div class="row fullrow"><%= FncLabelMostra(etiViews,"campoViews") %>
            <div id="campoViews<%= i %>" class="campo <%= FrmColCampo %>"><%= PageHitTotali %></div>
          </div>
          <% 
	End If 'PageHitTotali
	
	If totMedia>0 Then
	  Response.Write("</div>")
	  Response.Write("<div class=""col-sm-3"">")
	  Response.Write("<h4>Indice</h4><dl>")
	  For i_media =0 to TotMedia
		  tempo = ConvertiSec(arrMedia(3,i_media))
		  If tempo="" Then tempo = "<i class=""bi bi-camera-reels"" aria-hidden=""true""></i>"
		  MediaURL = arrMedia(2,i_media)
		  MediaURLParam = arrMedia(3,i_media)
		  Response.Write("<dt>"& tempo & "</dt><dd><a class=""fancybox-media"" target=""_blank"" data-fancybox=""media-gallery"" href="""& MediaURL & MediaURLParam &""" title="""& arrMedia(5,i_media) &""">" & arrMedia(5,i_media) &"</a></dd>")
	  Next
	  Response.Write("</dl></div>")
	  Response.Write("</div><!--//row-->")
	End If
    Response.Write("</div><!--page-cont-->")
	If opzNewsAllegati>0 Then CreaSezioneAllegati PageID, 1 
	
    If FileNome<>"" AND (FilePos=2 OR FilePos=4) AND bolEsisteImg(FileNome)=True Then 
		Response.Write("<div class=""Pages-include clearfix"">")
		'Response.Write(FileNome)
		'Response.End
		Server.Execute FileNome
		Response.Write("</div><!--/ file-->")
	  End If
%>
          <!--'**** RIEPILOGO PAGINE DIPENDENTI --> 
          <!--#include virtual="/easyPages/BoxAnteprima_inc.asp"--> 
          <!--CORRELATI --> 
          <!--#include virtual="/easyPages/BoxPagesCorr_inc.asp"-->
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
    <% If PageExist = True AND (riservato = bolFalse OR TipoUtente > eNUtenteRis) Then %>
    <div class="<%= cnfStileGriglia %>"> 
      <!--#include virtual="/pagine/inc/SocialBar_inc.asp"-->
      <% ContaVisite PageID,1 %>
    </div>
    <% End If ' PageExist %>
    
    <!--#include virtual="/pagine/parallax_inc.asp"--><!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
  <% If bolMostraAnteprime=True Then 'PAGINAZIONE ANTEPRIME %>
  <script src="/js/jquery/jquery.twbsPagination.min.js"></script>
  <% End If %>
  <script>
$(document).ready(function(){
<% If TipoUtente>=Redazione Then 'PANEL EDITING %>
	$( "#panel-editing" ).draggable();
<% End If %>

});//ready
</script> 
  <!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->