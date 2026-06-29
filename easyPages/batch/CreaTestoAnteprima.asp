<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If
ModuloID = 1

Dim Anteprima, Testo
Dim SQL, rs
Dim SQL2
Dim i

ReDim Testo(LangMax)
ReDim Anteprima(LangMax)

PageID = FixNumInt(request("PageID"),0)
CategoriaCOD = request("CategoriaCOD")
If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = CategoriaCODNavPred

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT Pages.`PageID`"
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		SQL = SQL & ", Anteprima" & suffix(i)& ", Testo" & suffix(i)
	End If
Next
SQL = SQL & " FROM  (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID"
If PageID>0 Then
	SQL = SQL & " WHERE PageID=" & PageID
Else
	SQL = SQL & " WHERE Categoria.CategoriaCOD='" & CategoriaCOD & "'"
End If
SQL = SQL & " ORDER BY Pages.`PageID`"
'Response.Write(SQL & "<br>")
rs.Open SQL, Connection

PageID = 0
Do While Not rs.EOF
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			Anteprima(i) = rs("Anteprima" & suffix(i))
			Testo(i) = rs("Testo" & suffix(i))
			'Request("sel")="1" : seleziona tutte anche con anteprima completa
			If (Anteprima(i)="" OR Request("sel")="1" OR PageID>0) AND Testo(i)<>"" Then
				Anteprima(i) = FncDescrBreve(Testo(i),15)
				SQL2 = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID SET Anteprima"& suffix(i) &"='"& Anteprima(i) &"' WHERE Pages.PageID=" & rs("PageID")
		  		Connection.Execute SQL2
		  		'Response.Write("Eseguito script: " & SQL2 & "<br />")
			End If
		End If
	Next
	rs.MoveNext
Loop
rs.close
Set rs = Nothing
ConnectionChiudi()

If errore=0 Then
	If PageID>0 Then
		Response.Redirect "/easyPages/DatiMod.asp?pageid=" & PageID
	Else
		Response.Redirect "/easyPages/setup/GestPages.asp?upd=1#tabs-3"
	End If
Else
  response.write " Numero Errore --> " & err.number & "<br />"
  response.write " Descrizione Errore --> " & err.description & "<br />"
End If
%>