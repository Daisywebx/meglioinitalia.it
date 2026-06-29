<% 
If bolMostraAnteprime=True Then
	Dim arrAnteprima, TotAnteprima
	Dim i_ante
	Dim BoxTotNew
	
	BoxOrdina = "MenuList"
	'''*** filtro
	BoxFiltra = " WHERE visibile='1' AND MenuParent=" & pagNewsHome 
	If opzNewsCalendario = True AND opzNewsFiltraXData=True Then
		BoxFiltra = BoxFiltra & " AND (datainizio<= Curdate()  AND (datafine>= Curdate()  OR IsNull(datafine)))"
	End If
	
	SQLBox = "SELECT "& strSelectTop &" Pages.PageID, Titolo" & LangArea & ", Testo"& LangArea 
	If lang<>LangPred Then
		SQLBox = SQLBox & ", Titolo"& LangAreaPred &", Testo" & LangAreaPred 
	End If
	SQLBox = SQLBox & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID" 
	SQLBox = SQLBox & BoxFiltra
	SQLBox = SQLBox &" ORDER BY Pages.PageCod"
	'SQLBox = SQLBox & " LIMIT 10"
'	Response.write SQLBox
'	Response.End
	Set rsBox = GetRecordset(SQLBox,1)
	If Not rsBox.EOF Then
		arrAnteprima = rsBox.GetRows()
		TotAnteprima = UBOUND(arrAnteprima,2)
	Else
		TotAnteprima = -1
	End If 
	rsBox.Close
	Set rsBox = Nothing
	
	FOR i_ante=0 TO TotAnteprima
%>
<!-- block BEGIN -->
<section class="promo-section" id="sez<%= arrAnteprima(0,i_ante) %>">
  <h2 class="text-center"><%= arrAnteprima(1,i_ante)%></h2>
  <%= arrAnteprima(2,i_ante)%> 
  </section>
<!-- block END -->
<% 	 Next 
	
End If	'bolMostraAnteprime %>
