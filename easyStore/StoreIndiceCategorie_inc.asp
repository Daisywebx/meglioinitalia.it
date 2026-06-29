<%
'*** REV Silvia 2020-12-29

BoxStile = ""		'se lo stile deve essere solo "box" lasciare vuoto
BoxColStile = "col-lg-4 col-md-6 col-sm-6"
BoxIcoPerc = "square/" 'opzioni: min/ square/  rect/ vert/ oppure "" (misura stabilita da configurazione)
If BoxIcoPerc= "" Then
  IcoW = CatIcoW
  IcoH = CatIcoH
Else
  IcoW = BoxIcoSquareW
  IcoH = BoxIcoSquareW
End If
If CropImmagine = 0 Then
	IcoClass = "object-fit-contain"
Else
	IcoClass = "object-fit-cover"
End if


'*** riscrittura Silvia 07-11-20148
If MostraIcoCategorie = True Then
	'*** FILTRO
	SelectSQL = " WHERE CatSchede.SchVisibile='1'"
	If eSUtenteSchedeRis>0 AND TipoUtente<eSUtenteSchedeRis Then
		SelectSQL = SelectSQL & " AND Settore.SettoreVisibilita=1 AND CatVisibilita=1"
	Else
		SelectSQL = SelectSQL & " AND (Settore.SettoreVisibilita>0 AND Settore.SettoreVisibilita<3)  AND CatVisibilita>0"	'seleziona anche riservate, esclude archivio
	End If
	If len(PageCod)=3 Then		'mostra icone categorie
		SelectSQL = SelectSQL & " AND Settore.SettoreCOD='"& PageCod &"' " 
		'SelectSQL = SelectSQL & " AND (CatSchede.SubCatID=0 Or IsNull(CatSchede.SubCatID))"
	ElseIf len(PageCod)=6 Then	 						'mostra icone sottocategorie
		SelectSQL = SelectSQL & " AND Categoria.CategoriaCOD='"& PageCod &"'" 
	Else 						'mostra icone sottocategorie
		SelectSQL = SelectSQL & " AND SubCatVisibilita=1"
		SelectSQL = SelectSQL & " AND SottoCategoria.SubCatCOD='"& PageCod &"'" 
	End If
	If eSUtenteSchedeRis>=TipoUtente AND bolRiservato=True Then
		SelectSQL = SelectSQL & " AND CatSchede.SchRiservato='1'"
	Else
		If eSUtenteSchedeRis>0 Then SelectSQL = SelectSQL & " AND CatSchede.SchRiservato='0'" 
	End If
	
	'''*** JOIN
	If CnfStoreCategorieMulti = True  Then
		JoinSQL = "CatSchede LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
		CnfCategorieTbl = "CatSchedexCategoria"
	Else
		JoinSQL = "CatSchede"
		CnfCategorieTbl = "CatSchede"
	End If
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
	JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
	
	'*** Lettura DB
	If len(PageCod)=3 Then '*** mostra icone categorie  (liv2)
		SQL = "SELECT DISTINCT(Categoria.CategoriaCOD), Categoria.CatNome"& LangArea&", Categoria.CatDescr"& LangArea&", Categoria.CatIco, MAX(CatSchede.SchFotoM), Settore.SettoreNome"& LangArea
		If Lang<>LangPred Then
			SQL = SQL & ", Categoria.CatNome"& LangAreaPred &", Categoria.CatDescr"& LangAreaPred &", Settore.SettoreNome"&LangAreaPred 
		End If
		SQL = SQL & " FROM " & JoinSQL & SelectSQL
		SQL = SQL & " GROUP BY Categoria.CategoriaCOD"  '& ", Categoria.CatNome"& LangArea&", Categoria.CatDescr"& LangArea&", Categoria.CatIco, Settore.SettoreNome"& LangArea& ", Categoria.CatList"
		If Lang<>LangPred Then
			SQL = SQL & ", Categoria.CatNome"& LangAreaPred &", Categoria.CatDescr"& LangAreaPred &", Settore.SettoreNome"&LangAreaPred 
		End If
		SQL = SQL & " ORDER BY Categoria.CatList"
	Else	' mostra icone sottocategorie (liv3)
		SQL = "SELECT Categoria.CategoriaCOD, Categoria.CatNome"& LangArea&", SottoCategoria.SubcatDescr"& LangArea&", SottoCategoria.SubcatIco, CatSchede.SchFotoM, Settore.SettoreNome"& LangArea&", SottoCategoria.SubcatCOD, SottoCategoria.SubcatNome"& LangArea 
		If Lang<>LangPred Then
			SQL = SQL & ", Categoria.CatNome"& LangAreaPred &", SottoCategoria.SubcatDescr"& LangAreaPred &", Settore.SettoreNome"& LangAreaPred &", SottoCategoria.SubcatNome"& LangAreaPred
		End If
		SQL = SQL & " FROM " & JoinSQL & SelectSQL
		SQL = SQL & " GROUP BY Categoria.CategoriaCOD, Categoria.CatNome"& LangArea&", SottoCategoria.SubcatDescr"& LangArea&", SottoCategoria.SubcatIco, Settore.SettoreNome"& LangArea&", SottoCategoria.SubcatCOD, SottoCategoria.SubcatNome"& LangArea &", SubcatList"
		If Lang<>LangPred Then
			SQL = SQL & ", Categoria.CatNome"& LangAreaPred &", SottoCategoria.SubcatDescr"& LangAreaPred &", Settore.SettoreNome"& LangAreaPred &", SottoCategoria.SubcatNome"& LangAreaPred
		End If
		SQL = SQL & " ORDER BY SubcatList, "& CnfCategorieTbl &".SchList"
	End If
'	Response.Write(CAtegoriaCOD)
'	Response.Write(SQL)
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		arrRecord = rs.GetRows()
		TotRecord = UBOUND(arrRecord,2)
		TotRecord = cint(TotRecord)
	Else
		TotRecord = -1
	End If
	rs.close
	If TotRecord=-1 Then
		Response.Write("<p>" & msgNoRecords) 
	ElseIf TotRecord=0 AND TipoUtente=999 Then 
		'''***reindirizza se categoria unica
		SettoreNome = arrRecord(5,0)
		CategoriaNome = arrRecord(1,0)	
		If Lang<>LangPred Then
			If len(PageCod)=3  Then
				If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = arrRecord(8,0)
				If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome= arrRecord(6,0)
			Else
				If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = arrRecord(10,0)
				If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome= arrRecord(8,0)
			End if
		End if	
		BoxLink = CreaLinkCategoria(ModuloID,SettoreNome, CategoriaNome, "", arrRecord(0,0), lang, 1 )
		Response.Redirect BoxLink
	ElseIf TotRecord>-1 Then
		If TotRecord <3 Then boxcontstile = "justify-content-center"
		Response.Write("<div id=""boxcategoria-cont""><div class=""row flex-container"">")
		FOR i=0 TO TotRecord
			SettoreNome = arrRecord(5,i)
			CategoriaNome = arrRecord(1,i)		
			If Lang<>LangPred Then
				If len(PageCod)=3  Then
					If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = arrRecord(8,i)
					If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome= arrRecord(6,i)
				Else
					If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = arrRecord(10,i)
					If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome= arrRecord(8,i)
				End if
			End if
			
			'*** Boxico
			BoxIco = arrRecord(3,i)
			
			If BoxIco<>"" AND Instr(BoxIco,"/easyUp/")=0 Then 
			  If BoxIcoPerc = "" Then
				BoxIco = "/easyUp/categorie/" & replace(BoxIco,"_m.",".")
			  Else
				If instr(BoxIco,"_m.") = 0 Then BoxIco = replace(BoxIco,".","_m.")
				BoxIco = "/easyUp/categorie/" & BoxIcoPerc & Boxico
			  End If
			Else
				If BoxIco<>"" Then BoxIco = replace(BoxIco, "/min/", "/" & BoxIcoPerc)
			End If
			If BoxIco="" OR IsNull(BoxIco) OR bolEsisteImg(BoxIco)=False Then
				If BoxIcoPerc="" Then
					BoxIco = eSImgPerc & BoxIcoPerc & replace(arrRecord(4,i),"_m.",".")	
				Else		'ritaglio
					BoxIco = eSImgPerc & BoxIcoPerc & arrRecord(4,i)	
				End If
			End If
			If BoxIco="" OR IsNull(BoxIco) OR bolEsisteImg(BoxIco)=False Then Boxico = NoFotoStore
			
			If len(Pagecod)=6 Then
			'If BoxID<>0 AND Not IsNull(BoxID) Then 'mostra sottocategorie (liv3)
				BoxID = arrRecord(6,i)	'SubcatID
				BoxTitolo = arrRecord(7,i)
				BoxTesto = ""
			Else
				BoxID = arrRecord(0,i)
				BoxTitolo = CategoriaNome
				BoxTesto = arrRecord(2,i)
				BoxTesto = FncDescrBreve(BoxTesto,20)
			End If
			BoxLink = CreaLinkCategoria(ModuloID,SettoreNome, CategoriaNome, "", BoxID, lang, 1 )
			%>

<div class="<%= BoxColStile %>">
  <div class="box boxcategoria <%= BoxStile %> clearfix">
    <div class="boxico"><a href="<%= BoxLink %>"><img src="<%= BoxIco %>" class="<%= IcoClass %>" style="max-width:100%; max-height:100%" alt="<%= BoxTitolo %>" title="<%= BoxTitolo %>"  width="<%= icoW %>" height="<%= IcoH %>"></a></div>
    <div class="boxcontent"><a href="<%= BoxLink %>">
      <h3 class="boxtitolo"><%= BoxTitolo %></h3>
      <div class="boxtesto"><%= BoxTesto %></div>
      </a> </div>
    <div class="boxlink"><a class="btn btn-lg" href="<%= BoxLink %>"><span><%= lCompraVedi %></span></a></div>
  </div>
</div>
<!--box - column-->
<% 
	  Next 
	  Response.Write("</div><!--/ row--></div><!--/ boxcategoria-cont-->")
	End If 	'''TotRecord>-1
End If	'MostraIcoCategorie

%>
