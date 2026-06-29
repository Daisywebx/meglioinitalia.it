<%
FUNCTION CampiFixed(strTesto, nDimensioni, strTipo)
	Dim i
	strTipo = UCASE(strTipo)
	If len(strTesto)< nDimensioni Then
		CampiFixed = strTesto
		For i= 1 TO (nDimensioni-len(strTesto))
			If strTipo="N" Then  'numerico
				CampiFixed = " " & CampiFixed
			ElseIf strTipo="C" OR strTipo="D" Then  'code/date
				CampiFixed = "0" & CampiFixed
			Else 'alfabetico
				CampiFixed = CampiFixed & " "
			End If
		Next
	Else
		CampiFixed = left(strTesto, nDimensioni)
	End If
END FUNCTION

SUB ElencoZone
	If IsArrayEmpty(Session("Zone"))=True OR TipoUtente>=0 Then		'Redazione
		Dim MappaElencoID, MappaAreaID
		Dim ZonaOptGroup
		Dim arrZone, totZone
		Dim SQLZone, rsZone
		Dim ZonaBmk, ZonaCod
		DIm VediRiga
		'*** Da riscrivere !!!!!
		'Dim JoinSQLmenu
	'
	'	If CnfCategorieMultiple = True Then
	'		CnfCategorieTbl = "CatSchedexCategoria"
	'	Else
	'		CnfCategorieTbl = "CatSchede"	
	'	End If
	'	JoinSQLmenu = "(((MappaElenco RIGHT JOIN (TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) ON MappaElenco.MappaElencoID = MappaCoord.MappaElencoID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN CatSchede ON TblRelazioni.SchedaID = CatSchede.SchedaID)"
	'	'*** Categorie
	'	If CnfStoreCategorieMulti = True Then	
	'		JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
	'	End If
	'	If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	'		JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
	'	End If
	'	JoinSQLmenu = "(" & JoinSQLmenu & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
	'	JoinSQLmenu = "Settore RIGHT JOIN (" & JoinSQLmenu & ") ON Categoria.SettoreID = Settore.SettoreID"
	
		Set rsZone = Server.CreateObject("ADODB.Recordset")
		SQLZone = "SELECT MappaElenco.MappaElencoID, MappaElenco.MappaNome"& LangArea&", MappaAree.MappaAreaID, MappaAree.AreaNome"& LangArea&", Categoria.CategoriaID"
		SQLZone = SQLZone  & " FROM ((((MappaElenco RIGHT JOIN (TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) ON MappaElenco.MappaElencoID = MappaCoord.MappaElencoID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN CatSchede ON TblRelazioni.SchedaID = CatSchede.SchedaID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
		'SQLZone = SQLZone  & " WHERE SettoreVisibilita='1' AND CatVisibilita='1' AND CatSchede.SchVisibile=" & strTrue
		If categoriaCod<>"" AND categoriaCod<>CategoriaCODNavPred Then
			SQLZone = SQLZone  & " WHERE left(Categoria.Categoria"&extDb&", " & len(categoriaCod)&")='" & categoriaCod & "'"
		End if
		SQLZone = SQLZone  & " ORDER BY MappaElenco.MappaNome" & LangAreaPred & ", AreaNome"& LangAreaPred
		rsZone.Open SQLZone, Connection, adOpenStatic, AdLockReadOnly
	'If request("t")="1" Then Response.Write(SQLZone)
		If not rsZone.EOF Then
			arrZone = rsZone.GetRows()
			TotZone = cint(Ubound(arrZone,2))
		Else
			TotZone = -1
		End If
		rsZone.Close
		Set rsZone = Nothing 
		Session("Zone") = arrZone
	Else
		arrZone = Session("Zone")
		TotZone = ubound(arrZone, 2)
		TotZone = cint(TotZone)
	End If
	'Response.Write(SQLZone & "***********")
	If TotZone="" OR IsNull(TotZone) Then TotZone = -1
	If TotZone>-1 Then 
		ZonaBmk = "0"
	%>
	<select name="ZonaCod" class="form-control form-control-sm" size="1"  <%= strSelect_onChange %>>
	  <option value="" >Località</option>
	  <% 
	  For Box_i=0 to TotZone
		MappaElencoID = arrZone(0,Box_i)
		MappaAreaID = arrZone(2,Box_i)
		If MappaAreaID="" OR IsNull(MappaAreaID) Then MappaAreaID = 0
		ZonaCod = CampiFixed(MappaElencoID,4,"D") &  CampiFixed(MappaAreaID,4,"D")
		VediRiga = False
		If CategoriaID = left(arrZone(4,Box_i),len(CategoriaID)) AND ZonaBmk<>ZonaCod Then VediRiga = True
		If ModuloID<>2 AND ZonaBmk<>ZonaCod Then VediRiga = True
		
		If ZonaOptGroup<>arrZone(0,Box_i) Then
			'If ZonaOptGroup<>"" THEN Response.write "</optgroup>"
			ZonaOptGroup = arrZone(0,Box_i)
			'Response.Write ("<optgroup label="""& arrZone(1,Box_i) &""">") 
		End If
		If VediRiga = True Then 
		  ZonaBmk = ZonaCod
	%>
		  <option value="<%= ZonaCod %>" <%= selected(ZonaCod, request("ZonaCod")) %>><%= arrZone(3,Box_i) %></option>
	  <% 
		End If
	Next 
	'Response.Write("</optgroup>") %>
	</select>
	<% End If 
END Sub

ElencoZone()

%>