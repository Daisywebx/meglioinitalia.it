<% 
strTitolo = "Titolo Scheda"
'***FILTRI
cong = " WHERE "
If visibilita="1" Then
	SelectSQL = cong & " SchVisibile="& strTrue&" AND SettoreVisibilita=1 AND CatVisibilita=1 " 
	cong = " AND "
ElseIf visibilita="0" Then
	SelectSQL = cong & " (SchVisibile="& strFalse&" OR SettoreVisibilita=0 OR CatVisibilita=0)"
	cong = " AND "
End If
If CategoriaCOD<>"0" Then
	If len(CategoriaCOD)=9 Then
		SelectSQL = SelectSQL & cong & " Sottocategoria.Subcat"& extDB&"='" & CategoriaCOD & "'" 
	Else
		SelectSQL = SelectSQL & cong & " Categoria.Categoria"& extDB&"='" & CategoriaCOD & "'" 
	End If
	cong = " AND "
	'*** completare multi categoria
End If


If SchCollezione>0 Then
	SelectSQL = SelectSQL & cong & " CatSchede.SchCollezione='" & SchCollezione & "'" 
	cong = " AND "
	'*** completare multi categoria
End If

If statusKeywords="1" Then
	SelectSQL = SelectSQL & cong & " (SchKeywords"& LangArea &"='' OR IsNull(SchKeywords"& LangArea & "))"
	cong = " AND "
End If
If statusKeywords="2" Then
	SelectSQL = SelectSQL & cong & " SchKeywords"& LangArea &"<>''"
	cong = " AND "
End If
If len(strCerca)>1 Then
	SelectSQL = SelectSQL & cong & " ("
	cong = " AND "
	concat = ""
	For i=0 To MaxCerca
		SelectSQL = SelectSQL & concat & " ( (SchNome" & LangArea & " LIKE '%"& arrCerca(i) &"%')  OR (CatTitle"&LangArea&" LIKE '%"& arrCerca(i) &"%') OR (SchKeywords"&LangArea&" LIKE '%"& arrCerca(i) &"%' ) OR (SchMetaDescr"&LangArea&" LIKE '%"& arrCerca(i) &"%' ))"
		concat = " AND "
	Next
	SelectSQL = SelectSQL & ")"
	strLink = strLink & "&strCerca=" & strCerca
End If

SQL = "SELECT COUNT(CatSchede.SchedaID) as conta "
SQL = SQL & " FROM ((CatSchede LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
SQL = SQL & SelectSQL
'	Response.Write(SQL & "<br /><br />")
'	Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta = cint(rs("conta"))
rs.close
If conta=0 Then
	Response.Write("<p>Nessun risultato trovato</p>")
Else
	Response.Write("<p>Sono stati trovati <strong>"& conta&" risultati</strong></p>")
End If
CreaPaginazione pg, conta, Paging, 10, strLink 

SQL = "SELECT SchedaID, SchCOD, SchSlug"& LangArea &",  SchNome"& LangArea &", SchAnteprima"& LangArea & ", SchDescr"& LangArea & ", VarNome, SchKeywords"& LangArea &", SchMetaDescr" & LangArea &", Categoria.CategoriaCOD, SubcatCOD, SettoreNome" & LangArea & ", CatNome" & LangArea  & " , SubcatNome"& LangArea  &", SettoreSEO" & LangArea & ", CatSEO" & LangArea  & " , SubcatSEO"& LangArea 
SQL = SQL & " FROM (((CatSchede LEFT JOIN Varianti ON CatSchede.VariantiID = Varianti.VariantiID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
SQL = SQL & SelectSQL

If ordina="Titolo" Then
	SQL = SQL & " ORDER BY SettoreList, CatList, SchNome" & LangArea 
ElseIf ordina="Titolo DESC" Then
	SQL = SQL & " ORDER BY SettoreList, CatList,SchNome" & LangArea & " DESC"
ElseIf ordina="ID" Then
	SQL = SQL & " ORDER BY SettoreList, CatList, SchedaID"
ElseIf ordina="ID DESC" Then
	SQL = SQL & " ORDER BY SettoreList, CatList,SchedaID DESC"
Else
	SQL = SQL & " ORDER BY SettoreList, CatList, SchList"
End If

If BaseDatiSito = "MySql" Then
	SQL = SQL & " LIMIT " & (Paging*(pg-1))& ", " & Paging
End If	
'Response.Write(SQL & " - 77<br /><br />")
'Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly

If Not rs.EOF Then
	If BaseDatiSito = "MSAccess" Then 
		rs.PageSize = Paging    ' n&deg; items per ogni pagina
		rs.AbsolutePage = pg    	' definisce la pagina corrente di visualizzazione dei record
	End If
	CategoriaBmk = ""
	Response.Write("<div class=""h_title3"">easyStore</div>")
	Response.Write(IntestazTbl)
	Response.Write(IntestazColonna)
    row = 0
	Do While Not rs.EOF  AND rowCount < Paging
	  rowcount = rowcount+1
	  If CategoriaBmk<> rs("CategoriaCOD") Then
		  CategoriaBmk = rs("CategoriaCOD" )
		  SettoreBmk = left(CategoriaBmk,3)
		  SubcatBmk = rs("SubcatCOD")
		  CategoriaCOD = rs("CategoriaCOD")
		  If SubcatBmk<>"" And Not IsNull(SubcatBmk) AND SubcatBmk<>"" Then
			  TrovaNomeCategoriaFull SubcatBmk, lang
		  Else
			  TrovaNomeCategoriaFull CategoriaCOD, lang
		  End If
		  Response.Write("<tr class=""bg-warning bg-opacity-25""><td colspan=""8""><strong>"& ucase(NomeCategoriaFull) & "</strong></td></tr>" & vbcrlf)
		 
		End If
		SchedaID = rs("SchedaID")
		PageTitolo = rs("SchNome" & LangArea)
		If PageTitolo = "" Or IsNull(PageTitolo) Then PageTitolo = rs("SchCOD")
		VarNome = rs("VarNome")
		'If VarNome<>"" AND Not IsNull(VarNome) Then PageTitolo = PageTitolo & " " &  VarNome
		PageSEO = rs("SchKeywords" & LangArea)
		PageMetaDescr = rs("SchMetaDescr" & LangArea)
		If PageMetaDescr="" Or IsNull(PageMetaDescr) Then
			If len(CategoriaCOD)=3 Then PageMetaDescr = rs("SettoreSEO" & LangArea)
			If len(CategoriaCOD)=6 Then PageMetaDescr = rs("CatSEO" & LangArea)
			If len(CategoriaCOD)=9 Then PageMetaDescr = rs("SubcatSEO" & LangArea)
		End If
		If PageMetaDescr="" Or IsNull(PageMetaDescr) Then PageMetaDescr = metaDescription
		PagePreview = rs("SchAnteprima" & LangArea)

		If rs("schSlug" & LangArea)<>"" Then 
			PaginaURLRewrite = rs("schSlug" & LangArea)
		Else
			PaginaURLRewrite = CreaSlug(PageTitolo)
		End If

		CreaSnippet 2, SchedaID
		
        If len(SnippetTitolo)>65 Then SnippetTitolo = left(SnippetTitolo,65) & "..."
		If len(SnippetTesto)>160 Then SnippetTesto = left(SnippetTesto,160) & "..."
		LinkModifica = "/easyStore/SEOMod.asp?back=SEO&SchedaID="& SchedaID & "&pg="&pg &strLink
		LinkVedi = SnippetLink
		
		Response.Write("<tr>"& vbcrlf)
		Response.Write("<td  align=""right""><a href=""" & LinkVedi &""" target=""_blank""><strong>" & SchedaID &"</strong></a></td>")
		Response.Write("<td  align=""center""><a class=""btn btn-danger"" href="""& LinkModifica &""" title="""& etiEditSEO1 &"""  style=""padding:4px 6px;""><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></a></td><td>"& rs("SchCOD")&"</td>")
		'Response.Write("<td >" & rs("SchNome" & LangArea) & "</td>")
		
		Response.Write("<td><strong>" & PageTitolo &"</strong>")
        If ModURLRewrite=True Then
            Response.Write("<br /><span class=""text-primary "" title="""& etiURLRewrite &""" ><i>" & PaginaURLRewrite &"</i></span>")
        End If
        Response.Write("</td>")



		Response.Write("<td>"& VarNome &"</td>")
		Response.Write("<td><button type=""button"" class=""btn btn-success"" data-bs-toggle=""modal"" title=""Simulazione snippet"" data-bs-toggle=""tooltip"" data-bs-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fab fa-google"" aria-hidden=""true""></i></td>")
		
		Response.Write("<td >" & rs("SchKeywords" & LangArea) &"&nbsp;</td>")
		Response.Write("<td >"& rs("SchMetaDescr" & LangArea) &"</td>")
		Response.Write("</tr>" & vbcrlf)
		rs.MoveNext
	Loop
End If
rs.close
Response.Write("</table>" & vbcrlf)
%>