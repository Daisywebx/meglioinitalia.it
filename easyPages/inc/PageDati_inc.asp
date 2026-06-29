<% 
'*** Definisce la dimensione di etichette e campi.
'FrmColLabel = "col-lg-4 col-sm-5"
'FrmColCampo = "col-lg-8 col-sm-7"

Dim PageText, PageTextPred, PageFotoTot, PageGalleryPosiz
Dim PageImg, PageAltLink
Dim sottotitolo, occhiello, TestoLat
Dim AllegatiTot, MediaTot, FotoTot
Dim PageSEO, PageMetaDescr
Dim PageFrame, PageModel 	  		
Dim PageExist, bolPageCanc, bolPageMod 
Dim riservato, visibile						'pagina ad accesso riservato
Dim PageAutoreFirma, PageAutoreID, PageAutoreTipo, PageDataPub, PageDataMod, PageDataDurata
Dim NewsCorrelate, SchedeCorrelate
Dim FileNome, FilePos
Dim NascondiMenuSx, NascondiMenuDx, NascondiFooter, NascondiHeader, NascondiTitolo, NascondiTopSlider, NascondiCommenti
Dim arrRecord, TotRecord		'incluso allegati
Dim VarNome
Dim CampoTesto(3), CampoNum(3), CampoBool(3), CampoUrl(3)
Dim PageVideo(3)
Dim arrTag
Dim NomeSezione
Dim MenuParent, MenuParent2 
Dim ContaSubordinatePagina
Dim PageHit, PageHitMobile
Dim StileColCont, StileColSidebox, StileColSideFile
Dim ajxPageUrl, ajxPageCont 	'*** variabili x ajax (box anteprima)
Dim pg, pgTot 
Dim SettoreDescr, CategoriaDescr, SubcatDescr
Dim SettorePageID, CatPageID, SubCatPageID


pgTot = 1		'richiesto da twbsPagination (viene ridefinito quando serve)
cong = " WHERE "

Set rs = Server.CreateObject("ADODB.Recordset")
'*** VALORI PREDEFINITI DI SEZIONE
If PageID > 0 Then
  SQL = "SELECT MenuSezNascondiTitolo, MenuSezNascondiMenuSx, MenuSezNascondiMenuDx, MenuSezNascondiHeader, MenuSezNascondiSlider, MenuSezNascondiFooter, MenuSezBoxClass FROM Pages LEFT JOIN MenuSezioni ON Pages.MenuPos=MenuSezioni.MenuSezPos WHERE Pages.PageID="& PageID 
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly	
  If Not rs.Eof Then
	  If NewsIndexMenuSx = True Then NascondiMenuSx = rs("MenuSezNascondiMenuSx") 
	  If NewsIndexMenuDx = True Then NascondiMenuDx = rs("MenuSezNascondiMenuDx") 
	  If rs("MenuSezNascondiHeader") = "1" Then MostraHeader = False
	  If rs("MenuSezNascondiFooter") = "1" Then MostraFooter = False
	  If rs("MenuSezNascondiSlider") = "1" Then MostraTopSlider = False
	  If rs("MenuSezNascondiTitolo") = "1" Then MostraTitoloPagina = False
	  If rs("MenuSezBoxClass")<>"" Then SezBoxStile = rs("MenuSezBoxClass") 
  End if
  rs.close
End If
'Response.Write(MostraTopSlider & "//"  )
'Response.End
'*** FILTRO
If PageID = 0 Then
	If FixNumInt(Request("rID"),0)>0 Then
		SelectSQL = SelectSQL & cong & " Pages.Num1='"& FixNumInt(Request("rID"),0) & "' AND Pages.CategoriaID=128"
	Else
		SelectSQL = SelectSQL & cong & " Pages.MenuPos='"& SezioneAttiva & "' AND Pages.MenuList=1"
	End If
	cong = " AND "
Else
	SelectSQL = SelectSQL & cong & " Pages.PageID="& PageID 
	cong = " AND "
End If
If TipoUtente<Redazione Then
	SelectSQL = SelectSQL & cong & " visibile='1' AND SettoreVisibilita>0 AND CatVisibilita>0"
	cong = " AND "
End If
If opzNewsCalendario = True AND opzNewsFiltraXData=True Then
	SelectSQL = SelectSQL & " AND datainizio<= Curdate()  AND (datafine>=Curdate()  OR IsNull(datafine) OR datafine='0000-00-00 00:00:00')"
End If
'*** Lettura Dati
SQL = "SELECT Pages.PageID, Pages.PageCod, categoria.CategoriaCOD, Pages.PageTipo, Pages.PageLayout, Pages.DataPubblicazione, Pages.DataIns, Pages.DataMod, Pages.DataInizio, Pages.DataFine, Pages.Foto1, CONCAT_ws(' ', anagrafica.nome,anagrafica.cognome) AS nick, SchedeCorrelate,  Pages.FileNome, Pages.FilePos, Pages.MenuPos, Pages.MenuParent, Pages.MenuParent2,  anagrafica.TipoUtente, Pages.LinkAlternativo, Pages.ContaSub, AllegatiTot, MediaTot, FotoTot, Pages.hit, Pages.hitMobile"
SQL = SQL & ", Pages.PageGallery, Pages.NascondiMenuSx, Pages.NascondiMenuDx, Pages.NascondiFooter, Pages.NascondiHeader, Pages.NascondiTitolo, Pages.NascondiCommenti, Pages.AnagraficaID, Pages.GalleryPosiz, Pages.PageBannerID, Pages.NascondiTopSlider, Pages.NascondiTitolo, Pages.BarraCondivisione, Pages.Riservato, Pages.Visibile, Pages.GestoreCanc, Pages.GestoreMod"
SQL = SQL & ", Titolo" & LangArea & ", sottotitolo"& LangArea &", occhiello"& LangArea & ", Testo" & LangArea & ", TestoLat" & LangArea & ", anteprima" & LangArea & ", VarNome"& LangArea &", Keywords"& LangArea & ", MetaDescr"& LangArea &" , UrlRewrite"& LangArea &" , SettoreNome"& LangArea & ", Settore.MenuPos as SettoreMenupos, NewsCorrelate"& LangArea & ", MenuSezioni.MenuSezLabel_" & l(lang) & ", Categoria.CatNome"& LangArea& ", MenuTit"& LangArea
If lang<>LangPred Then 
	SQL = SQL & ", Titolo" & LangAreaPred & ", Testo" & LangAreaPred & ", TestoLat" & LangAreaPred & ", sottotitolo"& LangAreaPred &", occhiello"& LangAreaPred & ", anteprima" & LangAreaPred & ", VarNome"& LangAreaPred &", Keywords"& LangAreaPred & ", MetaDescr"& LangAreaPred &" , UrlRewrite"& LangAreaPred &" , SettoreNome"& LangAreaPred & ", NewsCorrelate"& LangAreaPred& ", Categoria.CatNome"& LangAreaPred& ", MenuTit"& LangAreaPred
End If
For i=1 to 3 
	SQL = SQL & ", Pages.txt"& i &", Pages.bool"& i &", Pages.url"& i &", Pages.num"& i 
Next
'SQL = SQL & " FROM (Settore RIGHT JOIN ((Anagrafica RIGHT JOIN (Pages LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID) ON Anagrafica.AnagraficaID = Pages.AnagraficaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) ON Settore.SettoreID = Categoria.SettoreID) LEFT JOIN Varianti ON Pages.VariantiID = Varianti.VariantiID"

SQL = SQL & " FROM ((Settore RIGHT JOIN ((Anagrafica RIGHT JOIN (Pages LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID) ON Anagrafica.AnagraficaID = Pages.AnagraficaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) ON Settore.SettoreID = Categoria.SettoreID) LEFT JOIN Varianti ON Pages.VariantiID = Varianti.VariantiID) LEFT JOIN MenuSezioni ON Pages.MenuPos = MenuSezioni.MenuSezPos"

SQL = SQL & SelectSQL
If PageID = 0 Then
	SQL = SQL & " ORDER BY PageCod"
End If	
'If home= false Then
'Response.Write(SQL)
'Response.End
'End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If rs.EOF Then
	PageExist = False
	TitoloPagina = EtiPageNotFound
	IndicizzaMotori = "noindex, follow"
Else
	PageExist = True
	PageID = rs("PageID")
	PageCod = rs("PageCod")
	CategoriaCOD = rs("CategoriaCOD")
	CategoriaCODpage = CategoriaCOD
	If CategoriaCOD<>"" Then SettoreCOD = left(CategoriaCOD,3)
	SettoreNome = rs("SettoreNome"& LangArea)
	CategoriaNome = rs("CatNome"& LangArea)
	If lang<>LangPred AND (CategoriaNome="" OR IsNull(CategoriaNome)) Then 
		CategoriaNome = rs("CatNome" & LangAreaPred)
	End If	
	PageFrame = rs("PageTipo")
	PageLayout = rs("PageLayout")
	PageImg = rs("Foto1")
	bolPageCanc = rs("GestoreCanc")
	bolPageMod = rs("GestoreMod")
	TitoloPaginaBreve = rs("MenuTit"& LangArea)
	If lang<>LangPred AND (TitoloPaginaBreve="" OR IsNull(TitoloPaginaBreve)) Then 
		TitoloPaginaBreve = rs("MenuTit" & LangAreaPred)
	End If

	'*** Metatag
	PageTitolo = rs("titolo" & LangArea)
	If lang<>LangPred AND (PageTitolo="" OR IsNull(PageTitolo)) Then 
		PageTitolo = rs("titolo" & LangAreaPred)
	End If
	
	PaginaURLRewrite = rs("UrlRewrite" & LangArea)
	If lang<>LangPred AND (PaginaURLRewrite="" OR IsNull(PaginaURLRewrite)) Then 
		PaginaURLRewrite = rs("UrlRewrite" & LangAreaPred)
	End If	
	
	sottotitolo = rs("sottotitolo" & LangArea)
	If lang<>LangPred AND (sottotitolo="" OR IsNull(sottotitolo)) Then 
		sottotitolo = rs("sottotitolo" & LangAreaPred)
	End If	
	sottotitoloPagina = sottotitolo
	
	occhiello = rs("occhiello" & LangArea)
	If lang<>LangPred AND (occhiello="" OR IsNull(occhiello)) Then 
		occhiello = rs("occhiello" & LangAreaPred)
	End If
	
	PageText = rs("testo" & LangArea)
	If lang<>LangPred AND (PageText="" OR IsNull(PageText)) Then 
		PageTextPred = rs("testo" & LangAreaPred)
	End If
	
	TestoLat = rs("TestoLat" & LangArea)
	If lang<>LangPred AND (TestoLat="" OR IsNull(TestoLat)) Then 
		TestoLat = rs("TestoLat" & LangAreaPred)
	End If
	
	PagePreview = rs("anteprima" & LangArea)
	If lang<>LangPred AND (PagePreview="" OR IsNull(PagePreview)) Then 
		PagePreview = rs("anteprima" & LangAreaPred)
	End If
	
	PageSEO = rs("keywords" & LangArea)
	If lang<>LangPred AND (PageSEO="" OR IsNull(PageSEO)) Then 
		PageSEO = rs("keywords" & LangAreaPred)
	End If
	If PageSEO="" OR IsNull(PageSEO) Then PageSEO = Session("defaultTitle")
	
	PageMetaDescr = rs("MetaDescr" & LangArea)
	If lang<>LangPred AND (PageMetaDescr="" OR IsNull(PageMetaDescr)) Then 
		PageMetaDescr = rs("MetaDescr" & LangAreaPred)
	End If
	If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = Session("defaultDescription")
	
	PageAltLink = rs("LinkAlternativo")
	VarNome = rs("VarNome" & langArea)
	If lang<>LangPred AND (VarNome="" OR IsNull(VarNome)) Then 
		VarNome = rs("VarNome" & LangAreaPred)
	End If
		
	'*** Info varie
	PageAutoreFirma = rs("nick")
	PageAutoreTipo = rs("TipoUtente")
	PageAutoreID = rs("AnagraficaID")
	PageDataPub = rs("DataPubblicazione")
	If IsNull(PageDataPub) Then PageDataPub = rs("DataIns")
	PageDataMod = rs("DataMod")
	PageDataDurata = MostraBoxData(rs("DataInizio"), rs("DataFine"), 0,"")
	PageHit = rs("hit")
	PageHitMobile = rs("hitMobile")
	riservato = rs("riservato")
	visibile = rs("visibile")
	For i=1 to 3
		CampoTesto(i) = Trim(rs("Txt" & i))
		CampoNum(i) = Trim(rs("Num" & i))
		CampoBool(i) = Trim(rs("Bool" & i))
		CampoUrl(i) = rs("Url" & i)
		If CampoUrl(i)<>"" AND NewsUrl(i)<>"" AND NewsUrlType(i) = "video" Then 
			ShadowBoxAttivo = True
		    PageVideo(i) = CleanTagIframe(CampoUrl(i))
		End If
	Next
	AllegatiTot = rs("AllegatiTot")
	MediaTot = rs("MediaTot")
	FotoTot = rs("FotoTot")
	'*** Layout 
	PageModel = rs("PageGallery")
	PageGalleryPosiz = rs("GalleryPosiz")
	If NascondiMenuSx=0 Then NascondiMenuSx = rs("NascondiMenuSx")
	If NascondiMenuDx=0 Then NascondiMenuDx = rs("NascondiMenuDx")
	If NascondiFooter=0 Then NascondiFooter = rs("NascondiFooter")
	If NascondiTitolo=0 Then NascondiTitolo = rs("NascondiTitolo")
	If NascondiCommenti=0 Then NascondiCommenti = rs("NascondiCommenti")
	If NascondiTopSlider=0 Then NascondiTopSlider = rs("NascondiTopSlider")
	If NascondiHeader=0 Then NascondiHeader = rs("NascondiHeader")
	PageBannerID = FixNumInt(rs("PageBannerID"),0)
	'***inclusi	
	NewsCorrelate = rs("NewsCorrelate" & LangArea)
	If lang<>LangPred AND (NewsCorrelate="" OR IsNull(NewsCorrelate)) Then 
		NewsCorrelate = rs("NewsCorrelate" & LangAreaPred)
	End If
		
	SchedeCorrelate = rs("SchedeCorrelate")
	FileNome = rs("FileNome")
	FilePos = rs("FilePos")
	If AttivaIconeSocial = True Then		'variabile definita nel cnfsito.asp
		MostraIconeSocial = rs("BarraCondivisione")		'opzione selezionata da DatiAgg.asp
	Else
		MostraIconeSocial = "0"
	End If
	'*** gerarchia menu
	If CategoriaCOD<>CategoriaCODNavPred AND SezioneAttiva="0" Then SezioneAttiva = rs("SettoreMenuPos")
	If SezioneAttiva="0" Then SezioneAttiva = rs("MenuPos") 'se menu di settore=default
	MenuParent = rs("MenuParent")
	MenuParent2 = rs("MenuParent2")
	ContaSubordinatePagina = rs("ContaSub")
	
	If SezioneAttiva="" OR IsNull(SezioneAttiva) Then SezioneAttiva = Left(PageCod,1)
	SezioneAttiva = FixNumInt(SezioneAttiva,0)
	If SezioneAttiva>0 Then
		'NomeSezione = "<span>" & rs("MenuSezLabel" & LangArea) & "</span><br />"
		NomeSezione = "<span>" & LabelMenu(SezioneAttiva) & "</span><br />"
	Else
		NomeSezione = ""
	End If
	
End If
rs.close

'*** Elabora dati
TitoloPagina = PageTitolo

If PageDataPub<>"" Then PageDataPub = DataScrivi(PageDataPub, lang)
If PageText<>"" Then
	'errori da importazione
	PageText = replace(PageText,"alt=""src=/","src=""/")
End If
If bolEsisteImg(eNImgPerc & PageImg) = False Then
	SQL = "SELECT `Foto`, `FotoM` FROM `fotoextra` WHERE PageID="& PageID &" ORDER BY `FotoList` LIMIT 1"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If Not rs.EOF Then 
		PageImg = rs("Foto")
		PageIco = rs("FotoM")
	End If
	rs.close
	PageIco = eNIcoPerc & PageIco
	PageImg = eNImgPerc & PageImg
Else
	PageIco = eNIcoPerc & replace(PageImg,".","_m.")
	PageImg = eNImgPerc & PageImg
End If


If opzLeggiFileNews = True AND (PageText="" OR IsNull(PageText)) AND PageID>0 Then
	ActiveLang = Lang				'serve per la funzione LeggiFileNews
	PageText = LeggiFileNews(PageID)
End If
'leggo PageTextPred solo DOPO aver verificato l'esistenza di eventuali file di testo
If (PageText="" OR IsNull(PageText) OR len(PageText)<5) Then PageText = PageTextPred 
If PagePreview="" OR IsNull(PagePreview) OR len(PagePreview)<10 Then PagePreview = FncDescrBreve(PageText, 10)
If PaginaURLRewrite="" OR IsNull(PaginaURLRewrite) Then PaginaURLRewrite = TitoloPagina

Leggicod(PageCod)
PageLiv = liv
PageCod1 = cod1
PageCod2 = cod2


'*** Info Regione
RegioneID = CampoNum(1)
If RegioneID>0 Then
	SQL = "SELECT `Prov`, `ProvNome`, `ProvList`, `RegioneNome`, `RegioneID`, `SpedAreaID`, `CodMeteo`, `Capoluogo` FROM `listprovince` WHERE RegioneID =" & RegioneID & " ORDER BY Capoluogo DESC, `ProvNome`"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 	
	If not rs.EOF Then 
		RegioneNome = rs("RegioneNome")
	End If
	rs.close
End If
Set rs = Nothing

'*** Metatag
CreaSnippet 1, PageID
pageMetaTitle = SnippetTitolo
defaultDescription = SnippetTesto
defaultKeywords = SnippetTesto

'*** Layout
If NascondiTitolo = "1" Then MostraTitoloPagina = False
If NascondiTopSlider="1" OR MostraTopSlider = False Then		'SLIDER generale
	MostraTopSlider = False
Else
	MostraTopSlider = True
End If
If NascondiHeader = "1" Then MostraHeader = False
If NascondiFooter="1" Then MostraFooter = False

'***Slider - Conta foto visibili
PageFotoTot = 0
MostraTopSliderPagina = False
ContaFotoxGallery PageID, 1
If isArrayEmpty(arrGallery)=False Then
  For i = 0 to UBOUND(arrGallery,2)
	  PageFotoTot = PageFotoTot + cint(arrGallery(0,i))
  Next
End If
'''*** Photo Gallery
If PageFotoTot = 0 Then 
	bolMostraGallery = False
	Totfoto = -1
Else
	bolMostraGallery = True
	If PageID>0 Then GalleryCreaSQL "PageID=" & PageID, "", PageID	'RAND()
	If NewsSliderGruppiMax>1 Then	'*** Verifico se è attiva la testata (FotoGruppo=2)
		If totFotoGruppo(2)>0 Then MostraTopSliderPagina = True 'mostra slider di pagina (quello generale è controllato da MostraTopSlider)
	End If
End If
If PageGalleryPosiz=0 OR PageGalleryPosiz=99 Then bolMostraGallery = False		'Gallery in pagina separata/Shadowbox

'Attiva animazioni foto 
If PageModel = "" OR IsNull(PageModel) Then PageModel = PageGalleryPred
If bolMostraGallery = True AND (PageGalleryPosiz>0 OR PageFrame=4) Then		'Gallery su pagina
  SELECT CASE PageModel
	  CASE 2, 3, 8, 9		'Carosello + Shadowbox
	  JcarouselAttivo = True
	  CASE 4, 5, 6	'Dissolvenza - Carousel
	  JcarouselAttivo = True
	  'CycleAttivo = True
	  CASE 1, 7, 10, 14	'caricamento lazy
	  LazyAttivo = True
	  CASE 11	'Final Tiles Grid 
	  AnimazAttiva = "tilesgrid"
	  CASE 12	'Master slider
	  SliderAttivo = True
	  If PageFotoTot<=0 Then SliderAttivo = False
  END SELECT
End If

If PageFrame = 4 Then bolSliderGrid = True			
If bolMostraGallery = True OR PageFrame = 4 Then		'PageFrame = 4: Pagina Modulare
	If PageModel=11 AND PageGalleryPosiz>0 Then bolSliderGrid = True
	LazyAttivo = True
	If bolSliderGrid = True Then
		strJavascriptOnInit = strJavascriptOnInit & "$("".final-tiles-gallery"").finalTilesGallery();" & vbcrlf
	End If
End If
ShadowboxAttivo = True 'mi serve per link dentro l'editor
strJavascriptOnInit = strJavascriptOnInit & "$('[data-fancybox]').fancybox({ " &_
" image : {protect: true }," &_
"});" & vbcrlf
'" iframe : { css: { max-width: '80vw'; max-height: '80vh'}}" & _
'*** Dimensioni contenuto in base agli inclusi
StileColCont = "col-sm-12"			'N. colonne testo
StileColSidebox = "col-sm-12"		'N. colonne immagini
StileColSideFile = "col-sm-12"		'N. colonne file inclusi
'*** PhotoGallery a dx o sx
If PageGalleryPosiz=3 OR PageGalleryPosiz=4 Then
	StileColCont = "col-md-6 col-sm-6"
	StileColSidebox = "col-md-6 col-sm-6"
End If
'*** File inclusi (se gallery già non posizionata)
If PageGalleryPosiz=1 OR PageGalleryPosiz=2 OR bolMostraGallery = False Then
  If FilePos=3 OR FilePos=4 Then	'file a dx o sx
	  StileColCont = "col-md-6 col-sm-6"
	  StileColSideFile = "col-md-6 col-sm-6"
  End If
End if

'Pages correlate
If OpzNewsCorrelateKeywords=True AND NewsCorrelate="" AND PageSEO<>"" Then
	arrTag = split(PageSEO,",")
	For i=0 to UBOUND(arrTag) 
		NewsCorrelate = NewsCorrelate & arrTag(i) & "|"
	Next
End If

'*** commenti
'If CategoriaCOD=CategoriaCODNavPred Then NascondiCommenti = "1"
SELECT CASE PageID
	Case pagNewsHome, pagRegNewsletter, pagContatti, pagRegistrazione, pagPopUp, pagMappa, pagPrivacy, pagCondizVendita, pagPaginaRecesso, pagModuloReso, pagSpeseSped
	NascondiCommenti = "1"
END SELECT

'**Campi opzionali per categoria
If CategoriaCOD<>CategoriaCODNavPred Then 
	TrovaNomeCategoriaFull CategoriaCOD,lang
	PagesImpostaCampiOpz(CategoriaCOD)
	NascondiMenuSx = "1"
End If
%>