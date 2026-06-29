<!--#include virtual="/easyAdmin/ASPheader.asp"-->

<%
If TipoUtente=100 Then


ConnectionApri()
  Dim SQL

  SQL = "TRUNCATE TABLE `CatSchedexCategoria` "
  Connection.Execute SQL
  SQL = "ALTER TABLE `CatSchedexCategoria` auto_increment = 1"
  Connection.Execute SQL
  
  SQL = "INSERT INTO CatSchedexCategoria (SchedaID, CategoriaID, SubcatID, SchList) "
  SQL = SQL & "SELECT CatSchede.SchedaID, CatSchede.CategoriaID, CatSchede.SubcatID, CatSchede.SchList FROM CatSchede"
  Connection.Execute SQL
  Response.Write("Eseguito script: " & SQL)
  
  ConnectionChiudi()
End If

Response.Redirect "/easyStore/setup/GestStore.asp"
%>
