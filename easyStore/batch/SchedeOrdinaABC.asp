<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

Dim SQL, rs, JoinSQL
Dim CategoriaCODsel
Dim List
Dim SQL2, rs2

CategoriaCOD = 0
CategoriaCODsel = request("CategoriaCOD")

JoinSQL = CatSchede
If CnfStoreCategorieMulti = True  Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
If CnfStoreCategorieLivMax=3 Then 'Subcat attiva 
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
''*** Riordina tutto
SQL = "SELECT Categoria.CategoriaCOD, SubcaCOD, SchedaID FROM " & JoinSQL
If CategoriaCODsel<>"" Then
	If Len(CategoriaCODsel)=9 Then
		SQL = SQL & " WHERE SubcaCOD='"& CategoriaCODsel &"'"
	Else
		SQL = SQL & " WHERE CategoriaCOD='"& CategoriaCODsel &"'"
	End If
ENd If
SQL = SQL & " ORDER BY CategoriaCOD, SchNome" & LangPred
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

Set rs2 = Server.CreateObject("ADODB.Recordset")
Do while not rs.EOF
	If (Len(CategoriaCOD)=6 AND rs("CategoriaCOD")<>CategoriaCOD) OR (Len(CategoriaCOD)=9 AND rs("SubcaCOD")<>CategoriaCOD) Then
		list = 1
		If Len(CategoriaCODsel)=9 Then
			CategoriaCOD = rs("SubcaCOD")
		Else
			CategoriaCOD = rs("CategoriaCOD")
		End If
	Else
		list = list +1
	ENd If
	SQL2 = "UPDATE CatSchede SET SchList = " & list
	SQL2 = SQL2 & " WHERE SchedaID=" & rs("SchedaID")
	Response.Write(SQL2 & "<br />")
	rs2.Open SQL2, Connection
	rs.MoveNext
Loop
rs.Close
Set rs2 = Nothing

ConnectionChiudi()

If CategoriaCODsel<>"" Then
	Response.Redirect "/easyStore/SchedeList.asp?CategoriaCOD="& CategoriaCODsel
Else
	Response.Redirect "/easyStore/SchedeList.asp"
End If
%>
