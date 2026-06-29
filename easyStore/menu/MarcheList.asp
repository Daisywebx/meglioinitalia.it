<%
If TotVarianti="" OR IsNull(TotVarianti) Then TotVarianti = -1
If TotVarianti>-1 Then 
VarBmk = ""
'Response.Write(TotVarianti)
%>
<select name="VariantiID" <%= strSelect_onChange %> class="form-control">
  <option value="">TIPOLOGIA </option>
  <% 
	For var_i=0 to TotVarianti 
		'If arrVarianti(0,var_i)<>VarBmk AND left(CategoriaCOD,3)=left(arrVarianti(2,var_i),3) Then
		'Response.Write(left(arrVarianti(2,var_i),3) & "//" & left(CategoriaCOD,3) & "<br>")
		If left(CategoriaCOD,3)=left(arrVarianti(2,var_i),3) Then
			VarBmk = arrVarianti(0,var_i)
		%>
  <option value="<%= arrVarianti(0,var_i) %>" <%= selected(VariantiID, arrVarianti(0,var_i)) %>><%= arrVarianti(1,var_i) %> </option>
  <% 
		End If
	Next 
	%>
</select>
<% End If %>