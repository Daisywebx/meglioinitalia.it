<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<UtenteMinNews Then
	Response.Redirect "/entra"
End If  
ModuloID = 1

Dim PageLiv1, PageLiv1OLD
Dim SQL, rs
Dim conta

PageLiv1 = 52		'request("PageLiv1")
PageLiv1OLD = 43	'request("PageLiv1OLD")

ConnectionApri()
If PageLiv1OLD>0 Then
  SQL = "UPDATE Pages SET MenuParent="& PageLiv1 &" WHERE MenuParent=" & PageLiv1OLD
  Connection.Execute SQL
  Response.Write("Eseguito script: " & SQL & "<br>")
End If

SQL = "SELECT COUNT(PageID)AS conta FROM Pages WHERE MenuParent=" & PageLiv1
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, connection
If not rs.EOF Then 
	conta = cint(rs("conta"))
Else
	conta = 0
End If
Response.Write("Eseguito script: " & SQL & "<br>")
rs.close
Set rs = Nothing

SQL = "UPDATE Pages SET ContaSub=" & conta & " WHERE PageID=" & PageLiv1
Connection.Execute SQL
Response.Write("Eseguito script: " & SQL & "<br>")

ConnectionChiudi() 
'Response.Redirect "/easyPages/setup/GestPages.asp?NewsGestore=1"
%> 