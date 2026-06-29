<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If


Dim SQL
ConnectionApri()
'Svuota Prodotti senza Scheda parent
SQL = "Insert INTO catProdotti(SchedaID, ProdNome_it, ProdList) SELECT catschede.SchedaID, SchNome_it, '1' FROM `catschede` left join catprodotti on catschede.`SchedaID`=catprodotti.`SchedaID` WHERE IsNull(catprodotti.`SchedaID`) "
Connection.Execute SQL


ConnectionChiudi()

If errore=0 Then
	Response.Redirect "/easyStore/setup/GestStore.asp"
Else
  response.write " Numero Errore --> " & err.number & "<br />"
  response.write " Descrizione Errore --> " & err.description & "<br />"
End If
%>