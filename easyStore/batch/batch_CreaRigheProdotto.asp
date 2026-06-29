<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
'*** Crea righe prodotti mancanti
Dim campiOrig, campiDest
Dim SQL

backpage = "/easyStore/setup/GestStore.asp"
campiOrig = "SchedaID, ProdCOD, ProdNome_it"
campiDest = "catschede.`SchedaID`, `SchCod`, `SchNome_it`"

SQL = "INSERT INTO CatProdotti("& campiOrig &") SELECT "& campiDest &" FROM `catschede` LEFT JOIN CatProdotti on catschede.`SchedaID`=catprodotti.`SchedaID` WHERE IsNull(catprodotti.`SchedaID`)"

ConnectionApri()
Connection.Execute SQL
ConnectionChiudi()

Response.Write("<p>Create righe prodotti mancanti<br>Eseguito script: " & SQL)
%> 
<div class="text-right mb-3">
<button class="btn btn-light" type="button" onClick="goToURL('parent','<%= backpage %>');return false"><i class="fas fa-arrow-left" aria-hidden="true"></i> &nbsp;&nbsp;<%= BtnBack %></button>
</div>

