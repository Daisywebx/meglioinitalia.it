<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID, slug
Dim arrRecord, TotRecord
Dim SQL, rs
Dim i

LangArea = request("LangArea")
If LangArea="" Then LangArea = LangAreaPred

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT PageID, Titolo"& LangArea &" FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID ORDER BY PageID"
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
	  If arrRecord(1,i)="" Or IsNull(arrRecord(1,i)) Then
	  	SQL = "UPDATE Pages LEFT JOIN PagesLang set UrlRewrite"& LangArea &"='' WHERE PageID=" & arrRecord(0,i)
	  Else
		slug = CreaSlug(arrRecord(1,i))
		SQL = "UPDATE Pages LEFT JOIN PagesLang set UrlRewrite"& LangArea &"='"& slug&"' WHERE PageID=" & arrRecord(0,i)
	  End If
	  Connection.Execute SQL
	  Response.Write(SQL & "<br>")
	Next

End if ''TotRecord


ConnectionChiudi()

%> 