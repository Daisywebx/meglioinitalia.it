<% 
cong = " AND "				'occorre "ripulire" impostazioni precedenti
If cnfStoreCategorieMulti = True Then
	CnfCategorieTbl = "CatSchedexCategoria"
Else
	CnfCategorieTbl = "CatSchede"	
End If

If request("col")<>"" Then		'Dobleview
	BoxColStile = "col-md-"& request("col")
	strLink = strLink & "&col=" & replace(request("col"),"#doubleview","")
Else
	BoxColStile = CatalogoIndex		
	'BoxColStile = "col-lg-3 col-md-4 col-sm-6"
End If

'*** FILTRO/RICERCA (i campi sempre necessari sono già previsti)
SelectSQL = ""
'''*** cerca x stringa
If len(strCerca)>1 Then
	'''*** Campo di ricerca
	NomeCampo = "SettoreNome"& LangArea& ", CatNome"& LangArea & ", SchNome"& LangArea& ", SchAnteprima"& LangArea & ", ProdCod"& ", ProdNome"& LangArea
	If opzVarianti=True Then
		NomeCampo = NomeCampo &", VarNome" & LangAreaPred
	End If
	If CnfStoreCategorieLivMax=3 Then
		NomeCampo = NomeCampo & ", SubCatNome" & LangArea
	End If
	NomeCampo = "CONCAT_WS(' '," & NomeCampo & ")"

	
	If MaxCerca=0 Then
		SelectSQL = SelectSQL & " AND INSTR(" & NomeCampo & ",'"& strCerca &"')>0"
	Else
		SelectSQL = SelectSQL & " AND ("
		'concat = ""
		For i=0 To MaxCerca
		  If i>0 Then
			  SelectSQL = SelectSQL & " AND "
		  End If
		  SelectSQL = SelectSQL & " InSTR("& NomeCampo &", '"& arrCerca(i) &"')>0 "
		Next
		SelectSQL = SelectSQL & ")"
	End If
	strLink = strLink & "&strCerca=" & strCerca
End If

'*** Composizione
If ComposizioneID>0 Then
	SelectSQL = SelectSQL & " AND CatSchede.ComposizioneID=" & ComposizioneID
	strLink = strLink & "&ComposizioneID=" & ComposizioneID
End If

'''*** Cerca per data Scheda
If SchDataInizio<>""  Then 					
	SelectSQL = SelectSQL & " AND SchDataFine>='" & FixDateTime(SchDataInizio) & "'"
	strLink = strLink & "&DataInizio=" & SchDataInizio
End If
If SchDataFine<>""  Then 					
	SelectSQL = SelectSQL & " AND (SchDataFine<='" & FixDateTime(SchDataFine) & "' OR SchDataFine='0000-00-00 00:00:00')"
	strLink = strLink & "&DataFine=" & SchDataFine
End If

'''*** Codice/Rif
If SchCod<>"" Then
	SelectSQL = SelectSQL & " AND CatSchede.SchCod = '"& SchCod & "'"
	strLink = strLink & "&SchCod="& SchCod
End If

'''*** Parametri opz
If ParamOpz<>"" Then				
	arrParamSel = split(ParamOpz,",",-1,1)
	cong = cong & "("
	For each itemID in arrParamSel
		SelectSQL = SelectSQL & cong & "CatSchedexParametriOpz.Param" & Trim(itemID)&"=" & strTrue
		cong = " OR "
	Next
	SelectSQL = SelectSQL & ")"
	cong = " AND "
	strLink = strLink & "&param="& ParamOpz
End If

'*** Prezzo
If MinPrice>0 OR MaxPrice<100000000 Then		'almeno uno dei due limiti è stato impostato
  If MinPrice>0 AND MaxPrice<100000000 Then
	  SelectSQL = SelectSQL & " AND ((SchPrezzo BETWEEN "& MinPrice &" AND " & MaxPrice & "))" 'OR IsNull(SchPrezzo)
	  strPrezzo = "a partire da "& euro(MinPrice) & " fino a " &  euro(MaxPrice)
  Else
	  If MaxPrice<100000000 Then	'stabilito solo il limite max
		  SelectSQL = SelectSQL & " AND (SchPrezzo<" & MaxPrice & ")" 
		  strPrezzo = " fino a " & euro(MaxPrice)
	  End If
	  If MinPrice>0 Then					'stabilito solo il limite min
		  SelectSQL = SelectSQL & " AND (SchPrezzo>" & MinPrice & ")" 
		   strPrezzo = "a partire da " & euro(MinPrice) & strPrezzo
	  ENd If
  End If
  If MinPrice>0 Then strLink = strLink & "&MinPrice=" & MinPrice
  If MaxPrice<100000000 Then strLink = strLink & "&MaxPrice=" & MaxPrice
End If

'*** Collection
If collezione>0 Then
	SelectSQL = SelectSQL & " AND CatSchede.SchCollezione = "& collezione
	strLink = strLink & "&collezione="& collezione
End If

'*** Season
If stagione>0 Then
	SelectSQL = SelectSQL & " AND CatSchede.SchStagione = "& stagione
	strLink = strLink & "&stagione="& stagione
End If

'****Zona
If MappaElencoID>0 Then
	SelectSQL = SelectSQL & " AND MappaCoord.MappaElencoID = "& MappaElencoID
	strLink = strLink & "&MappaElencoID="& MappaElencoID
End If
If MappaAreaID>0 Then
	SelectSQL = SelectSQL & " AND MappaCoord.MappaAreaID = "& MappaAreaID
	strLink = strLink & "&MappaAreaID="& MappaAreaID
End If

If cnfStoreTipo=1 AND bolcerca=True Then 	'Immobiliari
  Select Case MaxMq
	Case 70
	MinMq = 0
	strMq = "fino a 70"
	
	Case 100
	MinMq = 71
	strMq = "70-100"
	
	Case 150
	MinMq = 101
	strMq = "100-150"
	
	Case 200
	MinMq = 151
	strMq = "150-200"
	
	Case 5001
	MinMq = 201
	strMq = "oltre i 200"
  End Select
  
  '***MQ
  If MinMq>0 AND MaxMq<5000 Then
  	SelectSQL = SelectSQL & " AND ((CatSchede.SchNum1) BETWEEN "& MinMq &" AND " & MaxMq & ")"
  Else
  	If MaxMq<5000 Then	'stabilisco solo il limite max
  		SelectSQL = SelectSQL & " AND (CatSchede.SchNum1<" & MaxMq & " OR CatSchede.SchNum1=0)" 
  	End If
  	If MinMq>0 Then					'stabilito solo il limite min
  		SelectSQL = SelectSQL & " AND (CatSchede.SchNum1>" & MinMq & " OR CatSchede.SchNum1=0)" 
  	ENd If
  End If
  'If MinMq>0 Then strLink = strLink & "&MinMq=" & MinMq
  'If MaxMq<5000 Then strLink = strLink & "&MaxMq=" & MaxMq
   If MinMq>0 Then strLink = strLink & "&MinMq=" & MinMq
   If MaxMq<5000 Then strLink = strLink & "&MaxMq=" & MaxMq
   
   '***Vani
  If SchNum2>0 Then 
  	SELECT CASE SchNum2
  		Case 6
		SelectSQL = SelectSQL & " AND (CatSchede.SchNum2 BETWEEN 0 AND 6 )"
		strVani = "1-6" 
		
		Case 8
		SelectSQL = SelectSQL & " AND (CatSchede.SchNum2 BETWEEN 7 AND 8 OR CatSchede.SchNum2=0)"
		strVani = "7-8" 
		
		Case 9
		SelectSQL = SelectSQL & " AND (CatSchede.SchNum2>8 OR CatSchede.SchNum2=0)"
		strVani = "oltre i 9"
  	END SELECT
  	strLink = strLink & "&vani=" & SchNum2
  End If
Else
  If SchNum1>0  Then
	Select Case SchNum1
		Case 1
		SelectSQL = SelectSQL & " AND (SchNum1=1)" 
		Case 2
		SelectSQL = SelectSQL & " AND (SchNum1 BETWEEN 2 AND 3)" 
		Case 3
		SelectSQL = SelectSQL & " AND (SchNum1 BETWEEN 3 AND 6)" 
		Case 7
		SelectSQL = SelectSQL & " AND (SchNum1 BETWEEN 7 AND 10)" 
		Case 10
		SelectSQL = SelectSQL & " AND (SchNum1 BETWEEN 10 AND 17)" 
		Case Else	''17/30
		SelectSQL = SelectSQL & " AND (SchNum1 BETWEEN 17 AND 30)" 
	End Select
  End If
  strLink = strLink & "&SchNum1="& SchNum1
End If 	' cnfStoreTipo=1 - Immobiliari

If SchBool1 = 1 Then
	cong = " AND "
	SelectSQL = SelectSQL & cong & " CatSchede.SchBool1='1'"
	strLink = strLink & "&bool1=1"
End If
If SchBool2 = 1 Then
	cong = " AND "
	SelectSQL = SelectSQL & cong & " CatSchede.SchBool2='1'"
	strLink = strLink & "&bool2=1"
End If
If SchBool3 = 1 Then
	cong = " AND "
	SelectSQL = SelectSQL & cong & " CatSchede.SchBool3='1'"
	strLink = strLink & "&bool3=1"
End If

'*** campi testo
If SchTxt1<>"" Then
	cong = " AND ("
	arrSelezione = split(SchTxt1,",")	'questa riga forse è inutile (compresa in ParamOpz_inc.asp)
	For each id_selezione in arrSelezione
		'SelectSQL = SelectSQL & cong & " CatSchede.SchTxt1 REGEXP '[[:<:]]"& id_selezione &"[[:>:]]'"
		SelectSQL = SelectSQL & cong & " Instr(CatSchede.SchTxt1,"& Trim(id_selezione) &")>0"
		cong = " OR "
	Next
	SelectSQL = SelectSQL & ")"
	cong = " AND "
	strLink = strLink & "&SchTxt1="& SchTxt1
End If


''*** Mese partenza 
If ProdDataFiltra=True AND ProdDataInizio<>"" Then
	SelectSQL = SelectSQL & " AND CatProdotti.ProdData1>='"& ProdDataInizio &"'"
	SelectSQL = SelectSQL & " AND CatProdotti.ProdData1<'"& ProdDataFine &"'"
	strLink = strLink & "&MeseSel1=" & MeseSel1
	strLink = strLink & "&MeseSel2=" & MeseSel2
End If

'*** Filtri promozionali
If evid1 = 1  Then 					'promozione
	SelectSQL = SelectSQL & " AND SchEvid1=" & strTrue
	strLink = strLink & "&evid1=1"
End If 
If evid2 = 1  Then 					'novit&agrave;/evid
	SelectSQL = SelectSQL & " AND SchEvid2=" & strTrue
	strLink = strLink & "&evid2=1"
End If
If evid3 = 1  Then 					'novit&agrave;/evid
	SelectSQL = SelectSQL & " AND SchEvid3=" & strTrue
	strLink = strLink & "&evid3=1"
End If
If promo = 1  Then 					'novit&agrave;/evid
	SelectSQL = SelectSQL & " AND ProdListino3>0 AND SchDataInizio<='"& FixDateTime(Date()) &"' AND SchDataFine>='" & FixDateTime(Date()) & "'"
	strLink = strLink & "&promo=1"
End If


FiltroRicercaAdv = eSSelectSQL & SelectSQL
If  CategoriaCOD<>"" Then
	If len(CategoriaCOD)=3 Then 
		FiltroRicercaAdv = FiltroRicercaAdv & " AND Left(Categoria.CategoriaCOD,3)='" & Left(CategoriaCOD,3) & "'"
	ElseIf len(CategoriaCOD)=9 Then 
		FiltroRicercaAdv = FiltroRicercaAdv & " AND Sottocategoria.SubcatCOD='" & CategoriaCOD & "'"
	Else
		FiltroRicercaAdv = FiltroRicercaAdv & " AND Categoria.CategoriaCOD='" & CategoriaCOD & "'"
	End If
End If

'Response.Write(FiltroRicercaAdv)
'Response.End
'***seguono filtri che devono essere esclusi dalla ricerca Adv
'**** categoria
If CategoriaCOD<>"" Then 
	If len(CategoriaCOD)=9 Then 		'sottocategoria
		SelectSQL = SelectSQL & " AND SottoCategoria.SubCat"& extDB &"='"& CategoriaCOD & "'"
	ElseIf len(CategoriaCOD)=3 Then 		'settori
		If bolCerca=True OR MostraIndiceCategorie=False Then
			SelectSQL = SelectSQL & " AND Left(Categoria.Categoria"& extDB &",3)='"& CategoriaCOD & "'"
		Else	'selezione da menu
			SelectSQL = SelectSQL & " AND Categoria.Categoria"& extDB &"='"& CategoriaCOD & "'"
		End If
	Else    	'settore/categoria
		SelectSQL = SelectSQL & " AND Categoria.Categoria"& extDB &"='"& CategoriaCOD & "'"
		SelectSQL = SelectSQL & " AND "& CnfCategorieTbl &".SubCatID='0'"
	End If
	strLink = strLink & "&CategoriaCOD=" & CategoriaCOD
End If
If strCategoria<>"" Then			'selezione multipla di categoria
	arrCategoriaSel = split(strCategoria,",",-1,1)	
	cong = cong & "("
	For each CategoriaCODsel in arrCategoriaSel
		SelectSQL = SelectSQL & cong & "Categoria.Categoria"& extDB &"='" & CategoriaCODsel & "'"
		cong = " OR "
	Next
	SelectSQL = SelectSQL & ")"
	cong = " AND "
	strLink = strLink & "&CategoriaCOD=" & strCategoria
End If

'''*** varianti/marche
If VariantiID>0 Then			
	SelectSQL = SelectSQL & " AND CatSchede.VariantiID="& VariantiID
	strLink = strLink & "&VariantiID="& VariantiID
Else
	If strVarianti<>"" Then		'selezione multipla di varianti
		arrMarcheSel = split(strVarianti,",")
		cong = cong & "("
		For each itemID in arrMarcheSel
		  itemID = FixNumInt(itemID,0)
		  If itemID>0 Then
			SelectSQL = SelectSQL & cong & "CatSchede.VariantiID=" & itemID
			cong = " OR "
		  End If
		Next
		If cong = " OR " Then SelectSQL = SelectSQL & ")"
		cong = " AND "
		strLink = strLink & "&VariantiID="& strVarianti
	End If
End If
'''*** modelli
If ModelloID<>"0" Then			
	SelectSQL = SelectSQL & " AND CatSchedexModelli.ModelloID="& ModelloID
	strLink = strLink & "&ModelloID="& ModelloID
Else
	If strModelli<>"" Then		'selezione multipla di modelli
		arrModelliSel = split(strModelli,",")
		cong = cong & "("
		For each itemID in arrModelliSel
			SelectSQL = SelectSQL & cong & "CatSchedexModelli.ModelloID=" & itemID
			cong = " OR "
		Next
		SelectSQL = SelectSQL & ")"
		cong = " AND "
		strLink = strLink & "&VariantiID="& strVarianti
	End If
End If
'*** ordina
'**** occorre riscrivere e limitare i casi ai nomi dei campi
If Instr(ordina,"=")>0 OR Instr(ordina," AND ")>0 Then ordina=""
If ordina = "last" Then
	OrdinaSQL = " ORDER BY SettoreList, CatList, CatSchede.SchedaID DESC"
	ordina = "last"
ElseIf ordina<>"" AND ordina<>"last" Then
	If SchCodVedi=True AND ordina = "SchNome"& LangArea  Then ordina = "SchCod, SchNome"& LangArea
	If ProdScontoVedi = True AND ordina = "SchPrezzo ASC" Then ordina = " (SchPrezzo *((100-SchSconto)/100)) ASC"
	If ProdScontoVedi = True AND ordina = "SchPrezzo Desc" Then ordina = " (SchPrezzo *((100-SchSconto)/100)) DESC"
	If lcase(ordina) ="schlist" Then ordina = CnfCategorieTbl & "." & ordina
	strLink = strLink & "&ordina=" & ordina
	OrdinaSQL = " ORDER BY " & ordina
Else
  If len(strCerca)>1 OR bolCerca=True OR CategoriaCOD="" Then
	  OrdinaSQL = " ORDER BY SettoreList, CatList, " & CnfCategorieTbl & ".SchList"
  Else	
	  OrdinaSQL = " ORDER BY " & CnfCategorieTbl & ".SchList, SchNome" & LangArea   
  End If
End If

'***Conteggio schede
SQL = "SELECT COUNT(DISTINCT(" & CnfCategorieTbl & ".SchedaID)) as conta"
SQL = SQL & eSJoinSQL
SQL = SQL & eSSelectSQL & SelectSQL

'If TipoUtente=100 Then  
	'Response.Write(SQL & "-------sql<br />")
  	'Response.End
'End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
TotSchede  = clng(rs("conta"))			
rs.close

If TotSchede=0 Then
	If bolCerca = True Then  
		Response.Write("<br /><br /><div class=""alert alert-warning""><p>" & MsgNoRecords & "</p></div>")
		MostraIcoCategorie = False  '''*** Non mostro icone scelta categoria
		%>
		<div class="text-center"><a class="btn btn-primary" href="/easyStore/?CategoriaCod=<%= categoriaCod %>"><%= btnBack %></a></div>
		
		<%
		
		
	Else
		MostraIcoCategorie = True  '''*** mostro icone scelta categoria
	End If
Else	'******** Inizio selezione prodotti
	MostraIcoCategorie = False
	BoxMax = StorePaging		'max Box selezionati per pagina (se 0: no paginazione)
	BoxStoreCreaSQL SelectSQL, 0, OrdinaSQL	
	'*** BoxStoreCreaSQL strSelect, nCurrentSchedaID, strOrdina  'definita in fncStore	
'	Response.Write(SQLBox)
'	Response.End
	
	''***reindirizza se scheda unica (ma NON se è il risultato di ricerca o ritorna da breadcrumbs)
	If TotSchede=1 AND bolcerca=0 AND request("back")<>"1" Then
	  BoxStoreLeggiDati(0)
	  Response.Redirect BoxLink
	Else
%>
	  <!--#include virtual="/easyStore/menu/PanelStoreMostra_inc.asp"-->
<%
	  BoxMostra = ""		'azzera eventuali configurazioni precedenti
	  CreaLayoutBox()		'imposta stile box/colonne in base a config o doubleview
	  BoxColStile = BoxColStile' & " col-xs-6"
	  Response.Write("<section id=""boxstore-cont"">")	
	  If totBox<=2 AND pg=1 Then
	  	'StileCont = "justify-content-center"
	  Else
	  	StileCont = ""
	  End If
	  Response.Write("<ul class=""row flex-container list-unstyled "& StileCont&""">")
	  For Box_i = 0 to totBox
		BoxStoreLeggiDati(Box_i)
		BoxStoreCreaView()		'scrive il box; definita in fncStore
	  Next
	  Response.Write "</ul><!--/row--></section><!--/ boxstore-cont-->"
	 
	  If TotSchede>=9 Then 
		Response.Write "<nav class=""text-center"">"
		CreaPaginazione pg, TotSchede, StorePaging, 10, strLink 
		Response.Write "</nav>"	
	  End If 'totBox x paginazione fondo pagina
	  
	End If	'TotSchede>1
End If ' TotSchede>0 
%>
