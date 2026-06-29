<%
Dim SQLMoto, rsMoto

SQLMoto = "SELECT First(CatSchedexModelli.ModelloID) AS ModelloID, Count(CatSchedexModelli.ModelloID) AS NumDuplicati, CatModelli.ModelloNome, FROM CatModelli RIGHT JOIN CatSchedexModelli ON CatModelli.ModelloID = CatSchedexModelli.ModelloID GROUP BY CatSchedexModelli.ModelloID, CatModelli.ModelloNome HAVING (((Count(CatSchedexModelli.ModelloID))>=1)) ORDER BY ModelloNome ASC"
Set rsMoto = Server.CreateObject("ADODB.Recordset")
rsMoto.Open SQLMoto, connection, adOpenStatic, adLockReadOnly
%>
<select name="ModelloID" >
  <option value="">- Scegli dall'elenco -</option>
  <% Do while not rsMoto.EOF %>
  <option value="<%= rsMoto("ModelloID") %>" <%= selected(rsMoto("ModelloID"), ModelloID ) %>><%= rsMoto("ModelloNome") %></option>
  <% rsMoto.moveNext
			  Loop %>
</select>
<% 
rsMoto.Close
Set rsMoto = Nothing 
%>
