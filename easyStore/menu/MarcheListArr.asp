<%
'**** Modifica Silvia 13/05/2014
'*** ATTENZIONE!!! NON togliere la categoria!!!!!!!!!!!!!
If IsArrayEmpty(Session("MenuVarianti"))=True OR TipoUtente>=Redazione Then
	Dim JoinSQLmenu
	Dim rsVar, SQLVar
	If ModuloID="" OR IsNull(ModuloID) Then ModuloID = 2
	If VariantiID="" OR IsNull(VariantiID) OR IsNumeric(VariantiID)=False Then
		VariantiID = 0
	End If
	If CnfCategorieMultiple = True Then
		CnfCategorieTbl = "CatSchedexCategoria"
	Else
		CnfCategorieTbl = "CatSchede"	
	End If
	JoinSQLmenu = "Varianti INNER JOIN CatSchede ON Varianti.VariantiID=CatSchede.VariantiID"
	If CnfStoreCategorieParamOpz=True Then
		JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN CatSchedexParametriOpz ON CatSchede.SchedaID = CatSchedexParametriOpz.SchedaID"
	End If
	'*** Categorie
	If CnfStoreCategorieMulti = True Then	
		JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
	End If
	If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
		JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
	End If
	JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
	JoinSQLmenu = "Settore RIGHT JOIN (" & JoinSQLmenu & ") ON Categoria.SettoreID = Settore.SettoreID"

	Set rsVar = Server.CreateObject("ADODB.Recordset")
	SQLVar = "SELECT DISTINCT(Varianti.VariantiID) AS ID, VarNome"& LangAreaPred & ", "& CnfCategorieTbl &".CategoriaID"
	SQLVar = SQLVar  & " FROM " & JoinSQLmenu
	'SQLVar = SQLVar  & " WHERE SettoreVisibilita='1' AND CatSchede.SchVisibile=" & strTrue
	SQLVar = SQLVar  & " WHERE CatSchede.SchVisibile=" & strTrue
	SQLVar = SQLVar  & " ORDER BY Varianti.VarNome" & LangAreaPred
	'Response.Write(SQLVar)
	'Response.End
	rsVar.Open SQLVar, Connection, adOpenStatic, AdLockReadOnly
	If rsVar.EOF Then
		totVarianti = -1
	Else
		arrVarianti = rsVar.GetRows()
		totVarianti = Ubound(arrVarianti,2)
	End If
	rsVar.Close
	Set rsVar = Nothing
	Session("MenuVarianti") = arrVarianti
Else
	arrVarianti = Session("MenuVarianti")
	totVarianti = Ubound(arrVarianti,2)
End If
%>