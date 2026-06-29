<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

On error resume next

Dim SQL

'Svuota Prodotti senza Scheda parent
SQL = "DELETE CatProdotti.* FROM CatProdotti LEFT JOIN CatSchede ON CatProdotti.SchedaID=CatSchede.SchedaID WHERE IsNull(CatSchede.SchedaID)"
Connection.Execute SQL
Response.Write("Eseguito script: " & SQL & "<br>")

'Svuota CatSchedexCategoria senza Scheda parent
SQL = "DELETE CatSchedexCategoria.* FROM CatSchedexCategoria LEFT JOIN CatSchede ON CatSchedexCategoria.SchedaID=CatSchede.SchedaID WHERE IsNull(CatSchede.SchedaID)"
Connection.Execute SQL
Response.Write("Eseguito script: " & SQL & "<br>")


'*** Cancella  foto incomplete (errore da batch)
SQL = "DELETE FROM `fotoextra` WHERE foto=''"
Connection.Execute SQL
Response.Write("Eseguito script: " & SQL & "<br>")

ConnectionChiudi()

If errore=0 Then
	Response.Redirect "/easyStore/setup/GestStore.asp"
Else
  response.write " Numero Errore --> " & err.number & "<br />"
  response.write " Descrizione Errore --> " & err.description & "<br />"
End If
%>