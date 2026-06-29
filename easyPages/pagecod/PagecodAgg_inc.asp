<%
'****Aggiornamento per MySQL Silvia 09-08-2016
'*** SQL per test: SELECT `PageID`, `PageCod`, `Titolo_it`, `MenuPos`, `MenuLiv`, `MenuParent`, `MenuParent2`, `MenuList` FROM `Pages` WHERE `PageID`>93  Order BY PageCod
'******************
Dim SQL2, CategoriaCODParent
'****** Modifico il codice originale (PageCod) della pagina
Set RStmp = Server.CreateObject("ADODB.Recordset")

'*** Raccolgo info pagina parent (destinazione)
If Cod1new<>"" OR Cod2new<>"" Then
	SQLtmp = "SELECT PageID, MenuPos, MenuParent, Categoria.Categoria"& extDB & " FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
	SQLtmp = SQLtmp & " WHERE Categoria.Categoria"& extDB &"='"& CategoriaCOD &"'"
	If Cod2new<>"" Then
		SQLtmp = SQLtmp & " AND PageCod='" & left(Cod2new, 6) & "000'"
	Else
		SQLtmp = SQLtmp & " AND PageCod='" & left(Cod1new, 3) & "000000'"
	End If
	RStmp.Open SQLtmp, Connection
	If RStmp.EOF Then
		errorform "Errore di sistema - Pagina non trovata", backpage
	Else
		If Cod2new<>"" Then
			MenuParent = RStmp("MenuParent")
			MenuParent2 = RStmp("PageID")
		Else
			MenuParent = RStmp("PageID")
			MenuParent2 = 0		'Pagina Parent di Liv1
		End If
		CategoriaCODParent = RStmp("Categoria"& extDB)
		MenuPos = RStmp("MenuPos") 
	End If
	RStmp.close
End If
Response.Write("<hr>Info pagina parent***** riga 34<br>")
Response.Write(SQLtmp & " SQLtmp (se pagina diventa subordinata)<br />")
Response.Write(MenuParent & " - MenuParent<br>")
Response.Write(MenuParent2 & " - MenuParent2<br>")

'*** Creo il codice per liv1 - solo se promosso a LIV1 o se cambia menu
If (AlzaLiv1=True OR CambiaMenuPos=True) Then
	SQLtmp = "SELECT MAX(PageCod) AS list1 FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
	SQLtmp = SQLtmp & " WHERE Categoria.Categoria"& extDB &"='"& CategoriaCOD &"'"
	SQLtmp = SQLtmp & " AND left(PageCod,1)='" & Menupos & "'"
	SQLtmp = SQLtmp & " AND Right(PageCod,6)='000000'"
	Response.Write("Determino dati nuova posizione:<br>")
	Response.Write(SQLtmp & " - 40<br /><br>")
	'Response.End
	RStmp.Open SQLtmp, Connection, adOpenStatic, adLockReadOnly 
	If RStmp.EOF Then
		list1 = 0
	Else
		list1 = MID(RStmp("list1"),2,2) 'considero solo ultime 2, la prima cifra è MenuPos
		If IsNull(list1) OR list1="" Then list1=0
	End If
	list1 = list1 + 1
	RStmp.Close
	
	'*** da verificare tutta procedura di attribuzione PageCod
	'*** Silvia 2018-02-08
	If CategoriaCOD<>CategoriaCODNavPred Then MenuPos = "0"		
'	If CategoriaCOD<>CategoriaCODNavPred Then
'		PageCod = "000000000"
'		cod1 = "000"
'	Else
		If len(list1)=1 Then list1="0" & list1
		cod1 = MenuPos & list1
		PageCod = cod1 & "000000"
'	End If
	Response.Write(PageCod & " - 66 Nuovo PageCod<br /><br>")
	
	''***ricodifico i livelli sottostanti alla pagina aggiornata 
	If Right(PageCodOLD, 3)="000" Then 'escludo liv3 - non ha sottopagine
		SQLtmp = "SELECT PageID, PageCod FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
		SQLtmp = SQLtmp & " WHERE MenuParent=" & PageID & " OR MenuParent2=" & PageID
		SQLtmp = SQLtmp & " ORDER BY PageCod"
		Response.Write("Rilevo subordinate da aggornare<br />")
		Response.Write(SQLtmp & " - 68<br />")
		RStmp.Open SQLtmp, Connection, adOpenKeyset, adLockOptimistic 
		Do While Not RStmp.EOF
			SQL2 = "UPDATE Pages SET "
			If Right(PageCodOLD,6)="000000" Then 'liv1 spostato: aggiorno liv2 e 3 sottostanti
				'cambio cod1 e mantengo il resto immutato	
				SQL2 = SQL2 & "PageCod='" & CampiFixed(cod1,3,"C") & Right(RStmp("PageCod"),6)&"'"	
			Else	'liv2 promosso: aggiorno liv3 a liv2
				SQL2 = SQL2 & "PageCod='" &  CampiFixed(cod1,3,"C") & Right(RStmp("PageCod"),3) & "000'"
			End If
			'*** Aggiorno MenuParent solo con spostamenti gerarchici
			If AlzaLiv1=True Then
			  SQL2 = SQL2 & ", MenuParent=" & PageID
			  SQL2 = SQL2 & ", MenuParent2=0"
			End If
			SQL2 = SQL2 & ", MenuPos='" &  MenuPos& "'"
			'RStmp("MenuPos") = MenuPos
			SQL2 = SQL2 & " WHERE PageID=" & RStmp("PageID")
			If test=0 Then 'RStmp.Update
				Connection.Execute SQL2
			Else
				Response.Write(SQL2 & " - 88 <br>")
			End If
			RStmp.MoveNext
		Loop
		RStmp. close
	End If 'escludo liv3

	MenuLiv = 1
	MenuList = list1
End If	'alzaliv1=True OR liv=1
	
'*** passa a liv2 (da liv1, liv2 o da liv3)
If Cod1new<>"" Then
	'*** conto le pagine presenti nella destinazione
	SQLtmp = "SELECT MAX(PageCod) AS list2 FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
	SQLtmp = SQLtmp & " WHERE Categoria.CategoriaCOD='"& CategoriaCOD &"'"
	SQLtmp = SQLtmp & " AND left(PageCod,3)='"& Cod1new &"'"
	'escludo liv1 
	SQLtmp = SQLtmp & " AND Mid(PageCod,4,3)<>'000'"
	'escludo liv3
	SQLtmp = SQLtmp & " AND right(PageCod,3)='000'"
	Response.Write("Conto le pagine presenti nella destinazione<br>")
	Response.Write(SQLtmp & " - 120<br />")
	RStmp.Open SQLtmp, Connection, adOpenStatic, adLockReadOnly 
	'*** creo cod2
	If RStmp.EOF Then
		list2 = 1
	Else
		RStmp.MoveLast
		list2 = mid(RStmp("list2"),4,3)
		If list2="" OR IsNull(list2) Then list2=0
		list2 = cint(list2) + 1
	End If
	RStmp.Close
	liv = 2
	cod1 = Cod1new
	cod2 = CampiFixed(list2,3,"C")
	PageCod = cod1 & cod2 & "000"		'nuovo codice della pagina scelta
	Response.Write(PageCod & " - PageCod******<br>")
	'Response.Write(PageCod & " - 93<br />")
	'*** se arrivo da liv 1: abbasso dipendenti da liv2 a liv3 e ricodifico tutto liv3;
	'*** se arrivo da liv 2: rinomino liv3 (spostamento)
	'*** se arrivo da liv 3: no altri passaggi (non ci sono pagine subordinate)
	If Right(PageCodOLD,3)="000"  Then 'escludo il liv 3, non serve ricodifica delle sottostanti
		SQLtmp = "SELECT PageID, PageCod, MenuPos, MenuLiv, MenuList FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
		SQLtmp = SQLtmp & " WHERE MenuParent=" & PageID	& " OR MenuParent2=" & PageID
		SQLtmp = SQLtmp & " ORDER BY PageCod"
		Response.Write(SQLtmp & " - 145<br />")
		'Response.End
		RStmp.Open SQLtmp, Connection
		If Not RStmp.EOF Then 
		  List3 = 0
		  Do While Not RStmp.EOF
			  List3 = List3 + 1
			  SQL2 = "UPDATE Pages SET MenuPos='" & left(cod1,1) &"'"
			  SQL2 = SQL2 & ", PageCod='" & cod1 & cod2 & CampiFixed(list3,3,"C") &"'" 
			  If Right(PageCod,6)="000000" Then
			  	SQL2 = SQL2 & ", MenuParent=" & PageID
			  	SQL2 = SQL2 & ", MenuParent2=0"
			  Else
			  	SQL2 = SQL2 & ", MenuParent=" & MenuParent
			  	SQL2 = SQL2 & ", MenuParent2=" & PageID
			  End IF
			  SQL2 = SQL2 & ", MenuLiv=3"
			  SQL2 = SQL2 & ", MenuList='" &  List3 &"'"
			  SQL2 = SQL2 & " WHERE PageID=" & RStmp("PageID")
			  Response.Write("**Aggiorno subordinate<br>")
			  Response.Write(SQL2 & " 161<br>")
			  'Response.End
			  If test=0 Then Connection.Execute SQL2
			  RStmp.MoveNext
		  Loop
		End If
		RStmp. close
	End If
	MenuLiv = 2
	MenuList = list2
End If
	
'*** passa a liv3 
If Cod2new<>"" Then
	SQLtmp = "SELECT MAX(PageCod) AS list3 FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
	SQLtmp = SQLtmp & " WHERE Categoria.Categoria"& extDB &"='"& CategoriaCOD &"'"
	'seleziono liv3 per il conteggio
	SQLtmp = SQLtmp & " AND LEFT(PageCod,6)='"& Cod2new &"' AND Right(PageCod,3)<>'000'"
	Response.Write(PageCod & " - 141<br />")
	RStmp.Open SQLtmp, Connection, adOpenStatic, adLockReadOnly  
	If RStmp.EOF Then
		list3 = 1
	Else
		list3 = right(RStmp("list3"),3)
		If list3 = "" OR IsNull(list3) Then list3=0
		list3 = Cint(list3) + 1
	End If
	RStmp.Close
	liv = 3
	PageCod = Cod2new & CampiFixed(list3,3,"C")
	
	'*** abbasso ex dipendenti a liv3 (stesso livello ex parent)
	If Right(PageCodOLD,3)="000" Then   'solo liv1 e liv2 : ex liv3 non ha dipendenti
		SQLtmp = "SELECT PageID FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
		SQLtmp = SQLtmp & " WHERE Categoria.Categoria"& extdb&"='"& CategoriaCODold &"'"
		If Right(PageCodOLD,6)="000000" Then ' ex liv1
			SQLtmp = SQLtmp & " AND Left(PageCod, 3)='"& Left(PageCodOLD, 3) & "'"
		Else ' ex liv2
			SQLtmp = SQLtmp & "  AND Left(PageCod, 6)='"& Left(PageCodOLD, 6) & "'"
			SQLtmp = SQLtmp & " AND Right(PageCod,3)<>'000'"
		End If
		SQLtmp = SQLtmp & " ORDER BY PageCod"
		Response.Write(PageCod & " - 189<br />")
		Response.Write(SQLtmp & " - 190<br />")
		RStmp.Open SQLtmp, Connection, adOpenKeyset, adLockOptimistic 
		list3 = 0
		Do While Not RStmp.EOF
			list3 = list3 + 1
			SQL2 = "UPDATE Pages SET PageCod='"& Cod2new & CampiFixed(list3,3,"C")& "'"
			SQL2 = SQL2 & ", MenuParent=" & MenuParent
			SQL2 = SQL2 & ", MenuParent2=" & MenuParent2
			SQL2 = SQL2  & ", MenuPos='" & left(Cod2new,1) & "'"
			SQL2 = SQL2  & ", MenuLiv=3, MenuList=" & list3
			SQL2 = SQL2  & " WHERE PageID=" & RStmp("PageID")
			Response.Write(SQL2 & " - 205<br />")
			If test=0 Then Connection.Execute SQL2
			RStmp.MoveNext
		Loop
		RStmp.Close
	End If
	MenuLiv = 3
	MenuList = list3
End If

'*** aggiorno CategoriaCOD subordinate
If CategoriaCODold<>CategoriaCOD Then		'AND liv<3 
  SQLtmp = "SELECT CategoriaID FROM Categoria WHERE CategoriaCOD='" & CategoriaCOD & "'"
  RStmp.Open SQLtmp, Connection
  If Not RStmp.EOF Then
	  CategoriaID = RStmp("CategoriaID")
  End If
  RStmp.close
  
  SQL = "UPDATE Pages SET CategoriaID="& CategoriaID &" WHERE MenuParent="& PageID&" OR MenuParent2="& PageID 
  Response.write SQL & " CategoriaCODold*******239<br />"
  If test=0 Then Connection.Execute SQL
End If
Set RStmp = Nothing

If test=1 Then 
	Response.Write("TEST ATTIVO - stop riga 282 NewscodeAgg_inc.asp")
	'Response.End
End If
%>