<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<UtenteMinNews Then
	Response.Redirect "/entra"
End If  
ModuloID = 1

Dim SQL

SQL = "UPDATE Pages SET AnagraficaID =2"
'SQL = SQL & " WHERE CatSchede.CategoriaID ='200100'"
ConnectionApri()
Connection.Execute SQL
ConnectionChiudi() 
Response.Write("Eseguito script: " & SQL)
Response.Redirect "/easyPages/setup/GestPages.asp?NewsGestore=1"
%> 