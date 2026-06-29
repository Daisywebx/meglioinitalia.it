<select class="form-select" name="ColoriCartellaID">
  <option value="0"><%= lscegli %></option>
  
  <% If isArrayEmpty(arrCartelleColori)=False Then %>
  <% If opzColore = 3 AND ThisPage()<>"/easystore/prodmod.asp" Then %>
  <option value="999" <%= SELECTED(999, CartellaID) %>><%= EtiCartellaColori %>  [ Righe Dettaglio ]</option><% End If %>

  <% For i=0 To TotCartelleColori %>
    <option value="<%= arrCartelleColori(0,i) %>" <%= SELECTED(arrCartelleColori(0,i), CartellaID) %>><%= arrCartelleColori(1,i) %></option>
    <% 
      Next 
	End If %>
</select>

