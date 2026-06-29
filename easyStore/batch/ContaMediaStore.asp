<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

'On error resume next
Dim SchedaID
Dim FotoTot, AllegatiTot, MediaTot
Dim arrRecord, totRecord
Dim SQL, rs
Dim i, cong
Dim SQL2

CategoriaID = Request("CategoriaID")
SchedaID = FixNumInt(Request("SchedaID"),0)

'SQL = "UPDATE CatSchede SET FotoTot=0"
'Connection.Execute SQL

'*** FOTO
SQL = "SELECT Count(FotoExtraID) as conta, SchedaID FROM FotoExtra WHERE SchedaID>0 GROUP BY SchedaID"
Set rs = Server.CreateObject("ADODB.Recordset")
'Response.Write(SQL & "------<br />")
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
For i=0 to TotRecord
  SQL = "UPDATE CatSchede set SchFotoTot=" & arrRecord(0,i) &" WHERE SchedaID="& arrRecord(1,i)
  'Response.Write(SQL & "<br>")
  Connection.Execute SQL
Next
	
'***VIDEO
SQL = "SELECT Count(MediaID) as conta, SchedaID FROM tblMedia WHERE SchedaID>0 GROUP BY SchedaID "
Set rs = Server.CreateObject("ADODB.Recordset")
'Response.Write(SQL & "------<br />")
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
If TotRecord=-1 Then
  SQL = "UPDATE CatSchede set SchMediaTot=0 "
  Connection.Execute SQL
Else
  For i=0 to TotRecord
    SQL = "UPDATE CatSchede set SchMediaTot=" & arrRecord(0,i) &" WHERE SchedaID="& arrRecord(1,i)
    'Response.Write(SQL & "<br>")
    Connection.Execute SQL
  Next
End If 

'*** ALLEGATI
SQL = "SELECT Count(DocumentoID) as conta, SchedaID FROM tbldocumentirelaz WHERE SchedaID>0 GROUP BY SchedaID"
Set rs = Server.CreateObject("ADODB.Recordset")
'Response.Write(SQL & "------<br />")
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
If TotRecord=-1 Then
  SQL = "UPDATE CatSchede set SchAllegatiTot=0 "
  Connection.Execute SQL
Else
  For i=0 to TotRecord
    SQL = "UPDATE CatSchede set SchAllegatiTot=" & arrRecord(0,i) &" WHERE SchedaID="& arrRecord(1,i)
    'Response.Write SQL & "----"
    Connection.Execute SQL
  Next
End If
Connection.Close
Set Connection = Nothing

Response.Redirect "/easyPages/setup/GestStore.asp?contafoto=ok"
%>
