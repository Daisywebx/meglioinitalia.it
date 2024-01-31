<%
Dim titolocatSettore,
Dim rscat, SQLcat

SQLcat = "SELECT Settore.SettoreID, Settore.SettoreNome1, Settore.SettoreList, Settore.ModuloID, Categoria.CategoriaID, Categoria.CatNome1 FROM Settore LEFT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID"
If PortaleLinkCat >0 Then
	SQLcat = SQLcat & " WHERE Settore.SettoreID='" & PortaleLinkCat &"'"
Else
	SQLcat = SQLcat & " WHERE Settore.ModuloID=3"
End If
SQLcat = SQLcat & "  ORDER BY SettoreNome1, CatNome1 "
Set rscat = Server.CreateObject("ADODB.Recordset")
rscat.Open SQLcat, Connection, adOpenKeyset, adLockOptimistic   
titolocat = ""
If IsNull(IDsubcat(1)) Then
	IDsubcat(1) = "0"
End If
If IsNull(IDsubcat(2)) Then
	IDsubcat(2) = "0"
End If
If IsNull(IDsubcat(3)) Then
	IDsubcat(3) = "0"
End If

FOR i=1 to 3
%>
	<select name="IDsubcat(<%= i %>)" size="1" >
	  <option <%= selected("0", IDsubcat(i)) %> value="0">- Scegli il settore -</option>
	  <%
	Do While Not rscat.EOF
		If titolocat <> rscat("SettoreID") Then
			If titolocat <>"" Then
				Response.write "</optgroup>"
			End If
			 %>
	  <optgroup label="<%= rscat("SettoreNome1") %>">
	  <% 
		End If
		titolocat = rscat("SettoreID")
	%>
	  <option <%= selected(rscat("CategoriaID"), IDsubcat(i)) %> value="<%= rscat("CategoriaID")%>" label="<%= rscat("CatNome1")%>"><%= rscat("SettoreNome1") %> - <%= rscat("CatNome1") %></option>
	  <% 
		rscat.MoveNext
	Loop
	%>
	  </optgroup>
	</select><br />

	<% 
		If TipoUtente<Redazione Then 
			i = 3
		Else
			rscat.MoveFirst
		End If
Next
rscat.Close
Set rscat = Nothing 
%>
