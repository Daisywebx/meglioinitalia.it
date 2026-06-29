<%
SUB CreaCheckboxCategorie(strNomeSelect)
'*** Revisione 18-1-2018 
	Dim arrCategoria, TotCategoria
	Dim Liv1COD, Liv2COD
	Dim SqlCat, rsCat
	Dim i_cat, NumDuplicati
	
	Liv1COD = ""
	Liv2COD = ""
	Liv1Eti = ""
	If CnfCategorieMultiple = True Then
		modTab ="CatSchedexCategoria"
	Else
		modTab = "CatSchede" 
	End If
	
	SqlCat = "SELECT Categoria.CategoriaCOD, Settore.SettoreNome" & LangAreaPred &", Categoria.CatNome" & LangAreaPred &", Count(" & modTab & ".CategoriaID) AS NumDuplicati"
	SqlCat = SqlCat & " FROM (Settore RIGHT JOIN (" & modTab & " RIGHT JOIN Categoria ON " & modTab & ".CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID)"
	SqlCat = SqlCat & " WHERE (Settore.ModuloID=2 OR Settore.ModuloID=0)"
	SqlCat = SqlCat & " GROUP BY " & modTab & ".CategoriaID, "& modTab &".SubcatID, Settore.SettoreNome" & LangAreaPred &", Categoria.CatNome" & LangAreaPred &", SettoreList, CatList"
	SqlCat = SqlCat & " ORDER BY SettoreList, CatList"
'	Response.Write(SqlCat)
'	Response.End
	Set rsCat = Server.CreateObject("ADODB.Recordset")
	rsCat.Open SqlCat, Connection, adOpenForwardOnly, adLockReadOnly
	If rsCat.EOF Then
		TotCategoria = -1
	Else
		arrCategoria = rsCat.GetRows()
		TotCategoria = cint(UBOUND(arrCategoria,2))
	End If
	rsCat.Close
	Set rsCat = Nothing 
	
	Response.Write("<div class=""row"">")
	For i_cat = 0 to TotCategoria
		RigaCOD = arrCategoria(0, i_cat)
		NumDuplicati = cdbl(arrCategoria(3, i_cat))	
		If NumDuplicati>0 Then 'conteggio
		  If Liv1COD <> left(RigaCOD,3) Then
			  If Liv1COD<>"" Then Response.Write("</div>")	''chiudo colonna precedente
			  Liv1COD = left(RigaCOD,3)
			  'If Liv1Eti<>arrCategoria(1, i_cat) Then
				  Liv1Eti = arrCategoria(1, i_cat)
				  Response.Write("<div class=""col-sm-6"">")	''apro colonna50
				  Response.Write("<h6>" & Liv1Eti & "</h6>")
			  'End If
		  End If	
		  If Liv2COD <> left(RigaCOD,6) Then
			  Liv2COD =  left(RigaCOD,6)
			  Liv2Eti = arrCategoria(2, i_cat)
		  End If	
		  %>
		<div class="radio"><label><input type="radio" name="<%= strNomeSelect %>" id="<%= strNomeSelect %>_<%= i_cat %>" value="<%= RigaCOD %>" <%= checked(CategoriaCOD, RigaCOD) %>>&nbsp;<%= Liv2Eti %></label></div>
	  <% End If 'NumDuplicati
	Next 
	Response.Write("</div></div>")	''chiudo ultima colonna + row
End SUB
CreaCheckboxCategorie("CategoriaCOD")
%>
