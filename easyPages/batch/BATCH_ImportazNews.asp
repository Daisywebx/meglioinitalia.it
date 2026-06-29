<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = 1

Dim SQL

ConnectionApri()
If  BaseDatiSito = "MySql" Then
	SQL = "UPDATE Pages SET CategoriaID = '"& CategoriaIDNavPred&"' WHERE CategoriaID=0 OR IsNull(CategoriaID)"
Else
	SQL = "UPDATE Pages SET CategoriaID = '"& CategoriaCODNavPred&"' WHERE CategoriaID='' OR IsNull(CategoriaID)"
End If
Connection.Execute SQL

SQL = "UPDATE Pages SET PageTipo = '1' WHERE IsNull(PageTipo)"  'PageTipo='' OR
Connection.Execute SQL

''''***Aggiorna CategoriaID
If  BaseDatiSito = "MySql" Then
	SQL = "UPDATE Pages LEFT JOIN Categoria On Pages.CategoriaCODTmp=Categoria.CategoriaCOD SET Pages.CategoriaID=Categoria.CategoriaID"
Connection.Execute SQL
End If

SQL = "UPDATE Pages SET ModuloID=1 WHERE ModuloID=0 OR IsNull(ModuloID)"  
Connection.Execute SQL

ConnectionChiudi()
Response.Write("Eseguito script: " & SQL)
Response.Redirect "/easyPages/setup/GestPages.asp"
%> 