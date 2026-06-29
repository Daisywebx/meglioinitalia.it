<!--#include virtual="/easyAdmin/function/fncCategorie.asp"--> 
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"--> 
<!--include virtual="/easyAdmin/function/FncMappe.asp"-->
<%
Dim bolExpand
If bolCerca = "1" OR RilevaMobile()=False Then
  bolExpand = "true"
Else
  bolExpand = "false"
End If

arrRegioni = CreaArrayRegione("")
%>
<div id="TblCerca" class="card mb-3">
<div class="card-header bg-success bg-gradient ">
  <h5 title="<%= btnToggle %>" class="card-title">
    <a class="text-white" data-bs-toggle="collapse" data-bs-target="#cerca-cont" role="button" aria-expanded="<%= bolExpand %>" aria-controls="cerca-cont">
    <i class="bi bi-search"></i> <%= lCerca %></a>
    

    <span class="float-end"> <a class="text-white" data-bs-toggle="collapse" data-bs-target="#cerca-cont" role="button" aria-expanded="<%= bolExpand %>" aria-controls="cerca-cont"><i class="bi bi-arrow-bar-down bi-lg"></i> </a></span>
  </h5>
</div>
  <div class="card-body pb-0">
    <div id="cerca-cont" class="collapse<% If bolExpand = "true" Then %> show<% End If %>">
      <form action="<%= ThisPage() %>" method="post" name="FrmCerca" id="FrmCerca">
          <% 
            strInput_onClick = " onClick=""document.FrmCerca.submit()""" 
            strSelect_onChange = " onChange=""document.FrmCerca.submit()""" 
          %>
          <div class="row">
          <div class="col-auto mb-1 bg-warning bg-opacity-25">
          <label>PortaleID 
          <%= FncIconHelp("utilizzando PortaleID in questo campo verranno ignorati tutti gli altri filtri") %></label>
          <input name="PortaleID" type="text" class="form-control form-control-sm inputwarning" id="CercaIDexact" <% If PortaleIDsel>0 Then %>value="<%= PortaleIDsel %>"<% End If %>>
        </div>


        <div class="col-auto p-1 mb-1">
          <label><%= EtiSettori %>/<%= etiCategorie %></label>
          <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
        </div>

         <div class="col-auto p-1 mb-1">
          <label>Regioni</label>
          <% creaSelectArr "RegioneID", arrRegioni, "form-select-sm", RegioneID  %>
        </div>
        
        <% If TipoUtente=999 Then %>
       <div class="col-auto p-1 mb-1">
          <label><%= etiZone %></label>
          <select name="MappaCoordID" class="form-select form-select-sm" <%= strSelect_onChange %> >
            <option value="0" <%= selected(0, MappaCoordID) %>>-</option>
            <% 
		   arrElencoZone "",""
		   FOR i =0 to totPortaleZone %>
            <option value="<%= arrPortaleZone(0,i) %>" <%= selected(MappaCoordID, arrPortaleZone(0,i)) %>><%= arrPortaleZone(4,i) %> - <%= arrPortaleZone(3,i) %></option>
            <% Next %>
          </select>
        </div>
        <% End If %>
        <div class="col-auto p-1 mb-1">
          <label>Dominio</label>
          <input class="form-control form-control-sm" name="POUrl" id="POUrl" type="text" value="<%= POUrl %>">
        </div>
        <div class="col-auto p-1 mb-1">
          <label>Città</label>
          <input class="form-control form-control-sm" name="POCitta" id="POCitta" type="text" value="<%= POCitta %>">
        </div>
        <div class="col-auto p-1 mb-1">
          <label><%= etiVisibilita %></label>
          <select class="form-select form-select-sm" name="visibilita"  <%= strSelect_onChange %>>
            <option value="" <%= selected("", visibilita)%>>- <%= LScegli %> -</option>
            <% If epEvid1Max>0 Then %>
            <option value="evid1" <%= selected("POevid1", visibilita)%>><%=LEvid1%></option>
            <% End If %>
            <% If epEvid2Max>0 Then %>
            <option value="evid2" <%= selected("POevid2", visibilita)%>><%= LEvid2 %></option>
            <% End If %>
            <% If epEvid3Max>0 Then %>
            <option value="evid3" <%= selected("POevid3", visibilita)%>><%= LEvid3 %></option>
            <% End If %>
            <option value="visibile" <%= selected("visibile", visibilita)%>>Visibili online</option>
            <option value="nonvisibile" <%= selected("nonvisibile", visibilita)%>>Non visibili online</option>
            <% For i = 1 to 3 %>
            <% If ePlbool(i)<>"" Then %>
            &nbsp;<%= ePlbool(i) %>
            <input name="PObool<%= i %>" type="checkbox" value="1" <%= checked(1,PObool(i)) %> />
            &nbsp;
            <% End If %>
            <% Next %>
          </select>
        </div>
        <% If ModMap = True AND TipoUtente = 999 Then %>
        <div class="col-auto p-1 mb-1">
          <label><%= etiMappe %></label>
          <% CreaSelectMappe(MappaID) %>
        </div>
        <% End If 'MappaCoordID %>

          
        <div class="col-auto p-1 mb-1">
          <label><%= lAzienda %></label>
          <input name="POazienda" type="text" class="form-control form-control-sm"  id="POazienda" size="16" />
        </div>
        <div class="col-auto p-1 mb-1">
          <label>Ultimo aggiornamento</label>
          <select class="form-select form-select-sm" name="POdataPub">
            <option value="0">-</option>
            <option value="365">&gt; 1 anno</option>
            <option value="180">&lt; 6 mesi</option>
            <option value="90">&lt; 3 mesi</option>
            <option value="30">&lt; 1 mese</option>
          </select>
        </div>
        <div class="col-auto p-1 mb-1 d-flex align-items-end">
             <input name="bolCerca" type="hidden" id="bolCerca" value="1" />
            <button type="button" class="btn btn-secondary" onClick="clearForm(this.form);goToURL('parent','<%= ThisPage %>?reset=1');return false;"><i class="bi bi-recycle"></i> Reset</button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button class="btn btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>&nbsp; &nbsp;
                

          </div>
          </div><!--//row-->
      </form>
      <div id="searchHelp" class="form-text">Azzera i filtri prima di effettuare una nuova ricerca</div>
    </div><!--//collapse--> 
  </div>
</div>
<!--card-->
