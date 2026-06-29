<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID
Dim visibilita, strVisibilita
Dim arrRecord, TotRecord
Dim SQL, rs, cong
Dim i

cong = " WHERE "
CategoriaID = FixNumInt(request("CategoriaID"),0)
VariantiID = FixNumInt(request("VariantiID"),0)
visibilita = FixNumInt(request("v"),1)

If visibilita = 1 Then
	strVisibilita = "visibili"
Else
	strVisibilita = "invisibili"
End If


ConnectionApri()
SQL = "UPDATE CatSchede SET SchVisibile='"& visibilita &"'"
If CategoriaID>0 Then
	SQL = SQL &  cong & " CategoriaID=" & CategoriaID
	cong = " AND "
End If
If VariantiID>0 Then
	SQL = SQL &  cong & " VariantiID=" & VariantiID
	cong = " AND "
End If
Connection.Execute SQL

ConnectionChiudi()
Response.Write("<div align=""center"">")
Response.Write("Eseguito aggiornamento:tutte le schede sono ora  <strong>"& strVisibilita &"</strong><br /><br />")
Response.Write("<div><a href=""/easyStore/setup/GestStore.asp""><strong>Indietro</strong></div>")
Response.Write("</div>")
%> 