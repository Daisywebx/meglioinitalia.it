<% 
Dim TabNome
Dim arrCategoria, TotCategoria
Dim JoinSQLCat, SQLCat, rsCat

SitemapLang = FixNumInt(SitemapLang,LangPred)
SitemapLangNum = SitemapLang
SitemapLang = "_" & l(SitemapLang)

TestoUrl = ""
TestoUrl = TestoUrl & vbcrlf &  "<url><loc>"& CreaLinkCompleto(CreaLinkHome(SitemapLangNum)) & "</loc>"
'TestoUrl = TestoUrl & vbcrlf & "<priority>1.0</priority>"
'TestoUrl = TestoUrl & vbcrlf & "<changefreq>monthly</changefreq>"
TestoUrl = TestoUrl & vbcrlf & "</url>"
ContaLink = 1

''Pages
SQL = "SELECT Pages.PageID, PageCod, Titolo" & SitemapLang & ", URLRewrite" & SitemapLang 
If SitemapLang<>LangAreaPred Then
	SQL = SQL & " , Titolo" & LangAreaPred & ", URLRewrite" & LangAreaPred  
End If
SQL = SQL & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID"
SQL = SQL & " WHERE ModuloID=1 AND(MenuPos>0 OR CategoriaID<>" & CategoriaIDNavPred & ") AND LinkAlternativo='' AND visibile='1' AND Riservato='0'" 
SQL = SQL & " AND Pages.PageID<>" & pagNewsHome & " AND ((MenuLiv=1 AND PageTipo=4) OR PageTipo<>4)"
SQL = SQL & " ORDER BY Pages.PageCod"
'Response.Write(sql)
rs.Open SQL, Connection

''*** Visualizza elenco
Do WHILE NOT rs.EOF
	TitoloNews = rs("URLRewrite" & SitemapLang)
	If TitoloNews="" OR IsNull(TitoloNews) Then TitoloNews = rs("Titolo" & SitemapLang)
	If TitoloNews="" OR IsNull(TitoloNews) Then TitoloNews = rs("URLRewrite" & LangAreaPred)
	If TitoloNews="" OR IsNull(TitoloNews) Then TitoloNews = rs("Titolo" & LangAreaPred)
	
	strLink = CreaLinkNews(xmlTextEncode(TitoloNews), rs("PageID"),ActiveLang)
	TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(strLink) & "</loc>"
	TestoUrl = TestoUrl & vbcrlf & "</url>"
	ContaLink = ContaLink + 1
	rs.MoveNext
Loop
rs.close

''Events
If ModEvents = True Then	
  SQL = "SELECT Eventi.EventiID, EventiTitolo" & SitemapLang & ", EventiData1, EventiData2, EventiURLRewrite" & SitemapLang 
  If SitemapLang<>LangAreaPred Then
	  SQL = SQL & " , EventiTitolo" & LangAreaPred & ", EventiURLRewrite" & LangAreaPred  
  End If
  SQL = SQL & " FROM Eventi"
  SQL = SQL & " WHERE EventiVisibile='1' AND (eventiData1>=CurDate() OR DateDiff(eventiData2,CurDate())>=0 OR EventiMostraSempre='1')"
  SQL = SQL & " ORDER BY EventiData1"
  'Response.Write(sql)
  rs.Open SQL, Connection
  
  ''*** Visualizza elenco
  Do WHILE NOT rs.EOF
	  TitoloNews = rs("EventiURLRewrite" & SitemapLang)
	  If TitoloNews="" OR IsNull(TitoloNews) Then TitoloNews = rs("EventiTitolo" & SitemapLang)
	  If TitoloNews="" OR IsNull(TitoloNews) Then TitoloNews = rs("EventiURLRewrite" & LangAreaPred)
	  If TitoloNews="" OR IsNull(TitoloNews) Then TitoloNews = rs("EventiTitolo" & LangAreaPred)
	  
	  strLink = CreaLinkEventi( xmlTextEncode(TitoloNews), rs("EventiID"), ActiveLang)
	  TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(xmlTextEncode(strLink)) & "</loc>"
	  TestoUrl = TestoUrl & vbcrlf & "</url>"
	  ContaLink = ContaLink + 1
	  rs.MoveNext
  Loop
  rs.close
End If

''store
If ModStore = True  Then
	strLink = CreaLinkCompleto(CreaLinkStoreIndex(SitemapLangNum))
	TestoUrl = TestoUrl & vbcrlf &  "<url><loc>" & lcase(strLink) & "</loc>"
	TestoUrl = TestoUrl & vbcrlf & "</url>"
	ContaLink = ContaLink + 1
	
	SQL = "SELECT DISTINCT(Categoria.CategoriaCOD), Categoria.CatNome" & SitemapLang  &", SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & ", Categoria.CatNome" & LangAreaPred & ", SettoreNome"& LangAreaPred
	End If
	SQL = SQL & " FROM (CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	'SQL = SQL & " FROM CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID"
'	SQL = SQL & " INNER JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " Where SettoreVisibilita=1 AND CatVisibilita=1"
	SQL = SQL  & " AND CatSchede.SchVisibile='1'" 
	SQL = SQL & " GROUP BY Categoria.CategoriaCOD, Categoria.CatNome" & SitemapLang &", SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & " , Categoria.CatNome" & LangAreaPred & ", SettoreNome"& LangAreaPred
	End If
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	
	Do While Not rs.EOF
		SettoreNome = xmlTextEncode(rs("SettoreNome"& SitemapLang))
		CategoriaNome = xmlTextEncode(rs("CatNome" & SitemapLang))
		If SitemapLang<>LangAreaPred Then
			If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = xmlTextEncode(rs("SettoreNome"& SitemapLang))
			If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome = xmlTextEncode(rs("CatNome" & SitemapLang))
		End If
		NomeCategoriaFull = SettoreNome
		If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
		
		'Response.Write(SitemapLang)
		'Response.End
		strlink = CreaLinkCategoria(2,SettoreNome, CategoriaNome, "",  rs("CategoriaCOD"), SitemapLangNum, 1)
		strLink = lcase(strLink)
		TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(strLink) & "</loc>"
		TestoUrl = TestoUrl & vbcrlf & "</url>"
		ContaLink = ContaLink + 1
		rs.MoveNext
	Loop
	rs.Close
	
	SQL = "SELECT CatSchede.SchedaID, Categoria.CategoriaCOD, Categoria.CatNome" & SitemapLang & ", CatSchede.SchNome" & SitemapLang& ", CatSchede.SchSlug" & SitemapLang &  ", SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & ", Categoria.CatNome" & LangAreaPred & ", CatSchede.SchNome" & LangAreaPred& ", CatSchede.SchSlug" & LangAreaPred &  ", SettoreNome"& LangAreaPred
	End If
	SQL = SQL & " FROM (CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " WHERE SchVisibile='1'"
	SQL = SQL & " AND SettoreVisibilita=1 AND CatVisibilita=1"
	'SQL = SQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
	SQL = SQL & " GROUP BY CatSchede.SchedaID, Categoria.CategoriaCOD, Categoria.CatNome" & SitemapLang & ", CatSchede.SchNome" & SitemapLang   &", SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & ", Categoria.CatNome" & LangAreaPred & ", CatSchede.SchNome" & LangAreaPred &  ", SettoreNome"& LangAreaPred
	End If
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	Do While Not rs.EOF
	  SettoreNome = rs("SettoreNome"& SitemapLang)
	  CategoriaNome = rs("CatNome" & SitemapLang)
	  SchedaNome = rs("SchSlug" & SitemapLang)
	  If SchedaNome="" Then SchedaNome = rs("SchNome" & SitemapLang)
	  If SitemapLang<>LangAreaPred Then
		  If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = rs("SettoreNome"& LangAreaPred)
		  If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome = rs("CatNome" & LangAreaPred)
		   If SchedaNome="" OR IsNull(SchedaNome) Then SchedaNome = rs("SchSlug" & LangAreaPred)
		  If SchedaNome="" OR IsNull(SchedaNome) Then SchedaNome = rs("SchNome" & LangAreaPred)
	  End If
	  NomeCategoriaFull = SettoreNome 
	  If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "/" & CategoriaNome
	  strLink = CreaLinkStore(NomeCategoriaFull, rs("CategoriaCOD"), 1, SchedaNome, rs("SchedaID"), ActiveLang )
	  strLink = lcase(strLink)
'	  Response.Write(strLink)
'	  Response.End
	  TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(xmlTextEncode(strLink)) & "</loc>"
	  TestoUrl = TestoUrl & vbcrlf & "</url>"
	  ContaLink = ContaLink + 1
	  rs.MoveNext
	Loop
	rs.Close
End If

''Portale
If ModPortale = True  Then
	strLink = CreaLinkCompleto(CreaLinkPortalIndex(SitemapLangNum))
	TestoUrl = TestoUrl & vbcrlf &  "<url><loc>" & lcase(strLink) & "</loc>"
	TestoUrl = TestoUrl & vbcrlf & "</url>"
	ContaLink = ContaLink + 1
	
	SQL = "SELECT DISTINCT(Categoria.CategoriaCOD), Categoria.CatNome" & SitemapLang  &", SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & ", Categoria.CatNome" & LangAreaPred & ", SettoreNome"& LangAreaPred
	End If
	SQL = SQL & " FROM (Portale LEFT JOIN Categoria ON Portale.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " Where SettoreVisibilita=1 AND CatVisibilita=1"
	SQL = SQL  & " AND Portale.POVisibile='1'" 
	SQL = SQL & " GROUP BY Categoria.CategoriaCOD, Categoria.CatNome" & SitemapLang &", SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & " , Categoria.CatNome" & LangAreaPred & ", SettoreNome"& LangAreaPred
	End If
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	
	Do While Not rs.EOF
		SettoreNome = xmlTextEncode(rs("SettoreNome"& SitemapLang))
		CategoriaNome = xmlTextEncode(rs("CatNome" & SitemapLang))
		If SitemapLang<>LangAreaPred Then
			If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = xmlTextEncode(rs("SettoreNome"& SitemapLang))
			If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome = xmlTextEncode(rs("CatNome" & SitemapLang))
		End If
		NomeCategoriaFull = SettoreNome
		If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
		
		'Response.Write(SitemapLang)
		'Response.End
		strlink = CreaLinkCategoria(3,SettoreNome, CategoriaNome, "",  rs("CategoriaCOD"), SitemapLangNum, 1)
		strLink = lcase(strLink)
		TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(strLink) & "</loc>"
		TestoUrl = TestoUrl & vbcrlf & "</url>"

		ContaLink = ContaLink + 1
		rs.MoveNext
	Loop
	rs.Close
	
	SQL = "SELECT Portale.PortaleID, Categoria.CategoriaCOD, Categoria.CatNome" & SitemapLang & ", Portale.POAzienda, Portale.POSlug, SettoreNome"& SitemapLang
	If SitemapLang<>LangAreaPred Then
		SQL = SQL & ", Categoria.CatNome" & LangAreaPred & ", Portale.SchNome" & LangAreaPred& ", SettoreNome"& LangAreaPred
	End If
	SQL = SQL & " FROM (Portale LEFT JOIN Categoria ON Portale.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " WHERE POVisibile='1'"
	SQL = SQL & " AND SettoreVisibilita=1 AND CatVisibilita=1"
	'SQL = SQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
	SQL = SQL & " GROUP BY Portale.PortaleID"

	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	Do While Not rs.EOF
	  SettoreNome = rs("SettoreNome"& SitemapLang)
	  CategoriaNome = rs("CatNome" & SitemapLang)
	  SchedaNome = rs("POSlug")
	  If SchedaNome="" Then SchedaNome = rs("POAzienda")
	  If SitemapLang<>LangAreaPred Then
		  If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = rs("SettoreNome"& LangAreaPred)
		  If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome = rs("CatNome" & LangAreaPred)
		  If SchedaNome="" OR IsNull(SchedaNome) Then SchedaNome = rs("SchNome" & LangAreaPred)
	  End If
	  NomeCategoriaFull = SettoreNome 
	  If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "/" & CategoriaNome
	  strLink = CreaLinkPortal(SchedaNome, rs("PortaleID"), ActiveLang)	
	  strLink = lcase(strLink)
'	  Response.Write(strLink)
'	  Response.End
	  TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(xmlTextEncode(strLink)) & "</loc>"
	  TestoUrl = TestoUrl & vbcrlf & "</url>"
	  ContaLink = ContaLink + 1
	  rs.MoveNext
	Loop
	rs.Close
End If

'*** Gallery
If ModGallery = True Then
	strLink = CreaLinkCompleto(CreaLinkGalleryIndex(SitemapLangNum))
	TestoUrl = TestoUrl & vbcrlf &  "<url><loc>" & lcase(strLink) & "</loc>"
	TestoUrl = TestoUrl & vbcrlf & "</url>"
	ContaLink = ContaLink + 1
	TabNome = "Gallery"
	'*** JoinSQLCat
	JoinSQLCat = TabNome
	If CnfCategorieMultiple = True  Then
		JoinSQLCat = "(" & JoinSQLCat & ") LEFT JOIN "& TabNome&"xCategoria ON "& TabNome&"."& TabPKey&" = "& TabNome&"xCategoria." & TabPKey
	End If
	'If CnfCategorieLivMax=3 Then 'Subcat attiva 
		JoinSQLCat = "(" & JoinSQLCat & ") LEFT JOIN SottoCategoria ON " & TabNome & ".SubcatID = SottoCategoria.SubcatID"
	'End If
	JoinSQLCat = "(" & JoinSQLCat & ") LEFT JOIN Categoria ON " & TabNome & ".CategoriaID = Categoria.CategoriaID"
	JoinSQLCat = "Settore RIGHT JOIN (" & JoinSQLCat & ") ON Categoria.SettoreID = Settore.SettoreID"
	
	'*** SqlCat
	SqlCat = "SELECT Categoria.CategoriaCOD, Settore.SettoreNome" & SitemapLang &", Categoria.CatNome" & SitemapLang &", Count("& TabNome&".CategoriaID) AS NumDuplicati, Sottocategoria.SubcatCOD, SottoCategoria.SubcatNome"& SitemapLang & ", Count(" & TabNome & ".SubcatID) AS NumDuplicatiSub FROM " & JoinSQLCat
	SqlCat = SqlCat & " WHERE Settore.ModuloID=4  AND SettoreVisibilita=1 AND CatVisibilita=1" 
	SqlCat = SqlCat & " GROUP BY Categoria.CategoriaCOD, Settore.SettoreNome" & SitemapLang &", Categoria.CatNome" & SitemapLang &", SottoCategoria.SubcatCOD, SottoCategoria.SubcatNome"& SitemapLang 
	'SqlCat = SqlCat & " ORDER BY SettoreNome"& SitemapLang &", Categoria.CatNome"& SitemapLang & ", SottoCategoria.SubcatNome"& SitemapLang
	SqlCat = SqlCat & " ORDER BY SettoreList, CatList"
	If CnfCategorieLivMax=3 Then
		SqlCat = SqlCat & ", SubcatList"
	End If
	'Response.Write(SqlCat)
	'Response.End
	Set rsCat = Server.CreateObject("ADODB.Recordset")
	rsCat.Open SqlCat, Connection, adOpenForwardOnly, adLockReadOnly
	If rsCat.EOF Then
		TotCategoria = -1
	Else
		arrCategoria = rsCat.GetRows()
		TotCategoria = cint(UBOUND(arrCategoria,2))
	End If
	rsCat.Close
	'Response.Write(TotCategoria & "***")
	For i=0 To TotCategoria
		CategoriaCOD = arrCategoria(4,i)
		If CategoriaCOD="" OR IsNull(CategoriaCOD) OR CategoriaCOD="0" Then CategoriaCOD = arrCategoria(0,i)	
		If ModURLRewrite = True  Then
			SettoreNome = xmlTextEncode(arrCategoria(1,i))
			CategoriaNome = xmlTextEncode(arrCategoria(2,i))
			If Not IsNull(arrCategoria(5,i)) Then CategoriaNome = CategoriaNome & "-" & xmlTextEncode(arrCategoria(5,i))
			'If SitemapLang<>LangAreaPred Then
'				If SettoreNome="" OR IsNull(SettoreNome) Then SettoreNome = rs("SettoreNome"& SitemapLang)
'				If CategoriaNome="" OR IsNull(CategoriaNome) Then CategoriaNome = rs("CatNome" & SitemapLang)
'			End If
			NomeCategoriaFull = SettoreNome
	
			If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
			strlink = CreaLinkCategoria(4,SettoreNome, CategoriaNome, "",  CategoriaCOD, SitemapLangNum, 1)
		Else
			If ModLingue>1 AND SiteMapLang<>LangAreaPred Then
				strLink = "/easyGallery/TilesGrid.asp?categoriaCOD=" & CategoriaCOD	 & "&amp;lang="&ActiveLang
			Else
				strLink = "/easyGallery/TilesGrid.asp?categoriaCOD=" & CategoriaCOD	
			End IF
		End If
		strLink = lcase(strLink)
		TestoUrl = TestoUrl & vbcrlf & "<url><loc>"  & CreaLinkCompleto(strLink) & "</loc>"
		TestoUrl = TestoUrl & vbcrlf & "</url>"
		ContaLink = ContaLink + 1
	Next
End If


'*** Scrivi il File
FileTxtFolder = "/pagine/"
'Response.Write(SitemapLang & "---SitemapLang<br>")
'Response.Write(LangAreaPred & "---LangAreaPred<br>")
'Response.End

If cstr(SitemapLang)=cstr(LangAreaPred) OR ModLingue=1 Then
	FileTxtNome = "sitemap.xml"
Else
	FileTxtNome = "sitemap"& SitemapLang &".xml"
End If

FileTxtTesto = "<?xml version=""1.0"" encoding=""UTF-8""?>"
FileTxtTesto = FileTxtTesto & "<urlset"
FileTxtTesto = FileTxtTesto & vbcrlf & "    xmlns=""http://www.sitemaps.org/schemas/sitemap/0.9"""
FileTxtTesto = FileTxtTesto & vbcrlf & "    xmlns:xsi=""https://www.w3.org/2001/XMLSchema-instance"""
FileTxtTesto = FileTxtTesto & vbcrlf & "    xsi:schemaLocation="""
FileTxtTesto = FileTxtTesto & vbcrlf & "         http://www.sitemaps.org/schemas/sitemap/0.9"
FileTxtTesto = FileTxtTesto & vbcrlf & "         http://www.sitemaps.org/schemas/sitemap/0.9/sitemap.xsd"">"
FileTxtTesto = FileTxtTesto & vbcrlf & TestoUrl & vbcrlf & "</urlset>"

If SitemapLang="_ru" Then		'TEMP, rilevare codifica
	ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 1
Else
	ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 0
End If
%>