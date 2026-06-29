<%
Dim rscat, SQLcat
Dim IDcatBkm


IDcatBkm = ""
Set rscat = Server.CreateObject("ADODB.Recordset")
SQLcat = "SELECT Settore.SettoreID, Settore.SettoreNome1, Settore.SettoreList, Categoria.CategoriaID, Categoria.CatNome1, Categoria.CatList"
SQLcat = SQLcat & " FROM Settore INNER JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID"
SQLcat = SQLcat & " WHERE Settore.SettoreID='" & PortaleInserzioniCat & "' ORDER BY SettoreList, CatList"
rscat.Open SQLcat, Connection, adOpenKeyset, adLockOptimistic   
%>
<select name="CategoriaID" size="1">
  <option value="">- scegli - </option>
  <% Do While Not rscat.EOF %>
  <option <%= selected(rscat("CategoriaID"), CategoriaID) %> value=<%= rscat("CategoriaID")%>> 
  <%= rscat("CatNome1") %></option>
  <% 
		rscat.MoveNext
Loop
%>
</select>
<% 
rscat.Close
Set rscat = Nothing 
%>
