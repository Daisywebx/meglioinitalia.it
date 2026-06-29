<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

Dim FotoID, SchedaID
Dim stringa, cong
Dim arrRecord, totRecord
Dim SQL, rs, selectSQL
Dim i

SchedaID = FixNumInt(request("SchedaID"), 0)
FotoID = FixNumInt(request("FotoID"), 0)
ActiveLang = FixNumInt(request("lang"), LangPred)

selectSQL = " WHERE CriterioLang="& ActiveLang 

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'ATTENZIONE! Questa struttura ottimizza l'efficienza server (RANDOM calcolato su indice)
SQL = "SELECT `CriterioNome` FROM seo_criteri AS t1 JOIN (SELECT CriterioID FROM seo_criteri "& selectSQL &" ORDER BY RAND() LIMIT 3) as t2 ON t1.CriterioID=t2.`CriterioID`"
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	totRecord = ubound(arrRecord, 2)
Else
	totRecord = -1
End If	
rs.close
Set rs = Nothing

cong = ""
If totRecord>-1 AND FotoID>0 Then
  For i=0 to totRecord
	If i = 1 Then cong = "|"
	stringa = stringa & cong & arrRecord(0,i)
  Next
  
  SQL = "UPDATE FotoExtra SET FotoSEO"& suffix(ActiveLang) &"='"& stringa &"' WHERE FotoExtraID=" & FotoID
  Connection.Execute SQL
End If
ConnectionChiudi()
Response.Redirect "/easyStore/foto/FotoMod.asp?SchedaID=" & SchedaID
%>