<% 
'Response.Write(CartellaID & "****<br>")
If CartellaID<>999 Then ProdCartellaID = CartellaID
CreaCartellaColori(ProdCartellaID)
'Response.Write(TotColori)
'Response.End

For color_i=0 to TotColori
  ColoreNome = Trim(arrColori(0,color_i))
  ColoreImg = Trim(arrColori(1,color_i))
  CreaIcoColore()
%>
<form name="shop<%= ProdottoID %>" id="shop<%= ProdottoID %>" method="post" action="<%= AzioneProdCart %>">
<tr>
<td data-hide="phone"><%= ColoreImg %></td>

 <% If ProdCodVedi=True AND bolMostraCod=True Then  %>
<td data-hide="phone"><%= Trim(arrColori(2,color_i)) %><!--Codice--></td>
 <% End If %>

<td data-bs-toggle="true"><%= ColoreNome %>
  <% If sconto>0 Then %>
  - <span class="evidword"><%=etiSconto %>&nbsp;<%= sconto %>%</span>
  <% End If %>
  <% For i= 1 to 3 %>
  <% If rsProd("ProdBool"&i)=bolTrue Then %>
  <br>
  <%= LProdBool(i) %>
  <% End If %>
  <% Next %>
  <% If opzProdDisponibilita=True AND ProdDisponibilitaSel<>"" AND NOT IsNull(ProdDisponibilitaSel) Then %>
  <div class="<%= arrProDispStile(ProdDisponibilitaSel) %>"><%= arrProDisp(1,ProdDisponibilitaSel) %></div>
  <% End If %></td>
<% If ProdDataVedi=True Then %>
<td data-hide="phone"><% If ProdDataInizio <> "" Then %>
  <span class="info">dal</span> <%= ProdDataInizio %> &nbsp;&nbsp;
  <% End If %>
  <% If ProdDataFine <> "" Then %>
  <span class="info">al</span> <%= ProdDataFine %>
  <% End If %></td>
<% End If 'ProdDataVedi %>
<% If opzMisure=True AND MisureID>0  AND bolMostraMisure=True Then  %>
<td><% If rsProd("ProdMisure")<>"" AND Not IsNull(rsProd("ProdMisure")) Then
	If MisureTipo=1 Then
		CreaSelect "RigaNote", ProdMisure, "" 
	Else		'MisureTipo=0 Then
		 For i=0 To (Ubound(arrMisureEti))
			Response.Write(arrMisureEti(i) & " ")
			Response.Write(arrMisureVal(i) & " ")
			If UBOUND(arrMisureUnita,1)>=i Then Response.Write(arrMisureUnita(i))
			Response.Write("<br />")
		 Next
	End If 
  End If
  %></td>
<% End If   '*** opzmisure=True %>

<% If opzTaglie=True AND len(SchTaglie)>0 Then  %>
<td><% CreaSelect "RigaNote", SchTaglie, "" 'EtiScegliTaglia %></td>
<% End If ''opzTaglie %>
<% If PrezzoVisibile=True Then %>
<% If PrezzoVisibileRiga=True Then %>
<td class="text-right" ><span class="prezzo"><%= euro(Prezzo) %></span>
  <% If ListinoBase<>Prezzo Then %>
  <br>
  <span class="barrato"><%= etiPrezzoListino %> &#8364; <%= Euro(ListinoBase) %></span>
  <% End If %></td>
<td class="text-right"  data-hide="phone"><% If TipoUtente>= eSUtentePrezzoScorporato Then %>
  <a style="font-size:16px;" href="#" title="<%= Euro(PrezzoImponibile) %> &#8364;&nbsp;<%= LImponibile %> + <%= Euro(PrezzoIVAImporto)%> &#8364;&nbsp;(<%= ProdIva %><%= LPercIVA %>)" data-bs-toggle="tooltip"><span class="fas fa-info"></span></a>
  <% End If 'TipoUtente>eSUtentePrezzoScorporato %></td>
<% Else 'If PrezzoVisibileRiga=True %>
<td>&nbsp;</td>
<td data-hide="phone">&nbsp;</td>
<% End If 'PrezzoVisibileRiga %>
<% End If 'PrezzoVisibile %>
<%  If ShoppingCartRiga=True Then  'condizione particolare riga
	If opzListaAcquisti = True Then %>
<td class="text-center" data-hide="phone"><button  title="<%= etiAggiungiLista %>" data-bs-toggle="tooltip" type="button" class="btn btn-sm btn-warning" onClick="CartToDesideri(<%= ProdottoID %>)" ><span class="fas fa-heart"></span></button></td>
<% End If ''opzListaAcquisti %>
<td class="text-center"><% If ProdMinord>1 OR ProdMaxOrd>0 Then %>
  <select name="qta" >
	<% For i=ProdMinord to ProdMaxOrd %>
	<option value="<%= i %>"><%= i %></option>
	<% Next %>
  </select>
  <% Else %>
  <input class="form-control shop-quantita" name="qta" size="6" type="text" value="<%= ProdMinord %>" >
  <% End If %>
  &nbsp;<%= ProdUM %></td>
<td align="right"><% If ProdDisponibilitaSel>GiacenzaMaxStatusAcquistabile AND opzChiediInfoxProdDisponibilita=True Then %>
  <!--ordina-->
  AAAAAAAAAAAAA
  <input name="VarNome" type="hidden" value="<%= VarNome %>" />
  <input name="SettoreNome" type="hidden" value="<%= SettoreNome %>" />
  <input name="CategoriaNome" type="hidden" value="<%= CategoriaNome %>" />
  <input name="SchedaTitolo" type="hidden" value="<%= SchNome %>" />
  <input name="SchedaIco" type="hidden" value="<%= SchedaIco %>" />
  <input name="ProdottoNome" type="hidden" value="<%= Nomeriga %>" />
  <input name="ProdottoPrezzo" type="hidden" value="<%= Prezzo %>" />
  <button class="btn btn-sm btn-info" type="submit" title="<%= BtnProcediOrdine %>"> <span class="fas fa-envelope"></span> </button>
  <% Else %>BBBBBBBB
  <!--compra-->
  
  <button class="btn btn-sm btn-success" type="submit"><span class="fas fa-shopping-cart"></span></button>
  <% End If ''ProdDisponibilitaSel %>
  <input name="GoBack" type="hidden" value="<%= ThisPage %>">
  <input name="pg" type="hidden" value="<%= pg %>">
  <input name="RigaNote" type="hidden" value="<%= Trim(arrColori(2,color_i)) %>&nbsp;<%= ColoreNome %>" />
  <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>">
  <input name="SchedaID" type="hidden" value="<%= SchedaID %>">
  <input name="ProdottoID" type="hidden" value="<%= ProdottoID %>"></td>
<td align="right" data-hide="phone"><%'= MostraProdInCarrello(ProdottoID) %></td>
<% End If 'ShoppingCartRiga = True %>
<% If OpzProdDisponibilita=True Then %>
<td><% If MsgProdDisp<>"" Then %>
  <%= MsgProdDisp %>
  <% End If %></td><% End If %>

</tr>

</form>
<% Next %>
