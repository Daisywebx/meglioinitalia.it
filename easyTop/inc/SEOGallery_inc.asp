<% 
strTitolo = "Titolo immagine"
'***FILTRI
cong = " WHERE "
If visibilita="1" Then
	SelectSQL = cong & " Gallery.eGvisibile="& strTrue&" AND SettoreVisibilita=1 AND CatVisibilita=1 " 
	cong = " AND "
ElseIf visibilita="0" Then
	SelectSQL = cong & " (Gallery.eGvisibile="& strFalse&" OR SettoreVisibilita=0 OR CatVisibilita=0)"
	cong = " AND "
End If

If CategoriaCOD<>"0" Then
	If len(CategoriaCOD)>6 Then
		SelectSQL = SelectSQL & cong & " Sottocategoria.SubcatCOD='" & CategoriaCOD & "'" 
	Else
		SelectSQL = SelectSQL & cong & " Categoria.CategoriaCOD='" & CategoriaCOD & "'" 
	End If
	cong = " AND "
End If
If statusKeywords="1" Then
	SelectSQL = SelectSQL & cong & " (EGKeywords"& LangArea &"='' OR IsNull(EGKeywords"& LangArea & "))"
	cong = " AND "
End If
If statusKeywords="2" Then
	SelectSQL = SelectSQL &cong & " EGKeywords"& LangArea &"<>''"
	cong = " AND "
End If
If len(strCerca)>1 Then
	SelectSQL = SelectSQL & cong & " ("
	cong = " AND "
	concat = ""
	For i=0 To MaxCerca
		SelectSQL = SelectSQL & concat & " ( (eGTitolo" & LangArea & " LIKE '%"& arrCerca(i) &"%')  OR (eGDescrizione"&LangArea&" LIKE '%"& arrCerca(i) &"%') OR (eGkeywords"&LangArea&" LIKE '%"& arrCerca(i) &"%' ))"
		concat = " AND "
	Next
	SelectSQL = SelectSQL & ")"
	strLink = strLink & "&strCerca=" & strCerca
End If

'*** JoinSQL = "Gallery"
If CnfGalleryCategorieMulti = True Then	
	CnfCategorieTbl = "GalleryxCategoria"
Else
	CnfCategorieTbl = "Gallery"	
End If
'*** Categorie
JoinSQL = "Gallery"
If CnfGalleryCategorieMulti = True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN GalleryxCategoria ON Gallery.GalleryID = GalleryxCategoria.GalleryID"
End If
'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
'End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
JoinSQL = " FROM " & JoinSQL

SQL = "SELECT COUNT(Gallery.GalleryID) as conta " 
SQL = SQL & JoinSQL & SelectSQL
'Response.Write(SQL & "<br /><br />")
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta = cint(rs("conta"))
rs.close
If conta=0 Then
	Response.Write("<p>Nessun risultato trovato</p>")
Else
	Response.Write("<p>Sono stati trovati <strong>"& conta&" risultati</strong></p>")
End If
Response.Write("<div class=""text-center"">")
CreaPaginazione pg, conta, Paging, 10, strLink 
Response.Write("</div>")
If conta>0 Then
  SQL = "SELECT GalleryID, eGTitolo" & LangArea & ", eGkeywords" & LangArea & ", CatTitle" & LangArea & ", SettoreNome" & LangArea & ", CatNome" & LangArea  & ", Settore.SettoreID, Categoria.CategoriaCOD, CatTitle" & LangArea & ", CatDescr" & LangArea & ", SettoreSEO" & LangArea & ", MenuPos"
  SQL = SQL & JoinSQL & SelectSQL
  If ordina="Titolo" Then
	  SQL = SQL & " ORDER BY eGTitolo" & LangArea 
  ElseIf ordina="Titolo DESC" Then
	  SQL = SQL & " ORDER BY eGTitolo" & LangArea & " DESC"
  ElseIf ordina="ID" Then
	  SQL = SQL & " ORDER BY GalleryID" 
  ElseIf ordina="ID DESC" Then
	  SQL = SQL & " ORDER BY GalleryID DESC" 
  Else
	  SQL = SQL & " ORDER BY Settore.SettoreList, Categoria.CatList, eGTitolo"& LangArea
  End If
  SQL = SQL & " LIMIT " & (Paging*(pg-1))& ", " & Paging

'	Response.Write(SQL & "<br /><br />")
'	Response.End
'	Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  
  If Not rs.EOF Then
	  Response.Write("<div class=""h_title3"">"& MostraModuloEti &"</div>")
	  Response.Write(IntestazTbl)
	  Response.Write(IntestazColonna)
	  CategoriaBmk = ""
	  Do While Not rs.EOF 
		  rowcount = rowcount+1
		  strSezAttiva = LabelMenu(rs("menuPos"))
		  If CategoriaBmk<> rs("CategoriaCOD") Then
			  CategoriaBmk =  rs("CategoriaCOD")
			  CategoriaNome = rs("SettoreNome" & LangArea)
			  If rs("CatNome" & LangArea)<>CategoriaNome Then CategoriaNome = CategoriaNome & " - " & rs("CatNome" & LangArea)
			  CategoriaSEO = rs("CatDescr" & LangArea)
			  If CategoriaSEO="" Or IsNull(CategoriaSEO) Then CategoriaSEO = rs("SettoreSEO" & LangArea)
			  If CategoriaSEO="" Or IsNull(CategoriaSEO) Then
				  CategoriaSEO = CategoriaNome & " " & defaultDescription
			  End If
			  CategoriaCOD = rs("categoriaCOD")
			  Response.Write("<tr class=""bg3"">"& vbcrlf)
			  Response.Write("<td>"& CategoriaCOD &"</td><td><a class=""btn btn-warning"" href=""/easyAdmin/categorie/CategorieKeywords.asp?COD=" & CategoriaBmk & """ alt="""& etiModifica &""" title="""& etiModifica &""" style=""padding:2px 4px;""><img src=""/easyAdmin/dashboard/images/icoSEO2.png""></a></td><td nowrap=""nowrap"">"& strSezAttiva &"</td><td><strong>"& ucase(CategoriaNome) & "</strong></td><td>&nbsp;</td><td colspan=""2"">"&CategoriaSEO&"</td>")
			  Response.Write("</tr>" & vbcrlf)
		  Else
			CategoriaSEO = rs("CatDescr" & LangArea)
			If CategoriaSEO="" Or IsNull(CategoriaSEO) Then CategoriaSEO = rs("SettoreSEO" & LangArea)
			If CategoriaSEO="" OR IsNull(CategoriaSEO) Then
				CategoriaSEO = CategoriaNome & " " & defaultDescription
			End If
			
		  End If
		  ''********* Costruisco Parole chiave indispensabili 
		  GalleryID = rs("GalleryID")
		  TrovaNomeCategoriaFull CategoriaCOD,lang
		  PageSEO = rs("eGkeywords" & LangArea)
		  PageMetaDescr = CategoriaSEO
		  PageTitolo = rs("eGTitolo" & LangArea)
		  'PagePreview = rs("Anteprima" & LangArea)
		  LinkVedi = "/easyGallery/PhotoGallery.asp?GalleryID="& GalleryID
		  LinkModifica = "/easyGallery/GalleryMod.asp?back=key&GalleryID="& GalleryID & "&pg="&pg &strLink
		  CreaSnippet 4,GalleryID


          If len(SnippetTitolo)>65 Then SnippetTitolo = left(SnippetTitolo,65) & "..."
		  If len(SnippetTesto)>160 Then SnippetTesto = left(SnippetTesto,160) & "..."

		  rowCount = rowCount + 1
		  Response.Write("<tr>"& vbcrlf) 
		  Response.Write("<td  align=""right""><a href=""" & LinkVedi &""" target=""_blank""><strong>" & GalleryID & "</strong></a></td>")
		  Response.Write("<td class=""text-center""><a class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:2px 4px;"" href=""" & LinkModifica &IDcollegatoVal& """><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></a></td>")
		  Response.Write("<td class=""text-center"">"& strSezAttiva &"</td>")
		  Response.Write("<td>" & rs("eGTitolo" & LangArea) &"&nbsp;</td>")
		  Response.Write("<td><button type=""button"" class=""btn btn-success"" data-bs-toggle=""modal"" title=""Simulazione snippet"" data-bs-toggle=""tooltip"" data-bs-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fab fa-google"" aria-hidden=""true""></i></button></td>")
		  Response.Write("<td>" & PageSEO & "</td>")
		  'Response.Write("<td >"& CategoriaSEO &"</td>")
		  Response.Write("</tr>" & vbcrlf)
		  rs.MoveNext
	  Loop

  End If
  rs.close
End If		'conta>0
Response.Write("</table>" & vbcrlf)
%>