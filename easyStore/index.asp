<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->

<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
ModuloID = 2
TitoloPagina = etiStore
'MostraBreadcrumbs = False
'MostraTitoloPagina = False
MostraTopSlider = False
'VediLoginPro = False

Dim SchCod
Dim SchedaID, ProdottoID
Dim VarNome, Varlogo, VarDescr, VarTesto
Dim VarPageID, ComposizioneID
Dim arrVariantiSel, strVarianti				'ricerca per varianti multiple
Dim evid1, evid2, evid3, promo
'*** Settori / Categorie
Dim arrRecord, TotRecord
Dim arrCategoriaSel, strCategoria, CategoriaCODsel		'ricerca per categoria multipla
Dim CategoriaTitle, CategoriaDescr, CategoriaSEO
Dim SettorePageID, CatPageID, SubCatPageID, TestoNews
Dim FirstIco, FirstIco2
Dim MostraIcoCategorie
Dim selectSQL, JoinSQL, SQL, rs
Dim cong, concat
Dim ordina, arrOrdinaSql
Dim OrdinaSQL
Dim strlink
Dim Paramback
Dim TotSchede
Dim pg, PgTot
Dim i, y, itemID
'*** Ricerca
Dim Nomecampo, arrTmp							'campo concatenato per la ricerca
Dim MarcaNome
Dim StileCont
'*** Ricerca Avanzata
Dim SchNome, SchDescr, SchColore
Dim ParamOpz
Dim SchTxt1, SchTxt2, SchTxt3, SchNum1, SchNum2, SchNum3
Dim SchBool1, SchBool2, SchBool3
Dim strVani, strMq, strPrezzo
Dim arrSelezione, id_selezione
Dim ModelloID, arrModelliSel, strModelli
Dim MisureID
Dim MostraPrezzo
Dim arrRangePrezzo, RangePrezzo
Dim IcoW, IcoH, IcoClass
'*** Predefinito: nessuna selezione (mostra indice cateorie)
bolSeleziona = False
MostraIcoCategorie = True

SezioneAttiva = FixNumInt(Request("menu"),0)
If SezioneAttiva=0 Then SezioneAttiva = FixNumInt(Request("sez"),0)
If SezioneAttiva=0 Then SezioneAttiva = FixNumInt(Request("pos"),0)
CategoriaCOD = FixTesto(FixDatiInput(Request("CategoriaCOD")))	'attenzione! Devo mantenere le virgole
VariantiID = FixTesto(FixDatiInput(Request("VariantiID")))	'attenzione! Devo mantenere le virgole
ModelloID = FixTesto(FixDatiInput(Request("ModelloID")))		'attenzione! Devo mantenere le virgole
'If ModelloID="" Then ModelloID = FixNumInt(Request("ModelloID[]"),0)
ComposizioneID = FixNumInt(Request("ComposizioneID"),0)
If ComposizioneID="" Then ComposizioneID = FixTesto(Request("ComposizioneID[]"))	'attenzione! Devo mantenere le virgole
MappaAreaID = FixNumInt(Request("MappaAreaID"),0)
MappaElencoID = FixNumInt(Request("MappaElencoID"),0)
ZonaCodSel = FixDatiInput(Request("zonacod"))
collezione = FixNumInt(Request("collezione"),0)
stagione = FixNumInt(Request("stagione"),0)
ParamOpz = FixTesto(Request("param"))
SchCod = FixTesto(Request("SchCod"))
evid1 = FixNumint(Request("evid1"),0)
evid2 = FixNumint(Request("evid2"),0)
evid3 = FixNumint(Request("evid3"),0)
promo = FixNumint(Request("promo"),0)
ordina = Fixtesto(Request("ordina"))		'ATTENZIONE! Deve conservare i punti, se ci sono
bolriservato = FixNumInt(Request("ris"),0)

If (ordina="" OR IsNull(ordina) OR ordina="-1") Then ordina = FixDatiInput(Request("o"))
If Instr(ordina,",")>0 Then
	arrOrdinaSql = split(ordina,",")
	ordina = Trim(arrOrdinaSql(0))
End If
strCerca = FixTesto((Request("strCerca")))
bolCerca = Request("bolCerca")	
	
pg = FixNumInt(Request( "pg" ),1)
If CategoriaCOD="" Then CategoriaCOD = FixTesto(Request("Settore" & extDB))	
If IsNull(CategoriaCOD) OR CategoriaCOD="-1" Then CategoriaCOD = ""	'elimino il caso null
If CategoriaCOD<>"" Then
	If Instr(CategoriaCOD,",")>0 Then			'selezione multipla di categorie
		strCategoria = CategoriaCOD
		CategoriaCOD = ""
	End If	
End If
If IsNull(VariantiID) OR VariantiID="" OR VariantiID="-1" Then VariantiID = "0"
If VariantiID<>"0" Then
	If Instr(VariantiID,",")>0 Then				'selezione multipla di categorie
		strVarianti = VariantiID
		VariantiID = 0
	Else
		VariantiID = FixNumInt(VariantiID,0)
	End If	
End If

If IsNull(ModelloID) OR ModelloID="" OR ModelloID="-1" Then ModelloID = "0"
If ModelloID<>"0" Then
	If Instr(ModelloID,",")>0 Then				'selezione multipla
		strModelli = ModelloID & ",-1"   		'serve per creare l'array
		arrModelliSel = split(strModelli,"1")
	End If
	ModelloID = FixNumInt(ModelloID,0)
	bolSeleziona = True		'??? serve ??
End If

'***Ricerca avanzata
SchCod = FixTesto(Request("SchCod"))
SchTxt1 = FixTesto(Request("SchTxt1"))
SchTxt2 = FixTesto(Request("SchTxt2"))
SchTxt3 = FixTesto(Request("SchTxt3"))
SchNum1 = FixNumInt(Request("SchNum1"),0)
SchNum2 = FixNumInt(Request("SchNum2"),0)
SchNum3 = FixNumInt(Request("SchNum3"),0)
SchBool1 = FixNumInt(Request("SchBool1"),0)
SchBool2 = FixNumInt(Request("SchBool2"),0)
SchBool3 = FixNumInt(Request("SchBool3"),0)
promo = FixNumInt(Request("promo"),0)
RangePrezzo = FixDatiInput(Request("RangePrezzo"))

If bolcerca = "1" Then
	TitoloPagina = lCerca
	bolcerca = True
End If

'*** Immobiliari
If cnfStoreTipo=1 AND bolcerca=True Then 	'Immobiliari
  MaxMq = FixNumInt(Request("MaxMq"),5000)
  MinMq = FixNumInt(Request("MinMq"),0)
  If SchNum2 = 0 Then SchNum2 = FixNumInt(Request("vani"),0)
End If
'*** Data Scheda / Prodotto
SchDataInizio = FixTesto(Request("SchDataInizio"))
SchDataFine = FixTesto(Request("SchDataFine"))
MeseSel1 = FixDatiInput(Request("MeseSel1"))
MeseSel2 = FixDatiInput(Request("MeseSel2"))
If ProdDataFiltra=True Then
	If MeseSel1="" OR IsNull(MeseSel1) OR IsNumeric(MeseSel1)=false Then MeseSel1 = 0
	If MeseSel2="" OR IsNull(MeseSel2) OR IsNumeric(MeseSel2)=false Then MeseSel2 = 0
	If MeseSel1>0 Then
		ProdDataInizio = FixDateTime("1/"& meseSel1 &"/"& year(Date()))
		If MeseSel2>0 Then
			ProdDataFine = FixDateTime("1/" & meseSel2 &"/"& year(Date()))
			If cint(meseSel2)<Month(date()) Then ProdDataFine = FixDateTime("1/" & meseSel2 &"/"& year(Date())+1)
		Else
			ProdDataFine = FixDateTime("1/" & meseSel1+1 &"/"& year(Date()))
			If MeseSel1="12" Then ProdDataFine = FixDateTime("1/1/"& year(Date())+1)
		End If
	End If
End If

'''***Prezzo
'Response.Write(RangePrezzo & "//" &request("slider-enabled") & "*******" )
If RangePrezzo<>"" AND request("slider-enabled")="1" Then
	If Instr(RangePrezzo,"€")>0 Then RangePrezzo = Replace(RangePrezzo, "€", "")
	arrRangePrezzo = split(RangePrezzo,"-",-1,1)
	MinPrice = FixNumInt(arrRangePrezzo(0),0)
	If UBOUND(arrRangePrezzo)>0 Then MaxPrice = FixNumInt(arrRangePrezzo(1),100000000)
Else
  MinPrice = FixNumInt(Request("MinPrice"),0)
  MaxPrice = FixNumInt(Request("MaxPrice"),100000000)
End If
If MaxPrice<MinPrice Then 
	pricetmp = MaxPrice
	MinPrice = MinPrice
	MinPrice = pricetmp
End If

'**** Attivare se ricerca per fasce
'Select Case MaxPrice
'	Case 150000, "150000"
'	MinPrice = 0
'	
'	Case 300000, "300000"
'	MinPrice = 150001
'	
'	Case 500000, "500000"
'	MinPrice = 300001
'	
'	Case 800000, "800000"
'	MinPrice = 500001
'	
'	Case 1000000, "1000000"
'	MinPrice = 800001
'	
'	Case 100000001, "100000001"
'	If bolcerca=True Then MinPrice = 1000001
'End Select

'''*** preparo stringa di ricerca
If len(strCerca)>1 Then
	bolCerca = True
	tmpArray = split(strCerca," ",-1,1)
	MaxCerca = UBound(tmpArray)
	If MaxCerca>4 Then MaxCerca=4		'cerco un massimo di 4 parole per non appesantire il server
	Redim arrcerca(MaxCerca)
	y = 0
	For i=0 To MaxCerca	'esamino tutte le parole inserite
	    If i>=1 Then	'parole sucessive alla prima
		   If len(tmpArray(i-1))<=2 Then		'articoli, particelle e preposizione li accorpo alla parola successiva
			arrCerca(y) = Trim(arrCerca(y) & " " & tmpArray(i))
		   Else
		      y = y + 1
			  arrCerca(y) = Trim(tmpArray(i))
		   End If
	     Else	'prima parola
		 	arrCerca(y) = Trim(tmpArray(i))
	     End If
	Next
	MaxCerca = y
	TitoloPagina = TitoloPagina & " " & strCerca
End If

ConnectionApri()
If SchTxt1<>"" OR SchTxt2<>"" OR SchTxt3<>"" Then 
  'If SchTxt1<>"" Then  arrSchTxt1 = CreaArrVarianti(2, 1)
  bolCerca = True
  For i=0 to UBOUND(arrSchTxt1,2)
	If cint(SchTxt1) = cint(arrSchTxt1(0,i))  Then
	  TitoloPagina = arrSchTxt1(1,i)
	  MostraTitoloPagina = True
	  Exit For
	End If
  Next
End If

If SchBool1=1 OR SchBool2=1 OR SchBool3=1 Then 
  bolCerca = True
  If SchBool1 = 1 Then TitoloPagina = LSchBool(1)
  If SchBool2 = 1 Then TitoloPagina = LSchBool(2)
  If SchBool3 = 1 Then TitoloPagina = LSchBool(3)
End If

Set rs = Server.CreateObject("ADODB.Recordset")
'*** bolSeleziona per Settore o Categoria (no per ricerca di categorie multiple)
If CategoriaCOD<>"" Then
	SQL = "SELECT Settore.SettoreNome"& LangArea &", Settore.SettoreTitle"& LangArea &", Settore.SettoreDescr"& LangArea &", Settore.SettoreSEO"& LangArea &", Categoria.CategoriaCOD, Categoria.CatNome"& LangArea &", Categoria.CatTitle"& LangArea &", Categoria.CatSEO"& LangArea &", Categoria.CatDescr"& LangArea &", SottoCategoria.SubCatCOD, SottoCategoria.SubCatNome" & LangArea &", SottoCategoria.SubCatTitle" & LangArea &", SottoCategoria.SubCatDescr" & LangArea&", SottoCategoria.SubCatSEO" & LangArea &", Settore.SettorePageID, Categoria.CatPageID, SottoCategoria.SubCatPageID, Settore.MenuPos"
	SQL = SQL & " FROM (Settore LEFT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) LEFT JOIN SottoCategoria ON Categoria.CategoriaID = SottoCategoria.CategoriaID" 
	If TipoUtente>=eSUtenteSchedeRis Then
		SQL = SQL & " WHERE SettoreVisibilita>0 AND SettoreVisibilita<3"
	Else
		SQL = SQL & " WHERE SettoreVisibilita=1"
	End If
	If len(CategoriaCOD)=9 Then 
		SQL = SQL & "  AND SottoCategoria.SubCatCOD='" & CategoriaCOD & "'"
	ElseIf len(CategoriaCOD)=6 Then 
		SQL = SQL & "  AND Categoria.CategoriaCOD='" & CategoriaCOD & "'"
	Else 
		SQL = SQL & "  AND Settore.SettoreCOD='" & left(CategoriaCOD,3) & "'"
	End If
	SQL = SQL & " ORDER BY SettoreList, CatList"
	'Response.Write(SQL)
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly	
	If rs.Eof Then
		bolSeleziona = False
		CategoriaCOD = ""		'annullo il valore non trovato/non valido
	Else
		bolSeleziona = True
		SettoreCOD = Left(CategoriaCOD,3)
		SettoreNome = rs("SettoreNome" & LangArea)
		CategoriaNome = rs("CatNome" & LangArea)
		SettorePageID = rs("SettorePageID")
		If len(CategoriaCOD)=9 Then
			SubcatCOD = rs("SubCatCOD")
			SubcatNome = rs("SubCatNome"& LangArea)
			SubCatPageID = rs("SubCatPageID")
			CategoriaTitle = rs("SubcatTitle" & LangArea)
			CategoriaDescr = rs("SubcatDescr" & LangArea)
			CategoriaSEO = rs("SubCatSEO" & LangArea)
			PageCod = SubcatCOD
			If bolcerca=True Then
				TitoloPagina = TitoloPagina & " " & SubcatNome
			Else
				TitoloPagina = SubcatNome
			End If
		ElseIf len(CategoriaCOD)=3 AND MostraIndiceCategorie=True Then
			CategoriaTitle = rs("SettoreTitle" & LangArea)
			CategoriaDescr = rs("SettoreDescr" & LangArea)
			CategoriaSEO = rs("SettoreSEO" & LangArea)
			PageCod = SettoreCOD
			If bolcerca=True Then
				TitoloPagina = TitoloPagina & " " & SettoreNome
			Else
				TitoloPagina = SettoreNome
			End If
		Else
			CategoriaCOD = rs("Categoria" & extDB)
			CatPageID = rs("CatPageID")
			CategoriaTitle = rs("CatTitle" & LangArea)
			CategoriaDescr = rs("CatDescr" & LangArea)
			CategoriaSEO = rs("CatSEO" & LangArea)
			PageCod = CategoriaCOD
			If bolcerca=True Then
				TitoloPagina = TitoloPagina & " " & CategoriaNome
			Else
				TitoloPagina = CategoriaNome
			End If
		End If
		SezioneAttiva = cint(rs("MenuPos"))
		'*** Elaborazione dati
		If SubCatPageID="" OR IsNull(SubCatPageID) Then SubCatPageID = 0
		
		NomeCategoriaFull = CategoriaNome
		If SettoreNome<>CategoriaNome Then NomeCategoriaFull=SettoreNome & "-" & NomeCategoriaFull
		If SubcatNome<>CategoriaNome Then NomeCategoriaFull= NomeCategoriaFull & "-" & SubcatNome
		If right(NomeCategoriaFull,1) = "-" Then NomeCategoriaFull = left(NomeCategoriaFull, len(NomeCategoriaFull)-1)
		pageMetaTitle = CategoriaTitle
		If pageMetaTitle="" Then pageMetaTitle = NomeCategoriaFull
	End If
	rs.close
End If

'***Ricerca per Reindirizzamento
Original_Url = lcase(Request.ServerVariables("HTTP_X_ORIGINAL_URL"))
If Instr(Original_Url,"marchi")>0 OR Instr(Original_Url,"brand")>0 OR Instr(Original_Url,"marca")>0 Then
	arrTmp = split(Original_Url,"/")
	MarcaNome = trim(arrTmp(UBOUND(arrTmp)))
	If MarcaNome="" Then MarcaNome = trim(arrTmp(UBOUND(arrTmp)-1))
	If MarcaNome<>"" Then
		MarcaNome = replace(MarcaNome,"-"," ")
		SQL = "SELECT VariantiID FROM Varianti WHERE VarNome" & LangAreaPred &"='" & Fixtesto(MarcaNome) & "'"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If Not rs.EOF Then
		VariantiID = rs("VariantiID")
	End If
	rs.close
  End If	'MarcaNome<>""
End If


'*** bolSeleziona per Marca/Varianti (no per ricerca di varianti multiple) 
If VariantiID>"0" OR strVarianti<>"" Then	
	bolCerca = True
	cong = " WHERE "
	SQL = "SELECT VarNome"& LangArea&", VarDescr"& LangArea&", VarTesto"& LangArea&", VarImg, VarPageID FROM Varianti"
	'**** Varianti Multiple
	If Instr(strVarianti,",")>0 Then		
		arrMarcheSel = split(strVarianti,",")	'questa riga forse è inutile (compresa in ParamOpz_inc.asp)
		For each itemID in arrMarcheSel
			itemID = FixNumInt(itemID,0)
			If itemID>0 Then 
			  SQL = SQL & cong & " VariantiID=" & itemID
			  cong = " OR "
			End If
		Next
	Else		''**** Varianti singole
		arrMarcheSel = split(VariantiID,",")		'serve per selezione variante singola
		VariantiID = FixNumInt(VariantiID,0)
		If VariantiID>0 Then
			SQL = SQL & cong &  " VariantiID=" & VariantiID
		End If
	End If
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	Do While Not rs.EOF
		VarNome = Trim(VarNome & " " & rs("VarNome" & LangArea))
		If strVarianti="" Then		'solo per variante singola
		  VarDescr = Trim(rs("VarDescr" & LangArea))
		  VarTesto = Trim(rs("VarTesto" & LangArea))
		End If
		VarPageID = FixNumInt(rs("VarPageID"),0)
		Varlogo = rs("VarImg")
		rs.MoveNext
	Loop
	rs.close
	TitoloPagina= TitoloPagina & " " & UCase(VarNome)
	PaginaCanonical = CreaLinkVarianti( VarNome,VariantiID,pg, lang )
	If Varlogo<>"" AND Instr(Varlogo,"_m.")=0 Then Varlogo = replace(Varlogo,".","_m.")
End If

'****Titolo Pagina per zona
If MappaAreaID=0 Then
  If ZonaCodSel<>"" AND len(ZonaCodSel)=12 Then
	  MappaElencoID = clng(Left(ZonaCodSel,6))
	  MappaAreaID = clng(right(ZonaCodSel,6))
  Else
	  MappaElencoID = 0
	  MappaAreaID = 0
  End If
End If
If MappaAreaID>0 Then
	bolcerca = True
	SQL = "SELECT MappaNome"& LangArea&", AreaNome"& LangArea&" From MappaAree LEFT JOIN MappaElenco On MappaAree.MappaElencoID=MappaElenco.MappaElencoID WHERE MappaAree.MappaAreaID=" & MappaAreaID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If Not rs.EOF Then
		ZonaNome = Trim(rs("MappaNome" & LangArea) & " - " & rs("AreaNome" & LangArea))
		ZonaNome = Replace(ZonaNome, "Genova - ","")
	End If
	rs.close
	TitoloPagina= TitoloPagina & " " & UCase(ZonaNome)
End If

'***evidenza
If evid1=1 Then
	bolSeleziona = True
	TitoloPagina = TitoloPagina & " " & etiStoreEvid1
End If
If evid2=1 Then
	bolSeleziona = True
	TitoloPagina = TitoloPagina & " " & etiStoreEvid2
End If
If evid3=1 Then
	bolSeleziona = True
	TitoloPagina = TitoloPagina & " " & etiStoreEvid3
End If
If promo=1 Then
	bolcerca = True
	TitoloPagina = etiOfferteATempo
End If
If collezione>0 Then
	bolcerca = True
	TitoloPagina = etiArray(arrCollection,collezione) & " " & TitoloPagina
End If
If stagione>0 Then
	bolcerca = True
	TitoloPagina = etiArray(arrStagione,stagione) & " " & TitoloPagina
End If
'*** verifico i parametri di ricerca
If bolCerca = True OR bolCerca = "1" Then 
	bolCerca = True
	strLink = strLink & "&bolcerca=1"
Else
	bolCerca = False
End If
'***** Dati generali pagina
If SezioneAttiva<>"0" AND CategoriaCOD="" Then
	CreaElencoSezioni()
	TitoloPagina = LabelMenu(SezioneAttiva)
	pageMetaTitle = EtiStore & " " & TitoloPagina
	MostraTitoloPagina = True
End If
'If Len(pageMetaTitle)<50 Then  pageMetaTitle = pageMetaTitle & " " & defaultTitle
If pageMetaTitle="" OR IsNull(pageMetaTitle) Then pageMetaTitle = defaultTitle & " " & EtiStore
pageMetaTitle = defaultStartTitle & " " & pageMetaTitle

If CategoriaSEO = "" OR IsNull(CategoriaSEO) Then 
	CategoriaSEO = TitoloPagina
	If Len(CategoriaSEO)<50 Then 
		defaultDescription = CategoriaSEO  & " " & defaultDescription
	Else
		defaultDescription = CategoriaSEO
	End If
Else
	If Len(CategoriaSEO)<50 Then 
		defaultDescription = CategoriaSEO  & " " & defaultKeywords
		defaultKeywords = CategoriaSEO  & " " & defaultKeywords
	Else
		defaultDescription = CategoriaSEO
		defaultKeywords = CategoriaSEO
	End If
End If
'Response.Write("439")
'Response.End
'***PaginaCanonical
If PageCod<>"" Then		'selezione per categoria
	PaginaCanonical = CreaLinkCompleto(CreaLinkCategoria(ModuloID,SettoreNome, CategoriaNome, SubcatNome, PageCod, lang,pg ))
Else
	PaginaCanonical = CreaLinkCompleto(CreaLinkStoreIndex(lang))
End If
''**** 301 redirect
'Redir2PaginaCanonical()
'Response.Write(PaginaCanonical)
'Response.End
'**** Per rimuovere il MenuSx dalla pagina dei settori
If StoreIndexMenuSx = False Then MenuSxSize = 0
If StoreIndexMenuDx = False Then MenuDxSize = 0
If bolSeleziona=False AND bolCerca=False Then 
  MostraBreadcrumbs = False
  MenuDxSize = 0
  MenuSxSize = 0
End If
ContSize = MenuDxSize + ContSize + MenuSxSize

'***Visibilità titolo senza selezione attiva
'If len(PageCod)=0 Then MostraTitoloPagina = False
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
          <%
	If bolRiservato = "1" AND TipoUtente < eSUtenteSchedeRis Then
		Server.Execute "/easyPages/PaginaRiservata.asp"
	Else
	  If bolSeleziona=True OR bolCerca=True Then 
		  '*** Mostro pagina per varianti
		  If VariantiID>0 AND VarPageID>0 Then
			 TestoNews = LeggiNews(VarPageID)
			 If TestoNews="" Then TestoNews = LeggiFileNews(VarPageID)
		  End If
		  ''** mostro Pagina di Pages per Categoria
		  If SettoreNewsVedi=True AND (CatPageID<>0 OR SettorePageID<>0 OR SubCatPageID<>0) Then 
			  If Len(CategoriaCOD)>6 Then
				  TestoNews = LeggiNews(SubCatPageID)
				  If TestoNews="" Then TestoNews = LeggiFileNews(SubCatPageID)
			  Else
				  If CatPageID=0 AND SettorePageID>0 Then 
					  TestoNews = LeggiNews(SettorePageID)
					  If TestoNews="" Then TestoNews = LeggiFileNews(SettorePageID)
				  Else
					  TestoNews = LeggiNews(CatPageID)
					  If TestoNews="" Then TestoNews = LeggiFileNews(CatPageID)
				  End If
			  End If
		  End If 		''SettoreNewsVedi=True 	  
		  If TestoNews<>"" AND IsNull(TestoNews)=False Then 
			  Response.Write("<div class=""page-cont"" class=""clearfix"">" & TestoNews & "</div>")
		  End If	
	 
		  %>
          <!--#include virtual="/easyStore/StoreMostra_inc.asp"--> 
          <!--#include virtual="/easyStore/StoreIndiceCategorie_inc.asp"-->
	<%  Else  ''' pagina indice  
		  '''*** cover Catalogo
		  If pagCatalogo<>0 Then
			  TestoNews = LeggiNews(pagCatalogo)
			  If TestoNews<>"" Then 
				Response.Write("<div class=""page-cont"">" & TestoNews & "</div>")
			  End If	
		  End If %>
	<!--#include virtual="/easyStore/StoreIndiceSettori_inc.asp"-->
	<% End If
	Set rs = Nothing 
	End If		'bolRiservato
%>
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
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!--#include virtual="/pagine/parallax_inc.asp"--><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --> <!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->
<% If (bolSeleziona=True OR bolCerca=True) AND TotSchede>0 AND cnfGoogleAnalytics<>"0" AND cnfGA_advanced = True Then %>
<script>
<% 
Crea_gtag_store "view_item", 0
%>
</script>
<% End If %>
  <!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->