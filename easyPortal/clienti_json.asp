<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/JSON_2.asp"-->
<!--#include virtual="/easyAdmin/function/JSON_UTIL.asp"-->
<%
ModuloID = 3

Dim SQL, rs
Dim arrRecord, TotRecord
Dim term
'Dim NomeSpecielang
Dim strNoResults

term = fixtesto(request("term"))
If term<>"" AND Not IsNull(term) Then
	term = replace(term, "http","")
	term = replace(term, "www.","")
End If
strNoResults = "[{""id"":,""value"":"""& term &"""}]"
'NomeSpecielang = Request.Cookies("admin")("NomeSpecie")
'If NomeSpecielang = "" Then NomeSpecielang = "NomeIta"

If term="" OR IsNull(term) Then
	Response.Write(strNoResults)
Else
	SQL = "SELECT PortaleID as id, Portale.POUrl as value FROM Portale"
	If term<>"" Then
		If len(term)>=5 Then
			SQL = SQL & " WHERE Portale.POUrl LIKE '%" & term & "%'"
		Else
'			SQL = SQL & " WHERE left(Portale.POUrl,"& len(term) &")='" & term & "'"
			SQL = SQL & " WHERE MID(Portale.POUrl,5,"& len(term) &")='" & term & "'"
		End If
	End If
	SQL = SQL & " ORDER BY Portale.POUrl"
	SQL = SQL & " LIMIT 0, 19"
	'Response.Write SQL & "<br />"
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection
	If not rs.Eof Then
		arrRecord = rs.GetRows()
		TotRecord = UBOUND(arrRecord,2)
	Else
		TotRecord = -1
	End If
	rs.Close
	set rs = Nothing
	
	If TotRecord=-1 Then
		Response.Write(strNoResults)
	Else
		'Response.ContentType = "application/json"
		QueryToJSON(connection, SQL).Flush
	End If
	ConnectionChiudi()
End If
%>
