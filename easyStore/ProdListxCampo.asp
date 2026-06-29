<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--include virtual="/easyStore/setup/CnfStore.asp"--> 
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID
Dim ProdList, NewList
Dim ParamBack
Dim SQL, rs
Dim SQL2
Dim campo

campo = Request("campo")
SchedaID =  Request("SchedaID")
ParamBack =  Request("ParamBack")
If campo="" Then campo = "Nome" & LangPred
If campo="ID" Then Campo="ottoID"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'*** Aggiorno List
SQL = "SELECT ProdottoID FROM Catprodotti"
SQL = SQL & " WHERE SchedaID=" & SchedaID
SQL = SQL & " ORDER BY Prod" & campo
'Response.Write(SQL & "<br />")
'Response.ENd
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
NewList = 0
Do While Not rs.EOF
	NewList = NewList + 1
	If cint(NewList)=cint(ProdList) Then NewList = NewList+1
	SQL2 = "UPDATE Catprodotti SET ProdList=" &  NewList & " WHERE ProdottoID=" & rs("ProdottoID")
	Connection.Execute SQL2
	
	rs.MoveNext
Loop
rs.close
Set rs = Nothing
ConnectionChiudi()

'Response.Write(sql)
Response.redirect "ProdMod.asp?SchedaID="& SchedaID  &  ParamBack
%>

