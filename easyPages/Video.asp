<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
'MostraTitoloPagina = False
MostraTopSlider = False
ContSize = ContSize + MenuSxSize
MenuSxSize = 0
ModuloID = 0


FUNCTION ConvertiSec(valore)
	On error resume next
	Dim ore, minuti, secondi
	Dim totSecondi, intSecondi
	Dim arrtmp, strtmp
	
	YouTubeSec = ""
	If valore<>"" Then
	  If instr(valore,"?t=")>0 AND instr(valore,"m=")>0 Then
	  	
		'*** YOUTUBE es.?t=13m22s
		strtmp = replace(valore,"?t=","")
		strtmp = replace(strtmp,"s","")
		arrtmp = split(strtmp,"m")
		totSecondi = (arrtmp(0) * 60) + arrtmp(1)
		YouTubeSec = totSecondi
		ore = clng(totSecondi) \ 3600
		intSecondi = totSecondi MOD 3600
		minuti = intSecondi \ 60
		secondi = intSecondi MOD 60
		ConvertiSec = ore & ":" & minuti & ":" & secondi
	  Else
		'*** VIMEO
		totSecondi = replace(valore,"#t=","")
		totSecondi = replace(totSecondi,"?t=","")
		totSecondi = replace(totSecondi,"s","")
		ore = clng(totSecondi) \ 3600
		intSecondi = totSecondi MOD 3600
		minuti = intSecondi \ 60
		secondi = intSecondi MOD 60
		ConvertiSec = ore & ":" & minuti & ":" & secondi
	  End If 
	  'Response.Write(ConvertiSec)
	Else
		ConvertiSec = ""
	End If
	
	If err Then ConvertiSec = ""
	err.clear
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
Dim YouTubeSec
Dim PageDataPub

PageID = FixNumInt(Request.QueryString("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
MediaID = FixNumInt(Request("videoID"),0)		'per costruire breadcrumbs corrette
StartingTime = request("t")

'''*** Lettura dati
ConnectionApri()
'**** VIDEO
SQL = "SELECT MediaID, MediaIco, MediaUrl, MediaUrlParam, MediaGruppo, tblMedia.MediaT"&suffix(lang)&", tblMedia.MediaD" & suffix(lang) & ", MediaSeo" & suffix(lang) & ", 	MediaHit, MediaHitMobile"
If lang<>LangPred Then
	SQL = SQL & " , tblMedia.MediaT"&suffix(LangPred)&", tblMedia.MediaD" & suffix(LangPred) & ", MediaSeo" & suffix(LangPred)
End If
SQL = SQL & " FROM tblMedia WHERE MediaVisibile='1' AND MediaTipo=0 "
If MediaID>0 Then
	SQL  = SQL & " AND MediaID=" & MediaID
End If
If PageID>0 Then
	SQL  = SQL & " AND PageID=" & PageID
End If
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
<link href="/js/vendor/ytplayer/css/jquery.mb.YTPlayer.min.cssjquery.mb.YTPlayer.min.css" media="all" rel="stylesheet" type="text/css">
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
   <!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
          <%
If totMedia=-1 Then
	MostraIconeSocial = "0"
	Response.Write "<div class=""page-cont""><div class=""alert alert-warning""><p>"& MsgPageNotFound &"</p></div></div>"
Else

%>
		<section id="tt-intro" class="video-intro">
				<div class="tt-intro-inner full-height-vh bg-dark tt-wrap"> 
					<div class="cover bg-transparent-3-dark"></div>
					<div class="youtube-bg-wrap ytp-full"> 
						<div class="youtube-bg" 
							style="background-image: url(<%= arrMedia(1,0)%>); background-position: 50% 50%;"
							data-property="{
								videoURL: '<%= arrMedia(2,0)%>',
								containment: 'self',
								quality: 'default',
								startAt: 0,
								stopAt: 0,
								autoPlay: true,
								loop: true,
								mute: true,
								showControls: false,
								showYTLogo: false,
								realfullscreen: true,
								addRaster: false,
								optimizeDisplay: true,
								stopMovieOnBlur: true
							}">

						</div> <!-- /.youtube-bg -->
					</div>

					<div class="intro-caption caption-animate intro-caption-xxlg center-left">
						<h1 class="intro-title"><%= arrMedia(5,0)%></h1>
						<h2 class="intro-subtitle">Aldersoft video</h2>

						<p class="intro-description max-width-650">
							<%= arrMedia(6,0)%>
						</p>

						
					</div>
					<!-- End intro caption -->

				</div> <!-- /.tt-intro-inner -->
			</section>


          <%
  'End If 'pagina riservata	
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
    <% If totMedia>-1   Then %>
    <div class="<%= cnfStileGriglia %>"> 
      <!--#include virtual="/pagine/inc/SocialBar_inc.asp"-->

    </div>
    <% End If ' PageExist %>
    
    <!--#include virtual="/pagine/parallax_inc.asp"--><!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
<script src="/js/vendor/ytplayer/js/jquery.mb.YTPlayer.min.js"></script>
<script>
jQuery(function(){
    $(".youtube-bg").mb_YTPlayer();
});
</script>
<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->