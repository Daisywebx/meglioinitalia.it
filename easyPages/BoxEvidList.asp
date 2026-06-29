<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<%
ModuloID = 1

Dim SQL, rs
Dim SQL2, rs2
Dim list, newlist
Dim campo, campoVal, escludi
Dim i

backpage = "/easyPages/BoxEvidSorting.asp"

PageID = FixNumInt(Request("PageID"),0)
CategoriaCOD = Request("CategoriaCOD")
campo = Request("campo")
list = Request(campo &"_list")
escludi = Request("escludi")

If escludi="1" Then 
	list = 0
	campoVal = strFalse
Else
	escludi = "0"
	campoVal = strTrue
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

If PageID>0 AND list<>"" AND campo<>"" Then
	SQL = "UPDATE Pages SET "&campo &"="& campoVal &", "&campo &"_list=" & list
	SQL = SQL & " WHERE PageID=" & PageID
'	Response.Write(SQL & "<br />")
'	Response.End
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
End If

'*** Riordina tutto
SQL = "SELECT PageID, DataInizio FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
SQL = SQL & " WHERE visibile='1' AND "& campo &"='1'" 	
If CategoriaCOD<>"" Then
	SQL = SQL & " AND left(CategoriaCOD,"& len(CategoriaCOD)&")='" & CategoriaCOD & "'"
Else
	SQL = SQL & " AND CategoriaCOD='" & CategoriaCODNavPred & "'"
End If
If PageID>0 Then
	SQL = SQL & " AND PageID<>" & PageID
End If
SQL = SQL & " ORDER BY "& campo &"_list"
'Response.Write(SQL & "<br />")
rs.Open SQL, Connection
newlist = 0
Set rs2 = Server.CreateObject("ADODB.Recordset")
Do while not rs.EOF
	newlist = newlist +1
	If cint(newlist)=cint(List) Then newlist=newlist+1
	SQL2 = "UPDATE Pages SET "& campo &"_list = " & newlist
	SQL2 = SQL2 & " WHERE PageID=" & rs("PageID")
	'Response.Write(SQL2 & "<br />")
	rs2.Open SQL2, Connection
	rs.MoveNext
Loop
rs.Close


Set rs2 = Nothing
Set rs = Nothing

ConnectionChiudi()
Response.Redirect backpage
%> 