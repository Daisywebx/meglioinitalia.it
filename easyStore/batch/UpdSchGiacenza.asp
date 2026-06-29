<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID
Dim arrRecord, TotRecord
Dim SQL, rs
Dim i

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT CatSchede.SchedaID, sum(ProdGiacenza) FROM `catschede` Left join CatProdotti on catschede.`SchedaID`=CatProdotti.`SchedaID` GROUP BY CatSchede.SchedaID "
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
Set rs = Nothing


If TotRecord>-1 Then
	For i=0 TO TotRecord
	  SQL = "UPDATE CatSchede set SchGiacenzaTot="& arrRecord(1,i) &" WHERE SchedaID=" & arrRecord(0,i)
	  Connection.Execute SQL
	  'Response.Write(SQL & "<br>")
	Next
	'opzione verifica giacenza
 	SQL = "UPDATE CatSchede LEFT JOIN CatProdotti on CatSchede.`SchedaID`=CatProdotti.`SchedaID` SET SchGiacenzaTot=1 WHERE SchGiacenzaTot=0 AND ProdGiacenzaVerifica='0'"
	Connection.Execute SQL
End if ''TotRecord

ConnectionChiudi()

%> 