<% 
'**** DA pensarla un po' meglio...
Sub BoxFooter()
  Dim BoxFull, BoxPrezzoVedi
  Dim NomeCampo, CampoNext 
  Dim BoxCategoriaID, BoxCategoriaFull
  Dim SelezioneAttiva
  Dim SelectSQL, JoinSQL
  
  
  BoxStile = ""
  If SettoreID = "" Then
	  SettoreID =  Request("SettoreID")
  End If
  
  SELECT CASE lcase(BoxMostra)		' default in cnfStore, altrimenti nella pagina "contenitore"
	  CASE "Novita", "evid1" 
	  BoxMax = Evid1Max
	  BoxRndEvid = BoxRndEvid1
	  NomeCampo = "SchEvid1"
	  SelezioneAttiva = etiStoreEvid1
	  
	  CASE "Outlet" , "evid3" 
	  BoxMax = Evid3Max
	  BoxRndEvid = BoxRndEvid3
	  NomeCampo = "SchEvid3"
	  SelezioneAttiva = etiStoreEvid3
	  
	  CASE Else
	  BoxMax = Evid2Max
	  BoxRndEvid = BoxRndEvid2
	  NomeCampo = "SchEvid2"
	  SelezioneAttiva = etiStoreEvid2
  End SELECT
  
  '''*** FILTRO/RICERCA
  SelectSQL = " WHERE CatSchede.SchVisibile=" & strTrue
  SelectSQL = SelectSQL & " AND SettoreVisibilita=1"
  'Response.Write(TipoUtente& "-<br />")
  'If TipoUtente=100 Then
  '	SelectSQL = " WHERE  SettoreVisibilita=1"
  'Else
  '	SelectSQL = " WHERE CatSchede.SchVisibile=" & strTrue
  '	SelectSQL = SelectSQL & " AND SettoreVisibilita=1"
  'End If
  
  SelectSQL = SelectSQL & " AND CatVisibilita=1"
  'If CnfStoreCategorieLivMax=3 AND len(CategoriaID)=9 Then 
	  SelectSQL = SelectSQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
  'End If
  ''*** selezione per Data
  'If ProdDataFiltra=True Then
  '	SelectSQL = SelectSQL & " AND (CatProdotti.ProdData1>Date() OR isNull(CatProdotti.ProdData1))"
  'End If
'  If eSUtenteSchedeRis>TipoUtente Then
'	  SelectSQL = SelectSQL & " AND CatSchede.SchRiservato=" & strFalse
'  End If
  If SettoreID<>"" Then
	  SelectSQL = SelectSQL & " AND left(CatSchede.CategoriaID,3)='" & SettoreID & "'"
  End If
  SelectSQL = SelectSQL &" AND CatSchede."& NomeCampo &"=" & strTrue
  
  '*** JoinSQL
  JoinSQL = "CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
  'If opzVarianti=True Then
	  JoinSQL = " Varianti RIGHT JOIN (" & JoinSQL & ") ON Varianti.VariantiID = CatSchede.VariantiID"
  'End If
  '*** Categorie
  If CnfStoreCategorieMulti = True  Then
	  JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
  End If
  'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva 
	  JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
  'End If
  JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
  JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
  JoinSQL = " FROM " & JoinSQL
  
  '*** LetturaDB 
  SQLBox = "SELECT DISTINCTROW CatSchede.SchedaID, CatSchede.CategoriaID, CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome"& LangArea &", CatSchede.SchDescr" & LangArea & ", Varianti.VarNome" & LangAreaPred &", Categoria.CatNome"& LangArea & ", Settore.SettoreNome"& LangArea
  SQLBox =  SQLBox & ", SchPrezzo, SchSconto, SchRigheTot , SchListino1, SchListino2, SchListino3"
  'If CnfStoreCategorieLivMax=3 Then
	  SQLBox =  SQLBox & ", CatSchede.SubcatID, Sottocategoria.SubCatNome"& LangArea & ", Sottocategoria.SubCatNome"& LangAreaPred
  'End If
  If lang<>LangPred Then
	  SQLBox = SQLBox & ", CatSchede.SchNome"&LangAreaPred & ", CatSchede.SchDescr"&LangAreaPred & ", Categoria.CatNome" & LangAreaPred &", Settore.SettoreNome"&LangAreaPred
  End If
  SQLBox = SQLBox & JoinSQL & SelectSQL
  'SQLBox = SQLBox &  " ORDER BY Sch" & BoxMostra & "list"
  SQLBox = SQLBox &  " ORDER BY Rand()"
  SQLBox = SQLBox &  " LIMIT 4"
  
  
  SQLBox = "SELECT DISTINCTROW CatSchede.SchedaID, CatSchede.CategoriaID, CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome_it, CatSchede.SchDescr_it, Varianti.VarNome_it, Categoria.CatNome_it, Settore.SettoreNome_it, SchPrezzo, SchSconto, SchRigheTot , SchListino1, SchListino2, SchListino3, CatSchede.SubcatID, Sottocategoria.SubCatNome_it, Sottocategoria.SubCatNome_it FROM Settore RIGHT JOIN ((( Varianti RIGHT JOIN (CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) ON Categoria.SettoreID = Settore.SettoreID WHERE CatSchede.SchVisibile='1' AND SettoreVisibilita=1 AND CatVisibilita=1 AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita)) ORDER BY Rand() LIMIT 3 "
  Set rsBox = Server.CreateObject("ADODB.Recordset")
  'If TipoUtente=100 Then Response.Write(SQLBox & "---<br />" )
  'Response.End
  rsBox.Open SQLBox, Connection, adOpenStatic, adLockReadOnly 
  
  '***ATTIVARE SE SI DESIDANO MOSTRARE COMUNQUE DELLE NOVITA'
  If rsBox.EOF THEN
	  rsBox.Close
	  'SQLBox = replace(SQLBox, "SELECT", "SELECT TOP 50 ") 
	  SQLBox = replace(SQLBox, " AND CatSchede."& NomeCampo &"="&strTrue&"", " ") 
	  'Response.Write(SQLBox)
	  'Response.End
	  rsBox.Open SQLBox, Connection, adOpenStatic, adLockReadOnly 
	  '****ATTENZIONE!!!! NON FUNZIONA SELECT TOP 50 + DISTINCTROW quindi provo nel modo sottostante
	  If Not rsBox.EOF AND BaseDatiSito = "MSAccess" Then
		rsBox.PageSize = 12    		' n articoli per ogni pagina
		rsBox.AbsolutePage = 1       ' pagina corrente di visualizzazione
	  End If	
  End If
  'Response.Write(SQLBox)
  'Randomize
  IF rsBox.EOF THEN
	  totBox = -1
  Else
	  arrBox = rsBox.GetRows()
	  totBox = UBOUND(arrBox, 2)
  End If
  rsBox.Close
  Set rsBox = Nothing
  
  If BoxMax>0 AND totBox>-1 Then
	  '*** inizio array 
	  BoxSkip = (totBox+1)  / BoxMax 
	  If (totBox+1) <= BoxMax OR BoxRndEvid=False Then BoxSkip = 1
	  '*** fine array %>
	  <!--<div id="boxcont" class="row">-->
	  <%  
	  FOR Box_i = 0 TO totBox STEP BoxSkip
		  BoxConta = BoxConta + 1
		  If BoxConta > BoxMax Then EXIT FOR		'vale solo per box random (con carosello vedo tutti i box)
		  If BoxRndEvid=True Then
			  BoxOffset = RND * ( BoxSkip - 1 )
		  Else
			  BoxOffset = 0
		  End If
		  BoxCategoriaID = 0		'azzero per loop successivi al primo. Non togliere
		  BoxID = arrBox(0, Box_i + BoxOffset)
		  If CnfStoreCategorieLivMax=3 Then BoxCategoriaID = arrBox(15, Box_i + BoxOffset)
		  If BoxCategoriaID=0 Then BoxCategoriaID = arrBox(1, Box_i + BoxOffset)
		  
		  BoxIco = arrBox(2, Box_i + BoxOffset)
		  BoxCod = Trim(arrBox( 3, Box_i + BoxOffset ))
		  BoxTitolo = arrBox(4, Box_i + BoxOffset) 'titolo
		  BoxTesto = arrBox(5, Box_i + BoxOffset)
		  BoxMarca = arrBox(6, Box_i + BoxOffset)
		  
		  ''** NOME settore - Categoria - Sottocategoria
		  BoxCategoriaFull = Trim(arrBox(8, Box_i + BoxOffset))		'settore
		  If Trim(arrBox(8, Box_i + BoxOffset))<>Trim(arrBox(7, Box_i + BoxOffset)) Then BoxCategoriaFull = BoxCategoriaFull & " " & arrBox(7, Box_i + BoxOffset )				'categoria
		  If len(BoxCategoriaID)=9 Then BoxCategoriaFull = BoxCategoriaFull & " " & arrBox(16, Box_i + BoxOffset )													'sottocategoria
		  SchPrezzo = arrBox(9, Box_i + BoxOffset)
		  SchSconto = arrBox(10, Box_i + BoxOffset)
		  SchRigheTot  = arrBox(11, Box_i + BoxOffset)
		  SchListino1 = arrBox(12, Box_i + BoxOffset)
		  SchListino2 = arrBox(13, Box_i + BoxOffset)
		  SchListino3 = arrBox(14, Box_i + BoxOffset)
		  '*** Verifica dati mancanti
		  If lang<>LangPred Then
			  If (BoxTitolo="" OR IsNull(BoxTitolo)) Then BoxTitolo = arrBox(17, Box_i + BoxOffset)
			  If (BoxTesto="" OR IsNull(BoxTesto)) Then BoxTesto = arrBox(18, Box_i + BoxOffset)
			  If (BoxCategoriaFull="" OR IsNull(BoxCategoriaFull)) Then BoxCategoriaFull =  Trim(arrBox(20, Box_i + BoxOffset) & " " & arrBox(20, Box_i + BoxOffset) )
			  If len(BoxCategoriaID)=9 Then BoxCategoriaFull = BoxCategoriaFull & " " & arrBox(16, Box_i + BoxOffset)
		  End If	'lang<>LangPred
		  
		  '*** Prezzo
		  MostraPrezzoScheda()	'elaboro prezzi da mostrare al pubblico
		  BoxPrezzoVedi = False  
		  If PrezzoPub>0 AND TipoUtente>=eSUtentePrezzoVedi Then
			  BoxPrezzoVedi = True
		  End If
		  
		  '*** Link
		  If ModURLRewrite = True Then
			  BoxLink = CreaLinkStore( BoxCategoriaFull, BoxCategoriaID, 1, BoxTitolo, BoxID, lang ) 
		  Else
			  BoxLink = "/easyStore/SchedeVedi.asp?SchedaID=" & BoxID
		  End If 	
		  
		  '***Icona
		  If boxico="" OR ISNull(boxico) Then
			  boxico = NoFotoStore
		  Else
			  BoxIco = eSImgPerc & "square/" & BoxIco
		  End If	
  
		  '**** IMPORTANTE TAGLIO NOME E DESCRIZIONE SCHEDA DOPO LA CREAZIONE DEL LINK CON  URLRewrite
		  If SchCodVedi= True AND BoxCod<>"" AND CnfStoreTipo=1 Then
			  BoxTitolo = "<span>" & BoxCod & "</span> " & BoxTitolo
		  End If
		  If opzVarianti=True AND BoxMarca<>"" Then
			  BoxTitolo = "<span>" & BoxMarca & "</span><br />" & BoxTitolo
		  End If
		  'BoxTitolo = FncDescrBreve(BoxTitolo,4)
		  BoxTesto = FncDescrBreve(BoxTesto,8)
		  %>
		<div class="media">
		 <div class="media-left media-middle"><img class="media-object" src="<%= EsisteImg(BoxIco) %>" alt="<%= removeHtmltag(BoxCategoriaFull) %>&nbsp;<%= removeHtmltag(BoxTitolo) %>" title="<%= removeHtmltag(BoxCategoriaFull) %>&nbsp;<%= removeHtmltag(BoxTitolo) %>" /></div><div class="media-body"><a href="<%= BoxLink %>"><h6 class="media-heading"><%= BoxTitolo %></h6><% If BoxPrezzoVedi = True Then %><strong><%= SchPrezzo %>&#8364;</strong><% End If %></a>
  </div><!-- media-body -->
		</div>
	<% Next %>
  <!--  <div class="clear"></div>
  </div>-->
  <% 
	End If
End Sub
If ModuloID=2 OR Home = True Then BoxFooter()
%>
