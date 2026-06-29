<% 
Dim EventiID

strTitolo = "Titolo Evento"
'***FILTRI
cong = " WHERE "
If visibilita="1" Then
	SelectSQL = cong & " EventiVisibile="& strTrue 
	cong = " AND "
ElseIf visibilita="0" Then
	SelectSQL = cong & " EventiVisibile="& strFalse
	cong = " AND "
End If

If CategoriaCOD<>"0" Then
  If len(CategoriaCOD)=9 Then
	  SelectSQL = SelectSQL & cong & " Sottocategoria.Subcat"& extDB&"='" & CategoriaCOD & "'" 
  Else
	  SelectSQL = SelectSQL & cong & " Categoria.Categoria"& extDB&"='" & CategoriaCOD & "'" 
  End If
  cong = " AND "
End If
If statusKeywords="1" Then
    SelectSQL = SelectSQL & cong &" (EventiKeywords"& LangArea &"='' OR IsNull(EventiKeywords"& LangArea & "))"
	cong = " AND "
End If
If statusKeywords="2" Then
    SelectSQL = SelectSQL & cong &" (Keywords"& LangArea &"<>'')"
	cong = " AND "
End If

'If opzNewsCalendario = True Then
'    SelectSQL = SelectSQL & cong &" datainizio<= Curdate()  AND (datafine>= Curdate()  OR IsNull(datafine))"
'	cong = " AND "
'End If
If len(strCerca)>1 Then
    SelectSQL = SelectSQL & cong & " ("
    cong = " AND "
	concat = ""
    For i=0 To MaxCerca
        SelectSQL = SelectSQL & concat & " ( (EventiTitolo" & LangArea & " LIKE '%"& arrCerca(i) &"%')  OR (EventiAnteprima"&LangArea&" LIKE '%"& arrCerca(i) &"%') OR (Keywords"&LangArea&" LIKE '%"& arrCerca(i) &"%' ))"
        concat = " AND "
    Next
    SelectSQL = SelectSQL & ")"
    strLink = strLink & "&strCerca=" & strCerca
End If

SQL = "SELECT COUNT(Eventi.EventiID) as conta "
SQL = SQL & " FROM ((Eventi LEFT JOIN SottoCategoria ON Eventi.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON Eventi.CategoriaID = Categoria.CategoriaID)"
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

SQL = "SELECT EventiID, EventiTitolo"& LangArea &", EventiAnteprima"& LangArea &", EventiKeywords"& LangArea &", SettoreNome" & LangArea & ", CatNome" & LangArea  & ", Settore.SettoreID, Categoria.Categoria"& extDB&", CatSEO" & LangArea & ", CatTitle" & LangArea & ", CatSEO" & LangArea & ", SettoreSEO" & LangArea & ", SubcatCOD, SubcatNome"& LangArea
SQL = SQL & " FROM ((Eventi LEFT JOIN SottoCategoria ON Eventi.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON Eventi.CategoriaID = Categoria.CategoriaID)"
SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
SQL = SQL & SelectSQL

If ordina="Titolo" Then
	SQL = SQL & " ORDER BY SettoreList, CatList, EventiTitolo" & LangArea 
ElseIf ordina="Titolo DESC" Then
	SQL = SQL & " ORDER BY SettoreList, CatList,EventiTitolo" & LangArea & " DESC"
ElseIf ordina="ID" Then
	SQL = SQL & " ORDER BY SettoreList, CatList, EventiID"
ElseIf ordina="ID DESC" Then
	SQL = SQL & " ORDER BY SettoreList, CatList,EventiID DESC"
Else
	SQL = SQL & " ORDER BY SettoreList, CatList, EventiList"
End If

SQL = SQL & " LIMIT " & (Paging*(pg-1))& ", " & Paging
'Response.Write(SQL & " - 409<br /><br />")
'Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly

If Not rs.EOF Then
	CategoriaBmk = ""
	Response.Write("<div class=""h_title3"">easyEvents</div>")
	Response.Write(IntestazTbl)
	Response.Write(IntestazColonna)
    row = 0
	Do While Not rs.EOF  AND rowCount < Paging
		rowcount = rowcount+1
		If CategoriaBmk<> rs("Categoria" & extDB) Then
			CategoriaBmk = rs("Categoria" & extDB)
			SettoreBmk = left(CategoriaBmk,3)
			SubcatBmk = rs("Subcat" & extDB)
			CategoriaNome = rs("SettoreNome" & LangArea)
			If rs("CatNome" & LangArea)<>CategoriaNome Then CategoriaNome = CategoriaNome & "<br />" & rs("CatNome" & LangArea)
			CategoriaSEO = rs("CatSEO" & LangArea)
			If CategoriaSEO="" Or IsNull(CategoriaSEO) Then CategoriaSEO = rs("SettoreSEO" & LangArea)
			CategoriaCOD = rs("CategoriaCOD")
			TrovaNomeCategoriaFull CategoriaCOD,lang
			Response.Write("<tr class=""bg3"">"& vbcrlf)
			Response.Write("<td >&nbsp;</td><td align=""center""><a class=""btn btn-warning"" href=""/easyAdmin/categorie/CategorieKeywords.asp?COD=" & CategoriaBmk & """ alt="""& etiModifica &""" title="""& etiModifica &""" style=""padding:2px 4px;""><img src=""/easyAdmin/dashboard/images/icoSEO2.png""></a></td><td >&nbsp;</td><td><strong>"& ucase(CategoriaNome) & "</strong></td><td><span style=""color: #FF0000"">"&CategoriaSEO&"</span></td>")
			Response.Write("</tr>" & vbcrlf)
			Response.Write(IntestazColonna)
			PageMetaDescr = CategoriaSEO
		Else
		  CategoriaSEO = rs("CatSEO" & LangArea)
		  If CategoriaSEO="" Or IsNull(CategoriaSEO) Then CategoriaSEO = rs("SettoreSEO" & LangArea)
		End If
		EventiID = rs("EventiID")

		PageSEO = rs("EventiKeywords" & LangArea)
		PageTitolo = rs("EventiTitolo" & LangArea)
		PagePreview = rs("EventiAnteprima" & LangArea)
		
		CreaSnippet 6, EventiID
        If len(SnippetTitolo)>65 Then SnippetTitolo = left(SnippetTitolo,65) & "..."
		If len(SnippetTesto)>160 Then SnippetTesto = left(SnippetTesto,160) & "..."
		LinkModifica = "/easyEvents/EventiMod.asp?back=key&EventiID="& EventiID & "&pg="&pg &strLink
		LinkVedi = SnippetLink
		
		Response.Write("<tr>"& vbcrlf)
		Response.Write("<td valign=""top"" align=""right""><a href=""" & LinkVedi &""" target=""_blank""><strong>" & EventiID &CategoriaCOD &"</strong></a></td>")
		Response.Write("<td class=""text-center""><a class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:2px 4px;"" href=""" & LinkModifica &IDcollegatoVal& """><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></a></td>")
		Response.Write("<td><button type=""button"" class=""btn btn-success"" data-bs-toggle=""modal"" title=""Simulazione snippet"" data-bs-toggle=""tooltip"" data-bs-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fab fa-google"" aria-hidden=""true""></i></td>")
		Response.Write("<td valign=""top"">" & PageTitolo & "&nbsp;</td>")
		Response.Write("<td valign=""top"">" & rs("EventiKeywords" & LangArea) &"&nbsp;</td>")
		'Response.Write("<td valign=""top"">"& CategoriaSEO &"</td>")
		Response.Write("</tr>" & vbcrlf)
		rs.MoveNext
	Loop
End If
rs.close
Response.Write("</table>" & vbcrlf)
%>