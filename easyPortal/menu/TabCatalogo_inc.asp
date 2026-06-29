<div id="store-tab" class="margin-bottom-20">
  <ul class="nav nav-tabs">
    <% If SchedaID>0 Then %>
    <li <%= FncMenuClassActive(ThisPage(),"/easyportal/catalogomod.asp") %>><a href="/easyPortal/CatalogoMod.asp?SchedaID=<%= SchedaID %>">Scheda Prodotto</a></li>
    <li <%= FncMenuClassActive(ThisPage(),"/easyportal/catalogofoto.asp") %>><a href="/easyPortal/CatalogoFoto.asp?SchedaID=<%= SchedaID %>">Immagini</a></li>
   <!-- <li <%'= FncMenuClassActive(ThisPage(),"/easyportal/catalogodettagli.asp") %>><a href="/easyStore/SchedeVedi.asp?VediAdmin=1&SchedaID=<%= SchedaID %>" target="_blank">Anteprima</a></li>-->
    <% Else %>
   <!-- <li <%= FncMenuClassActive(ThisPage(),"/easyportal/catalogomod.asp") %>><a href="#">Nuovo Prodotto</a></li>-->
   <!-- <li <%= FncMenuClassActive(ThisPage(),"/easyportal/catalogofoto.asp") %>><a href="#">Immagini</a></li>-->
<!--    <li><a href="#">Anteprima</a></li>-->
    <% End If %>
  </ul>
</div>
