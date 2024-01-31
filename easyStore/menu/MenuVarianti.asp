<% 
If IsArrayEmpty(Session(EtiVarianti))=True OR TipoUtente>=Redazione Then
	Set rsMenu = Server.CreateObject("ADODB.Recordset") 
	SQLmenu = "SELECT First(CatSchede.VariantiID) AS VariantiIDCampo, VarNome"& LangArea &", Count(CatSchede.VariantiID) AS NumDuplicati"
	SQLmenu= SQLmenu & " FROM ((CatSchede LEFT JOIN Varianti ON CatSchede.VariantiID = Varianti.VariantiID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQLmenu = SQLmenu & " WHERE CatSchede.SchVisibile="& strTrue&" AND Settore.SettoreVisibilita=1"
	SQLmenu= SQLmenu & " GROUP BY CatSchede.VariantiID, VarNome"& LangArea
	SQLmenu = SQLmenu  & " HAVING (((First(CatSchede.VariantiID))<>0) AND ((Count(CatSchede.VariantiID))>=1))"
	SQLmenu= SQLmenu & " ORDER BY VarNome"& LangArea
'	Response.Write(SQLmenu)
'	Response.End
	rsmenu.Open SQLmenu, Connection, adOpenStatic, adLockReadOnly
	
	If not RSmenu.EOF Then
		arrVarianti = RSmenu.GetRows()
		TotVarianti = cint(UBOUND(arrVarianti,2))
		Session(EtiVarianti) = arrVarianti
	Else
		TotVarianti = -1
	End If
	rsmenu.Close
Else
	arrVarianti = Session(EtiVarianti)
	TotVarianti = cint(UBOUND(arrVarianti,2))
End If
'Response.Write(TotVarianti)

If TotVarianti>-1 Then
  Response.Write("<ul class=""liv2"">")
  For yMenu = 0 To TotVarianti
	 ' RigaLiv = 1
	  If Request("VariantiID")=arrVarianti(0,yMenu) Then
		  RigaLiv = " class=""sel"""
	  End If
	  RigaEti = arrVarianti(1,yMenu)
	  If ModURLRewrite = True Then
		  RigaLink = "/catalogo/"& VarNome&"/" & arrVarianti(0,yMenu) & "/" & RigaEti & ".html"
	  Else
		  RigaLink = "/easyStore/index.asp?VariantiID="& arrVarianti(0,yMenu)
	  End If
	  Response.Write("<li"& RigaLiv &">")
	  Response.Write("<a href=""" & RigaLink & """>")
	  Response.Write(RigaEti)
	  Response.Write("</a></li>")
  Next
  Response.Write("</ul>")
End If
%>