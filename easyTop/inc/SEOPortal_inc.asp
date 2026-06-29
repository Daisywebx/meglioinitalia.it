<% 
'***FILTRI
cong = " WHERE "
If visibilita="1" Then
	SelectSQL = cong & " POvisibile='1'"
	cong = " AND "
ElseIf visibilita="0" Then
	SelectSQL = cong & " POvisibile='0'"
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
        SelectSQL = SelectSQL & concat & " ( (POAzienda LIKE '%"& arrCerca(i) &"%')  OR (MetaDescr"&LangArea&" LIKE '%"& arrCerca(i) &"%') OR (Keywords"&LangArea&" LIKE '%"& arrCerca(i) &"%' ))"
        concat = " AND "
    Next
    SelectSQL = SelectSQL & ")"
    strLink = strLink & "&strCerca=" & strCerca
End If

SQL = "SELECT COUNT(PortaleID) as conta "
SQL = SQL & " FROM Portale LEFT JOIN Categoria ON Portale.CategoriaID=Categoria.CategoriaID"
SQL = SQL & SelectSQL
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta = cint(rs("conta"))
rs.close
If conta=0 Then
    Response.Write("<p>Nessun risultato trovato</p>")
Else
    Response.Write("<p>Sono stati trovati <strong>"& conta&" risultati</strong></p>")
End If

CreaPaginazione pg, conta, Paging, 10, strLink 

SQL = "SELECT Portale.PortaleID, CategoriaCOD, POAzienda, POAnteprima, MetaDescr" & LangArea & ", Keywords" & LangArea & ", POSlug, CatNome"&LangAreaPred
SQL = SQL & " FROM Portale LEFT JOIN Categoria ON Portale.CategoriaID=Categoria.CategoriaID"
SQL = SQL & SelectSQL
If ordina="Titolo" Then
    SQL = SQL & " ORDER BY POAzienda"
ElseIf ordina="Titolo DESC" Then
    SQL = SQL & " ORDER BY POAzienda DESC"
ElseIf ordina="ID" Then
    SQL = SQL & " ORDER BY Portale.PortaleID" 
ElseIf ordina="categoria" Then
    SQL = SQL & " ORDER BY CatNome" & LangAreaPred 
ElseIf ordina="ID DESC" Then
    SQL = SQL & " ORDER BY Portale.PortaleID DESC"
Else
    SQL = SQL & " ORDER BY POAzienda ASC"      
' Else
'     SQL = SQL & " ORDER BY PageCod, Titolo" & LangArea 
End If
SQL = SQL & " LIMIT " & (Paging*(pg -1))& ", " & Paging
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection

If Not rs.EOF Then
    Response.Write("<div class=""h_title3"">easyPortal</div>")
    Response.Write(IntestazTbl)
    Response.Write(IntestazColonna)
    row = 0
    Do While Not rs.EOF  AND row < Paging
        PortaleID = rs("PortaleID")
        row = row + 1 
        If (row MOD 2)<> 0 Then ' colore righe alternate 
            bg = "bg2"
        Else
            bg =" bg1"
        End If
        If Request("PortaleID") = cstr(PortaleID) Then 
            bg = " class=""bg-success"" "
        Else
            bg = ""
        End If
        If ModURLRewrite = True Then
            MostraUrl = True
        Else
            MostraUrl = False
        End If
		
        PageTitolo = rs("POAzienda")
		PageSEO = rs("Keywords" & LangArea)
		PageMetaDescr = rs("MetaDescr" & LangArea)
        CategoriaCOD = rs("CategoriaCOD")
        If rs("POSlug")<>"" Then 
			PaginaURLRewrite = rs("POSlug")
		Else
			PaginaURLRewrite = CreaSlug(PageTitolo)
		End If

		'PagePreview = rs("Anteprima" & LangArea)
		LinkVedi = CreaLinkPortal(PaginaURLRewrite, PortaleID, lang)
		LinkModifica = "/easyPortal/POSEOMod.asp?back=key&PortaleID="& PortaleID & "&pg="&pg &strLink
		CreaSnippet 1,PortaleID
        If len(SnippetTitolo)>65 Then SnippetTitolo = left(SnippetTitolo,65) & "..."
		If len(SnippetTesto)>160 Then SnippetTesto = left(SnippetTesto,160) & "..."
        Response.Write("<tr "& bg & ">"& vbcrlf)
        Response.Write("<td><a href="""& LinkVedi &""" target=""_blank""><strong>" & PortaleID & "</strong></a></td>")
        Response.Write("<td class=""text-center""><a class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:2px 4px;"" href=""" & LinkModifica & """><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></a></td>")
        Response.Write("<td class=""small"">"& rs("CatNome" & LangAreaPred) &"</td>")
        Response.Write("<td><strong>" & PageTitolo&"</strong>")
        If ModURLRewrite=True Then
            Response.Write("<br /><span class=""text-primary "" title="""& etiURLRewrite &""" ><i>" & PaginaURLRewrite &"</i></span>")
        End If
        Response.Write("</td>")
		Response.Write("<td><button type=""button"" class=""btn btn-success"" data-bs-toggle=""modal"" title=""Simulazione snippet"" data-bs-toggle=""tooltip"" data-bs-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fab fa-google"" aria-hidden=""true""></i></button></td>")
        'Response.Write("<td>" & PageSEO &"</td>")
        Response.Write("<td>" & SearchOnGoogle(PageSEO,"|") &"</td>")
        Response.Write("<td>" & SearchOnGoogle(PageMetaDescr,"|") &"</td>")
        Response.Write("</tr>" & vbcrlf)
        rs.MoveNext
    Loop
    Response.Write("</table>" & vbcrlf)
End If
rs.close 
%>