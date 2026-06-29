<% 
If SchBundle="1" Then
	Dim selectBundle
	Dim startItemBundle, stopItemBundle
	Dim bundleprezzo1, bundleprezzo2, bundleprezzo3
	Dim bundlescondo
	Dim arrBundle, totBundle
	Dim i_bundle
	
	startItemBundle = ""
	stopItemBundle = ""
	selectBundle = ""
	
	SQL = "SELECT `BundleID` FROM `catschedebundle` WHERE SchedaID=" & SchedaID
	rs.Open SQL, Connection
	Do while not rs.EOF
		selectBundle = selectBundle & " CatSchede.SchedaID=" & rs("BundleID") & " OR "
		rs.MoveNext
	Loop
	rs.close	 
	selectBundle = LEFT(selectBundle,len(selectBundle)-4)
	
	If selectBundle<>"" Then
		SQL = "SELECT CatSchede.SchedaID, SchFotoM, SchCod, SchNome" & LangArea & ", Varianti.VarNome_it, Categoria.CategoriaCOD, Categoria.CatNome" & LangArea & ", ProdNome" & LangArea & ", ProdPrezzo, ProdBundlePrezzo, ProdListino2, ProdottoID, FotoExtra.FotoM"
		SQL = SQL & " FROM ((Varianti RIGHT JOIN (CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN FotoExtra ON CatProdotti.FotoExtraID = FotoExtra.FotoExtraID" 
		SQL = SQL & " WHERE (" 
		SQL = SQL & selectBundle
		SQL = SQL & ") AND CatSchede.SchedaID<>" & SchedaID
		SQL = SQL & " AND CatSchede.SchVisibile=" & strTrue
		SQL = SQL & " AND CatVisibilita=" & strTrue
		SQL = SQL & " AND ProdBundlePrezzo>0"
		SQL = SQL & " ORDER BY SchNome" & LangArea
		'SQL = SQL & " Limit 0, 3"
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
'		Response.write SQL
'		Response.End
		'Randomize
		If not rs.EOF Then 
			arrBundle = rs.GetRows()
			totBundle = ubound(arrBundle, 2)
		Else
			totBundle = -1
		End If	
		rs.close
		Response.Write("<div id=""prodottibundle"">")
%>
<h2>Extra Sconto su questi <span>acquisti correlati:</span></h2>
<%		
		 	For i_bundle=0 To TotBundle
				BoxID = arrBundle(0,i_bundle)
				miniatura = arrBundle(12,i_bundle)
				If miniatura="" OR IsNull(miniatura) Then miniatura = arrBundle(1,i_bundle)
				miniatura = BoxIcoPerc & miniatura
				miniatura="/easyAdmin/upload/ViewImage.asp?f=" & miniatura & "&w="& BoxIcoW &"&h=" & BoxIcoH
				BoxTitolo = arrBundle(7,i_bundle)
				'If arrBundle(2,i_bundle)<>"" OR IsNull(arrBundle(2,i_bundle)) Then BoxTitolo = "<span>" & arrBundle(1,i_bundle) & "</span><br />" & BoxTitolo
				bundleprezzo1 = arrBundle(10,i_bundle)	'ProdListino2
				bundleprezzo2 = arrBundle(8,i_bundle) 	'ProdPrezzo
				bundleprezzo3 = arrBundle(9,i_bundle)	'ProdPrezzoBundle
				If bundleprezzo1=0 Then 
					bundlescondo = Round(((bundleprezzo2-bundleprezzo3)*100)/bundleprezzo2)
					'bundlescondo = 0
				Else
					bundlescondo = Round(((bundleprezzo1-bundleprezzo3)*100)/bundleprezzo1)
				End If
				VarNome = arrBundle(4,i_bundle)
				CategoriaCOD = arrBundle(5,i_bundle)
				CategoriaNome = arrBundle(6,i_bundle)
				If ModURLRewrite=True Then
					strLink = CreaLinkStore(CategoriaNome, CategoriaCOD, pg, BoxTitolo, BoxID)
				Else
					strlink = "/easyStore/SchedeVedi.asp?SchedaID=" & BoxID
				End If 			'*****ModURLRewrite	
				strlink = lcase(strlink)
				
				'**** IMPORTANTE TAGLIO NOME E DESCRIZIONE SCHEDA DOPO LA CREAZIONE DEL LINK CON  URLRewrite
				BoxTitolo = FncDescrBreve(BoxTitolo,7)
				If VarNome<>"" Then BoxTitolo = "<span>" & VarNome & "</span><br />" & BoxTitolo
				BoxTesto = FncDescrBreve(BoxTesto,6)
				
				If CatalogoIndex=1 Then  'Visualizzazione BOX
					stile = "boxsmall"
				Else
					stile = "boxanteprima"
				End If	
				Response.Write(startItemBundle)	  
				%>
<div class="box <%= stile %>"><a href="<%= strlink %>">
  <div class="boxico"><img src="<%= miniatura %>" alt="<%= BoxTitolo %>" title="<%= BoxTitolo %>" /></div>
  <div class="boxtitolo"><%= BoxTitolo %></div>
  <table width="100%" border="0" cellspacing="0" cellpadding="2">
  <% If bundleprezzo1>0 Then %>
  <tr>
    <td>Listino</td>
    <td nowrap="nowrap" class="text-right barrato"><%= euro(bundleprezzo1) %> &#8364;</td>
    <td>&nbsp;</td>
  </tr>
  <% End If %>
  <tr>
    <td>Prezzo</td>
    <td class="text-right" nowrap="nowrap" ><%= euro(bundleprezzo2) %> &#8364;</td>
    <td>&nbsp;</td>
  </tr>
  
  <tr>
    <td><strong>Correlato</strong></td>
    <td class="text-right" nowrap="nowrap" ><strong><%= euro(bundleprezzo3) %> &#8364;</strong></td>
    <td>&nbsp;</td>
  </tr>

</table>
<% If bundlescondo Then %>
  <div class="evidword text-center clear">sconto <%= bundlescondo %>%</div><% End If %>
</a>
</div>
<!--box-->
<%  		Response.Write(stopItemBundle)
		  Next
		  Response.Write("<div class=""clear""></div></div>")
	End If	'selectBundle<>""
End If 'SchBundle
%>
