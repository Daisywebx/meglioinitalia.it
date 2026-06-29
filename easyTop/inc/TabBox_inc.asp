<ul class="alder-tabs">
  <% If TipoUtente=100 Then %>
  <li <%= FncMenuClassActive(MostraModulo,"0") %>><a href="/easyAdmin/config/MetaTagMod.asp"><i class="fas fa-gem" aria-hidden="true"></i>&nbsp; <%= etiKeywords %> default</a></li>
  <% Else %>
  <li <%= FncMenuClassActive(MostraModulo,"0") %>><a href="/easyTop/SEORiepilogo.asp?mod=0"><i class="fas fa-bullhorn" aria-hidden="true"></i> <%= etiKeywords %></a></li>
  <% End If %>
  <li><a href="/easyTop/CreaSiteMap.asp?lang=<%= LangPred %>">&nbsp;&nbsp;<span class="bi bi-arrow-clockwise"></span>&nbsp;&nbsp;<%= etiAggiorna %> &nbsp;<%= EtiMappaSito %></a></li>
  <li <%= FncMenuClassActive(MostraModulo,"1") %>><a href="/easyTop/SEORiepilogo.asp?mod=1&PagesLang=<%= lang %>"><%= arrModuloNome(1) %></a></li>
  <% If ModEvents = True Then %>
  <li <%= FncMenuClassActive(MostraModulo,"6") %>><a href="/easyTop/SEORiepilogo.asp?mod=6&ActiveLang=<%= lang %>"><%= arrModuloNome(6) %></a></li>
  <% End If %>
  <% If ModStore = True Then %>
  <li <%= FncMenuClassActive(MostraModulo,"2") %>><a href="/easyTop/SEORiepilogo.asp?mod=2&ActiveLang=<%= lang %>"><%= arrModuloNome(2) %></a></li>
  <% End If %>
   <% If ModPortale = True Then %>
  <li <%= FncMenuClassActive(MostraModulo,"3") %>><a href="/easyTop/SEORiepilogo.asp?mod=3&ActiveLang=<%= lang %>"><%= arrModuloNome(3) %></a></li>
  <% End If %>
  <% If ModGallery = True Then %>
  <li <%= FncMenuClassActive(MostraModulo,"4") %>><a href="/easyTop/SEORiepilogo.asp?mod=4&ActiveLang=<%= lang %>"><i class="bi bi-camera"></i> <%= arrModuloNome(4) %></a></a></li>
  <% End If %>
  <li <%= FncMenuClassActive(MostraModulo,"99") %>><a href="/easyTop/SEORiepilogo.asp?mod=99&ActiveLang=<%= lang %>"><%= etiImmagini %></a></li>
  <li><a href="/easyAdmin-php/admin/analisi-gsc">Google Search Console</a></li>
</ul>
