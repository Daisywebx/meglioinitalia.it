<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<% 
ModuloID = 1 
BoxColStile = NewsIndex & " col-sm-6"				'impostazione manuale per bypassare/integrare configurazione
BoxStile = ""
'MostraTitoloPagina = False		'impostazione manuale per bypassare configurazione
indiceSez = True

Dim evid1, evid2, evid3
Dim strLink, strCategoria
Dim SQL2, rs2
Dim TestoNews
Dim SettoreDescr, CategoriaDescr, SubcatDescr
Dim SettorePageID, CatPageID, SubCatPageID
Dim PageSEO, PageMetaDescr
Dim NascondiMenuSx, NascondiMenuDx
Dim PagineRiservate
Dim StileCont
Dim SQL, rs, joinSQL
Dim ParamBack
Dim pg, i

'*** Visibilità menu laterali (da conf. layout)
If NewsIndexMenuSx = False Then NascondiMenuSx = 1
If NewsIndexMenuDx = False Then NascondiMenuDx = 1
StileCont = ""

pg = FixNumInt(Request("pg"),1)

CategoriaCOD = FixDatiInput(Request("CategoriaCOD"))	'attenzione! devo mantenere le virgole nel valore
If CategoriaCOD="" Then CategoriaCOD = FixDatiInput(Request("SettoreCOD"))	
If CategoriaCOD<>"" Then SettoreCOD = left(CategoriaCOD,3)
PagineRiservate = FixNumInt(Request("ris"),0)
evid1 = FixNumInt(Request("evid1"),0)
evid2 = FixNumInt(Request("evid2"),0)
evid3 = FixNumInt(Request("evid3"),0)


'Response.Write(CategoriaCOD)
'Response.End
'*** pulisto i dati di input
If IsNull(CategoriaCOD) OR CategoriaCOD="-1" Then CategoriaCOD = ""	
If CategoriaCOD<>"" Then
	If Instr(CategoriaCOD,",")>0 Then			'selezione multipla di categorie
		strCategoria = CategoriaCOD
		CategoriaCOD = ""
	End If	
	NascondiMenuSx = 1
End If

'***Parametri per la paginazione
ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "pg")
ParamBack = replace(ParamBack,"?","")

'***Creo filtri di sezione: quelli generali (visibilita, data etc.) sono già presenti nella funzione
BoxRndEvid =  False	
BoxMax = -1							'non ci sono limiti di pagine da mostrare
BoxFiltra = " AND Pages.MenuLiv=1"		'solo liv1

If CategoriaCOD = "" AND PagineRiservate=0 AND SezioneAttiva=0 Then 
  If cdsn="aldersoft.com" Then
  	SezioneAttiva = 5
  Else
	SezioneAttiva = 3
  End If
End If
If SezioneAttiva>0 Then BoxFiltra = BoxFiltra & " AND Pages.MenuPos=" & SezioneAttiva

If PagineRiservate=1 Then
	TitoloPagina = "Pagine riservate"
	SezioneAttiva = 99
	NascondiMenuSx = 1
	NascondiMenuDx = 1
	BoxFiltra = BoxFiltra & " AND Pages.Riservato='1'"
	
	If Cdsn="aldersoft.com" AND PagineRiservate=1 AND TipoUtente>0 Then Response.Redirect "/it/menu-5/area-clienti"

Else
	If CategoriaCOD<>"" Then
		BoxFiltra = BoxFiltra & " AND Categoria.CategoriaCOD='"& CategoriaCOD & "'"
		strLink = strLink & "&CategoriaCOD=" & CategoriaCOD
	Else
		BoxFiltra = BoxFiltra & " AND Categoria.CategoriaCOD='"& CategoriaCODNavPred & "'"
	End If
	'''Pages per categoria
	BoxFiltra = BoxFiltra  & " AND Pages.MenuPos<>'z'"	
	If SezioneAttiva>0 AND SezioneAttiva<99 Then 
	  BoxFiltra = BoxFiltra  & " AND  Pages.MenuPos='" & SezioneAttiva & "'"
	  strLink = strLink & "&menu=" & SezioneAttiva
	  BoxOrdina = "MenuList"
  Else
	  If CnfMostraDataPub=True Then 
		  BoxOrdina = "Pages.DataPubblicazione DESC"
	  Else
		  BoxOrdina = "MenuList"
	  End If
	End If
	For i=1 to 3
	  If eval("evid"&i)="1" Then 
		  BoxFiltra = BoxFiltra & " AND evid"& i&"="& strTrue
		  BoxOrdina = "Evid"& i &"_list"
		  TitoloPagina = eval("lEvid" & i)
	  End If
	Next
End If
ConnectionApri()

'*** conta
BoxConta = ContaNews(BoxFiltra)

'*** Leggi dati 
BoxMax = NewsPaging
BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, pg

'Response.Write SQLBox & " - 108<br>"
'Response.Write(BoxFiltra)
'************ SETTORI/CATEGORIE
If CategoriaCOD<>CategoriaCODNavPred Then 
	TrovaNomeCategoriaFull CategoriaCOD, lang
	TitoloPagina = NomeCategoriaFull
	If SettoreNewsVedi=True Then 
		If len(CategoriaCOD)=3 Then TestoNews = LeggiNews(SettorePageID)
		If len(CategoriaCOD)=6 Then TestoNews = LeggiNews(CatPageID)
		If len(CategoriaCOD)=9 Then TestoNews = LeggiNews(SubCatPageID)
	End If 		''SettoreNewsVedi=True	
End if	''CategoriaCod<>"" AND SettoreNewsVedi=True

'************ SEZIONI
If SezioneAttiva>0 AND SezioneAttiva<99 AND CategoriaCOD="" Then 
	'*** Variabili per breadcrumbs
	PageLiv = 1
	CategoriaCOD = CategoriaCODNavPred
	'*** Genero array sezioni
	SezioniMenuArr()
	TitoloPagina = LabelMenu(SezioneAttiva)
	
	'Testo di presentazione
	SQL2 = "SELECT MenuSezTesto_" & l(lang) &", MenuSezRiservato, MenuSezNascondiTitolo, MenuSezNascondiMenuSx, MenuSezNascondiMenuDx, MenuSezNascondiHeader, MenuSezNascondiSlider, MenuSezNascondiFooter, MenuSezBoxClass FROM MenuSezioni"
	SQL2 = SQL2 & " WHERE MenuSezPos='" & SezioneAttiva & "'"
	Set rs2 = Server.CreateObject("ADODB.Recordset")
	rs2.Open SQL2, Connection, adOpenStatic, adLockReadOnly	
	If Not rs2.Eof Then
		TestoNews = rs2("MenuSezTesto_"& l(lang)) 
		If NewsIndexMenuSx = True Then NascondiMenuSx = rs2("MenuSezNascondiMenuSx") 
		If NewsIndexMenuDx = True Then NascondiMenuDx = rs2("MenuSezNascondiMenuDx") 
		If rs2("MenuSezNascondiHeader") = "1" Then MostraHeader = False
		If rs2("MenuSezNascondiFooter") = "1" Then MostraFooter = False
		If rs2("MenuSezNascondiSlider") = "1" Then MostraTopSlider = False
		If rs2("MenuSezNascondiTitolo") = "1" Then MostraTitoloPagina = False
		If rs2("MenuSezBoxClass")<>"" Then SezBoxStile = rs2("MenuSezBoxClass") 
		'Da completare: MenuSezRiservato
	End if
	rs2.close
	Set rs2 = Nothing
	
	If SezBoxStile<>"" Then BoxStile = SezBoxStile
End If

''***BANNER per settore/sezione
SQL2 = "SELECT BannerID FROM TBLBanner WHERE BannerVisibile='1'"
If CategoriaCOD<>CategoriaCODNavPred Then 
	SQL2 = SQL2 & " AND (BannerCategoriaCOD='" & SettoreCOD &"' OR LEFT(BannerNome,7)='SET_"& SettoreCOD  &"')"
Else
	SQL2 = SQL2 & " AND BannerSez=" & SezioneAttiva
End If

Set rs2 = Server.CreateObject("ADODB.Recordset")
rs2.Open SQL2, Connection, adOpenStatic, adLockReadOnly	
If Not rs2.Eof Then
	PageBannerID = rs2("BannerID")
	If MostraTopSlider <> False Then MostraTopSlider = True	
Else
	PageBannerID = 0
End If
rs2.close
Set rs2 = Nothing

'*** Metatag
If PageSEO="" OR IsNull(PageSEO) Then PageSEO = defaultTitle
If len(pageMetaTitle)>20 Then 
	pageMetaTitle = defaultStartTitle & " " & TitoloPagina
Else
	pageMetaTitle = defaultStartTitle & " " & PageSEO & " " & TitoloPagina
End If
pageMetaTitle = RemoveHtmlTag(pageMetaTitle)

If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = defaultDescription
'If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = PagePreview	
If PageMetaDescr<>"" Then 
	PageMetaDescr = RemoveHtmlTag(PageMetaDescr)
	defaultDescription = PageMetaDescr
End If
defaultDescription = Trim(replace(defaultDescription,vbcrlf," "))
defaultKeywords = defaultDescription		'le keywords sono uguali alla description

'*** PaginaCanonical
PaginaCanonical = CreaLinkCompleto(CreaLinkSezione("", SezioneAttiva, lang, pg))
'Response.Write(PaginaCanonical)
'Redir2PaginaCanonical()
'**** 301 redirect

'**** Menu laterali
If NascondiMenuSx = 1 Then
	ContSize = ContSize + MenuSxSize
	MenuSxSize = 0
End If
If NascondiMenuDx = 1 Then
	ContSize = ContSize + MenuDxSize
	MenuDxSize = 0
End If

'***ALDERSOFT - SEO
If cdsn="aldersoft.com" AND left(categoriaCOD,3)="04A" Then MostraTopSlider = False
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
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

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
<% 
If TestoNews<>"" AND IsNull(TestoNews)=False Then

	Response.Write("<section><div class=""page-cont"">")
	Response.Write(TestoNews)
	Response.Write("</div></section>")
End If								

If TotBox>=0 Then
	BoxMostra = ""
	If TotBox<=2 Then StileCont = ""
'	If TotBox=1 Then
'	  BoxStile = "boxhorizontal"		'non rimuovere: resetta alla scelta di default
'	  BoxColStile = "col-sm-12"
'	End If
	Response.Write("<div class=""text-center"">")
	CreaPaginazione pg, BoxConta, NewsPaging, 10, strLink 
	Response.Write("</div>")
	CreaLayoutBox ()			'imposta stile box e larghezza colonne
	Response.Write("<section id=""sezione-cont""><ul class=""list-unstyled row flex-container "&StileCont&""">")
	FOR Box_i=0 TO TotBox
		BoxSkip = Box_i
		BoxNewsLeggiDati()
		BoxNewsCreaView()		'scrive il box; definita in fncBox
	NEXT 
	Response.Write("</ul></section>") ''*** anteprimacont
Else		'BoxCategoria
	If CategoriaCOD<>"" AND CategoriaCOD<>CategoriaCODNavPred Then
		CreaBoxCategoria CategoriaCOD, 1, "min"
	End If
End If '''TotBox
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
   <div class="<%= cnfStileGriglia %>"> 
	<div class="row"> 
		<div class="<%= MenuSxColumns %>"></div>
		<div class="<%= ContColumns %>">
		<div id="page-buttons" class="row"> 
			<div class="col-auto"><!--#include virtual="/pagine/inc/UserButtons_inc.asp"--> </div>
			<div class="col-auto"><!--#include virtual="/pagine/inc/SocialBar_inc.asp"--></div>
		</div>
	  </div>
	</div>
		
    </div><!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" --><!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/parallax_inc.asp"-->
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --><!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->