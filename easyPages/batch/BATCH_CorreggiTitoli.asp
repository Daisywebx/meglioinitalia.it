<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = 1

Dim Titolo, MenuTit
Dim SQL, rs
Dim i

SQL = "SELECT Pages.PageID " 
For i=1 to LangMax
	If Eval("lang"&i)=True Then 
		SQL = SQL & ", Titolo" & suffix(i) & ", MenuTit" & suffix(i)
	End If
Next
SQL = SQL & " FROM Pages Left JOIN PagesLang ON Pages.PageID = PagesLang.PageID"
Response.Write(SQL & "<br>")
'Response.End
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLocKOptimistic

Do While not rs.EOF
	For i=1 to LangMax
		If Eval("lang"&i)=True Then 
			Titolo = lcase(rs("Titolo" & suffix(i)))
			MenuTit = lcase(rs("MenuTit" & suffix(i)))
			If Titolo="" OR IsNull(Titolo) Then Titolo = rs("Titolo" & LangAreaPred)
			If MenuTit="" OR IsNull(MenuTit) Then MenuTit = rs("MenuTit" & LangAreaPred)
			'rs("Titolo" & suffix(i)) = UCase(Left(Titolo,1)) & Right(Titolo,Len(Titolo)-1)
			'rs("MenuTit" & suffix(i)) = UCase(Left(MenuTit,1)) & Right(MenuTit,Len(MenuTit)-1)
			rs("Titolo" & suffix(i)) = Capitalize(Titolo)
			rs("MenuTit" & suffix(i)) = Capitalize(MenuTit)
		End If
	Next
	rs.update
	rs.MoveNext
Loop
ConnectionChiudi()

If errore=0 Then Response.Write("Eseguito script: " & SQL)
Response.Redirect "/easyPages/setup/GestPages.asp"
%> 