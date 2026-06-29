<% 
'If Trim(SchCorrelate)<>"" AND opzSchedeCorrelate=true Then
Dim stringaAccessori
Dim arrAccessori, totAccessori, i_Accessori

If opzSchedeAccessori=true Then
	BoxStile = "boxstore"
	'BoxOffset = 12\(opzStoreAttivaCarouselMin)
	BoxOffset = 4
	
	BoxColStile = "col-sm-" & BoxOffset '& " col-xs-6"
	BoxMax = 0	'annulla la paginazione
	stringaAccessori = ""

	'*** JoinSQL
	joinSQL = "(catschederelaz LEFT JOIN CatSchede ON catschederelaz.RelazID = CatSchede.SchedaID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
	'joinSQL = "(" & joinSQL & ") LEFT JOIN CatMisure ON CatMisure.MisureID = CatSchede.MisureID"
	If ProdFototExtra=True Then
		joinSQL = "(" & joinSQL & ") LEFT JOIN FotoExtra ON CatProdotti.FotoExtraID = FotoExtra.FotoExtraID"
	End If
	If CnfStoreCategorieMulti = True  Then
		JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
	End If
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
	JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
	'*** selectSQL
	selectSQL = " WHERE Settore.SettoreVisibilita=1"
	selectSQL = selectSQL & " AND CatVisibilita=1"
	selectSQL = selectSQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
	selectSQL = selectSQL & " AND CatSchede.SchVisibile='1'"
	'selectSQL = selectSQL & " AND (SchDataFine>=Curdate() OR IsNull(SchDataFine))"


	SQL = "SELECT catschederelaz.RelazID FROM "& JoinSQL & selectSQL &"  AND catschederelaz.SchedaID=" & SchedaID
	'Response.write SQL
	'Response.End
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		arrAccessori = rs.GetRows()
		totAccessori = cint(ubound(arrAccessori, 2))
	Else
		totAccessori = -1
	End If	
	rs.close
	Set rs = Nothing
	If totAccessori>=0 Then 
	  For i_Accessori = 0 to totAccessori
	  	stringaAccessori = stringaAccessori & arrAccessori(0 ,i_Accessori)
		If i_Accessori<totAccessori Then stringaAccessori = stringaAccessori & "," 
	  Next
	
'	Response.Write(stringaAccessori & " stringaAccessori<br>")
'	Response.Write(totAccessori & " totAccessori<br>")
	'*** FILTRO/RICERCA (i campi sempre necessari sono già previsti)
	selectSQLBox = " AND CatSchede.SchedaID IN ("& stringaAccessori &")"
	'*** Lettura DB
	BoxOrdina = " ORDER BY SettoreList, CatList, CatSchede.SchList"
	BoxStoreCreaSQL selectSQLBox, 0, BoxOrdina	
	'Response.Write(totBox & "//" & opzStoreAttivaCarouselMin)
	If totBox>=0 Then
	  
	  Response.Write("<section id=""boxaccessori-cont"" class=""noprint"">")
	  Response.Write("<div class="""& cnfStileGriglia &""">")
	  Response.Write("<div class=""heading brd-std""><h4>" & etiSchedeAccessori &"</h4></div>")  
	  '*** JoinSQL
	  'If totBox>=BoxOffset Then
		BoxColStile = "item"	
		Response.Write("<ul id=""owl-accessori"" class=""list-unstyled owl-carousel owl-carousel-std owl-theme"">")
	 ' Else
	 '	  Response.Write("<ul class=""row flex-slider list-unstyled"">")
	  'End If		'opzStoreAttivaCarouselMin
	  FOR Box_i = 0 TO totBox 
		  BoxStoreLeggiDati(Box_i) 
		  BoxStoreCreaView()
	  Next
	  Response.Write("</ul>")
	  Response.Write("</div>")
	  Response.Write("</section>")
	End If		'If totBox>=0
	End If 'totAccessori
End If 'Trim(SchCorrelate)<>""
%>
