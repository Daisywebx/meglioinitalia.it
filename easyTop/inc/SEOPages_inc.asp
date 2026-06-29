<% 
'***FILTRI
cong = " WHERE "
If visibilita="1" Then
	SelectSQL = cong & " visibile='1'"
	cong = " AND "
ElseIf visibilita="0" Then
	SelectSQL = cong & " visibile='0'"
	cong = " AND "
End If

If CategoriaCOD<>"0" Then
    SelectSQL = SelectSQL & cong &" Categoria.CategoriaCOD='" & CategoriaCOD & "'" 
	cong = " AND "
End If
If statusKeywords="1" Then
    SelectSQL = SelectSQL & cong &" (Keywords"& LangArea &"='' OR IsNull(Keywords"& LangArea & "))"
	cong = " AND "
End If
If statusKeywords="2" Then
    SelectSQL = SelectSQL & cong &" (Keywords"& LangArea &"<>'')"
	cong = " AND "
End If
SelectSQL = SelectSQL & cong &" LinkAlternativo=''"
cong = " AND "

'If opzNewsCalendario = True Then
'    SelectSQL = SelectSQL & cong &" datainizio<= Curdate()  AND (datafine>= Curdate()  OR IsNull(datafine))"
'	cong = " AND "
'End If
If len(strCerca)>1 Then
    SelectSQL = SelectSQL & cong & " ("
    cong = " AND "
	concat = ""
    For i=0 To MaxCerca
        SelectSQL = SelectSQL & concat & " ( (Titolo" & LangArea & " LIKE '%"& arrCerca(i) &"%')  OR (MetaDescr"&LangArea&" LIKE '%"& arrCerca(i) &"%') OR (Keywords"&LangArea&" LIKE '%"& arrCerca(i) &"%' ))"
        concat = " AND "
    Next
    SelectSQL = SelectSQL & ")"
    strLink = strLink & "&strCerca=" & strCerca
End If

SQL = "SELECT COUNT(Pages.PageID) as conta "
SQL = SQL & " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
SQL = SQL & SelectSQL
'Response.Write(SQL)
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

SQL = "SELECT Pages.PageID, Pages.PageCod, Titolo" & LangArea & ", Anteprima" & LangArea & ", MetaDescr" & LangArea & ", Keywords" & LangArea & ", UrlRewrite" & LangArea
SQL = SQL & " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
SQL = SQL & SelectSQL
If ordina="Titolo" Then
    SQL = SQL & " ORDER BY Titolo" & LangArea 
ElseIf ordina="Titolo DESC" Then
    SQL = SQL & " ORDER BY Titolo" & LangArea & " DESC"
ElseIf ordina="ID" Then
    SQL = SQL & " ORDER BY Pages.PageID" 
ElseIf ordina="ID DESC" Then
    SQL = SQL & " ORDER BY Pages.PageID DESC" 
Else
    SQL = SQL & " ORDER BY PageCod, Titolo" & LangArea 
End If
SQL = SQL & " LIMIT " & (Paging*(pg -1))& ", " & Paging
'Response.Write(SQL)
rs.Open SQL, Connection

If Not rs.EOF Then
    Response.Write("<div class=""h_title3"">easyPages</div>")
    Response.Write(IntestazTbl)
    Response.Write(IntestazColonna)
    row = 0
    Do While Not rs.EOF  AND row < Paging
        PageID = rs("PageID")
        row = row + 1 
        If (row MOD 2)<> 0 Then ' colore righe alternate 
            bg = "bg2"
        Else
            bg =" bg1"
        End If
        If Request("PageID") = cstr(PageID) Then bg="bg3"
        If ModURLRewrite = True AND rs("URLRewrite" & LangArea)<>"" Then
            MostraUrl = True
        Else
            MostraUrl = False
        End If
		If ModURLRewrite = True AND rs("URLRewrite" & LangArea)<>"" Then 
			PaginaURLRewrite = rs("URLRewrite" & LangArea)
		Else
			PaginaURLRewrite = rs("Titolo" & LangArea)
		End If
		PageSEO = rs("Keywords" & LangArea)
		PageMetaDescr = rs("MetaDescr" & LangArea)
		PageTitolo = rs("Titolo" & LangArea)
		'PagePreview = rs("Anteprima" & LangArea)
		LinkVedi = CreaLinkNews(PaginaURLRewrite, PageID, lang)
		LinkModifica = "/easyPages/PageSEOMod.asp?back=key&PageID="& PageID & "&pg="&pg &strLink
		CreaSnippet 1,PageID
        If len(SnippetTitolo)>65 Then SnippetTitolo = left(SnippetTitolo,65) & "..."
		If len(SnippetTesto)>160 Then SnippetTesto = left(SnippetTesto,160) & "..."
        Response.Write("<tr class="""& bg & """>"& vbcrlf)
        Response.Write("<td><a href="""& LinkVedi &""" target=""_blank""><strong>" & PageID & "</strong></a></td>")
        Response.Write("<td class=""text-center""><a class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:2px 4px;"" href=""" & LinkModifica & """><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></a></td>")
        Response.Write("<td>"& rs("PageCod")&"</td>")
        Response.Write("<td><strong>" & PageTitolo&"</strong>")
        If ModURLRewrite=True Then
            'Response.Write("<br />"& etiURLRewrite &": <strong>" & PaginaURLRewrite &"</strong>")
            Response.Write("<br /><span class=""text-primary "" title="""& etiURLRewrite &""" ><i>" & PaginaURLRewrite &"</i></span>")
        End If
        Response.Write("</td>")
		Response.Write("<td><button type=""button"" class=""btn btn-success"" data-bs-toggle=""modal"" title=""Simulazione snippet"" data-bs-toggle=""tooltip"" data-bs-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fab fa-google"" aria-hidden=""true""></i></button></td>")
        Response.Write("<td>" & PageSEO &"</td>")
        Response.Write("<td>" & PageMetaDescr &"&nbsp;</td>")
        Response.Write("</tr>" & vbcrlf)
        rs.MoveNext
    Loop
    Response.Write("</table>" & vbcrlf)
End If
rs.close 
%>