<%
Dim BoxIcoPerc
Dim DataInizio, DataFine
Dim Anno
Dim BoxData1, BoxData2
Dim partenze_i
Dim contarighe
BoxStile = ""

Anno = Year(Date())
If cint(MeseSel)<cint(MeseData) Then
	Anno = Anno + 1		'anno successivo
End If
DataInizio = meseSel &"/1/"& Anno
DataFine = meseSel+1 &"/1/"& Anno
If MeseSel="12" Then DataFine = "1/1/"& Anno+1
'Response.Write(MeseData & "//"& MeseSel & "<br />")

'*** FILTRO/RICERCA
SelectSQL = " WHERE CatSchede.SchVisibile=" & strTrue
SelectSQL = SelectSQL & " AND SettoreVisibilita=1"
SelectSQL = SelectSQL & " AND CatVisibilita=1"
If CnfStoreCategorieLivMax=3 AND len(CategoriaID)=9 Then 
	SelectSQL = SelectSQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
End If
''*** selezione per Data
If ProdDataFiltra=True Then
	SelectSQL = SelectSQL & " AND (CatProdotti.ProdData1>Date() OR isNull(CatProdotti.ProdData1))"
End If
If eSUtenteSchedeRis>TipoUtente Then
	SelectSQL = SelectSQL & " AND CatSchede.SchRiservato=" & strFalse
End If
If SettoreID<>"" Then
	SelectSQL = SelectSQL & " AND left(CatSchede.CategoriaID,3)='" & SettoreID & "'"
End If
'**** scelta mese - ATTENZIONE!!!! la data di Access è all'inglese!!!!
SelectSQL = SelectSQL & " AND CatProdotti.ProdData1>=#"& DataInizio&"#"
SQLBox = SelectSQL & " AND CatProdotti.ProdData1<#"& DataFine &"#"

'*** JoinSQL
JoinSQL = "CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
If opzVarianti=True Then
	JoinSQL = " Varianti RIGHT JOIN (" & JoinSQL & ") ON Varianti.VariantiID = CatSchede.VariantiID"
End If
'*** Categorie
If CnfStoreCategorieMulti = True  Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
'If StoreOpzMappa = True Then
'	JoinSQL = "(" & JoinSQL & ") LEFT JOIN (TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) ON CatSchede.SchedaID = TblRelazioni.SchedaID"
'End If	'StoreOpzMappa
JoinSQL = " FROM " & JoinSQL

'*** LetturaDB
Set rsBox = Server.CreateObject("ADODB.Recordset")
SQLBox = "SELECT CatSchede.SchedaID, CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome"& LangArea &", CatSchede.SchDescr" & LangArea &", Categoria.CatNome"& LangArea & ", Settore.SettoreNome"& LangArea & ", Sottocategoria.SubCatNome"& LangArea & ", Varianti.VarNome" & LangAreaPred
SQLBox =  SQLBox & ", SchPrezzo, SchSconto, SchRigheTot , SchListino1, SchListino2"
SQLBox =  SQLBox & ", CatSchede.CategoriaID, CatSchede.SubcatID"
SQLBox =  SQLBox & ", CatProdotti.ProdData1, CatProdotti.ProdData2"
If lang<>LangPred Then
	SQLBox = SQLBox & ", CatSchede.SchNome"&LangAreaPred & ", CatSchede.SchDescr"&LangAreaPred & ", Categoria.CatNome" & LangAreaPred &", Settore.SettoreNome"&LangAreaPred & ", Sottocategoria.SubCatNome"& LangAreaPred
End If
SQLBox = SQLBox & JoinSQL & SelectSQL
SelectSQL = SelectSQL &  " ORDER BY CatSchede.SchedaID, CatProdotti.ProdData1"
'If TipoUtente=100 Then Response.Write(SQLBox)
'SQLBox = SQLBox &  " LIMIT 1" 
'Response.End
rsBox.Open SQLBox, Connection, adOpenStatic, adLockReadOnly 

If rsBox.EOF THEN
	totBox = -1
Else
	arrBox = rsBox.GetRows()
	totBox =  UBOUND( arrBox, 2 )
End If
rsBox.Close
Set rsBox = Nothing

If totBox=-1 Then
	Response.Write("<div class=""alert alert-warning""><p>Nessuna proposta per il periodo scelto. Torna a trovarci per i prossimi aggiornamenti</p></div>")
Else
'*** inizio box
	FOR Box_i = 0 TO totBox
		contarighe = 0
		BoxID = arrBox(0, Box_i)
		BoxIco = arrBox(1, Box_i)
		BoxCodice = Trim(arrBox( 2, Box_i ))
		BoxTitolo = arrBox(3, Box_i) 'titolo
		BoxTesto = arrBox(4, Box_i)
		BoxMarca = arrBox(8, Box_i)
		BoxData1 = arrBox(16, Box_i)
		BoxData2 =arrBox(17, Box_i)
		
		''** NOME settore - Categoria - Sottocategoria
		NomeCategoriaFull = Trim(arrBox(6, Box_i))
		If Trim(arrBox(5, Box_i))<>"" AND Trim(arrBox(5, Box_i))<>Trim(arrBox(6, Box_i)) Then NomeCategoriaFull = NomeCategoriaFull & " " & arrBox(5, Box_i )
		If Trim(arrBox(7, Box_i))<>"" Then NomeCategoriaFull = NomeCategoriaFull & " " & arrBox(7, Box_i )
		CategoriaID = arrBox(15, Box_i)
		If CategoriaID=0 OR IsNull(CategoriaID) OR CategoriaID="" Then CategoriaID = arrBox(14, Box_i)
				
		'*** Verifica dati mancanti
		If lang<>LangPred Then
			If (BoxTitolo="" OR IsNull(BoxTitolo)) Then BoxTitolo = arrBox(18, Box_i)
			If (BoxTesto="" OR IsNull(BoxTesto)) Then BoxTesto = arrBox(19, Box_i)
			If (NomeCategoriaFull="" OR IsNull(NomeCategoriaFull)) Then NomeCategoriaFull =  Trim(arrBox(21, Box_i) & "-" & arrBox(20, Box_i) & "-" & arrBox(22, Box_i))
		End If	'lang<>LangPred
		
		'*** BoxPrezzo
		SchPrezzo = arrBox(9, Box_i)
		SchSconto = arrBox(10, Box_i)
		SchRigheTot  = arrBox(11, Box_i)
		SchListino1 = arrBox(12, Box_i + BoxOffset)
		SchListino2 = arrBox(13, Box_i + BoxOffset)
		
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
		If BoxIco="" OR ISNull(boxico) Then
			BoxIco = NoFotoStore
		Else
			BoxIco = BoxIcoPerc & BoxIco
		End If	
		
		'**** IMPORTANTE TAGLIO NOME E DESCRIZIONE SCHEDA DOPO LA CREAZIONE DEL LINK CON  URLRewrite
		'If BoxTitolo<>""  AND len(BoxTitolo)>70  Then BoxTitolo = left(BoxTitolo,70) & " ..."
		If BoxPrezzoVedi=True Then 
			BoxTesto = FncDescrBreve(BoxTesto,8)
		'Else
			'BoxTesto = FncDescrBreve(BoxTesto,16)
		End If		
%>

<div class="box <%= BoxStile %>"><a href="<%= BoxLink %>">
  <div class="boxico"><img src="<%= EsisteImg(BoxIco) %>" alt="<%= NomeCategoriaFull %>&nbsp;<%= BoxTitolo %>" title="<%= NomeCategoriaFull %>&nbsp;<%= BoxTitolo %>" /></div>
  <div class="boxtitolo"><%= BoxTitolo %></div>
  <div class="boxdata">
    <ul>
      <% 
		 For partenze_i = Box_i To totBox    
			If BoxID=arrBox(0, partenze_i) Then 'verifico se partenza successiva è nella stessa scheda
				Box_i = partenze_i
				BoxID = arrBox(0, Box_i)
				contarighe = contarighe + 1
				If contarighe<4 Then
					Response.Write("<li>dal " & arrBox(18, Box_i)) 
					If arrBox(19, Box_i)<>"" Then Response.Write(" al " & arrBox(19, Box_i))
					Response.Write("</li>")
				End If
				If contarighe=4 Then Response.Write("<li>Altre date in questo mese...</li>")
			End If
		 Next 
		%>
    </ul>
  </div>
  <!--boxdata-->
  <% If TipoUtente=999 Then %>
  <div class="boxtesto"><%= BoxTesto %></div>
  <% If BoxPrezzoVedi=True Then 
		Response.Write("<div class=""boxprezzo"">")
		If SchRigheTot >1 Then Response.Write("<span class=""piccolo"">a partire da</span><br />")
		%>
  <span class="prezzo" title="prezzo">&#8364;&nbsp;<%= Euro(PrezzoPub) %></span>
  <% If ScontoPub>0 Then %>
  &nbsp;&nbsp;<span class="barrato" title="listino">&#8364; <%= Euro(ListinoBase) %></span> <!--&nbsp;&nbsp;<span class="sconto" title="sconto">sconto <%= ScontoPub %>%</span>-->
  <% End If 'SchSconto 
	  	Response.Write("</div><!--boxprezzo-->")
	  End If 'BoxPrezzoVedi=True%>
  <% End If 'TipoUtente=999 %>
  </a> </div>
<!--box-->
<%   Next 
END IF  'totBox>-1 %>
</div>
