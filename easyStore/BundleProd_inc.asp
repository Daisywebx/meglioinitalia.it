<% 
If SchBundle="1" Then 
	If AttivaAcquistoBundle = False Then ShoppingCartRiga = False
	%>
<table cellspacing="0" cellpadding="0" class="table table-sm table-striped">
  <thead>
    <tr>
      <% If ProdFototExtra=True Then %>
      <th>&nbsp;</th>
      <% End If %>
      <th >Acquisti correlati con Extra Sconto</th>
      <% If ProdDataVedi=True Then %>
      <th ><%= LData %></th>
      <% End If '***ProdDataVedi %>
      <% If opzMisure=True AND MisureID>0  AND TipoUtente=999 Then  %>
      <th ><%= etiMisure %></th>
      <% End If '***opzMisure %>
      <% If opzColore>0 AND opzColore<3 AND SchColore<>"" Then %>
      <th><%= etiColore %></th>
      <% End If '*** opzColore%>
      <% If opzTaglie=True AND SchTaglie<>"" Then  %>
      <th class="text-center"><%= LTaglie %></th>
      <% End If'*** opzTaglie %>
      <% If PrezzoVisibile=True Then %>
      <th class="text-right" title="<%= thPrezzo %>"><%= etiPrezzo %></th>
      <% End If %>
      <% If ShoppingCart=True Then %>
      <th class="text-center"><%= lquantita %></th>
      <th class="text-center"><%= lcompra %></th>
      <th class="text-center"><%= etiCart %></th>
      <% End If '** ShoppingCart%>
      <% If opzListaAcquisti = True Then %>
      <th class="text-center"><%= etiLista %></th>
      <% End If '***opzListaAcquisti %>
    </tr>
  </thead>
  <% For i_bundle=0 To TotBundle %>
  <form name="shop<%= ProdottoID %>" id="shop<%= ProdottoID %>" method="post" action="/easyCommerce/BundleCartAgg.asp">
    <tr>
      <% If ProdFototExtra=True Then %>
      <td>&nbsp;</td>
      <% End If %>
      <td><%= arrBundle(4,i_bundle) %>&nbsp;<%= arrBundle(7,i_bundle) %>-<%= arrBundle(0,i_bundle) %></td>
      <% If ProdDataVedi=True Then %>
      <td >&nbsp;</td>
      <% End If '***ProdDataVedi %>
      <% If opzMisure=True AND MisureID>0  AND TipoUtente=999 Then  %>
      <td >&nbsp;</td>
      <% End If '***opzMisure %>
      <% If opzColore>0 AND opzColore<3 AND SchColore<>"" Then %>
      <td>&nbsp;</td>
      <% End If '*** opzColore%>
      <% If opzTaglie=True AND SchTaglie<>"" Then  %>
      <td class="text-center">&nbsp;</td>
      <% End If'*** opzTaglie %>
      <% If PrezzoVisibile=True Then %>
      <td class="text-right" title="<%= thPrezzo %>"><strong>&#8364; <%= euro(arrBundle(9,i_bundle)) %></strong></td>
      <% End If %>
     
      <td class="text-center">1</td> 
	  <% If ShoppingCartRiga=True Then %>
      <td class="text-center"><button class="btn btn-success btn-sm" title="<%= lcompra %>" type="submit"><span class="fas fa-shopping-cart"></span></button>
        <input name="BundleID" type="hidden" value="<%= SchedaID %>" />
        <input name="ProdottoID" type="hidden" value="<%= arrBundle(11,i_bundle) %>" /></td>
      <td class="text-center"><%= MostraProdInCarrello(arrBundle(11,i_bundle)) %></td>
      <% Else %>
      <td class="text-center"><button class="btn btn-danger btn-sm disabled" role="button" title="<%= lcompra %>" type="button"><span class="fas fa-shopping-cart"></span></button></td>
      <td>&nbsp;</td>
      <% End If '** ShoppingCart%>
      <% If opzListaAcquisti = True Then %>
      <td class="text-center">&nbsp;</td>
      <% End If '***opzListaAcquisti %>
    </tr>
  </form>
  <% Next %>
</table>
<% End If %>
