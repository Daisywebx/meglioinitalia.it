<% If TipoUtente=0 OR Request.Cookies("NuovoAccount")="1" Then %>
<% If TipoUtente=0 OR PageID=26 OR (Request.Cookies("NuovoAccount")="1" AND pb_step<4) Then %>

<ul class="progressbar hidden">
  <li <%= FncMenuClassSel(pb_step,1) %>><span>Crea Account</span></li>
  <li <%= FncMenuClassSel(pb_step,2) %>><span>Dove e Quando</span></li>
  <li <%= FncMenuClassSel(pb_step,3) %>><span><%= etiPortaleAzienda %></span></li>
  <li <%= FncMenuClassSel(pb_step,4) %>><span>Contatti</span></li>
  <li <%= FncMenuClassSel(pb_step,5) %>><span><span class="hidden-xs">Catalogo</span> Prodotti</span></li>
</ul>
<% Else %>
<ul class="progressbar hidden">
  <li <%= FncMenuClassSel(pb_step,1) %>><span><a href="/easyUsers/UtentePdc.asp"><%= LAreaRis %></a></span></li>
  <li <%= FncMenuClassSel(pb_step,2) %>><span><a href="/easyPortal/AccountDove.asp">Geolocalizzazione</a></span></li>
  <li <%= FncMenuClassSel(pb_step,3) %>><span><a href="/easyPortal/AccountAzienda.asp">vetrina</a></span></li>
  <li <%= FncMenuClassSel(pb_step,4) %>><span><a href="/easyPortal/AccountAnagrafica.asp">I miei dati</a></span></li>
  <li <%= FncMenuClassSel(pb_step,5) %>><span><a href="/easyPortal/AccountCatalogo.asp"><span class="hidden-xs">Catalogo </span>Prodotti</a></span></li>
</ul>
<% End If %>
<% 
Else 
	
	If Request.Cookies("NuovoAccount")<>"1" Then 
	BreadcrumbUsersMostra()
	End if
End If 'TipoUtente=0 
%>
