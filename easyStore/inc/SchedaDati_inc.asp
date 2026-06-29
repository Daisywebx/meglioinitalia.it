<% 
SUB TitoloScheda(mediaq)
	Dim stile
	If mediaq ="all" Then
		stile = ""
	ElseIf mediaq ="xs" Then 
		stile = "d-block d-lg-none visible-xs"
	Else
		stile = "d-none d-lg-block hidden-xs"
	End if
	Response.Write("<div class=""schedatitolo "& stile &""">")
	BreadcrumbStoreMostra()
	Response.Write(VarLogo)
	Response.Write("<div class=""heading""><h2>")
	If opzVarianti=True AND VarNome<>"" Then 
	  Response.Write( "<span class=""piccolo marca"">" & VarStringa & "</span>")
	End If 'opzVarianti=True
	If CnfStoreTipo=1 AND SchZonaNome<>"" Then ' Immobiliare
		Response.Write("<span class=""piccolo"">"& SchZonaNome &"</span><br>")
    End If
	If SchCodVedi = True AND len(SchCod)>0 AND cnfStoreTipo=1 Then
	  Response.Write(SchCod & "&nbsp;")
	End If 'SchCodVedi
	Response.Write(SchNomePub)
	Response.Write("</h2></div></div>")
	
	If MostraPrezzo = True Then
		Response.Write "<div class=""schedaprezzo-cont "& stile &""">"
		If SchRigheTot >1 Then Response.Write("<span class=""piccolo"">a partire da</span> <br>")
		If percScontoPub>0 Then 
			%>
			<span class="schedaprezzo" title="prezzo scontato">&#8364;&nbsp;<%= Euro(PrezzoPub) %></span> &nbsp;&nbsp;<span class="barrato"  title="listino">&#8364; <%= Euro(ListinoBase) %></span> &nbsp;&nbsp;<span class="schedasconto" title="sconto">sconto <%= Round(percScontoPub) %>%</span>
				<% 
		Else 'no sconto 
			Response.Write "<span class=""schedaprezzo"">"
			If cnfStoreTipo = 1 Then  'Per non mostrare i decimali (es. Immobiliari etc.) 
				Response.Write EuroNoCent(PrezzoPub) 
			Else 
				Response.Write Euro(PrezzoPub) & ""
			End If 
			Response.Write "&nbsp;&#8364;</span>"
		End If 'ScontoPub 
		Response.Write "</div>"
	End If 'MostraPrezzo = True 
End SUB

Function LeggiArrTxt(num)
	'mostra come stringa i valori selezionati in SchTxtn (quando usato come array)
	Dim arrValori
	Dim arrTemp, strValori
	Dim i
	
	arrValori = eval("arrSchTxt"&num)
	arrTemp = split(CampoTesto(num),",")
	strValori = ""
	For i=0 to Ubound(arrTemp)
		strValori = strValori & " " & MostraArrayEti(arrValori, arrTemp(i))
	Next
	Response.Write(Trim(strValori))
End Function

Sub CreaBgAlternato()
  contariga = contariga + 1
  If (contariga MOD 2)<> 0 Then ' colore righe alternate
	  bg = "bg1"
  Else
	  bg = "bg2"
  End If 
End Sub

Dim SchFoto, SchIco, SchedaIco
Dim SchCod, SchNomePub, SchAnteprima, SchSlug
Dim SchedaID, ProdottoID, FotoExtraIDsel
Dim SchDescr, SchColore, SchNote, SchLayout
Dim SchKeywords, SchMetaDescr
Dim SchTaglie, SchCollezione, SchStagione
Dim SchCorrelate
Dim CategoriaTitle, CategoriaSEO
Dim VarNome, VarTesto, VarLogo, VarImg, VarStringa, VarPageID
Dim DescrParamOpz, arrDescrParamOpz
Dim ComposizNome, ImgColore
Dim MappaCoordID, MappaCoordTipo, PercorsoID
Dim PuntoCoordinate, CoordLat, CoordLng, MappaID
Dim SchZonaNome
Dim MisureID
Dim CartellaID, ProdCartellaID
Dim CampoTestoML(3), CampoTesto(3), CampoNum(3), CampoBool(3)
Dim CampoUrl(3), totMedia, SchMediaTot
Dim evid1, evid2, evid3, evid4
Dim SchedaData', SchDataInizio, SchDataFine
Dim TitoloNews
Dim SchRiservato, SchVisibile
'Dim SchDescrSegue, PosizPunto
Dim conta
Dim SQL, rs
Dim i, y
Dim SchAllegatiTot, SchAttach(3) 
'**** richiamati dagli inclusi
Dim bg				'righe alternate (SchedaProd_inc.asp)
Dim arrRecordsColor, SchColoreTot
Dim record
Dim StileCont
Dim PgLink, cong
Dim strlink, pg, PgTot
Dim prezzo, sconto		'prezzo finale esposto per riga in base a Tipo utente, listini personalizzati etc.
Dim returnPage, Paramback
Dim strQRCode
Dim arrRecord, TotRecord
Dim bolMostraDetails, totDetails
Dim contariga
'**** Esposizione Prezzo
Dim MostraPrezzo
'Dim Prezzo, Sconto
Dim ProdottoIco
Dim ProdPrezzo, ProdSconto,ProdNonScontabile
Dim ProdListino1, ProdListino2, ProdListino3
Dim ProdListino1Sconto, ProdListino2Sconto, ProdListino3Sconto
Dim ProdIva, TotaleIva, TotaleIvato
Dim ProdMinord, ProdMaxOrd, ProdGiacenza, ProdGiacenzaVerifica, ProdDisponibilita		'servono per popup messaggi cart
Dim ProdFSped, ProdUM
Dim SqlElencoCampi
'****variabili per i Box (correlati etc.) e la ricerca
Dim BoxFull, BoxPrezzoVedi
Dim BoxCategoriaID, BoxCategoriaFull
Dim startItem, stopItem
Dim strPrezzo
Dim SchBool1, SchBool2, SchBool3
Dim SchNum1, SchNum2, SchNum3
Dim JoinSQL, selectSQL
'****Condivisione pagina
Dim PageMetaDescr, PageSEO
Dim PageHit, PageHitMobile
Dim ajxPageUrl, ajxPageCont
'***Layout
Dim SizeColImages, SizeColDescr 
Dim ModelloID, ModelloNome
Dim NewsCorrelate
Dim bolAttiva360
		
PgTot = 1
totMedia = 0

SchedaID = FixNumInt(Request("SchedaID"),0)
If SchedaID=0 Then SchedaID = FixNumInt(Request("IDCatSchede"),0)
If SchedaID=0 Then SchedaID = FixNumInt(Request("ID"),0)
ProdottoID = FixNumInt(Request("ProdottoID"),0)
If ProdottoID=0 Then ProdottoID = FixNumInt(Request("cart"),0)
pg = FixNumInt(Request("pg"),1)		 'per tornare indietro/infobar
bolCerca = Request("bolCerca")			'form di ricerca
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "back")
If ModURLRewrite = True Then
  ParamBack = ParamPagina(ParamBack, "CategoriaCOD")
  ParamBack = ParamPagina(ParamBack, "pg")
  ParamBack = ParamPagina(ParamBack, "l")
End If

'*** verifico i parametri di ricerca
If bolCerca = "True" OR bolCerca = "1" Then 
	bolCerca = True
Else
	bolCerca = False
End If
If SchedaID=0 Then
  Response.Redirect "/easyStore/index.asp"
  conta = -1
  TitoloPagina = EtiStore
  IndicizzaMotori = "noindex, nofollow"
Else
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")

  '''*** inizio elenco campi ******
  SqlElencoCampi = " CatSchede.SchCod, CatSchede.SchNome"& LangArea & ", CatSchede.SchDescr"& LangArea &", SchColore" & LangArea & ", SchKeywords" & LangArea & ", SchMetaDescr"& LangArea &", SchNote" & LangArea& ", SchSlug"& LangArea &", SchAnteprima"& LangArea &", SchPrezzo, SchSconto, SchNonScontabile, SchIVA, SchFoto, SchFotom, SchRigheTot , SchCorrelate, SchNewsCorr, SchCollezione, SchStagione,  CatSchede.MisureID, CatSchede.SchTaglie, CatSchede.SchRiservato, CatSchede.SchVisibile, CatSchede.ColoriCartellaID, CatSchede.Hit, CatSchede.HitMobile, SchDataInizio, SchDataFine, SchAllegatiTot, TblRelazioni.PageID, SchSlide, SchMediaTot, SchAllegatiTot, SchLayout"
  For i=1 to 3
	  SqlElencoCampi = SqlElencoCampi & ", CatSchede.SchEvid"& i &", SchListino"& i &", SchTxt"&i& LangArea & ", SchTxt"& i &", SchNum"& i &", SchBool" & i& ", SchUrl" & i & ", SchAttach" & i 
  Next
  If opzVarianti=True Then  
	  SqlElencoCampi = SqlElencoCampi & ", CatSchede.VariantiID, VarNome"& LangArea &", VarTesto"& LangArea &", VarImg, VarPageID"
  End If
  SqlElencoCampi = SqlElencoCampi &", Categoria.CatNome"&LangArea &", CatTitle"& LangArea &", CatSEO"& LangArea &", Settore.MenuPos, Settore.SettoreNome"& LangArea  &", Settore.SettoreSEO" &LangArea& ", Categoria.CategoriaCOD"
  If CnfStoreCategorieLivMax=3 Then 
	  SqlElencoCampi = SqlElencoCampi &", SottoCategoria.SubCatNome" & LangArea & ", SottoCategoria.SubCatCOD"
	  If lang<>LangPred Then SqlElencoCampi = SqlElencoCampi &", SottoCategoria.SubCatNome"& LangAreaPred
  End If
  If opzComposizione=True Then
	  SqlElencoCampi = SqlElencoCampi & ", CatComposizione.Composizione"& LangArea
  End If
  If StoreOpzMappa=True Then
	  SqlElencoCampi = SqlElencoCampi & ", TblRelazioni.PercorsoID, TblRelazioni.MappaCoordID, MappaCoord.CoordTipo, MappaCoord.CoordLat, MappaCoord.CoordLng, MappaCoord.MappaElencoID, MappaNome_it, AreaNome_it"
  End If
  If CnfStoreCategorieParamOpz = True Then
	  SqlElencoCampi = SqlElencoCampi & ", CatSchedexParametriOpz.*"
  End If
  If lang<>LangPred Then
	  SqlElencoCampi = SqlElencoCampi & ", SchNome"& LangAreaPred&", SchSlug" & LangAreaPred &", SchDescr" & LangAreaPred &", SchColore" & LangAreaPred &",SchKeywords" & LangAreaPred& ", SchMetaDescr"& LangAreaPred &", SchNote" & LangAreaPred & ", SchAnteprima"& LangAreaPred &", Categoria.CatNome" &LangAreaPred& ", CatSEO" &LangAreaPred& ", CatTitle" & LangAreaPred& ", Settore.SettoreNome"& LangAreaPred & ", Settore.SettoreSEO"& LangAreaPred &", SchTxt1"& LangAreaPred & ", SchTxt2"& LangAreaPred & ", SchTxt3"& LangAreaPred 
	  If opzVarianti=True Then
		 SqlElencoCampi = SqlElencoCampi & ", VarNome"& LangAreaPred &", VarTesto"& LangAreaPred 
	  End If
  End If
  '''*** fine elenco campi ****
  
  '''**** sql
  SQL = "SELECT "& SqlElencoCampi & eSJoinSQL
  SQL = SQL & eSSelectSQL & " AND CatSchede.SchedaID="& SchedaID
  'If TipoUtente=100 Then 
	'Response.Write(sql & "--<br>")
	'Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If rs.EOF Then 
	  conta = -1
	  'If TipoUtente<Redazone Then 
	  Response.redirect "/easyStore/index.asp"
  Else
	  conta = 1
	  SchCod = rs("SchCod")
	  SchAnteprima = rs("SchAnteprima"& LangArea)
	  SchNomePub = rs("SchNome"& LangArea)
	  If (SchNomePub = "" OR IsNull(SchNomePub)) AND lang<>LangPred Then
		  SchNomePub= rs("SchNome" & LangAreaPred)
	  End If
	  SchSlug = rs("SchSlug"& LangArea)
	  If (SchSlug = "" OR IsNull(SchSlug)) AND lang<>LangPred Then
		  SchSlug= rs("SchSlug" & LangAreaPred)
	  End If
	  SchDescr = rs("SchDescr"& LangArea)
	  If (SchDescr = "" OR IsNull(SchDescr)) AND lang<>LangPred Then
		  SchDescr= rs("SchDescr" & LangAreaPred)
	  End If
	  CategoriaCOD = rs("CategoriaCOD")
	  SettoreNome = rs("SettoreNome"& LangArea)
	  If (SettoreNome = "" OR IsNull(SettoreNome)) AND lang<>LangPred Then
		  SettoreNome= rs("SettoreNome" & LangAreaPred)
	  End If
	  CategoriaNome = rs("CatNome" &LangArea)
	  If (CategoriaNome = "" OR IsNull(CategoriaNome)) AND lang<>LangPred Then
		  CategoriaNome= rs("CatNome" & LangAreaPred)
	  End If
	  If CnfStoreCategorieLivMax=3 Then 
		SubcatCOD = rs("SubcatCOD")
		SubcatNome = rs("SubCatNome" & LangArea)
		If (SubcatNome = "" OR IsNull(SubcatNome)) AND lang<>LangPred Then
			SubcatNome= rs("SubCatNome" & LangAreaPred)
		End If
	  End If
	  If opzVarianti=True Then
		VariantiID = rs("VariantiID")
		VarNome = rs("VarNome"& LangAreaPred) 'di solito non è tradotto (es.Marche)
		VarImg = rs("VarImg")
		VarTesto = rs("VarTesto" & LangArea)
		If lang<>LangPred AND VarTesto="" Then VarTesto = rs("VarTesto" & LangAreaPred)
		VarPageID = rs("VarPageID")
		If VarPageID = "" Then VarPageID = 0
	  End If
	  If opzComposizione=True Then ComposizNome = rs("Composizione"& LangArea)
	  SchColore = rs("SchColore" & LangArea)
	  If SchColore="" OR IsNull(SchColore) Then
		  SchColore= rs("SchColore" & LangAreaPred)
	  End If
	  If IsNull(SchColore) Then SchColore=""
	  If opzTaglie=True Then  
		  SchTaglie = rs("SchTaglie")
		  If IsNull(SchTaglie) Then SchTaglie=""
	  End if
	  SchStagione= FixNumInt(rs("SchStagione"),0)
	  SchCollezione = FixNumInt(rs("SchCollezione"),0)
	  SchKeywords = rs("SchKeywords" & LangArea)
	  SchMetaDescr = rs("SchMetaDescr" & LangArea)
	  '' Se manca la versione inglese/francese pesco quella in italiano
	  If (SchKeywords="" OR IsNull(SchKeywords)) AND lang<>LangPred Then SchKeywords = rs("SchKeywords" & LangAreaPred)
	  If (SchMetaDescr="" OR IsNull(SchMetaDescr)) AND lang<>LangPred Then SchMetaDescr = rs("SchMetaDescr" & LangAreaPred)
	  SchNote = rs("SchNote" & LangArea)
	  If (SchNote="" OR IsNull(SchNote)) AND lang<>LangPred Then 
		  SchNote= rs("SchNote" & LangAreaPred)
	  End If
	  If SchNote<>"" Then SchNote = replace(SchNote,vbcrlf,"<br />")
	  SchPrezzo = FixDecimal4Calc(rs("SchPrezzo"),-1)
	  SchSconto = FixDecimal4Calc(rs("SchSconto"),-1)
	  SchNonScontabile = rs("SchNonScontabile")
	  SchIVA = FixDecimal4Calc(rs("SchIVA"),-1)
	  SchListino1 = FixDecimal4Calc(rs("SchListino1"),-1)
	  SchListino2 = FixDecimal4Calc(rs("SchListino2"),-1)
	  SchListino3 = FixDecimal4Calc(rs("SchListino3"),-1)
	  SchFoto = rs("SchFoto")
	  SchIco = rs("SchFotom")
	  SchRigheTot  = rs("SchRigheTot")
	  SchMediaTot = rs("SchMediaTot")
	  SchAllegatiTot = rs("SchAllegatiTot")
	  If SchIco<>"" AND Not IsNull(SchIco) Then 
		  SchedaIco = BoxIcoPerc &  SchIco
	  End If
	  SchCorrelate = rs("SchCorrelate")
	  NewsCorrelate = rs("SchNewsCorr")
	  SchDataInizio = rs("SchDataInizio")
	  SchDataFine = rs("SchDataFine")
	  If SchDataInizio<=Now() AND SchDataFine>=Now() Then
		  BolSchedaOffertaTempo = True
		  EtiApartire = "Occasione!"
		  If SchPrezzo=0 OR IsNull(SchPrezzo) OR IsNumeric(SchPrezzo)=False Then SchPrezzo = rs("SchPrezzo")
	  Else
		  BolSchedaOffertaTempo = False
	  End If
	  
	  If StoreOpzMappa=True Then
		PercorsoID = rs("PercorsoID")
		MappaCoordID = rs("MappaCoordID")
		MappaID = rs("MappaElencoID")
		MappaCoordTipo = rs("CoordTipo")
		CoordLat = rs("CoordLat")
		CoordLng = rs("CoordLng")
		SchZonaNome = rs("MappaNome_it")
		If rs("AreaNome_it")<>SchZonaNome Then SchZonaNome = SchZonaNome & " " & rs("AreaNome_it")
		If CoordLat<>"" AND CoordLng<>"" AND MappaCoordID>0 Then PuntoCoordinate="True"
		If PercorsoID >0 Then PuntoCoordinate="True"	
	  End If
	  PageID = rs("PageID")	
	  MisureID = rs("MisureID") '  uguale per tutti gli articoli
	  SchTaglie = rs("SchTaglie")
	  CartellaID = rs("ColoriCartellaID")
	  SchRiservato = rs("SchRiservato")
	  SchVisibile = rs("SchVisibile")
	  SchAllegatiTot = FixNumInt(rs("SchAllegatiTot"),0)
	  For i=1 to 3
		CampoTestoML(i) = Trim(rs("SchTxt" & i & LangArea))
		If lang<>LangPred AND CampoTestoML(i)="" Then CampoTestoML(i) = Trim(rs("SchTxt" & i & LangAreaPred))
		CampoTesto(i) = Trim(rs("SchTxt" & i))
		CampoNum(i) = rs("SchNum" & i)
		CampoBool(i) = rs("SchBool" & i)
		CampoUrl(i) = CleanTagIframe(rs("SchUrl" & i))
		If CampoUrl(i)<>"" And Not IsNull(CampoUrl(i)) Then totMedia = totMedia + 1 
		SchAttach(i) = rs("SchAttach" & i)
		If SchAttach(i)<>"" And Not IsNull(SchAttach(i)) Then SchAllegatiTot = SchAllegatiTot + 1 
	  Next	
	  If rs("SchEvid1")= bolTrue Then
		  evid1 = 1
	  End If
	  If rs("SchEvid2")= bolTrue Then
		  evid2 = 1
	  End If
	  If rs("SchEvid3")= bolTrue Then
		  evid3 = 1
	  End If
	  If rs("SchSlide")= bolTrue Then
		  evid4 = 1
	  End If
	  CategoriaTitle = rs("CatTitle" & LangArea)
	  If (CategoriaTitle="" OR IsNull(CategoriaTitle)) AND lang<>LangPred Then CategoriaTitle = rs("CatTitle" & LangAreaPred)		
	  If len(CategoriaCOD)=3 Then CategoriaSEO = rs("SettoreSEO" & LangArea)
	  If len(CategoriaCOD)=6 Then CategoriaSEO = rs("CatSEO" & LangArea)
	  If len(CategoriaCOD)=9 Then CategoriaSEO = rs("SubcatSEO" & LangArea)
	  '''**** ParamOpz
	  If CnfStoreCategorieParamOpz = True Then
		For i = 0 To 9
			If rs("Param"&i)=True Then
				DescrParamOpz = DescrParamOpz & "," & i
			End If
		Next
		If DescrParamOpz<>"" Then DescrParamOpz = right(DescrParamOpz, len(DescrParamOpz)-1)
	  End If
	  SezioneAttiva = rs("MenuPos")
	  SchLayout = rs("SchLayout")
	  PageHit = rs("Hit")
	  PageHitMobile = rs("HitMobile")
  End If 		'''rs.EOF
  rs.Close
  If conta>-1 Then
	SchStagione = MostraArrayEti(arrStagione, SchStagione)
	SchCollezione = MostraArrayEti(arrCollection, SchCollezione)
	'***definisci se mostrare l'opzione dettagli
	bolMostraDetails = False
	If CnfStoreTipo = 1 AND (CampoNum(1)>0 OR CampoNum(2)>0) Then bolMostraDetails = True
	If opzTabCustom = True Then
		SQL = "SELECT count(ID) as conta FROM CatCustom WHERE SchedaID=" & SchedaID
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		totDetails = cint(rs("conta"))
		rs.close
		If totDetails>0 Then bolMostraDetails = True
	End If
  
	'*** Verifica Dati
	MostraPrezzo = False
	MostraPrezzoScheda()				'elaboro prezzi da mostrare al pubblico
	If PrezzoPub>0 AND TipoUtente>=eSUtentePrezzoVedi AND (TipoUtente>=eSUtenteSchedeRis OR SchRiservato="0") Then MostraPrezzo = True 
	
	PageCod = SubcatCOD		'selezione nei menu
	If SubcatCOD="" OR SubcatCOD="0" OR IsNull(SubcatCOD) Then PageCod = CategoriaCOD
	SettoreCOD = left(CategoriaCOD,3)
	NomeCategoriaFull = SettoreNome
	If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
	If SubcatNome<>"" Then NomeCategoriaFull = NomeCategoriaFull & "-" & SubcatNome
	'strlink = "index.asp?CategoriaCOD="& CategoriaCOD
'	If pg<>"" Then
'		strlink = strlink & "&pg=" & pg
'	End If
'	If Request("VariantiID")<>"" Then
'		strlink = strlink & "&VariantiID=" & Request("VariantiID")
'	End If
	If SchDescr<>"" Then
	  If SchDescr = "<p>&#160;</p>" Then SchDescr=Replace(SchDescr, "<p>&#160;</p>", "")
	  SchDescr = replace(SchDescr,"&&#035;160;"," ")
	  'SchDescr = replace(SchDescr,"&#160;"," ")
	End If
	'Anteprima
	If (SchAnteprima="" OR IsNull(SchAnteprima)) AND SchDescr<>"" Then
'		PosizPunto = instr(SchDescr,".")
'		If PosizPunto=0 Then PosizPunto=50 	'taglio arbitrario
'		SchAnteprima = "<p>" & RemoveHtmlTag(Left(SchDescr,PosizPunto)) & "</p>"
'		SchDescrSegue = Trim(Mid(SchDescr,PosizPunto+1, Len(SchDescr)))
'		SchDescr = SchDescrSegue
		SchAnteprima = FncDescrBreve(SchDescr,50)
	End If
	SchAnteprima = replace(SchAnteprima,vbCrLf,"<br>")
	'*** ATTENZIONE: l'opzione è definita in cnfStore
	If AttivaDescrBreve = True AND (len(SchDescr)>len(SchAnteprima) OR len(SchDescr)>1500) Then
		AttivaDescrBreve = True
	Else
		AttivaDescrBreve = False
	End If

	If SchFoto="" Or IsNull(SchFoto) Then
		If SchIco<>"" Then SchFoto = replace(SchIco,"_m.",".")		'serve per dati OpenGraph (:OG / Facebook)
	End If
	If bolEsisteImg(SchFoto)=False Then
	  SQL = "SELECT `Foto`, `FotoM` FROM `fotoextra` WHERE SchedaID="& SchedaID&" ORDER BY `FotoList` LIMIT 1"
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  If Not rs.EOF Then 
		  SchFoto = rs("Foto")
		  SchIco = rs("FotoM")
	  End If
	  rs.close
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
	
	'''***Marca e logo
	If VarNome<>"" Then
		VarStringa = VarNome
		If VarImg<>"" AND IsNull(VarImg)=False Then 
			VarImg = Replace(VarImg, ".", "_m.")
			VarImg = "/easyUp/logo/min/" & VarImg 
		End If
		If VarImg<>"" AND bolEsisteImg(VarImg)=True  Then
			VarLogo = "<img src="""& VarImg &""" class=""img-fluid"" alt=""" & VarNome &""" title="""& VarNome &""">"
			VarLogo = "<div class=""scheda-logo"">" & VarLogo & "</div>"
		Else
			VarLogo = ""
		End if
		If VarPageID>0 Then 
			VarStringa = "<a href=""" & CreaLinkNews(VarNome, VarPageID,Lang) &""" target=""_blank"">" & VarNome & "</a>"
			If VarLogo<>"" AND bolEsisteImg(VarImg)=True Then
				VarLogo = "<a href=""" & CreaLinkNews(VarNome, VarPageID,Lang) &""" target=""_blank""><img src="""& VarImg &""" alt=""" & VarNome &""" title="""& VarNome &"""> </a>"
			End If	'VarLogo
		End If		'VarPageID

	Else
		VarLogo = ""
	End If		'VarNome
	
		'*** DATA
	If SchDataVedi = True	AND (SchDataInizio<>"" OR SchDataFine<>"") Then
	  If SchDataInizio<>"" Then SchedaData = SchDataInizio
	  If SchDataFine<>"" AND SchDataInizio<>SchDataFine Then SchedaData = "dal " & SchedaData & " al " & SchDataFine
	  SchedaData = "<div class=""boxdata"">" & SchedaData & "</div>" 
	End If
	
	''*** Metatag pagina
	TitoloPagina = SchNomePub
	If (TitoloPagina="" OR IsNull(TitoloPagina)) AND SchCod<>"" Then TitoloPagina = SchCod

	If CategoriaSEO<>"" Then
		defaultDescription = Trim(CategoriaSEO)
	Else
		defaultDescription =  defaultDescription & " " & Trim(NomeCategoriaFull)
	End If
	defaultKeywords = defaultDescription
	
	PageTitolo = SchNomePub		'seve per CreaSnippet
	If VarNome<>"" OR IsNull(VarNome)=False Then
		PageTitolo = PageTitolo &  " " & VarNome
	End If
	PageSEO = SchKeywords
	PagePreview = SchAnteprima		'rs("SchAnteprima" & LangArea)
	PageMetaDescr = SchMetaDescr
	If PageMetaDescr="" Or IsNull(PageMetaDescr) Then PageMetaDescr = CategoriaSEO
	If PageMetaDescr="" Or IsNull(PageMetaDescr) Then PageMetaDescr = defaultDescription
	'*** Metatag
	CreaSnippet 2, SchedaID
	pageMetaTitle = SnippetTitolo
	defaultDescription = SnippetTesto
	defaultKeywords = SnippetTesto

	'*** Pagina Canonical e reindirizzamento
	CreaPaginaCanonical(SchedaID)
	
	PageIco = eSImgPerc & "zoom/" & replace(SchFoto,".","_z.")
	If BolEsisteImg(PageIco)=False Then PageIco = eSImgPerc & SchFoto
	VideoUrl = CampoUrl(1) 
	If totMedia>0 Then ShadowboxAttivo=True
	
	'***TitoloNews
	If PageID>0 Then
	  SQL = "SELECT Titolo"& LangArea & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID WHERE Visibile='1' AND Pages.PageID=" & PageID
	rs.Open SQL, Connection
	If Not rs.EOF THEN 
	  TitoloNews = rs("Titolo"& LangArea)
	End If
	rs.close
	End If
	
'	'*** FotoExtraIDsel
'	If ProdottoID>0 Then
'		SQL = "SELECT FotoExtraID FROM CatProdotti WHERE ProdottoID=" & ProdottoID 
'		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
'		If Not rs.EOF Then 
'			FotoExtraIDsel = FixNumInt(rs("FotoExtraID"),0)
'		End If
'		rs.close
'	Else
'		SQL = "SELECT ProdottoID FROM CatProdotti WHERE SchedaID=" & SchedaID & " ORDER BY ProdList LIMIT 1" 
'		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
'		If Not rs.EOF Then 
'			ProdottoID = rs("ProdottoID")
'		End If
'		rs.close
'	End If

	If opzModelli = True Then
	  SQL = "SELECT DISTINCT(catschedexmodelli.ModelloID), ModelloNome"&LangArea&" FROM catschedexmodelli LEFT JOIN catmodelli ON catschedexmodelli.ModelloID=catmodelli.ModelloID WHERE catschedexmodelli.SchedaID=" & SchedaID
	  rs.Open SQL, Connection
	  If Not rs.EOF THEN 
	  	ModelloID = rs("ModelloID")
		ModelloNome = rs("ModelloNome"& LangArea)
	  Else
	  	ModelloID = 0
	  End If
	  rs.close
	End If
	
	'*** QRCode
	If Instr(request.ServerVariables("SERVER_NAME"),"ilnuovosito")>0 Then 
		strQRCode = "<img src=""https://chart.apis.google.com/chart?chs=150x150&cht=qr&chl=http://"& request.ServerVariables("SERVER_NAME") & Replace(GoBack,"&amp;","&") & """ width=""250"" height=""250"" alt="""& TitoloPagina &""" >"
	Else
		Dim strPaginaCanonical
		strPaginaCanonical = CreaLinkCompleto(CreaLinkStore (NomeCategoriaFull, CategoriaCOD, pg, SchSlug, SchedaID, i))
		strQRCode = "<img src=""https://chart.apis.google.com/chart?chs=150x150&cht=qr&chl="& strPaginaCanonical &""" width=""250"" height=""250"" alt="""& TitoloPagina &""" >"
	End If
 End If	'conta
 Set rs = Nothing 
End If	'SchedaID<>0 

'**** ICONE VIDEO
Dim arrTmp, MediaIco(3), CodiceVideo(3)
For i=1 to 3
  If CampoUrl(i)<>"" Then
	CodiceVideo(i) = EstraiCodiceVideo(CampoUrl(i))
	MediaIco(i) = MostraIconaVideo("/easyUp/noFoto.jpg", CampoUrl(i))
  End If
Next

'*** Testata scheda con NascondiTopSlider=True (da ottimizzare e verificare)
bolAttiva360 = False
ContaFotoxGallery SchedaID, 2

If StoreSlideGruppiMax>1 Then
	If totFotoGruppo(2)>0 Then MostraTopSliderPagina = True 'testata 
	If StoreSlideGruppiMax>=4 Then
		If totFotoGruppo(4)>0 Then bolAttiva360 = True 'Foto3D 
	End If
End If
'*** Attivazione Javascript
If ProdFototExtra=True OR SlideZoom>0 Then ShadowboxAttivo=True
SliderAttivo = False
If SchCorrelate<>"" Then JcarouselAttivo=True

If ModCommerce=True Then
	If MostraPrezzo = False Then
		ajxPageUrl = "/easyStore/inc/SchedaOrdina_ajx.asp"
		ajxPageCont = "#shopinfo-cont"
	Else
		ajxPageUrl = "/easyStore/inc/SchedaProd_ajx.asp"
		ajxPageCont = "#shopdetails-cont"
	End If
End If

'*** Bottone indietro (da completare)
Paramback = request.querystring
returnPage = returnPage = CreaLinkStoreIndex(lang)	
If Instr(returnPage,"?")>0 Then
	cong = "&"
Else
	cong = "?"
End If
If CategoriaCOD<>"" AND Instr(returnPage,categoriaCOD)=0 Then
	returnPage = returnPage & cong & "CategoriaCOD=" & categoriaCOD
	cong = "&"
End If
If request("collezione")<>"" Then
	returnPage = returnPage & cong & "collezione=" & request("collezione")
	cong = "&"
End If
If request("stagione")<>"" Then
	returnPage = returnPage & cong & "stagione=" & request("stagione")
	cong = "&"
End If
If request("MaxMq")<>"" Then
	returnPage = returnPage & cong & "MaxMq=" & request("MaxMq")
	cong = "&"
End If
If request("MaxPrice")<>"" Then
	returnPage = returnPage & cong & "MaxPrice=" & request("MaxPrice")
	cong = "&"
End If
If request("MappaAreaID")<>"" Then
	returnPage = returnPage & cong & "MappaAreaID=" & request("MappaAreaID")
	cong = "&"
End If
If request("strCerca")<>"" Then
	returnPage = returnPage & cong & "strCerca=" & request("strCerca")
	cong = "&"
End If
If pg>1 AND Left(ThisPage(),4)<>"/"& suffix(lang) &"/" Then 
	returnPage = returnPage & cong & "pg=" & pg
	cong = "&"
End If
%>