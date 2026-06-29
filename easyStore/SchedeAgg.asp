<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 2 
TitoloPagina = "Inserisci/Modifica Scheda"
bcLiv2 = "Scheda Catalogo"	'serve per i breadcrumbs
bcLink = StoreElencoBack

Dim SchedaID, ModelloID
Dim AnagraficaID, PortaleID
Dim SchCOD
Dim strCategoria, arrCategoria, TotCategoria
Dim SchNome, SchSlug, SchAnteprima, SchDescr, SchColore, SchNote
Dim SchTxt(3),SchNum(3), SchBool(3),SchUrl(3)
Dim SchLayout, SchVisibile, SchRiservato, SchEvid(3), SchSlide
Dim SchTxtML
Dim SchNomeVal, VarNome
Dim SchTaglie, SchCollezione, SchStagione
Dim CartellaID, ComposizioneID
Dim SchCorrelate, arrSchCorrelate, SchNewsCorrelate, arrNewsCorrelate
Dim SchAccessori, arrAccessori, totAccessori
Dim tiporelaz			'd definire da configurazione, ora manuale impostato alla riga 690
Dim arrModelliSel
Dim arrRecord, TotRecord, i_record
Dim DataInizio, DataFine, NumGiorni
Dim ValCampo
Dim MisureID
Dim indirizzo, cap, citta, prov, nazione
Dim MappaCoordID, ZonaCod
Dim CoordTipo
Dim List, CatList
Dim bolDuplicaScheda
'Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim SQL, rs, cong
Dim ParamBack
Dim Conta
Dim i,y
Dim strModelloID

ReDim SchNome(LangMax)
Redim SchSlug(LangMax)
Redim SchAnteprima(LangMax)
ReDim SchDescr(LangMax)
ReDim SchNote(LangMax)
ReDim SchColore(LangMax)
ReDim SchTxtML(3,LangMax)

SchCOD = Fixtesto(Request("SchCod"))
SchedaID = FixNumInt(Request("SchedaID"),0)
PortaleID = FixNumInt(Request("PortaleID"),0)
AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)
strCategoria = Trim(Request("CategoriaCOD"))
SchLayout = FixNumInt(Request("SchLayout"),0)
SchCorrelate = Fixtesto(Request("SchCorrelate"))
SchnewsCorrelate = Fixtesto(Request("SchNewsCorrelate"))
SchAccessori = Fixtesto(Request("SchAccessori"))
SchTaglie = Fixtesto(Request("SchTaglie"))
SchStagione= FixNumInt(Request("SchStagione"),0)
SchCollezione = FixNumInt(Request("SchCollezione"),0)
VariantiID = FixNumInt(Request("VariantiID"),0)
CartellaID = FixNumInt(Request("ColoriCartellaID"),0)
MisureID = FixNumInt(Request("MisureID"),0)
ComposizioneID = FixNumInt(Request("ComposizioneID"),0)
strModelloID = Fixtesto(Request("ModelloID"))
SchPrezzo = FixDatiInput(Trim(Request("SchPrezzo")))
SchSconto = FixDatiInput(Trim(Request("SchSconto")))
DataInizio = Trim(Request("DataInizio"))
DataFine = Trim(Request("DataFine"))
indirizzo = Fixtesto(Request("indirizzo"))
cap = Fixtesto(Request("cap"))
citta = Fixtesto(Request("citta"))
prov = Fixtesto(Request("prov"))
nazione = Fixtesto(Request("nazione"))
MappaElencoID  = FixNumInt(Request("MappaElencoID"),1)
MappaCoordID = FixNumInt(Request("MappaCoordID"),0)
ZonaCod = FixDatiInput(Request("ZonaCod")) 
PageID = FixNumInt(Request("PageID"),0)
SchVisibile = FixNumInt(Request("SchVisibile"),0)
SchRiservato = FixNumInt(Request("SchRiservato"),0)
For i=1 to 3 
	SchTxt(i) = Fixtesto(Request("SchTxt" & i))
	SchNum(i) = FixNumFloat(Request("SchNum" & i),-1,0)	'FixNumFloat -1: non tocca i decimali
	SchBool(i) = Request("SchBool" & i)
	SchUrl(i) = FixTestoEditor(Request("SchUrl" & i))
	If SchUrl(i)="" OR IsNull(SchUrl(i)) Then 
		SchUrl(i) = ""
	Else
		SchUrl(i) = replace(SchUrl(i),"“","""")
		SchUrl(i) = replace(SchUrl(i),"”","""")
	End If
	SchEvid(i) = FixNumInt(Request("SchEvid"&i),0)
Next
SchSlide = Request("SchSlide")
ParamBack = Fixtesto(Request("Paramback"))
For i=1 to LangMax
  If eval("lang"& i)= True Then
	  SchNome(i) = Fixtesto(Request("SchNome" & i))
	  SchSlug(i) = Fixtesto(Request("SchSlug" & i))
	  SchAnteprima(i) = left(Fixtesto(request("SchAnteprima" & i)),500)
	  If SchAnteprima(i)<>"" Then 
	  	SchAnteprima(i) = replace(SchAnteprima(i),vbcrlf,"§", 1, -1, 0)
		SchAnteprima(i) = RemoveHtmlTag(SchAnteprima(i))
		SchAnteprima(i) = replace(SchAnteprima(i),"§","<br>", 1, -1, 0)
	  End If
	  SchDescr(i) = FixTestoEditor(Request("SchDescr" & i))
	  SchColore(i) = Request("SchColore" & i)
	  SchNote(i) = FixTestoEditor(Request("SchNote" & i))
	  For y=1 to 3 
		SchTxtML(y,i) = Request("SchTxt"& y & suffix(i))
	  Next
	  If len(SchNome(i))>0 Then 
		  SchNome(i) = fixtesto(left(SchNome(i), 100))
	  End If
	  If SchSlug(i) = "" Then
		  SchSlug(i) = CreaSlug(VarNome & " " & SchNome(i))
		  If SchNome(i) = "" Then SchSlug(i) = CreaSlug(VarNome & " " & SchCod)
	  'Else
		'  SchSlug(i) = CreaSlug(SchSlug(i))
	  End If
	  
	  If SchDescr(i)="" OR IsNull(SchDescr(i)) Then
	  	 SchDescr(i) = ""
	  Else
	    If opzAdvEditor = False Then
			  SchDescr(i) = Replace(SchDescr(i), vbcrlf, "<br />")
		  End If
		  SchDescr(i) = FixTestoEditor(SchDescr(i))
		  If SchAnteprima(i)="" OR IsNull(SchAnteprima(i)) Then SchAnteprima(i) = Left(RemoveHtmlTag(SchDescr(i)),250)
	  End If

	  If len(SchColore(i))>0 Then 
		  SchColore(i) = fixtesto(left(SchColore(i),250))
	  End If
	  For y=1 to 3
		  If SchTxtML(y,i)="" OR IsNull(SchTxtML(y,i)) Then 
			  SchTxtML(y,i) = ""
		  Else
			  SchTxtML(y,i) = Fixtesto(SchTxtML(y,i))
		  End If
	  Next
  End If
Next

'***Calcolo NumGiorni
If DataInizio<>"" OR DataFine<>"" Then 
  If Not IsDate(datainizio) AND IsDate(DataFine) Then datainizio = Date()
  If Not IsDate(DataFine) Then DataFine = ""
  If DataFine="" Then 
	  NumGiorni = 1
  Else
	  NumGiorni = DateDiff("d",DataInizio,DataFine) 
  End If
End If

'***DUPLICAZIONI
bolDuplicaScheda = False
If opzDuplicazioni = True Then
	If Request("DuplicaScheda")="1" Then bolDuplicaScheda = True	
	If Request("DuplicaProdotti")="1" OR Request("DuplicaImg")="1" OR Request("DuplicaAllegati")="1" OR Request("DuplicaModelli")="1" OR Request("DuplicaInfoAggiuntive")="1" Then bolDuplicaScheda = True	
	If bolDuplicaScheda = True Then azione = "duplica"
End If
'*** Verifica dati obbligatori
azione = "verifica"
backPage = "/easyStore/SchedeMod.asp?SchedaID=" & SchedaID
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
<% 
If strCategoria="" OR IsNull(strCategoria) Then
	errorform "Non è stata specificata la categoria", backpage
Else
	arrCategoria = split(strCategoria, ",")
	TotCategoria = UBound(arrCategoria)
	CategoriaCOD = arrCategoria(0)
End If
If CategoriaCOD="" OR IsNull(CategoriaCOD) OR CategoriaCOD="0" Then
	errorform "Non è stata indicata la categoria della scheda", backpage
End If

'Response.Write(strCategoria & " - 228<br>")
'Response.Write(TotCategoria & " - 228<br>")
'Response.End
'*** Informazioni aggiuntive

If SchNome(LangPred)="" AND SchCOD="" Then 
	errorform "Non &egrave; stato inserito n&egrave; il nome della scheda n&egrave; un codice identificativo", backpage
End If

'***schede correlate
arrSchCorrelate = split(SchCorrelate,",",-1,1)
SchCorrelate = ""
For i=0 to UBOUND(arrSchCorrelate)
	If FixNumInt(arrSchCorrelate(i),0)>0 Then SchCorrelate = SchCorrelate & Trim(arrSchCorrelate(i))& "|"
Next

'***pagine correlate
arrNewsCorrelate = split(SchNewsCorrelate,",",-1,1)
SchNewsCorrelate = ""
For i=0 to UBOUND(arrNewsCorrelate)
	If FixNumInt(arrNewsCorrelate(i),0)>0 Then SchNewsCorrelate = SchNewsCorrelate & Trim(arrNewsCorrelate(i))& "|"
Next


'*** accessori
If SchAccessori<>"" Then
  arrAccessori = split(SchAccessori,",",-1,1)
  SchAccessori = ""
  For i=0 to UBOUND(arrAccessori)
	  If FixNumInt(arrAccessori(i),0)>0 Then SchAccessori = SchAccessori & Trim(arrAccessori(i))& "|"
  Next
  arrAccessori = split(SchAccessori,"|",-1,1)
  totAccessori = UBOUND(arrAccessori)
End If

If Isnull(SchPrezzo)=False AND SchPrezzo<>"" Then 
	SchPrezzo = Replace(SchPrezzo,"&#8364;","")
	SchPrezzo = Replace(SchPrezzo,"Euro","",1,-1,1)
	SchPrezzo = Replace(SchPrezzo,".",",",1,-1,1)
	If Isnumeric(SchPrezzo) Then
		SchPrezzo = Cdbl(SchPrezzo)
	Else
		errorform "C'è un errore nel prezzo inserito", backpage
	End If
Else
	SchPrezzo = 0
End If

If Len(SchSconto)>0 Then
	SchSconto=Replace(SchSconto,".",",") 
	If Isnumeric(SchSconto) Then
		If SchSconto>100 Then
			errorform "C'è un errore nello sconto inserito", backpage
		End If
	Else
		errorform "C'è un errore nello sconto inserito", backpage
	End If
	If SchSconto="" OR ISNull(SchSconto) Then SchSconto = 0
Else
	SchSconto = 0   '''non togliere - dà errore
End if

'*** Definisce azione. NON spostare sopra!!!
If bolDuplicaScheda = False Then
  If SchedaID = 0 Then
	  azione = "inserisci"
  Else
	  azione  ="modifica"
  End If
End If

'*** backpage
backpage = "/easyStore/SchedeMod.asp"
If azione = "inserisci" Then backpage = "foto/FotoMod.asp"
If ParamBack<>"" Then
	If Instr(ParamBack,"back=key")>0 Then
		backpage = "/easyTop/SEORiepilogo.asp?mod=2&" & ParamBack & "&"
	Else
		backpage = backpage & "?" & ParamBack & "&"
	End If
Else
	backpage = backpage & "?"
End If

If errore=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT * FROM CatSchede WHERE SchedaID="& SchedaID
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	'verifica identità dell'utente
	If SchedaID > 0 Then
		If TipoUtente<Redazione AND IDutente<>rs("AnagraficaID") Then
			errorform "MODIFICA NON AUTORIZZATA.", backpage
		End If
	ElseIf SchedaID = 0 Then
		azione="inserisci"
	End If
	rs.close
	
	If PortaleID>0 Then
	  If TipoUtente>=Redazione Then
		  SQL = "SELECT AnagraficaID FROM Portale WHERE PortaleID=" & PortaleID 
		  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		  If rs.EOF Then
			  errorform  etiPortaleAzienda & " non trovato", backpage
		  Else
			  AnagraficaID = rs("AnagraficaID")
		  End If
		  rs.close
	  Else
		  AnagraficaID = IDUtente
	  End If
	End If
	
	If errore = 0 Then
		''*** rilevo CategoriaID - solo MySQL (eliminato MSAccess - 2/6/2016)
		cong = " WHERE "
		SQL = "SELECT Categoria.CategoriaID, Sottocategoria.SubcatID, Categoria.CategoriaCOD, Sottocategoria.SubcatCOD FROM Categoria LEFT JOIN Sottocategoria ON Categoria.CategoriaID=Sottocategoria.CategoriaID"
		For i = 0 to TotCategoria
			If len(Trim(arrcategoria(i)))=9 Then
				SQL = SQL & cong & " Sottocategoria.SubcatCOD='"& Trim(arrcategoria(i)) &"'"
				cong = " OR "
			Else
				SQL = SQL & cong & " Categoria.CategoriaCOD='"& Trim(arrcategoria(i)) &"' "
				cong = " OR "
			End If
		Next
		'Response.Write(SQL & " - riga 357<br>")
		rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
		If not rs.Eof Then
			arrRecord = rs.GetRows()
			TotRecord = ubound(arrRecord, 2)
		Else
			TotRecord = -1
		End If	
		rs.close
		CategoriaID = arrRecord(0,0)
		If len(Trim(arrcategoria(0)))=9 Then
			SubcatID = arrRecord(1,0)
		Else
			SubcatID = 0
		End If
		If IsNull(SubcatID) Then SubcatID = 0	

	
		'Response.Write(CAtegoriaCOD & "////" & CategoriaID& "//" &SubcatID & " -riga 387<br>")
		'Response.End
		If azione="inserisci" Then
			SQL = "INSERT INTO CatSchede "
			SQL = SQL & " (AnagraficaID, SchDataIns, SchVisibile, SchEvid1, SchEvid2, SchEvid3, SchLayout, SchRiservato) "
			SQL = SQL & " VALUES ('"& AnagraficaID &"', '"& FixDateTime( Now()) &"', '1', '0', '0', '0',"& SchLayout &",'0') "
			rs.Open SQL, connection
			
			'*** Definisci SchedaID
			SQL = "SELECT @@identity"
			rs.Open SQL, Connection
			SchedaID = rs(0)
			rs.Close
		End If
		
		If azione="inserisci" OR azione = "modifica" Then
		  SQL = "UPDATE CatSchede SET AnagraficaID=" & AnagraficaID & ", PortaleID=" & PortaleID
		  SQL = SQL & ", CategoriaID=" & CategoriaID & ", SubcatID='" & SubcatID & "'"
		  If len(SchCOD)>0 Then
			  SchCOD = fixtesto(left(SchCOD, 100)) 
			  SQL = SQL & ", SchCod='" & ucase(SchCOD) & "'"
		  Else
			  SQL = SQL & ", SchCod=''"
		  End If
		  
		  For i = 1 to LangMax
			  If eval("lang"& i)= True Then
				  SchNomeVal = SchNome(i)
				  If SchNomeVal="" AND i<>LangPred Then SchNomeVal = SchNome(LangPred)
				  If IsNull(SchNomeVal) Then SchNomeVal=""
				  If IsNull(SchAnteprima(i)) Then SchAnteprima(i)=""
				  SQL = SQL & ", SchNome" & suffix(i) & "='" & SchNomeVal & "'"
				  SQL = SQL & ", SchSlug" & suffix(i) & "='" & SchSlug(i) & "'"
				  SQL = SQL & ", SchDescr"& suffix(i) & "='" & SchDescr(i) & "'"
				  SQL = SQL & ", SchAnteprima" & suffix(i) & "='" & SchAnteprima(i) & "'"
				  SQL = SQL & ", SchColore" & suffix(i) & "='" & SchColore(i) & "'"
				  SQL = SQL & ", SchNote" & suffix(i) & "='" & SchNote(i) & "'"
				  For y=1 to 3
					  SQL = SQL & ", SchTxt" & y & suffix(i) & "='" & SchTxtML(y,i) & "'"
				  Next
			  End If
		  Next
		  '''**** Campi facoltativi
		  If SchPrezzoVedi=True Then
			  If Isnumeric(SchPrezzo) Then
				  SQL = SQL & ", SchPrezzo='" & SchPrezzo & "'"
			  End If
			  If Isnumeric(SchSconto) Then
				  SQL = SQL & ", SchSconto='" & Replace(SchSconto,",",".",1,-1,1) & "'"
			  End If
		  End If
		  If SchTaglie<>"" Then 
			  SQL = SQL & ", SchTaglie='" & left(SchTaglie,250) & "'"
		  Else
			  SQL = SQL & ", SchTaglie=''"
		  End If
		  SQL = SQL & ", SchCollezione=" & SchCollezione
		  SQL = SQL & ", SchStagione=" & SchStagione
		  If SchCorrelate<>"" Then 
			  SQL = SQL & ", SchCorrelate='" & left(SchCorrelate,len(SchCorrelate)-1) & "'"
		  Else
			  SQL = SQL & ", SchCorrelate=''"
		  End If
		  If SchNewsCorrelate<>"" Then 
			  SQL = SQL & ", SchNewsCorr='" & left(SchNewsCorrelate,len(SchNewsCorrelate)-1) & "'"
		  Else
			  SQL = SQL & ", SchNewsCorr=''"
		  End If
		  'If SchDataVedi=True Then
			  If DataInizio<>"" Then 
				  SQL = SQL & ", SchDataInizio='" & FixDateTime(DataInizio) & "'"
			  Else
				  SQL = SQL & ", SchDataInizio=''"
			  End If
			  If DataFine<>"" Then 
				  SQL = SQL & ", SchDataFine='" & FixDateTime(DataFine) & "'"
			  Else
				  SQL = SQL & ", SchDataFine=''"
			  End If
		  'End If	'''SchDataVedi=True  
		  For i= 1 to 3
			  SQL = SQL & ", SchTxt" & i & "='" & SchTxt(i) & "'"
			  SQL = SQL & ", SchNum" & i & "='" & SchNum(i) & "'"
			  If SchBool(i)=bolTrue Then 
				  SQL = SQL & ", SchBool" & i & "=" & strTrue
			  Else
				  SQL = SQL & ", SchBool" & i & "=" & strFalse
			  End If
			  SQL = SQL & ", SchUrl" & i&  "='" & SchUrl(i) & "'"
			  SQL = SQL & ", SchEvid" & i&  "='" & SchEvid(i) & "'"
		  Next
		  If SchSlide="1" Then
			  SQL = SQL & ", SchSlide='1'"
		  Else
			  SQL = SQL & ", SchSlide='0'"
		  End If
		  SQL = SQL & ", SchLayout=" & SchLayout
		  SQL = SQL & ", SchVisibile='" & SchVisibile& "'"
		  SQL = SQL & ", SchRiservato='" & SchRiservato& "'"
		  SQL = SQL & ", ComposizioneID=" & ComposizioneID 'elenco a discesa
		  SQL = SQL & ", VariantiID=" & VariantiID 'elenco a discesa
		  SQL = SQL & ", MisureID=" & MisureID   'elenco a discesa
		  SQL = SQL & ", ColoriCartellaID=" & CartellaID
		  'If SchBundle = True Then
	  '		SQL = SQL & ", SchBundle='1'"
	  '	Else
	  '		SQL = SQL & ", SchBundle='0'"
	  '	End If
		  SQL = SQL & ", SchDataMod=Now()" 
		  SQL = SQL & " WHERE SchedaID=" & SchedaID
		  'Response.Write(SQL & " - riga 506<br>")
		  'Response.Write(" - riga 506<br>")
		  'Response.End	
		  rs.Open SQL, Connection
	  End If
	End If	'"modifica"
	
	'**** MAPPA
	If StoreOpzMappa=True  Then
		If ZonaCod<>"" Then
			MappaElencoID = clng(Left(ZonaCod,4))
			MappaAreaID = clng(right(ZonaCod,4))
		End If
		''*** MappaCoord - aggiungo un nuovo record/aggiorno  con mappacoordID e indirizzo ....
		SQL = "SELECT MappaCoord.MappaCoordID "
		SQL  = SQL & "FROM (MappaCoord LEFT JOIN tblrelazioni ON MappaCoord.MappaCoordID = tblrelazioni.MappaCoordID) "
		SQL  = SQL & " LEFT JOIN CatSchede ON tblrelazioni.SchedaID=CatSchede.SchedaID"
		SQL  = SQL & " WHERE CatSchede.SchedaID=" & SchedaID 
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		If rs.EOF Then
			azione = "inserisci"
			MappaCoordID=0
		Else
			azione = "modifica"
			MappaCoordID = rs("MappaCoordID")
		End If
		rs.close
		
		CoordTipo = DefinisciCoordTipo '''funzione definita in cnfStore 

		SQL = "SELECT * FROM MappaCoord"
		If azione= "modifica" Then
			SQL = SQL & " WHERE MappaCoordID=" & MappaCoordID
		End If	
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		If azione = "inserisci" Then
			rs.AddNew
			rs("ModuloID") = 2
		End If
		rs("MappaElencoID") = MappaElencoID
		rs("MappaAreaID") = FixNumInt(MappaAreaID,1)
		rs("CoordTipo") = CoordTipo
		If SchNome(LangPred)<>"" Then 	''Salvo il titolo gallery come Nome per il punto mappa
			rs("CoordNome") = left(SchNome(LangPred), 50)
		End If
		For i = 1 to 2	''LangMax
			If Eval("lang"&i)=True Then
				If SchDescr(i)<>"" Then 
					rs("CoordEti1_" & l(i)) = FixTestoEditor(Left(SchDescr(i), 150))
				Else
					rs("CoordEti1_" & l(i)) = ""
				End If
			End If
		Next
		If cap<>"" Then 
			rs("cap") = cap
		End If
		If citta<>"" Then 
			rs("citta") = citta
		Else
			rs("citta") = ""
		End If
		If indirizzo<>"" AND IsNull(indirizzo)=False Then 
			rs("indirizzo") = indirizzo
		Else
			rs("indirizzo") = ""
		End If
		If prov<>"" Then 
			rs("provincia") = prov
		Else
			rs("provincia") = ""
		End If
		If nazione<>"" Then 
			rs("nazione") = nazione
		End If
		rs.Update
		rs.close

		If MappaCoordID=0 Then	'azione=inserisci
		  SQL = "SELECT @@identity"
		  rs.Open SQL, Connection
		  MappaCoordID = rs(0)
		  rs.Close
		  'Response.Write(MappaCoordID & " **MappaCoordID<br>")
		End If
		
		AggiornaTblRelazioni 2, "SchedaID", "MappaCoordID"
	End If	 ''StoreOpzMappa

	'*** PRODOTTI	'''***ATTENZIONE! Un prodotto x scheda DEVE esserci sempre
	SQL = "SELECT Count(ProdottoID) AS conta FROM CatProdotti "
	SQL  = SQL & " WHERE SchedaID=" & SchedaID 
	rs.Open SQL, Connection
	conta = cint(rs("conta"))
	rs.close

	''' Aggiorno tabella Prodotti
	If conta = 0 Then 
		SQL = "SELECT ProdottoID, SchedaID, ProdCod, ProdPrezzo, ProdIVA, ProdSconto, ProdList, ProdGiacenzaVerifica"
		For i = 1 to LangMax
			If Eval("lang"&i)=True Then
				SQL  = SQL & ", ProdNome"& suffix(i)
			End If
		Next
		SQL  = SQL & " FROM CatProdotti"
		SQL  = SQL & " WHERE SchedaID=" & SchedaID & " AND ProdList=1"
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic	
		If rs.EOF Then
			rs.AddNew
			rs("SchedaID") = SchedaID
			rs("ProdList") = 1
		End If
		If len(SchCOD)>0 Then 
			rs("ProdCod") = ucase(SchCOD)
		End If
		For i=1 to LangMax
			If Eval("lang"&i)=True Then
				If SchNome(i)<>"" AND IsNull(SchNome(i))=False Then
					'rs("ProdNome" & suffix(i)) = left(FncDescrBreve(SchNome(i),3),20)
					rs("ProdNome" & suffix(i)) = left(SchNome(i),200)
				End If
			End If
		Next
		'If SchPrezzoVedi=True Then	'inserisco il prezzo da qui solo se scheda monoprodotto
			If Isnumeric(SchPrezzo) Then
				rs("ProdPrezzo") = SchPrezzo
			Else
				rs("ProdPrezzo") = 0
			End If
			rs("ProdIVA") = ZonaVAT
			If Isnumeric(SchSconto) Then
				rs("ProdSconto") = SchSconto
			Else
				rs("ProdSconto") = 0
			End If
		'End If
		If opzprodGiacenza=True Then
			rs("ProdGiacenzaVerifica") = "1"
		Else
			rs("ProdGiacenzaVerifica") = "0"
		End If
		rs.Update
		rs.close
	End if 	''**SchPrezzoVedi=True or azione="inserisci"
	
End If '***errore=0
'Response.Write(errore & " - riga 654<br>")
'''*** CategorieMultiple - solo MySQL (eliminato MSAccess - 2/6/2016)
'If errore=0 AND CnfStoreCategorieMulti = True Then	
If errore=0 Then	
	SQL = "DELETE" & strCanc & "  FROM CatSchedexCategoria WHERE SchedaID=" & SchedaID 
	For i=0 to TotRecord
		If arrRecord(1,i)<>0 Then
			SQL = SQL & " AND SubCatID<>" & arrRecord(1,i)
		Else
			SQL = SQL & " AND CategoriaID<>" & arrRecord(0,i)
		End If
	Next
	'Response.Write(SQL & "<br>")
	'Response.End
	Connection.Execute SQL
	CatList = 0
	For i = 0 to TotCategoria
		CatList = CatList + 1
		For i_record= 0 to TotRecord		'seleziono  CategoriaID/SubcatID
		'Response.Write(arrcategoria(i) & "//" & arrRecord(2,i_record)  & "- 658<br>")
			If Trim(arrcategoria(i))=arrRecord(2,i_record) Then
				CategoriaID = arrRecord(0,i_record)
				SubcatID = 0
				Exit For
			End If
			'Response.Write(arrcategoria(i) & "//" & arrRecord(3,i_record)  & " - 664<br>")
			If Trim(arrcategoria(i))=arrRecord(3,i_record) Then
				CategoriaID = arrRecord(0,i_record)
				SubcatID = arrRecord(1,i_record)
				Exit For
			End If
		Next
		'ATTENZIONE!! Non posso cancellare le categorie esistenti altrimenti per il list attribuit0 - Silvia 25/11/2016
		SQL = "INSERT IGNORE INTO CatSchedexCategoria (CategoriaID, SubCatID, SchedaID) VALUES"
		SQL = SQL & "(" & CategoriaID &", " & SubcatID & ", "& SchedaID & ")"
		Connection.Execute SQL
		'Response.Write(SQl & " - riga 689<br>" )
	Next

	'***Modelli
	If opzModelli = True Then
		If strModelloID<>"" Then
		  arrModelliSel = split(strModelloID,",")
		  SQL = "DELETE * FROM catschedexmodelli WHERE SchedaID=" & SchedaID & " AND ModelloID not IN (" & strModelloID & ")"
		  
		  Connection.Execute SQL

		  For i=0 to UBOUND(arrModelliSel)
			SQL = "INSERT INTO catschedexmodelli (ModelloID, SchedaID, list) VALUES"
			SQL = SQL & "(" & arrModelliSel(i) &", " & SchedaID & ","& i + 1 &") ON DUPLICATE KEY UPDATE list=" & i + 1
			'Response.Write(SQL)
	  	    'Response.End
			Connection.Execute SQL
		  Next
		Else
			SQL = "DELETE FROM catschedexmodelli WHERE SchedaID=" & SchedaID 
			Connection.Execute SQL
		End If
	End If
End If
'Response.Write("663<br>")
'Response.End

'*** FILTRI MULTIPLI (attivare quando serve)
If TipoUtente=999 Then
	Dim arrFiltri, i_filtri, strSQL
	cong = ","
	If Schtxt(1)<>"" Then 
		arrFiltri = split(Schtxt(1),",")
		SQL = "INSERT IGNORE INTO `variantirelaz`(`VariantiID`, `RelazID`, `ModuloID`) VALUES "
		For i_filtri=0 to UBOUND(arrFiltri)
			If i_filtri=UBOUND(arrFiltri) Then cong = ""
			strSQL = strSQL & "("& Trim(arrFiltri(i_filtri)) &","& SchedaID &","& ModuloID &")" & cong 
		Next
		strSQL = SQL & strSQL
		'Response.Write strSQL
		'Response.End
		Connection.Execute strSQL

		SQL = "DELETE FROM variantirelaz WHERE ModuloID="& ModuloID & " AND RelazID="& SchedaID & " AND VariantiID NOT IN ("& Schtxt(1) &")"
		Connection.Execute SQL
	Else
		SQL = "DELETE FROM variantirelaz WHERE ModuloID="& ModuloID & " AND RelazID="& SchedaID
		Connection.Execute SQL
	End If
End If

'****Accessori
If opzSchedeAccessori = True Then 
	If SchAccessori<>"" Then
		SQL = "DELETE FROM catschederelaz WHERE Tipo='2' AND SchedaID=" & SchedaID & " AND RelazID NOT IN (" & replace(SchAccessori,"|",",") & "0)"
		'Response.Write SQL
		'Response.End
		Connection.Execute SQL
		List = 0
		For i=0 to TotAccessori-1 'elimino ultimo campo vuoto
		List = i + 1
		SQL = "INSERT IGNORE INTO catschederelaz (RelazID, Tipo, SchedaID, List) VALUES"
		SQL = SQL & "(" & arrAccessori(i)& ",'2'," & SchedaID & ", " & List& ")"
		'Response.Write(SQL & "<br>")
		' Response.End
		Connection.Execute SQL
		Next
	Else
		SQL = "DELETE FROM catschederelaz WHERE Tipo='2' AND SchedaID=" & SchedaID 
		Connection.Execute SQL
	End If
End If

''*** Tabelle correlate
If SchNewsIDVedi=True AND errore=0 AND PageID>0 Then AggiornaTblRelazioni 2, "SchedaID", "PageID"

If CnfStoreCategorieParamOpz = True AND errore=0 Then
	'****Configuratore: Parametri opzionali
	SQL = "SELECT * FROM CatSchedexParametriOpz"
	SQL = SQL & " WHERE SchedaID=" & SchedaID
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	If rs.EOF Then
		rs.AddNew
		rs("SchedaID") = SchedaID
	End If
	For i= 0 To 9
		If request("Param" & i)="1" Then
			Valcampo = "1"
		Else
			Valcampo = "0"
		End If
		rs("Param"&i)= Valcampo
	Next
	rs.Update
	rs.Close
End If

If bolDuplicaScheda = True Then 
%>
<!--#include virtual="/easyStore/inc/SchedaDuplicaAgg_inc.asp"-->
<%
End If

Set rs = Nothing
ConnectionChiudi()

If errore=0 Then
	Response.Cookies("store")("CategoriaCOD") = CategoriaCOD
	Response.Cookies("store")("VariantiID") = VariantiID
	If TipoUtente>=Redazione Then Response.Cookies("store")("PortaleID") = PortaleID
	If request("back")="pub" Then
		Response.Redirect "/easyStore/SchedeVedi.asp?VediAdmin=1&SchedaID=" & SchedaID
	Else
		Response.Redirect BackPage & "save=1&SchedaID=" & SchedaID
	End If
End If '***errore=0
%>
              <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
