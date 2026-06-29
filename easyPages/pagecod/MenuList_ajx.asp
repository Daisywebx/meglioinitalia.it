<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
ConnectionApri()
SezioniMenuArr() 
ConnectionChiudi()

Dim MenuPos
Dim i

CategoriaCOD = request("CategoriaCOD")
MenuPos = request("MenuPos")
If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = CategoriaCODNavPred
%>
<select class="form-select" name="menupos" id="menupos" onchange="AggiornaElencoLiv1(menupos.options[menupos.selectedIndex].value);return false;">
  <% If cstr(CategoriaCOD)<>cstr(CategoriaCODNavPred) Then %>
  <option value="0">Predefinita</option>
  <% Else 
  For i=0 To UBound(LabelMenu) 
	If LabelMenu(i)<>"" Then 
		'If TipoUtente=100 OR i=0 OR i>2 Then
		If i=0 OR i>2 Then
		%>
  <option value="<%= i %>" <%= selected(menupos,i) %>><%= LabelMenu(i) %></option>
  <% End If 		'TipoUtente=100 OR i=0 OR i>2 
	  End If		'LabelMenu(i)<>""
	Next 'UBound(LabelMenu)
End If	'CategoriaCOD<>CategoriaCODNavPred %>
</select>
