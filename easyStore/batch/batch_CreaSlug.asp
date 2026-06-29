<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID, slug
Dim arrRecord, TotRecord
Dim SQL, rs
Dim i

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT SchedaID, SchNome_it FROM CatSchede ORDER BY SchedaID"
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
	  slug = left(lcase(CreaLink(arrRecord(1,i))),100)
	  SQL = "UPDATE CatSchede set SchSlug_it='"& slug&"' WHERE (SchSlug_it='' OR IsNull(SchSlug_it)) AND SchedaID=" & arrRecord(0,i)
	  Connection.Execute SQL
	  'Response.Write(SQL & "<br>")
	Next

End if ''TotRecord

ConnectionChiudi()

%> 