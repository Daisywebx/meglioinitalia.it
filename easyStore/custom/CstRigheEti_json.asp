<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/JSON_2.asp"-->
<!--#include virtual="/easyAdmin/function/JSON_UTIL.asp"-->
<%
Dim SQL, rs
Dim arrRecord, TotRecord
Dim term
Dim strNoResults

term = fixtesto(request("term"))

strNoResults = "[{""id"":,""value"":"""& term &"""}]"
If term="" OR IsNull(term) Then
	TotRecord = -1
Else
  ConnectionApri()
  SQL = "SELECT RigaEti_en as id, RigaEti_it as value FROM tblcustomrighe"
  If term<>"" Then
	  If len(term)>=3 Then
		  SQL = SQL & " WHERE SchedaID=0 AND RigaEti_it LIKE '%" & term & "%'"
	  Else
		  SQL = SQL & " WHERE SchedaID=0 AND left(RigaEti_it,"& len(term) &")='" & term & "'"
	  End If
  End If
  SQL = SQL & " ORDER BY RigaEti_it"
  SQL = SQL & " LIMIT 0, 19"
  'Response.Write SQL & "<br />"
  Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, connection
  If not rs.Eof Then
	  arrRecord = rs.GetRows()
	  TotRecord = UBOUND(arrRecord,2) 
	  
	  'Response.ContentType = "application/json"
  	  QueryToJSON(connection, SQL).Flush
  Else
	  TotRecord = -1
  End If
  rs.Close
  set rs = Nothing
  ConnectionChiudi()
End If

If TotRecord=-1 Then
	Response.Write(strNoResults)
End If

%>
