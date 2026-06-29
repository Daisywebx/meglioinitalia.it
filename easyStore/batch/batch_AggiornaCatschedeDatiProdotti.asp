<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID, ProdNonScontabile
Dim arrRecord, TotRecord
Dim SQL, rs
Dim i

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT DISTINCT(SchedaID) FROM CatProdotti ORDER BY SchedaID"
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = cdbl(ubound(arrRecord, 2))
Else
	TotRecord = -1
End If	
rs.close
Set rs = Nothing
'Response.Write(TotRecord & "------TotRecord-<br /><br />")
'Response.End
If TotRecord>200 Then 
	AggiornamentoRapidoPrezziScheda()

	For i=0 TO TotRecord
		SchedaID = arrRecord(0,i)
		CalcolaValoriScheda SchedaID		' da riscrivere
		If i MOD 500 = 0 Then Response.Flush()
	Next
	'Response.End

End If
ConnectionChiudi()
If request("btnback")="1" Then
  Response.Write("<div align=""center"">")
  Response.Write("<strong>Eseguito aggiornamento</strong><br /><br />")
  Response.Write("<div><a href=""/easyStore/setup/GestStore.asp""><strong>Indietro</strong></div>")
  Response.Write("</div>")
End If
%> 