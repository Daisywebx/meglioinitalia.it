<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

Dim SchedaID, List
Dim SQL, rs
Dim SQL2

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT `FotoExtraID`, `SchedaID`, `FotoList` FROM `fotoextra` ORDER BY `SchedaID`, FotoGruppo,`FotoList`, FotoExtraID"
'SQL = SQL & " LIMIT 30"
rs.Open SQL, Connection
SchedaID = 0
Do While Not rs.EOF
	If rs("SchedaID")<>SchedaID Then
		SchedaID = rs("SchedaID")
		List = 1
	Else
		List = List + 1
	End If
	SQL2="UPDATE fotoextra SET FotoList="& list &" WHERE FotoExtraID=" & rs("FotoExtraID")
	Connection.Execute SQL2
	'Response.Write("Eseguito script: " & SQL2 & "<br />")
	rs.MoveNext
Loop
rs.close
Set rs = Nothing
ConnectionChiudi()
%>