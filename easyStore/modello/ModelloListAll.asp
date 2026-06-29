<%
Dim SQLMod, rsMod

SQLMod = "SELECT ModelloID, ModelloNome FROM CatModelli ORDER BY ModelloNome ASC"
Set rsMod = Server.CreateObject("ADODB.Recordset")
rsMod.Open SQLMod, connection, adOpenStatic, adLockReadOnly
%>

<select name="ModelloID" >
  <option value=""><%= lscegli %></option>
  <% Do while not rsMod.EOF %>
  <option value="<%= rsMod("ModelloID") %>" <%= selected(rsMod("ModelloID"), ModelloID ) %>><%= rsMod("ModelloNome") %></option>
  <% rsMod.moveNext
	 Loop %>
</select>
<% 
rsMod.Close
Set rsMod = Nothing 
%>
