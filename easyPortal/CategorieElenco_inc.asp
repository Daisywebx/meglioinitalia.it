<%
'*** REV. Silvia 2020-12-2020 
Dim SezCatalogo
Dim BoxLinkSett
Dim ContaCat				'serve per mostrare solo le prime tot categorie
Dim MostraElencoCategorie
Dim SettoreIcoW, SettoreIcoH

If home=True Then
	'SezBoxStile = "col-nopadding mb-3"		'Stile contenitore
	BoxColStile = "col-lg-3 col-sm-4"
	BoxStile = ""		'se non ci sono stili aggiuntivi lasciare vuoto
Else
	SezBoxStile = "mb-3"
	BoxColStile = "col-lg-3 col-md-4 col-sm-6"
	'If MenuSxSize = 0 AND MenuDxSize = 0 Then BoxColStile = "col-sm-4"
	BoxStile = "boxoverlay"		'se non ci sono stili aggiuntivi lasciare vuoto
End If
BoxIcoPerc = "vert/" 'opzioni: min/ square/  rect/ vert/ oppure "" (misura stabilita da configurazione)
If BoxIcoPerc= "" Then			'Dimensione specifica per Settori/Categorie
  SettoreIcoW = CatIcoW
  SettoreIcoH = CatIcoH
Else
  SettoreIcoW = BoxIcoH		'BoxIcoH, BoxIcoSquareW, BoxIcoRectW ATTENZIONE! Con BoxIcoPerc = "vert/" BoxIcoH & BoxIcoW sono invertite
  SettoreIcoH = BoxIcoW
End If
If CropImmagine = 0 Then
	IcoClass = "object-fit-contain"
Else
	IcoClass = "object-fit-cover"
End if

MostraElencoCategorie = False		'True:indice categorie, False: descrizione categoria

'*** FILTRO
SelectSQL = " WHERE CatSchede.SchVisibile='1' " 
If ProdDataFiltra=True AND (request.queryString("VediAdmin")<>"1" ) AND request.queryString("archivio")<>"1" Then
	SelectSQL = SelectSQL & " AND (SchDataInizio>=Curdate() OR IsNull(SchDataFine))"
'End If
'If ProdDataFiltra=True Then
	'eSSelectSQL = eSSelectSQL & " AND (CatProdotti.ProdData1>=CurDate() OR isNull(CatProdotti.ProdData2))"
End If

''*** ARTICOLI RISERVATI O NO
If bolRiservato = True Then		'la selezione attiva chiede le pagine riservate
	'*** SOLO riservate
	If eSUtenteSchedeRis>=TipoUtente  Then
		SelectSQL = SelectSQL & " AND SettoreVisibilita=2 AND CatVisibilita=2 AND CatSchede.SchRiservato='1'" 'Seleziona SOLO schede riservate
	End If
Else
	'*** ANCHE riservate
	If eSUtenteSchedeRis>0 AND TipoUtente>=eSUtenteSchedeRis Then
		SelectSQL = SelectSQL & " AND SettoreVisibilita<=2 AND CatVisibilita<=2" 'AND CatSchede.SchRiservato='0'"  'solo non riservate
	Else
		SelectSQL = SelectSQL & " AND SettoreVisibilita=1 AND CatVisibilita=1"  'se voglio mostrare insieme riservate e non riservate, esclude archivio
	End If
End If


If SezioneAttiva>0 AND SezioneAttiva<>3 Then	'***TEMP (per siti collapsible)
	SelectSQL = SelectSQL  & " AND Settore.MenuPos='" &  SezioneAttiva & "'"
End If
If CnfStoreCategorieLiv1Attivo=False Then
	SelectSQL = SelectSQL  & " AND LENGTH(Categoria.CategoriaCOD)=6"
End If

SQL = "SELECT Categoria.CategoriaCOD, Categoria.CatNome"& LangArea  &", Categoria.CatIco, Settore.SettoreNome"&LangArea &", Settore.SettoreIco, CatSchede.SchFotoM, Settore.MenuPos, Settore.SettoreDescr"&LangArea
If Lang<>LangPred Then
	SQL = SQL & ", Categoria.CatNome"& LangAreaPred  &", Settore.SettoreNome"&LangAreaPred &", Settore.SettoreDescr"&LangAreaPred
End If
If CnfStoreCategorieMulti=True Then	'Multicategoria Store
	SQL = SQL & " FROM Settore RIGHT JOIN ((CatSchede LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID) LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID"
Else
	'SQL = SQL & " FROM Settore INNER JOIN (CatSchede INNER JOIN Categoria ON CatSchede.CategoriaID=Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID "
	SQL = SQL & " FROM Settore RIGHT JOIN (CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID=Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID "
End If
SQL = SQL & SelectSQL
SQL = SQL & " GROUP BY Categoria.CategoriaCOD, Categoria.CatNome"& LangArea &", Categoria.CatIco, Categoria.CatList, Settore.SettoreNome"& LangArea &", Settore.SettoreIco, Settore.SettoreList, Settore.MenuPos"
If Lang<>LangPred Then
	SQL = SQL & ", Categoria.CatNome"& LangAreaPred  &", Settore.SettoreNome"&LangAreaPred 
End If
SQL = SQL & " ORDER BY MenuPos, SettoreList, CatList"
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	TotRecord = UBOUND(arrRecord,2)
	TotRecord = cint(TotRecord)
Else
	TotRecord = -1
End If
rs.close
If TotRecord=-2 AND Home=False Then 
	Set rs = Nothing
	ConnectionChiudi()
	'*** se c'è una sola categoria, la apre senza passare per l'icona
	If Request.Form<>"" Then
		Paramback = Request.Form
	Else
		Paramback = Request.Querystring
	End If
	Paramback = ParamPagina(Paramback,"CategoriaCOD")
	
	CategoriaNome = Trim(arrRecord(1,0))
	SettoreNome = Trim(arrRecord(3,0))
	If Lang<>LangPred Then
		If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome= arrRecord(7,0)
		If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome= arrRecord(8,0)
	End if
	If ModURLRewrite = True Then
		BoxLinkSett = CreaLinkCategoria(2,SettoreNome,CategoriaNome,"", arrRecord(0,0), lang, 1 )
	Else
		BoxLinkSett = "/easystore/index.asp?CategoriaCOD=" & arrRecord(0,0) & Paramback
	End If
	Response.Redirect BoxLinkSett
	
ElseIf TotRecord>=0 Then 
	SettoreID = ""
	SezCatalogo = "0"
	If TotRecord<3 Then boxcontstile = "justify-content-center"
	Response.Write("<div id=""boxsettore-cont"" class="""& SezBoxStile &"""><div class=""row flex-container "& boxcontstile & """>")
	SettoreCOD = ""
	For i=0 TO  TotRecord
		CategoriaCOD = arrRecord(0,i)
		CategoriaNome = Trim(arrRecord(1,i))
		SettoreNome = Trim(arrRecord(3,i))
		BoxTesto = Trim(arrRecord(7,i))
		If Lang<>LangPred Then
			If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome= arrRecord(8,i)
			If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome= arrRecord(9,i)
		End if
		NomeCategoriaFull = SettoreNome
		If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "/" & CategoriaNome
		
		'''*** NUOVO SETTORE - inizio blocco
		If left(CategoriaCOD,3)<>SettoreCOD Then 
			If SettoreCOD<>"" Then 'chiudo blocco precedente, se iteraz. successiva alla prima
				If MostraElencoCategorie = True Then Response.Write("</ul>")
				Response.Write("</div><!--/ boxtesto-->") 
				Response.Write("<div class=""boxlink""><a href="""& BoxLinkSett &"""><span>"&LVedi &"</span></a></div><!--/ boxlink--></div><!--/ boxcontent-->")
				Response.Write "</div></div><!--/ box+column-->" 	
			End If
			ContaCat = 0
			SettoreCOD =  ucase(left(CategoriaCOD,3))
			'''*** Icona
			If arrRecord(4,i)<>"" Then 
				BoxIco = arrRecord(4,i)		'Settore			
			Else
				BoxIco = arrRecord(2,i)		'categoria
			End If
			BoxIco = replace(Boxico, "/easyUp/categorie/min/", "")
			'Response.Write(BoxIco & "--")
			If instr(BoxIco,"/easyUp/") = 0 AND BoxIco<>"" Then 
			  If BoxIcoPerc = "" Then
				  If instr(BoxIco,"_m.") >0 Then BoxIco = replace(BoxIco,"_m.",".")
				  BoxIco = "/easyUp/categorie/" & BoxIco
			  Else
			    If instr(BoxIco,"_m.") = 0 Then BoxIco = replace(BoxIco,".","_m.")
				BoxIco = "/easyUp/categorie/" & BoxIcoPerc & Boxico
			  End If
			End If	'"/easyUp/"
			
			If BoxIco = "" OR IsNull(BoxIco) OR bolEsisteImg(BoxIco)=False Then
			  BoxIco = arrRecord(5,i)	'prima icona prodotti
			   If BoxIcoPerc="" Then
			  	If instr(BoxIco,"_m.") >0 Then BoxIco = replace(BoxIco,"_m.",".")
				BoxIco = "/easyUp/store/" & BoxIco
			  Else
				If instr(BoxIco,"_m.") = 0 Then BoxIco = replace(BoxIco,".","_m.")
				BoxIco = "/easyUp/store/" & BoxIcoPerc & BoxIco
			  End If
			End If		'BoxIco = ""
			If bolEsisteImg(BoxIco)=False Then Boxico = NoFotoStore
			If (FotoW <> SettoreIcoW OR FotoH <> SettoreIcoH) AND INSTR(BoxIco,"ViewImage")=0 Then 
				BoxIco = "/easyAdmin/upload/ViewImage.asp?crop="&CropIco&"&amp;f=" & BoxIco & "&amp;w="& SettoreIcoW &"&amp;h=" & SettoreIcoH
			End If
			''***Link
			'BoxLinkSett = CreaLinkCategoria (ModuloID,SettoreNome,CategoriaNome,"", SettoreCOD, lang, 1)
			If MostraIndiceCategorie = False Then 
				BoxLinkSett = CreaLinkCategoria (2,SettoreNome,CategoriaNome,"", CategoriaCOD,  lang,1)
			Else
				BoxLinkSett = CreaLinkCategoria (2,SettoreNome,"","", SettoreCOD, lang, 1 )
			End If

			
			If arrRecord(6,i)<>SezCatalogo Then  
				Response.Write("</div><!--row-->")	'chiudi sezione precedente
				SezCatalogo = arrRecord(6,i)
				Response.Write("<div class=""row flex-container""><div class=""col-sm-12""><h3>" & LabelMenu(SezCatalogo) & "</h3></div>")
			End If
			Response.Write "<div class="""& BoxColStile &""">" 
			Response.Write "<div class=""box boxsettore "& BoxStile &" cod"& SettoreCOD&" clearfix"">" 
			%>
            <div class="boxico"><a href="<%= BoxLinkSett %>"><img src="<%= BoxIco %>"  title="<%= SettoreNome %>" class="<%= IcoClass %>" decoding="async" loading="lazy" style="width:<%= SettoreIcoW %>px; height:<%= SettoreIcoH %>px;" alt="<%= SettoreNome %>"></a><% ScriviEtiIcona(BoxIcoPerc) %></div><div class="boxcontent">
            <h3 class="boxtitolo"><a href="<%= BoxLinkSett %>"><%= SettoreNome  %></a></h3>
            <div class="boxtesto clearfix"><%'= BoxTesto %><% 
            If MostraElencoCategorie = True Then Response.Write "<ul class=""ul-inline"">"
		End If     '*** NUOVO SETTORE - fine
		
		If MostraElencoCategorie = True Then
			'''************ Elenco Categorie 'inizio
			ContaCat = ContaCat + 1
			BoxLink = CreaLinkCategoria(2,SettoreNome, CategoriaNome, "", CategoriaCOD, lang, 1 )
			''*** Opz. 1 Mostre un numero limitato di categorie
			'If CnfStoreCategorieLivMax>1 AND ContaCat<=7 Then
				'If ContaCat>1 Then Response.Write(" - ")
				'Response.Write("<a href=""" & BoxLink &""">"& CategoriaNome &"</a>")
			'End If	''CnfStoreCategorieLivMax
			'If CnfStoreCategorieLivMax>1 AND ContaCat=8 Then Response.Write("...")
			'''*** Opz. 2 Mostra tutte le categorie
			If CnfStoreCategorieLivMax>1 Then %>
				<li><a href="<%= BoxLink %>"><%= CategoriaNome %>&nbsp;&nbsp;</a></li>
			<% End If	''CnfStoreCategorieLivMax
			''************ Elenco Categorie - fine
		End If
	Next
	If MostraElencoCategorie = True Then Response.Write "</ul>"  
	Response.Write "</div><!--/ boxtesto-->"  
	Response.Write("<div class=""boxlink""><a class=""btn btn-lg"" href="""& BoxLinkSett &"""><span>"&LVedi &"</span></a></div><!--/ boxlink--></div><!--/ boxcontent-->")
	Response.Write("</div></div><!--/ box+column-->")
	Response.Write("</div></div><!--/ boxsettore-cont + row -->")		''boxsettore -column
End If
%>