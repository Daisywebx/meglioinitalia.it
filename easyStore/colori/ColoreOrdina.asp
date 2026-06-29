<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"--> 
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

Dim cartellaID, ColoriDefID
Dim list, newList, OrdinaPer
Dim SQL, rs
Dim SQL2
Dim i

azione = "verifica"
ColoriDefID = FixnumInt(request("ColoriDefID"),0)
CartellaID  = FixnumInt(request("cartellaID"),0)
newList = FixnumInt(request("new"),9999)
OrdinaPer = lcase(request("o"))


backpage = "ColoreMod.asp?cartellaID=" & cartellaID

If cartellaID=0 Then 
	errorform "Non &egrave; stato specificato l'ID della Cartella", backpage
End If

If errore=0 Then
	ConnectionApri()
	If ColoriDefID>0 Then 
		SQL = "UPDATE ColoriDef SET ColList="& newList & " WHERE ColoriDefID=" & ColoriDefID
		Connection.Execute SQL
	End If
	'*** Aggiorno l'ordinamento
	SQL = "SELECT ColoriDefID FROM ColoriDef"
	SQL = SQL & " WHERE ColoriCartellaID=" & cartellaID &" AND ColoriDefID<>" & ColoriDefID
	If OrdinaPer="cod" Then
		SQL = SQL & " ORDER BY ColCodCliente, ColNome" & LangAreaPred
	ElseIf OrdinaPer="nome" Then
		SQL = SQL & " ORDER BY ColNome" & LangAreaPred
	Else
		SQL = SQL & " ORDER BY ColList, ColNome" & LangAreaPred
	End If
	'Response.Write(SQL)
	'Response.End
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection
	list = 0
	Do While Not rs.EOF
		list = list +1
		If list = cint(newList) Then list = list +1
		SQL2 = "UPDATE ColoriDef SET ColList=" & list & " WHERE ColoriDefID=" & rs("ColoriDefID")
		Connection.Execute SQL2
		rs.MoveNext
	Loop
	rs.Close
	Set rs = Nothing
	ConnectionChiudi()
	
	If errore = 0 Then
		If ColoriDefID>0 Then backpage = backpage & "&coloreID=" & ColoriDefID
		Response.Redirect backpage
	End If
End If
%>



