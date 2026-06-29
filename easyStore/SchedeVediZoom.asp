<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
ModuloID = 2
If ProdFototExtra=True Then ShadowboxAttivo=True
MostraTopSlider = False

'*** Definisce la dimensione di etichette e campi nell'elenco dati
'*** Definisce la dimensione di etichette e campi.
'FrmColLabel = "col-lg-4 col-sm-5"
'FrmColCampo = "col-lg-8 col-sm-7"

Dim SchFoto, SchIco, SchedaIco
Dim SchCod, SchNome
Dim SchedaID, ProdottoID
Dim SchDescr, SchColore, SchNote, SchKeywords
Dim SchCorrelate, SchTaglie
Dim VarNome, VarLogo, VarStringa, VarPageID
Dim DescrParamOpz, arrDescrParamOpz
Dim ComposizNome
Dim CategoriaDescr
Dim MappaCoordID, MappaCoordTipo
Dim PuntoCoordinate, CoordLat, CoordLng
Dim MisureID
Dim CartellaID
'Dim SchPrezzo, SchSconto
Dim CampoTesto(3), CampoNum(3), CampoBool(3)
Dim CampoUrl(3)
Dim evid1, evid2, evid3
Dim IcoNew, IcoPromo
Dim SchedaRiservata
Dim conta
Dim SQL, rs
Dim i, y
'**** richiamati dagli inclusi
Dim bg				'righe alternate (SchedaProd_inc.asp)
Dim arrRecordsColor, SchColoreTot
Dim record
Dim StileCont
Dim PgLink
Dim strlink, pg, PgTot
Dim prezzo, sconto		'prezzo finale esposto per riga in base a Tipo utente, listini personalizzati etc.
Dim Paramback, CategoriaTabSel
Dim strQRCode

MostraTitoloPagina = False
ContSize = MenuDxSize + ContSize
MenuDxSize = 0
PgTot = 1
IcoNew = 0
IcoPromo = 0

SchedaID = FixDatiInput(Request("SchedaID"))
If SchedaID="" Then SchedaID = FixDatiInput(Request("IDCatSchede"))
If SchedaID="" Then SchedaID = FixDatiInput(Request("ID"))
If IsNumeric(SchedaID)=False OR IsNull(SchedaID) Then SchedaID=""
pg = FixDatiInput(Request("pg"))		 'per tornare indietro/infobar
If pg = "" OR IsNull(pg) OR IsNumeric(pg)=False Then pg = 1
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
bolCerca = Request("bolCerca")			'form di ricerca

'*** verifico i parametri di ricerca
If bolCerca = "True" OR bolCerca = "1" Then 
	bolCerca = True
Else
	bolCerca = False
End If
If SchedaID="" OR IsNumeric(SchedaID)=False Then
	Response.Redirect "/easyStore/index.asp"
	conta = -1
	TitoloPagina = EtiStore
Else
	SQL = "SELECT CatSchede.*, Varianti.VarNome"&LangAreaPred &", Varianti.VarImg, Varianti.VarPageID, TblRelazioni.PageID, TblRelazioni.MappaCoordID"
	SQL = SQL & ", Categoria.CatNome"&LangArea &", Catdescr"& LangArea &", Settore.SettoreNome"& LangArea  &", SottoCategoria.SubCatNome" & LangArea & ", CatComposizione.Composizione"& LangArea & ", Settore.SettoreDescr" &LangArea
	If StoreOpzMappa=True Then
		SQL = SQL & " , MappaCoord.CoordTipo, CoordLat, CoordLng"
	End If
	If lang<>LangPred Then
		SQL = SQL & ", Varianti.VarNome"& LangAreaPred&", Categoria.CatNome" &LangAreaPred& ", Catdescr" &LangAreaPred& ", Settore.SettoreNome"& LangAreaPred &", SottoCategoria.SubCatNome"& LangAreaPred & ", Settore.SettoreDescr"&LangAreaPred
	End If
	If CnfStoreCategorieParamOpz = True Then
		SQL = SQL & ", CatSchedexParametriOpz.* FROM ((((("
	Else
		SQL = SQL & " FROM (((("
	End If
	If StoreOpzMappa=True Then
		SQL = SQL & " ("
	End If
	SQL = SQL & " Varianti RIGHT JOIN CatSchede ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN (Settore RIGHT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN CatComposizione ON CatSchede.ComposizioneID = CatComposizione.ComposizioneID"
	If StoreOpzMappa=True Then
		SQL = SQL & ") LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID"
	End If
	If CnfStoreCategorieParamOpz = True Then
		SQL = SQL & ") LEFT JOIN CatSchedexParametriOpz ON CatSchede.SchedaID = CatSchedexParametriOpz.SchedaID"
	End If
	SQL = SQL & " WHERE CatSchede.SchedaID="& SchedaID
	'If TipoUtente<Redazione Then
		SQL = SQL & " AND SchVisibile=" & strTrue
		SQL = SQL & " AND SettoreVisibilita=1 AND CatVisibilita=1"
		SQL = SQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
	'End If
	If SchDataVedi = True Then
		SQL = SQL  & " AND SchDataInizio<= Curdate()  AND SchDataFine>" & strDate
	End If
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If rs.EOF Then 
		conta = -1
	Else
		SubcatID = rs("SubCatID")
		CategoriaID = rs("CategoriaID")
		SchCod = rs("SchCod")
		
		VarPageID = rs("VarPageID")
		If VarPageID = "" Then VarPageID = 0
		ComposizNome = rs("Composizione"& LangArea)
		
		SchNome = rs("SchNome"& LangArea)
		If SchNome = "" OR IsNull(SchNome) Then
			SchNome= rs("SchNome" & LangAreaPred)
		End If
		
		SchDescr = rs("SchDescr"& LangArea)
		If SchDescr = "<p>&#160;</p>" Then SchDescr=Replace(SchDescr, "<p>&#160;</p>", "")
		If SchDescr = "" OR IsNull(SchDescr) Then
			SchDescr= rs("SchDescr" & LangAreaPred)
		End If
		
		VarNome = rs("VarNome"& LangAreaPred) 'di solito non è tradotto (es.Marche)
		VarLogo = rs("VarImg")
		If VarLogo<>"" AND IsNull(VarLogo)=False Then 
			VarLogo = Replace(VarLogo, ".", "_m.")
			VarLogo = "/easyUp/logo/min/"	 & VarLogo 
		End If
		
		SettoreNome = rs("SettoreNome"& LangArea)
		If SettoreNome = "" OR IsNull(SettoreNome) Then
			SettoreNome= rs("SettoreNome" & LangAreaPred)
		End If
		
		CategoriaNome = rs("CatNome" &LangArea)
		If CategoriaNome = "" OR IsNull(CategoriaNome) Then
			CategoriaNome= rs("CatNome" & LangAreaPred)
		End If
		
		SubcatNome = rs("SubCatNome" & LangArea)
		If SubcatNome = "" OR IsNull(SubcatNome) Then
			SubcatNome= rs("SubCatNome" & LangAreaPred)
		End If
		
		SchColore = rs("SchColore" & LangArea)
		If SchColore="" OR IsNull(SchColore) Then
			SchColore= rs("SchColore" & LangAreaPred)
		End If
		If IsNull(SchColore) Then SchColore=""
	
		SchKeywords = rs("SchKeywords" & LangArea)
		'' Se manca la versione inglese/francese pesco quella in italiano
		If (SchKeywords="" OR IsNull(SchKeywords)) AND lang<>LangPred Then SchKeywords = rs("SchKeywords" & LangAreaPred)
		If SchKeywords="" OR IsNull(SchKeywords) Then 
			SchKeywords= rs("SchKeywords" & LangAreaPred)
		End If

		SchNote = rs("SchNote" & LangArea)
		If SchNote="" OR IsNull(SchNote) Then 
			SchNote= rs("SchNote" & LangAreaPred)
		End If
		If SchNote<>"" Then SchNote = replace(SchNote,vbcrlf,"<br />")
		
		SchPrezzo = rs("SchPrezzo")
		SchSconto = rs("SchSconto")
		SchFoto = rs("SchFoto")
		SchIco = rs("SchFotom")
		If SchIco<>"" AND Not IsNull(SchIco) Then 
			SchedaIco = BoxIcoPerc &  SchIco
		End If
		SchCorrelate = rs("SchCorrelate")
		VariantiID = rs("VariantiID")
		If StoreOpzMappa=True Then
		  MappaCoordID = rs("MappaCoordID")
		  MappaCoordTipo = rs("CoordTipo")
		  CoordLat = rs("CoordLat")
		  CoordLng = rs("CoordLng")
		  If CoordLat<>"" AND CoordLng<>"" AND MappaCoordID<>"" Then PuntoCoordinate="True"
		End If
		PageID = rs("PageID")	
		MisureID = rs("MisureID") '  uguale per tutti gli articoli
		SchTaglie = rs("SchTaglie")
		CartellaID = rs("ColoriCartellaID")
		SchedaRiservata = rs("SchRiservato")
		For i=1 to 3
			'CampoTesto(i) = Trim(rs("SchTxt" & i))
			CampoTesto(i) = Trim(rs("SchTxt" & i & "_" & LangArea))
			CampoNum(i) = rs("SchNum" & i)
			CampoBool(i) = rs("SchBool" & i)
			CampoUrl(i) = rs("SchUrl" & i)
		Next
		
		If CnfStoreCategorieParamOpz = True Then	'**** ParamOpz
			For i = 0 To 9
				If rs("Param"&i)="1" Then
					DescrParamOpz = DescrParamOpz & "," & i
				End If
			Next
			If DescrParamOpz<>"" Then DescrParamOpz = right(DescrParamOpz, len(DescrParamOpz)-1)
		End If
		
		If rs("SchEvid1")= True Then
			evid1 = 1
			IcoNew = 1
		End If
		If rs("SchEvid2")= True Then
			evid2 = 1
			IcoPromo = 1
		End If
		
		CategoriaDescr = rs("CatDescr" & LangArea)
		If (CategoriaDescr="" OR IsNull(CategoriaDescr)) AND lang<>LangPred Then CategoriaDescr = rs("Catdescr" & LangAreaPred)
		If (CategoriaDescr="" OR IsNull(CategoriaDescr)) Then CategoriaDescr = rs("SettoreDescr" & LangArea)
		If (CategoriaDescr="" OR IsNull(CategoriaDescr)) AND lang<>LangPred Then CategoriaDescr = rs("SettoreDescr" & LangAreaPred)

		'**** ParamOpz
		If CnfStoreCategorieParamOpz = True Then
		  For i = 0 To 9
			  If rs("Param"&i)=True Then
				  DescrParamOpz = DescrParamOpz & "," & i
			  End If
		  Next
		  If DescrParamOpz<>"" Then DescrParamOpz = right(DescrParamOpz, len(DescrParamOpz)-1)
		End If
	End If 'rs.EOF
	rs.Close
	
	'*** Verifica Dati
	PageCod = SubcatID		''selezione nei menu
	If SubcatID="" OR SubcatID=0 OR IsNull(SubcatID) Then PageCod = CategoriaID
	SettoreID = left(CategoriaID,3)
	NomeCategoriaFull = SettoreNome
	If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
	If SubcatNome<>"" Then NomeCategoriaFull = NomeCategoriaFull & "-" & SubcatNome
	'strlink = "index.asp?CategoriaID="& CategoriaID
'	If pg<>"" Then
'		strlink = strlink & "&pg=" & pg
'	End If
'	If Request("VariantiID")<>"" Then
'		strlink = strlink & "&VariantiID=" & Request("VariantiID")
'	End If
	If SchDescr<>"" Then
	  SchDescr = replace(SchDescr,"&&#035;160;"," ")
	  SchDescr = replace(SchDescr,"&#160;"," ")
	End If
	
	If SchFoto="" Then
		SchFoto = SchIco
	End If
	
	If IsNull(SchTaglie) Then SchTaglie=""
	For i=1 to 3
		If SchNumType(i) = "select" AND CampoNum(i)<>"" Then 
			For y=0 to ubound(eval("arrSchNum" & i),1)
				If eval("arrSchNum" & i)(y,0)=cstr(CampoNum(i)) Then 
					CampoNum(i) = eval("arrSchNum" & i)(y,1)
					exit For
				End If
			Next
		End If
	Next
	
	'***Marca
	If VarNome<>"" Then
		VarStringa = VarNome
		If VarLogo<>"" Then
			VarLogo = "<img src="""& VarLogo &""" alt=""" & VarNome &""" title="""& VarNome &""" border=""0"" />"
		End If''VarLogo
		If VarPageID>0 Then 
			VarStringa = "<a href=""/easyPages/Page.asp?pageid=" & VarPageID & " target=""_blank"" "">" & VarNome & "</a>"
			If VarLogo<>"" Then
				VarLogo = "<a href=""/easyPages/Page.asp?pageid=" & VarPageID & " target=""_blank"" "">" & VarLogo & "</a>"
			End If	'VarLogo
		End If		'VarPageID
	End If		'VarNome
	
	If ModURLRewrite = True Then
		PaginaCanonical = CreaLinkStore(NomeCategoriaFull, CategoriaID, pg, SchNome, SchedaID, lang )
		'**** 301 redirect
		Pagina301 = PaginaCanonical
		If Request("f")<>"" Then	' FotoExtra
			Pagina301 =Pagina301 & "?f=" &Request("f")
		End If 
		If Request("cart")<>"" Then	' carrello
			Pagina301 =Pagina301 & "?cart=" & Request("cart")
		End If 
'		ParamBack = ParamPagina(Request.QueryString, "SchedaID")
'		ParamBack = ParamPagina(ParamBack, "id")
'		If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")
'		If ParamBack<>"" Then
'			Pagina301 = Pagina301 & "?" & ParamBack
'		End If 
		PaginaURLRewrite = Request.ServerVariables("HTTP_X_REWRITE_URL")
		'If PaginaURLRewrite<>Pagina301 Then
		'TEMP sospeso fino a termine url rewrite
'			Pagina301 = "http://www." & CDSN  & Pagina301
'			Response.Write(Pagina301)
'			Response.Status="301 Moved Permanently"
'			Response.AddHeader "Location", Pagina301
'		End If
		'**** 301 redirect
	Else
		PaginaCanonical = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaID
	End If
	PaginaCanonical = "http://www." & CDSN  & PaginaCanonical
	
	
	'*** TitoloPagina (visibile pubblico)
	TitoloPagina = SchNome
	'*** Metatag pagina

	'*** pageMetaTitle
	pageMetaTitle =  SchNome & " " & SchKeywords
	If IsNull(pageMetaTitle) Then pageMetaTitle = TitoloPagina
	If len(pageMetaTitle)<(100-(Len(defaultStartTitle))) Then
		pageMetaTitle = pageMetaTitle & " " & NomeCategoriaFull
		If VarNome<>"" OR IsNull(VarNome)=False Then
			pageMetaTitle = pageMetaTitle &  " " & VarNome
		End If
	End If
	If len(pageMetaTitle)<(100-(Len(defaultStartTitle))) Then pageMetaTitle = pageMetaTitle & " " & defaultTitle	
	
	If CategoriaDescr<>"" Then
		defaultDescription = CategoriaDescr	
	Else
		defaultDescription = NomeCategoriaFull & " " & defaultDescription
	End If
	defaultKeywords	= defaultDescription
	If (defaultKeywords="" OR IsNull(defaultKeywords)) Then defaultKeywords = Trim(SchKeywords & " " & TitoloPagina)
	If len(defaultKeywords)<60 Then defaultKeywords = defaultKeywords & " " & defaultTitle

	'*** QRCode
	strQRCode = "<img src=""http://chart.apis.google.com/chart?chs=250x250&cht=qr&chl="& PaginaCanonical &""" width=""250"" height=""250"" align=""right"" alt="""& TitoloPagina &""" />"
End If
If conta=-1 Then
	IndicizzaMotori = "noindex, nofollow"
End If
pageMetaTitle = defaultStartTitle & " " & pageMetaTitle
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
<!-- EasyZoom -->
<link rel="stylesheet" href="/js/easyzoom/css/easyzoom.css" />
<link rel="stylesheet" type="text/css" href="/js/easyZoom/css/jcarousel.basic.css">
<% If opzListaAcquisti=True Then %>
<script>
// Serie di conferme per delle azioni del carrello e della lista di riserva
function CartToDesideri(num)
  {
  if( confirm ("Vuoi mettere questo oggetto nella <%= etiListaAcquisti %>?") )
    location='/easyCommerce/ListaAcquisti/ListaDesideriMod.asp?id='+num+'&conferma=1';
  }
</script>
<% End If %>
<style>
	.zoom-image {width:300px;}
</style>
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
          <% If conta=-1 Then %>
          <div class="alert alert-info">
            <p><%= MsgNoRecords %></p>
          </div>
          <div align="center">
            <button type="button" onClick="goToURL('parent','/index.asp');return false"><%= EtiHomePage %></button>
          </div>
          <% Else %>
          <!--#include virtual="/easyStore/foto/SchedeFotoZoom_inc.asp"-->
          <div>
            <%
	  Set rs = Nothing 


End If 'conta  
%>
          </div>
          <!-- scheda --> 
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
<!-- #BeginEditable "scripting" --> 
<!-- jQuery --> 
<script src="/js/jquery/js/jquery-1.10.1.min.js"></script> 
<script src="/js/easyzoom/js/jquery.jcarousel.min.js"></script> 
<script src="/js/easyzoom/js/jcarousel.basic.js"></script> 
<!-- EasyZoom --> 
<script src="/js/easyzoom/js/easyzoom.min.js"></script> 
<script>
	// Start easyZoom
	var $zoom = $('#zoom-target').easyZoom({
	  parent: 'div.zoom-container',
	  error: '<p class="zoom-error">There has been a problem attempting to loading the image.</p>',
	  loading: '<p class="fullsize-loading">Loading</p>',
	  cursor: 'crosshair',
	  touch: true
	});

	// Start gallery extension
	$zoom.data('easyZoom').gallery('a.zoom-thumbnail');
	</script> 
<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->