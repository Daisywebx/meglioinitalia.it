<%  
n = 0

SELECT CASE MisureID
	CASE 6, "6"			'*** scarpe uomo
	arrTaglie = split("7|7.5|8|8.5|9|9.5|10|10.5|11|11.5|12|12.5|13|13.5|14","|")
%>
<table cellpadding="0" cellspacing="1" class="table table-sfondo">
  <tr>
  <th width="30" align="center">US</th>
    <% For x_column=0 to Ubound(arrTaglie)  %>
    <th width="30" align="center"><%= arrTaglie(x_column) %></th>
    <% Next %>
  </tr>
  
  <tr>
  <th width="30" align="center">UK</th>
    <% For x_column=6 to 13 STEP .5 %>
    <th width="30" align="center"><%= x_column %></th>
    <% Next %>
  </tr>
  
  <tr>
  <td>&nbsp;</td>
    <% 
	For x_column=0 to Ubound(arrTaglie)
		valcampo = arrTaglie(x_column)
		If ProdottoID="" Then  misure=  valcampo
	  %>
    <td width="30" align="center"><input type="checkbox" name="ProdMisure" value="<%= valcampo %>" id="ProdMisure<%= n %>" title="<%= valcampo %>" <%= SelCheckboxArrayTxt(misure,valcampo) %>/></td>
    <% 
		n = n + 1
	Next 'colonne coppe %>
  </tr>
</table>
<%
CASE 9, "9"			'*** scarpe donne= Server.CreateObject("")
arrTaglie = split("5|5.5|6|6.5|7|7.5|8|8.5|9|9.5|10|10.5|11|11.5","|")
%>
<table cellpadding="0" cellspacing="1" class="table table-sfondo">
  <tr>
  <th width="30" align="center">US</th>
    <% 	 For x_column=0 to Ubound(arrTaglie) %>
    <th width="30" align="center"><%= arrTaglie(x_column) %></th>
    <% 	Next %>
  </tr>
  
  <tr>
  <th width="30" align="center">UK</th>
    <% For x_column=3 to 9.5 STEP .5 %>
    <th width="30" align="center"><%= x_column %></th>
    <% Next %>
  </tr>
  
  <tr>
  <td>&nbsp;</td>
    <% 
	'On error resume next
	For x_column=0 to Ubound(arrTaglie)
	 	valcampo = arrTaglie(x_column)
		If ProdottoID="" Then  misure=  valcampo
	  %>
    <td width="30" align="center"><input type="checkbox" name="ProdMisure" value="<%= valcampo %>" id="ProdMisure<%= n %>" title="<%= valcampo %>" <%= SelCheckboxArrayTxt(misure,valcampo) %>/></td>
    <% 
		n = n + 1
	Next 'colonne coppe %>
  </tr>
</table>
<%



	CASE 7, "7"			'*** abbigliamento
	arrTaglie = split("XXS, XS,S,M,L,XL,2XL,3XL,4XL",",")
%>
<table cellpadding="0" cellspacing="1" class="table table-sfondo">
  <tr>
    <% For x_column=0 to Ubound(arrTaglie) %>
    <th width="30" align="center"><%= arrTaglie(x_column) %></th>
    <% Next %>
  </tr>
  <tr>
    <% 
	For x_column=0 to Ubound(arrTaglie) 
	  valcampo = arrTaglie(x_column)
	  %>
    <td width="30" align="center"><input type="checkbox" name="ProdMisure" value="<%= valcampo %>" id="ProdMisure<%= n %>" title="<%= valcampo %>" <%= SelCheckboxArrayTxt(misure,valcampo) %>/></td>
    <% 
		n = n + 1
	Next 'colonne coppe %>
  </tr>
</table>
<%
	CASE 99, "99"		'Reggiseni su misura (circonferenza, coppe)
	arrCirconferenza = split("60,65,70,75,80,85,90,95,100,105,110,115,120",",")
	arrCoppe = split("B,C,D,DD,E,F,FF,G,GG,H,HH,J,JJ,K",",")
	
	yConta = 0
	%>
<table cellpadding="0" cellspacing="1" class="table table-sfondo">
  <!-- Didascalie coppe -->
  <tr>
    <th width="40" align="right">&nbsp;</th>
    <% For x_column=0 to Ubound(arrCoppe) %>
    <th width="20" align="center"><%= arrCoppe(x_column) %></th>
    <% Next %>
  </tr>
  <% For y_row=0 to Ubound(arrCirconferenza) 
			yConta = yConta + 1
			If (yConta MOD 2)<> 0 Then ' colore righe alternate
				bg = "bg1"
			Else
				bg = "bg2"
			End If
			%>
  <tr class="<%= bg %>">
    <th width="40" align="right"><%= arrCirconferenza(y_row) %></th>
    <% For x_column=0 to Ubound(arrCoppe) 
				n = n + 1
				valcampo = arrCirconferenza(y_row)& " " & arrCoppe(x_column)
		%>
    <td width="20" align="center"><input type="checkbox" name="ProdMisure" value="<%= valcampo %>" id="ProdMisure<%= n %>" title="<%= valcampo %>" <%= SelCheckboxArrayTxt(misure,valcampo) %>/></td>
    <% Next 'colonne coppe %>
  </tr>
  <% Next 'righe circonf %>
</table>
<% 
	CASE ELSE		'testo semplice
 %>
&nbsp;
<input name="ProdMisure" type="text" class="bordo" value="<%= ProdMisure %>" size="50" />
<% END SELECT %>