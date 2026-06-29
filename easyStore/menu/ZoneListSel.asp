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

SUB CreaSelectZone(strNomeSelect)
	If IsArrayEmpty(Session("Zone"))=True OR TipoUtente>=0 Then		'Redazione
		Dim ZonaBmk, ZonaCOD
		Dim VediRiga
		Dim arrZone, totZone
		Dim rsZone, SQLZone
		
		Set rsZone = Server.CreateObject("ADODB.Recordset")
		SQLZone = "SELECT MappaElenco.MappaElencoID, MappaElenco.MappaNome"& LangArea&", MappaAree.MappaAreaID, MappaAree.AreaNome"& LangArea&", Categoria.CategoriaID"
		SQLZone = SQLZone  & eSJoinSQL & eSSelectSQL
		If CategoriaCod<>"" AND CategoriaCod<>CategoriaCODNavPred Then
			SQLZone = SQLZone  & " AND left(Categoria.Categoria"&extDb&", " & len(categoriaCod)&")='" & categoriaCod & "'"
		End if
		SQLZone = SQLZone  & " ORDER BY MappaElenco.MappaNome" & LangAreaPred & ", AreaNome"& LangAreaPred
		rsZone.Open SQLZone, Connection, adOpenStatic, AdLockReadOnly
	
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
	If TotZone="" OR IsNull(TotZone) Then TotZone = -1
	If TotZone>-1 Then 
		ZonaBmk = "0"
	%>

<select name="<%= strNomeSelect %>" class="form-control" size="1">
  <option value="" ><%= lscegli %></option>
  <% 
	  For Box_i=0 to TotZone
		MappaElencoID = arrZone(0,Box_i)
		MappaAreaID = arrZone(2,Box_i)
		If MappaAreaID="" OR IsNull(MappaAreaID) Then MappaAreaID = 0
		ZonaCod = CampiFixed(MappaElencoID,6,"D") &  CampiFixed(MappaAreaID,6,"D")
		VediRiga = False
		If CategoriaID = left(arrZone(4,Box_i),len(CategoriaID)) AND ZonaBmk<>ZonaCod Then VediRiga = True
		If ModuloID<>2 AND ZonaBmk<>ZonaCod Then VediRiga = True
		
		If ZonaOptGroup<>arrZone(0,Box_i) Then
			If ZonaOptGroup<>"" THEN Response.write "</optgroup>"
			ZonaOptGroup = arrZone(0,Box_i)
			Response.Write ("<optgroup label="""& arrZone(1,Box_i) &""">") 
		End If
		If VediRiga = True Then 
		  ZonaBmk = ZonaCod
	%>
  <option value="<%= ZonaCod %>" <%= selected(ZonaCod, request("ZonaCod")) %>><%= arrZone(3,Box_i) %></option>
  <% 
		End If
	Next 
	Response.Write("</optgroup>") %>
</select>
<% 
	End If 
END SUB

CreaSelectZone("ZonaCod")
%>
