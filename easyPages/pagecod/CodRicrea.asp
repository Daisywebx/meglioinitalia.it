<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
'***REV Silvia 2020-06-19
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
'Questa pagina ricrea alcuni campi base di ordinamento, selezione e gerarchia in caso di importazioni o errori. E' utile soprattutto per la manutenzione dei menu.

'on error resume next
Const test = 0

SUB CodRicrea_liv2(nPageID, strCOD1, CatID)
  Dim strSQL, SQL, rs
  Dim arrRecord,totRecord
  Dim i
   
  SQL = "SELECT PageID FROM Pages WHERE MenuParent="& nPageID &" AND MenuParent2=0 ORDER BY PageCod, menulist"
  Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
  If not rs.Eof Then
	  arrRecord = rs.GetRows()
	  totRecord = ubound(arrRecord, 2)
  Else
	  totRecord = -1
  End If	
  rs.close
  Set rs = Nothing
  list2 = 0
  list3 = 0
  cod1 = strCOD1
  For i = 0 to totRecord
	Liv = 2
	list2 = list2 +1 
	If list2>999 Then list2 = 999
	cod2 = CampiFixed(list2,3,"C")
	PageCod = ScriviCod
	SQL = "UPDATE Pages SET PageCod='" & PageCod & "', MenuPos='" & left(cod1,1) & "', MenuLiv=2, MenuList="& list2 &", MenuParent="& nPageID &", MenuParent2=0, ContaSub=" & FncContaSubID( arrRecord(0,i)) & ", CategoriaID="& CatID &" WHERE PageID=" & arrRecord(0,i)
	If test=0 Then 
		Connection.Execute SQL
	Else
		Response.Write SQL & "<br />" 
	End If
	CodRicrea_liv3 nPageID, arrRecord(0,i), left(PageCod,6), CatID
  Next
END SUB 

SUB CodRicrea_liv3(MenuParent, MenuParent2, strCOD2, CatID)
  Dim strSQL, SQL, rs
  Dim arrRecord,totRecord
  Dim i
   
  SQL = "SELECT PageID FROM Pages WHERE MenuParent="& MenuParent &" AND MenuParent2="& MenuParent2 &" ORDER BY PageCod, menulist"
  Set rs = Server.CreateObject("ADODB.Recordset")
  If test=1 Then Response.Write(SQL & " --54<br>")
  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
  If not rs.Eof Then
	  arrRecord = rs.GetRows()
	  totRecord = ubound(arrRecord, 2)
  Else
	  totRecord = -1
  End If	
  rs.close
  Set rs = Nothing
  list3 = 0
  cod1 = left(strCOD2,3)
  cod2 = right(strCOD2,3)
  For i = 0 to totRecord
	Liv = 3
	list3 = list3 +1
	If list3>999 Then list3 = 999
	cod3 = CampiFixed(list3,3,"C")
	PageCod = ScriviCod
	SQL = "UPDATE Pages SET PageCod='" & PageCod & "', MenuPos='" & left(cod1,1) & "', MenuLiv=3, MenuList="& list3 &", MenuParent="& MenuParent &", MenuParent2="& MenuParent2 &", ContaSub=0, CategoriaID="& CatID &" WHERE PageID=" & arrRecord(0,i)
	If test=0 Then 
		Connection.Execute SQL
	Else
		Response.Write SQL & "<br />" 
	End If
  Next
END SUB 

		
Dim arrRecord, TotRecord
Dim list1, list2, list3
Dim SQL, rs
Dim strSQL, SelectSQL
Dim vedicod
Dim MenuPos
Dim ParentPage, ParentPage2
Dim MenuList
Dim Paramback
Dim i
Dim RedirPage

vedicod = Fixtesto(Request("vedicod"))
CategoriaCOD = Fixtesto(Request("CategoriaCOD"))
MenuPos = Fixtesto(Request("MenuPos"))
ParamBack = Request.QueryString
RedirPage = request("back")

If IsNull(RedirPage) Then RedirPage = ""

'*** Filtro
SelectSQL = " WHERE ModuloID=1 AND MenuLiv=1"
If CategoriaCOD="" OR IsNull(CategoriaCOD) Then 
	SelectSQL = SelectSQL & " AND Pages.CategoriaID=" & CategoriaIDNavPred 
Else
	SelectSQL = SelectSQL & " AND Categoria.CategoriaCOD='"& CategoriaCOD &"'"	
End If
If MenuPos<>"" Then SelectSQL = SelectSQL & " AND (MenuPos='"& MenuPos &"' OR LEFT(PageCod,1)='" & MenuPos & "')"
If vedicod<>"" Then	SelectSQL = SelectSQL & " AND left(PageCod,3)='" & vedicod & "'"		'solo quando viene eseguito da DatiAgg.asp o simile

ConnectionApri()
clonaPages()		'crea copia di backup di pages
Set rs = Server.CreateObject("ADODB.Recordset")

'*** Seleziono tutte le pagine della categoria selezionata
SQL = "SELECT PageID, PageCod, MenuPos, MenuList, Pages.CategoriaID from Pages LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID"
SQL = SQL & SelectSQL
SQL = SQL & " ORDER BY PageCod, MenuList"
If test=1 Then Response.Write SQL & " -- 120<br />"
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then
	arrRecord = rs.GetRows()
	TotRecord = UBOUND(arrRecord,2)
	TotRecord = cint(TotRecord)
Else
	TotRecord = -1
End If
rs.Close

list1 = 0
ParentPage = 0		'non cancellare: serve in caso di errori di codifica
ParentPage2 = 0		'non cancellare: serve in caso di errori di codifica
If MenuPos = "" Then MenuPos = 0
If CategoriaCOD<>CategoriaCODNavPred Then MenuPos = 0
If TotRecord>=0 Then
  For i=0 TO TotRecord
	PageID = arrRecord(0,i)
	Liv = 1
	If CategoriaCOD=CategoriaCODNavPred AND arrRecord(2,i)<>MenuPos Then		'cambio di menu
		MenuPos = arrRecord(2,i)
		list1 = 1
	Else
		list1 = list1 + 1
		If list1>99 Then list1 = 99
	End If
	cod1 = MenuPos & CampiFixed(list1,2,"C")
	PageCod = ScriviCod
	SQL = "UPDATE Pages SET PageCod='" & PageCod & "', MenuPos='" & MenuPos & "', MenuLiv=" & liv & ", MenuList="& list1 & ", MenuParent=0, MenuParent2=0, ContaSub=" & FncContaSubID(PageID) & ", Pages.CategoriaID="& arrRecord(4,i) &" WHERE PageID=" & PageID
	If test=0 Then 
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		'If err then response.End
	Else
	  Response.Write SQL & " - 154<br />" 
	End If
	CodRicrea_liv2 PageID, cod1, arrRecord(4,i)
  Next
End If

Set rs = Nothing 
ConnectionChiudi()

If test=1 Then Response.End
	
If Err OR errore>0 Then
	Response.Write Err.Number & " = " & Err.Description
Else
	If request("back")="1" Then Response.Redirect "/easyPages/PagesElenco.asp?" & Request.QueryString
	If request("back")="2" Then Response.Redirect "/easyPages/setup/GestPages.asp"
	If request("back")="3" Then Response.Redirect "/easyPages/PagesSorting.asp?" & Request.QueryString
End If
%>
