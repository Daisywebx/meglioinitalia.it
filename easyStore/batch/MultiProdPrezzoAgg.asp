<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim RadioVariazPrezzo, VariazPrezzo
Dim prezzo, sconto
Dim ProdListino(3) 
Dim SchDescr_it, SchDescr_en, SchDescr_de
Dim SchNomeAggiungi
Dim SQL, SQLSeleziona
Dim SQLUpd, SqlVariazPrezzo
Dim esito
Dim AggiornaFSped, FSped
Dim ProdDisponibilita2, AggiornaProdDisponibilita
Dim ProdGiacenza
Dim VariazSconto, RadioVariazSconto
Dim MisuraVariazPrezzo
Dim RadioSelEvid1, RadioSelEvid2
Dim cong
Dim strCategoria
Dim arrCategoriaSel, CategoriaCODsel
Dim i
Dim bolUpd

esito = 0
bolUpd = 0
cong = " WHERE "
CategoriaCOD = Request("CategoriaCOD")
VariantiID = Request("VariantiID")
If VariantiID="" OR IsNull(VariantiID) Then VariantiID="0"
prezzo = Trim(Request("prezzo"))
sconto = Trim(Request("sconto"))
RadioVariazPrezzo = Trim(Request("RadioVariazPrezzo"))
RadioVariazSconto = Trim(Request("RadioVariazSconto"))
VariazPrezzo = Trim(Request("VariazPrezzo"))
VariazSconto = Trim(Request("VariazSconto"))
SchDescr_it = Fixtesto(Request("SchDescr_it"))
'SchDescr_en = Fixtesto(request("SchDescr_en"))
'SchDescr_de = Fixtesto(request("SchDescr_de"))
SchNomeAggiungi = Fixtesto(Request("SchNomeAggiungi"))
If opzProdSpecificaPeso = 2 Then
	FSped = Trim(Request("ProdFSpedMulti"))
Else
	FSped = Trim(Request("FSped"))
End If
AggiornaFSped = Request("AggiornaFSped")
ProdDisponibilita2 = Request("ProdDisponibilitaMulti")
ProdGiacenza = FixNumInt(Request("ProdGiacenzaMulti"),0)
AggiornaProdDisponibilita = Request("AggiornaProdDisponibilita")
MisuraVariazPrezzo = Request("MisuraVariazPrezzo")
RadioSelEvid1 = Request("RadioSelEvid1")
If IsNull(RadioSelEvid1) Then RadioSelEvid1 = ""
RadioSelEvid2 = Request("RadioSelEvid2")
If IsNull(RadioSelEvid2) Then RadioSelEvid2 = ""
For i=1 to 3
	ProdListino(i) = Trim(Request("ProdListino" & i)) 
Next

If IsNull(CategoriaCOD) Then CategoriaCOD = "0"	'elimino il caso null
If CategoriaCOD<>"0" Then
	If Instr(CategoriaCOD,",")>0 Then			'selezione multipla di categorie
		strCategoria = CategoriaCOD
		CategoriaCOD = "0"
	End If	
End If

'*** Verifica dati
BackPage = "MultiProdPrezzoMod.asp"
If request.Form="" Then
	errorform "Nessun campo selezionato", BackPage
End If

'If (CategoriaCOD="0" OR IsNull(CategoriaCOD)) AND (VariantiID="0") AND RadioSelEvid1="" AND RadioSelEvid2="" Then
'	'errorform "<strong>Non è stata selezionata la Categoria o " & EtiVariante & "</strong>", BackPage
'	errorform "<strong>ATTENZIONE! </strong> Non è stata inserito nessun <strong>Criterio di selezione</strong>", BackPage
'End If

'If (CategoriaCOD="" OR IsNull(CategoriaCOD)) AND (VariantiID="0") AND RadioSelEvid1="" AND RadioSelEvid2="" Then
'	'errorform "<strong>Non è stata selezionata la Categoria o " & EtiVariante & "</strong>", BackPage
'	errorform "<strong>ATTENZIONE! </strong> Non è stata inserito nessun <strong>Criterio di selezione</strong>", BackPage
'End If


If request("selPrezzo")="1" AND(IsNumeric(prezzo)=False) Then
	errorform "Il prezzo inserito non è corretto", BackPage
End If

If request("selSconto")="1" AND(IsNumeric(sconto)=False) Then
	errorform "Lo sconto inserito non è corretto", BackPage
End If

If request("selvariazPrezzo")="1" AND(IsNumeric(VariazPrezzo)=False) Then
	errorform "La variazione di prezzo inserita non è completa", BackPage
End If

If request("selvariazSconto")="1" AND(IsNumeric(VariazSconto)=False) Then
	errorform "La variazione di sconto inserita non è completa", BackPage
End If


If request("selSchNomeAggiungi")="1" AND SchNomeAggiungi="" Then
	errorform "Non è stato inserito il testo da aggiungere", BackPage
End If

If request("selSchDescr_it")="1" AND SchDescr_it="" Then
	errorform "Non è stata inserita la descrizione in Italiano", BackPage
End If

'If request("selSchDescr_en")="1" AND SchDescr_en="" Then
'	errorform "Non è stata inserita la descrizione in Inglese", BackPage
'End If
'
'If request("selSchDescr_de")="1" AND SchDescr_de="" Then
'	errorform "Non è stata inserita la descrizione in Tedesco", BackPage
'End If

'*** Pulizia valori
If VariazPrezzo<>"" Then
	VariazPrezzo = replace(VariazPrezzo,",",".")
	
	If MisuraVariazPrezzo = "assoluta" Then
		If RadioVariazPrezzo="aumenta" Then
			SqlVariazPrezzo = "+" & VariazPrezzo
		Else
			SqlVariazPrezzo = "-" & VariazPrezzo
		End If
		SqlVariazPrezzo =  "(ProdPrezzo"& SqlVariazPrezzo & ")"
	Else ''' percentuale
		If RadioVariazPrezzo="aumenta" Then
			VariazPrezzo = 100+cint(VariazPrezzo)
		Else
			VariazPrezzo = 100-cint(VariazPrezzo)
		End If
		SqlVariazPrezzo =  "((ProdPrezzo*"& VariazPrezzo & ")/100)"
	End If	''MisuraVariazPrezzo 
End If	''VariazPrezzo

If prezzo<>"" Then
	prezzo = replace(prezzo,",",".")
End If

If sconto<>"" Then
	sconto = replace(sconto,",",".")
End If

If errore=0 Then
	ConnectionApri()
	'''SQL di partenza
	SQLUpd = "UPDATE (CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID"
	
	'''compongo il sql di selezione 
	If CategoriaCOD<>"0" AND Not IsNull(CategoriaCOD)  Then
		SQLSeleziona = SQLSeleziona & cong & " Categoria.CategoriaCOD='" & CategoriaCOD & "'"
		cong = " AND "
	End If	
	If strCategoria<>"" Then			'selezione multipla di categoria
		arrCategoriaSel = split(strCategoria,",",-1,1)	
		cong = cong & "("
		For each CategoriaCODsel in arrCategoriaSel
			SQLSeleziona = SQLSeleziona & cong & "Categoria.CategoriaCOD='" & Trim(CategoriaCODsel) & "'"
			cong = " OR "
		Next
		SQLSeleziona = SQLSeleziona & ")"
		cong = " AND "
	End If

	If VariantiID<>"0"  Then
	   SQLSeleziona = SQLSeleziona & cong & " CatSchede.VariantiID=" & VariantiID 
	   cong = " AND "
	End If
	If Evid1Max>0 AND RadioSelEvid1<>"" Then
	   SQLSeleziona = SQLSeleziona & cong & " CatSchede.SchEvid=" & RadioSelEvid1 
	   cong = " AND "
	End If
	If Evid2Max>0 AND RadioSelEvid2<>"" Then
	   SQLSeleziona = SQLSeleziona & cong & " CatSchede.SchEvid=" & RadioSelEvid2 
	   cong = " AND "
	End If
	''vecchi impostazione
'	SQL = SQL & " WHERE CatSchede.CategoriaCOD='" & CategoriaCOD & "'"
'	If VariantiID<>"0" Then
'	  SQL = SQL & " AND CatSchede.VariantiID=" & VariantiID 
'	End If

	If Request("selSchNomeAggiungi")="1" AND SchNomeAggiungi<>"" Then
	 ' If BaseDatiSito = "MySql" Then
		  SQL = SQLUpd & " SET SchNome_it=CONCAT_WS(' ', SchNome_it, '"& SchNomeAggiungi &"')"
	     'SQL = SQL & ", SchNome_en=CONCAT_WS(' ', SchNome_en, '"& SchNomeAggiungi &"')"
	     'SQL = SQL & ", SchNome_de=CONCAT_WS(' ', SchNome_de, '"& SchNomeAggiungi &"')"
		  SQL = SQL & ", ProdNome_it=CONCAT_WS(' ', ProdNome_it, '"& SchNomeAggiungi &"')"
		 'SQL = SQL & ", ProdNome_en=CONCAT_WS(' ', ProdNome_en, '"& SchNomeAggiungi &"')"
		 'SQL = SQL & ", ProdNome_de=CONCAT_WS(' ', ProdNome_de, '"& SchNomeAggiungi &"')"
	 ' Else
	      'SQL = SQL & " SET SchNome1=('eval(SchNome1) " & SchNomeAggiungi &"')"
		  'SQL = SQL & ", ProdNome1=('eval(ProdNome1) "& SchNomeAggiungi &"')"
	 ' End If	''BaseDatiSito
	  SQL = SQL & SQLSeleziona
	  'If TipoUtente=100 Then 
		 ' Response.Write(SQL & "--selSchNomeAggiungi<br />")
		 ' Response.End
	  ' End If
	  Connection.Execute SQL
	  esito = 1
	End If

	If Request("selSchDescr_it")="1" AND SchDescr_it<>"" Then
	  SQL = "UPDATE CatSchede SET SchDescr_it='"& SchDescr_it &"'"
	  SQL = SQL & SQLSeleziona
	  'If TipoUtente=100 Then Response.Write(SQL & "--selSchDescr_it<br />")
	  Connection.Execute SQL
	  esito = 1
	End If

	If Request("selPrezzo")="1" AND IsNumeric(prezzo) Then
	  SQL = SQLUpd & " SET CatProdotti.ProdPrezzo = "& prezzo 
	  SQL = SQL & SQLSeleziona
	  Connection.Execute SQL
	  esito = 1
	  bolUpd = 1
	End If
	
	If Request("selVariazPrezzo")="1" AND IsNumeric(VariazPrezzo) Then
	  SQL = SQLUpd & " SET CatProdotti.ProdPrezzo=" & SqlVariazPrezzo
	  SQL = SQL & SQLSeleziona
	  'Response.Write(SQL)
	  'Response.End
	   Connection.Execute SQL
	  esito = 1
	  bolUpd = 1
	End If
	
	For i= 1 to 3
	  If Request("selListino"&i)="1" Then
		SQL = SQLUpd & " SET CatProdotti.ProdListino1=" & FixDecimal4DB(ProdListino(i),-1)
		SQL = SQL & SQLSeleziona
		'Response.Write(SQL)
		'Response.End
		Connection.Execute SQL
		esito = 1
		bolUpd = 1
	  End If


	Next

	If Request("selVariazSconto")="1" AND IsNumeric(VariazSconto) Then
	  If RadioVariazSconto="aumenta" Then
	  	 SQL = SQLUpd & " SET CatProdotti.ProdSconto=(ProdSconto+"& VariazSconto & ")" 
	  Else
	  	 SQL = SQLUpd & " SET CatProdotti.ProdSconto=(ProdSconto-"& VariazSconto & ")" 
	  End If
	  SQL = SQL & SQLSeleziona
	  'If TipoUtente=100 Then Response.Write(SQL & "--selVariazPrezzo<br />")
	  Connection.Execute SQL
	  esito = 1
	  bolUpd = 1
	End If

	If Request("selSconto")="1" AND IsNumeric(sconto) Then
	  SQL = SQLUpd & " SET CatProdotti.ProdSconto = "& sconto 
	  SQL = SQL & SQLSeleziona
	  'If TipoUtente=100 Then Response.Write(SQL & "--selSconto<br />")
	  Connection.Execute SQL
	  esito = 1
	  bolUpd = 1
	End If
	
	If Request("selPeso")="1" AND IsNumeric(FSped) Then
	  SQL = SQLUpd & " SET CatProdotti.ProdFSped="& FSped 
	  SQL = SQL & SQLSeleziona
	  If AggiornaFSped="pesominore" Then
	  	  SQL = SQL & " AND ProdFSped<" & FSped 
	  End If
	  If AggiornaFSped="peso0" Then
	  	  SQL = SQL & " AND ProdFSped=0"
	  End If
	 'If TipoUtente=100 Then Response.Write(SQL & "--selPeso<br />")
	  Connection.Execute SQL
	  esito = 1
	End If
	
	If Request("selDisponibilita")="1" AND IsNumeric(ProdDisponibilita2) Then
	  SQL = SQLUpd & " SET CatProdotti.ProdDisponibilita="& ProdDisponibilita2 
	  SQL = SQL & SQLSeleziona 
	  SQL = SQL & " AND ProdDisponibilita<>" & ProdDisponibilita2 
	  If AggiornaProdDisponibilita="nodisp" Then
	  	 SQL = SQL & " AND IsNull(ProdDisponibilita)"
	  End If
	  If BaseDatiSito = "MySql" Then
		 Connection.Execute SQL
	  Else
	  	 Connection.Execute SQL
	  End If
	  esito = 1
	  bolUpd = 1
	End If	
	
	If Request("selGiacenza")="1" AND IsNumeric(ProdGiacenza) Then
	  SQL = SQLUpd & " SET CatProdotti.ProdGiacenza="& ProdGiacenza
	  SQL = SQL & SQLSeleziona 
	  If request("AggiornaProdGiacenza")="zero" Then
	  	 SQL = SQL & " AND ProdGiacenza=0"
	  End If
	  Connection.Execute SQL
	  esito = 1
	  bolUpd = 1
	End If	
End If 
ConnectionChiudi()


If esito = 1 AND bolUpd = 1 Then Server.Execute "/easyStore/batch/batch_AggiornaCatschedeDatiProdotti.asp"

If errore=0 Then Response.Redirect BackPage & "?esito=" & esito
%> 

