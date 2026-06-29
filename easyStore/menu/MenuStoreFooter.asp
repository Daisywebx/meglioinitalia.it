<% 
''' pesco dall'array dello store
Dim MenuLiv1Cod, MenuLiv2Cod
Dim SettoreIDxFooter

MenuLiv1Cod = ""
MenuLiv2Cod= ""

For yMenu=0 to TotStore
	SettoreIDxFooter = left((arrStore(0, yMenu)),3)
	SettoreNome = (arrStore(1, yMenu))
	If MenuLiv1Cod<>SettoreIDxFooter Then 'Primo Livello - Settori
		If MenuLiv1Cod<>"" Then ' chiudo Liv2 precedente, escludo prima voce di menu
			Response.Write("</ul></div>")
		End If 
		MenuLiv1Cod = SettoreIDxFooter 
		RigaLink = "/easyStore/index.asp?CategoriaCOD=" & SettoreIDxFooter
		Response.Write("<div class=""colonna25"">")
		Response.Write("<h3>")
		Response.Write("<a href=""" & RigaLink & """>")
		Response.Write(SettoreNome)
		Response.Write("</a></h3>")
		Response.Write("<ul>")
	End If	
	
	'Secondo Livello - Categorie
	If Len(arrStore(0, yMenu))>3 Then
		RigaLink = "/easyStore/index.asp?CategoriaCOD=" & arrStore(0, yMenu)
		If MenuLiv2Cod<>arrStore(0, yMenu) Then 'Secondo Livello - Cat
			MenuLiv2Cod = Left(arrStore(0, yMenu),6)
			Response.Write("<li>")
			Response.Write("<a href=""" & RigaLink & """>")
			Response.Write(arrStore(2, yMenu))
			Response.Write("</a>")
			Response.Write("</li>")
		 End If	''MenuLiv2Cod
	End IF
Next
Response.Write("</ul></div>") 'chiudo menu liv 2
%>