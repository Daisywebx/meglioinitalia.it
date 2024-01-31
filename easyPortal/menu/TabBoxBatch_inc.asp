<!-- Tab menu STORE OPERAZIONI BATCH-->

<ul class="alder-tabs">
  <li <%= FncItemClassActive(TabSel,"3") %>><a href="/easyPortal/MultiPortaleCanc.asp?CBCancellaz=<%= strSchedeSel %>&amp;<%= ParamBack %>"><i class="bi bi-trash"></i> <%= etiCancella %></a></li>
  <li <%= FncItemClassActive(TabSel,"1") %>><a href="/easyPortal/MultiPortaleCategoria.asp?CBCategoria=<%= strSchedeSel %>&amp;<%= ParamBack %>"><i class="bi bi-diagram-3"></i> <%=etiCategorie %></a></li>
  <!-- <li <%= FncItemClassActive(TabSel,"2") %>><a href="/easyPortal/MultiSchedeVar.asp?CBVarianti=<%= strSchedeSel %>&amp;<%= ParamBack %>"><i class="fa fa-tags"></i> <%= etiVarianti %></a></li>-->
  
</ul>
