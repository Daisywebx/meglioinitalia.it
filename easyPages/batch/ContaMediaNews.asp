<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

'On error resume next
Dim FotoTot, AllegatiTot, MediaTot
Dim arrRecord, totRecord
Dim SQL, rs
Dim i, cong
Dim SQL2

CategoriaID = Request("CategoriaID")
PageID = FixNumInt(Request("PageID"),0)

ConnectionApri()
'*** FOTO
SQL = "SELECT Count(FotoExtraID) as conta, PageID FROM FotoExtra WHERE PageID>0 GROUP BY PageID"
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
  SQL = "UPDATE Pages set FotoTot=" & arrRecord(0,i) & " WHERE PageID="& arrRecord(1,i)
  Connection.Execute SQL
Next
SQL = "UPDATE Pages SET PageGallery=" &  PageGalleryPred  & " WHERE FotoTot>0 AND PageGallery=0"
'Response.Write(SQL & "<br>")
Connection.Execute SQL
	
'***VIDEO
SQL = "SELECT Count(MediaID) as conta, PageID FROM tblMedia GROUP BY PageID"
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
  SQL = "UPDATE Pages set MediaTot=" & arrRecord(0,i) &" WHERE PageID="& arrRecord(1,i)
  'Response.Write(SQL & "<br>")
  Connection.Execute SQL
Next

'*** ALLEGATI
SQL = "SELECT Count(DocumentoID) as conta, PageID FROM tbldocumentirelaz GROUP BY PageID"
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
  SQL = "UPDATE Pages set AllegatiTot=" & arrRecord(0,i) &" WHERE PageID="& arrRecord(1,i)
  Connection.Execute SQL
Next

Connection.Close
Set Connection = Nothing

Response.Redirect "/easyPages/setup/GestPages.asp?contafoto=ok"
%>
