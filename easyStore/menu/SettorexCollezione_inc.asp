<% 
'** arrCollection - impostare cnfStoreCollezioni = True
'arrCollection(0,0) = "1"
'arrCollection(1,0) = "Uomo"
'arrCollection(0,1) = "2"
'arrCollection(1,1) = "Donna"
'arrCollection(0,2) = "3"
'arrCollection(1,2) = "Bambino"
'arrCollection(0,3) = "4"
'arrCollection(1,3) = "Bambina"
'
''** arrStagione - impostare cnfStoreStagioni = True
'arrStagione(0,0) = "1"
'arrStagione(1,0) = "Primavera/Estate"
'arrStagione(0,1) = "2"
'arrStagione(1,1) = "Autunno/Inverno"
'If cnfStoreCollezioni = True Then
  Response.Write("<div id=""collezione-cont"" class=""row flex-container"">")
  SQLmenu = "SELECT Categoria.CategoriaCOD, Settore.SettoreIco, Settore.SettoreNome_it, Categoria.CatIco, Categoria.CatNome_it, SottoCategoria.SubcatIco, SottoCategoria.SubcatNome_it, SottoCategoria.SubcatCOD, Count(CatSchede.CategoriaID) AS NumDuplicati, Count(CatSchede.SubcatID) AS NumDuplicatiSub, Settore.MenuPos, CatSchede.SchCollezione FROM (Settore RIGHT JOIN (CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID) LEFT JOIN Sottocategoria ON CatSchede.SubcatID = Sottocategoria.SubcatID WHERE Settore.ModuloID=2 AND Settore.SettoreVisibilita=1 AND CatVisibilita=1 AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita)) AND CatSchede.SchVisibile='1' GROUP BY Categoria.CategoriaCOD, Sottocategoria.SubcatCOD, Settore.SettoreNome_it, Categoria.CatNome_it, SubcatNome_it, SettoreList, CatList, SubcatList, Settore.MenuPos, CatSchede.SchCollezione"
  Set rsMenu = Server.CreateObject("ADODB.Recordset")
  rsmenu.Open SQLmenu, Connection, adOpenStatic, adLockReadOnly
  If not RSmenu.EOF Then
	  arrStore = rsmenu.GetRows()
	  TotStore = UBOUND(arrStore,2)
	  TotStore = cint(TotStore)
  Else
	  TotStore = -1
  End If
  rsmenu.Close
  Set rsMenu = Nothing
  
  Dim i_collection
  
  For i_collection=0 to UBOUND(arrCollection,2)
	BoxTitolo = arrCollection(1,i_collection)
	Response.Write(Response.Write("<div id=""" & BoxTitolo & """ class=""col-xl-3 col-sm-6"">"))
	Response.Write(Response.Write("<div class=""box boxhorizontal"">"))
	Response.Write(Response.Write("<div class=""boxico""><a href=""/easyStore/index.asp?gen="& arrCollection(0,i_collection)&"""><img src="""& arrCollection(2,i_collection) &""" class=""img-fluid""><h4>"& BoxTitolo &"</h4></div>"))
	Response.Write(Response.Write("<div class=""boxtesto""><ul classs=""list-inline"">"))
	For yMenu=0 To TotStore
		If cint(arrStore(11,yMenu)) = cint(arrCollection(0,i_collection)) Then
		  RigaEti = arrStore(2,yMenu)		'SettoreNome
		  RigaLink = "/easyStore/index.asp?CategoriaCOD=" & arrStore(0,yMenu)& "&gen=" & arrCollection(0,i_collection)
		  Response.Write("<li><a href="""& RigaLink &""">"& RigaEti &"</a></li>")
		End If
	Next
	Response.Write(Response.Write("</ul></div>"))
	Response.Write("</div></div>")
  Next
  Response.Write("</div><!-- // collezione-cont -->")
'End If
%>