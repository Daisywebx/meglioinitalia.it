<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<%
If TipoUtente=0 Then
	Response.Redirect "/entra"
End If

ModuloID = 1

Dim SQL, rs
Dim SQL2, rs2
Dim list, newlist
Dim i

backpage = "/easyUsers/UtentePdc.asp"
list = Request("list")
PageID = Request("id")

If list="" OR IsNull(list) Then 
	errorform "Non è stato inserito il numero di ordinamento", backpage
Else
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	
	If PageID<>"" AND list<>"" Then
		SQL = "UPDATE Pages SET MenuList=" & list
		SQL = SQL & " WHERE PageID=" & PageID
		SQL = SQL & " AND AnagraficaID="& IDUtente
		Response.Write(SQL & "<br />")
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	End If
	
	'*** Riordina tutto
	SQL = "SELECT PageID FROM Pages"
	SQL = SQL & " WHERE AnagraficaID=" & IDUtente
	If PageID<>"" Then
		SQL = SQL & " AND PageID<>" & PageID
	End If
	SQL = SQL & " ORDER BY Menulist"
	Response.Write(SQL & "<br />")
	'Response.End
	rs.Open SQL, Connection
	newlist = 0
	
	Set rs2 = Server.CreateObject("ADODB.Recordset")
	Do while not rs.EOF
		newlist = newlist +1
		If cint(newlist)=cint(List) Then newlist=newlist+1
		SQL2 = "UPDATE Pages SET MenuList=" & newlist
		SQL2 = SQL2 & " WHERE PageID=" & rs("PageID")
		Response.Write(SQL2 & "<br />")
		rs2.Open SQL2, Connection
		rs.MoveNext
	Loop
	rs.Close
	Set rs2 = Nothing
	Set rs = Nothing
	
	ConnectionChiudi()
	Response.Redirect backpage
End If	'list
%> 