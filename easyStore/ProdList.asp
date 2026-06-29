<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID, ProdottoID
Dim ProdList, NewList
Dim ParamBack
Dim SQL, rs
Dim SQL2

errore = 0
azione = "modifica"

SchedaID = FixNumInt(Request("SchedaID"),0) 
ProdottoID = FixNumInt(Request("ProdottoID"),0)
ProdList = FixNumInt(Request("ProdList"),9999)
ParamBack = Request("ParamBack")

backpage = "ProdMod.asp?SchedaID=" & SchedaID &  ParamBack

If ProdList="0" Then ProdList="1"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "UPDATE CatProdotti SET ProdList="& ProdList &" WHERE ProdottoID=" & ProdottoID
'Response.Write SQL& "<br />"
rs.Open SQL, Connection, adOpenStatic, adLockOptimistic 

'*** Aggiorno List
SQL = "SELECT ProdottoID FROM Catprodotti"
SQL = SQL & " WHERE SchedaID=" & SchedaID & " AND ProdottoID<>" & ProdottoID
SQL = SQL & " ORDER BY ProdList, ProdNome" & LangAreaPred
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
NewList = 0
Do While Not rs.EOF
	NewList = NewList + 1
	If cint(NewList)=cint(ProdList) Then NewList = NewList+1
	SQL2 = "UPDATE Catprodotti SET ProdList=" &  NewList & " WHERE ProdottoID=" & rs("ProdottoID")
	Connection.Execute SQL2
	'Response.Write(SQL2 & "<br />")
	rs.MoveNext
Loop
rs.close
Set rs = Nothing
ConnectionChiudi()

If errore = 0 Then
	Response.Redirect backpage
End If
%>