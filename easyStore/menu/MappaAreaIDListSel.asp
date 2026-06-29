<%
If IsArrayEmpty(Session("AreaID"))=True OR TipoUtente>=0 Then		'Redazione
	Dim rsZone, SQLZone
	'Dim arrZone, TotZone
	Dim ZonaBmk
	Dim VediRiga

	Set rsZone = Server.CreateObject("ADODB.Recordset")
'	SQLZone = "SELECT MappaElenco.MappaElencoID, MappaElenco.MappaNome"& LangArea&", MappaAree.MappaAreaID, MappaAree.AreaNome"& LangArea&", Categoria.CategoriaID"
'	SQLZone = SQLZone  & " FROM (((MappaElenco RIGHT JOIN (TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) ON MappaElenco.MappaElencoID = MappaCoord.MappaElencoID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN CatSchede ON TblRelazioni.SchedaID = CatSchede.SchedaID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID"
'	SQLZone = SQLZone  & " WHERE SettoreVisibilita=1 AND CatSchede.SchVisibile=" & strTrue
'	SQLZone = SQLZone  & " ORDER BY MappaElenco.MappaNome" & LangAreaPred & ", AreaNome"& LangAreaPred
	SQLZone = "SELECT DISTINCT (MappaAree.MappaAreaID) AS MappaAreaID, MappaAree.AreaNome"& LangArea &", MappaElenco.MappaNome"& LangArea &", MappaElenco.MappaElencoID, Categoria.CategoriaID"
SQLZone = SQLZone & " FROM ((((MappaAree RIGHT JOIN MappaCoord ON MappaAree.MappaAreaID = MappaCoord.MappaAreaID) LEFT JOIN MappaElenco ON MappaAree.MappaElencoID = MappaElenco.MappaElencoID) RIGHT JOIN (CatSchede LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) ON MappaCoord.MappaCoordID = TblRelazioni.MappaCoordID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQLZone = SQLZone & " WHERE MappaAree.MappaAreaID Is Not Null AND CatSchede.SchVisibile=" & strTrue
	If CategoriaCOD<>"" Then
		SQLZone = SQLZone & " AND left(Categoria.CategoriaCOD,3)='" & CategoriaCOD & "' AND SettoreVisibilita=1 "
	End If
	SQLZone = SQLZone & " ORDER BY MappaElenco.MappaNome"& LangArea &", AreaNome" & LangArea
'	Response.Write(SQLZone)
'	Response.End
	rsZone.Open SQLZone, Connection, adOpenStatic, AdLockReadOnly
	If not rsZone.EOF Then
		arrZone = rsZone.GetRows()
		TotZone = cint(Ubound(arrZone,2))
	Else
		TotZone = -1
	End If
	rsZone.Close
	Set rsZone = Nothing 
	Session("AreaID") = arrZone
Else
	arrZone = Session("AreaID")
	TotZone = ubound(arrZone, 2)
	TotZone = cint(TotZone)
End If
If TotZone="" OR IsNull(TotZone) Then TotZone = -1
If TotZone>-1 Then 
	ZonaBmk = "0"
%>
<select name="MappaAreaID" <%= strSelect_onChange %> class="form-control">
  <option value="" >Zona</option>
  <% 
  For Box_i=0 to TotZone
  	MappaElencoID = arrZone(3,Box_i)
	MappaAreaID = arrZone(0,Box_i)
	'If MappaAreaID="" OR IsNull(MappaAreaID) Then MappaAreaID = 0
  	VediRiga = False
	If CategoriaID = left(arrZone(4,Box_i),len(CategoriaID)) AND ZonaBmk<>MappaAreaID Then VediRiga = True
	If ZonaBmk<>MappaAreaID Then VediRiga = True
	
	If ZonaOptGroup<>MappaElencoID Then
		If ZonaOptGroup<>"" THEN Response.write "</optgroup>"
		ZonaOptGroup = MappaElencoID
		Response.Write ("<optgroup label="""& arrZone(2,Box_i) &""">") 
	End If
	If VediRiga = True Then 
	  ZonaBmk = MappaAreaID
%>
  <option value="<%= MappaAreaID %>" <%= selected(MappaAreaID, request("MappaAreaID")) %>><%= arrZone(1,Box_i) %></option>
  <% 
	End If
Next 
Response.Write("</optgroup>") %>
</select>
<% End If %>
