<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<%
Dim bolExpand
If bolCerca = True OR RilevaMobile()=False Then
  bolExpand = "true"
Else
  bolExpand = "false"
End If
%>
<div id="TblCerca" class="card mb-1">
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
            <label class="form-label form-label-sm"  for="">PageID <%= FncIconHelp("utilizzando PageID in questo campo verranno ignorati tutti gli altri filtri") %></label>
            <input name="CercaIDexact" type="text" class="form-control form-control-sm" id="CercaIDexact" <% If CercaIDexact>0 Then %>value="<%= CercaIDexact %>" <% End If %> size="4" />
          </div>
          <div class="col-auto p-1 mb-1">
            <% If ModuloIDxCerca>1 Then %>
            <label class="form-label form-label-sm"  for="ModuloIDxCerca">Modulo</label>
            <input type="form-control form-control-sm-plaintext" value="<%= arrModuloNome(ModuloIDxCerca) %>">
            <% Else %>
             <label class="form-label form-label-sm"  for="CategoriaCOD"><%= etiSettori %>/<%= etiCategoria %></label>
            <% If cnfNewsCategorie = True Then %>
            <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
            <% Else %>
            <strong>Pagine Redazionali </strong>
            <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCODNavPred %>" />
            <% End If 'cnfNewsCategorie %>
            <% End If 'ModuloIDxCerca%>
          </div>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm"  for="menupos"><%= etiMenuPos %></label>
            <select class="form-control form-control-sm" name="menupos" id="menupos" <%= strSelect_onChange %>>
              <option value="" <%= selected("", MenuPosSel) %>>-</option>
              <option value="0" <%= selected("0", MenuPosSel) %>><%= etiOutOfMenu %></option>
              <% 
					For i=3 To UBound(LabelMenu) 
						If LabelMenu(i)<>"" Then
						%>
              <option value="<%= i %>" <%= selected(MenuPosSel,i) %>><%= LabelMenu(i) %></option>
              <% 
						End If
					Next 'For i=0 To UBound(LabelMenu)%>
            </select>
          </div>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm"  for="titolo"><%= EtiTitolo %>
              <% If OpzNewsCorrelateKeywords=True Then %>
              o Keywords
              <% End If %>
            </label>
            <input name="titolo" type="text" class="form-control form-control-sm" id="titolo" value="<%= titolo%>" >
          </div>
          <div class="col-auto mb-1">
            <label class="form-label form-label-sm" for="CercaID">
              <%= btnCerca %><%= FncIconHelp("cerca all'interno di un range di pagine") %>
            </label>
            <div id="CercaID">
            <input name="CercaID1" type="text" class="form-control form-control-sm" id="CercaID1" placeholder="<%=LInizio%>" style="width:50%; float:left;" <% If CercaID1>0 Then %>value="<%= CercaID1 %>" <% End If %>>
            <input name="CercaID2" type="text" class="form-control form-control-sm" id="CercaID2" placeholder="<%= LFine%>" style="width:50%; float:left;" <% If CercaID2>0 Then %>value="<%= CercaID2 %>" <% End If %>>
            </div>
          </div>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm"  for="visibilita"><%= etiVisibilita %></label>
            <select class="form-control form-control-sm" name="visibilita" id="visibilita" <%= strSelect_onChange %>>
              <option value="all" <%= selected("all", VediPagine) %>><%= etiTutto %></option>
              <option value="online" <%= selected("online", VediPagine) %>><%= Capitalize(etiVisibileON) %></option>
              <option value="hidden" <%= selected("hidden", VediPagine) %>><%= EtiExpiredHidden %></option>
              <% If eNUtenteRis>0 AND eNUtenteRis<999 Then %>
              <option value="riservate" <%= selected("riservate", VediPagine) %>>Pagine <%= etiRiservato %></option>
              <% End If %>
              <% For i=1 To 3 %>
              <% If eval("BoxEtiEvid"&i)<>"" Then %>
              <option value="evid<%= i %>" <%= selected("evid" & i, VediPagine) %>><%= eval("BoxEtiEvid"&i) %></option>
              <% End If %>
              <% Next %>
              <% If OpzNewsRss = True Then %>
              <option value="FeedRSS">Feed RSS</option>
              <% End If %>
            </select>
          </div>
          <div class="col-auto p-1 mb-1"><div class="form-label form-label-sm">Gerarchia</div>
          <div class="form-check">
            <label class="form-label form-label-sm"  for="ScegliLiv_1"><%= etiMostra %> &nbsp;<%= EtiSolo %> <%= EtiLivello %> 1</label>
            <input name="liv" class="form-check-input" type="radio" id="ScegliLiv_1" value="1" <%= strSelect_onChange %> <%= checked(1, scegliliv) %> />
          </div>  
          <div class="form-check">
            <label class="form-label form-label-sm"  for="ScegliLiv_3"><%= EtiShowSub %></label>
            <input class="form-check-input" type="radio" name="liv" value="3" id="ScegliLiv_3" <%= strSelect_onChange %> <%= checked(3, scegliliv) %> />
            </div>
          </div>
          <% If ModMultiLingua=true Then %>
          <div class="col-auto p-1 mb-1"><div class="form-label form-label-sm">Traduzioni</div>
            <input name="MostraLingue" type="checkbox" class="form-check-input" value="1" <%= checked(MostraLingue,1) %> <%= strInput_onClick %>>
            <label class="form-label form-label-sm"  for="MostraLingue"><%= etiMostra %> &nbsp;<%= etiTutto %></label>
          </div>
          <% End If %>
          <% If TipoUtenteNews<100 Then %>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm"  for="AnagraficaID"><%= EtiAutore %></label>
            <% CreaListUtentixTipo TipoUtenteNews, "AnagraficaID" 'cnfUsers: CreaListTipoUtente(TipoUtente, Nomecampo)%>
          </div>
          <% End If %>
          <div class="col-auto p-1 mb-1 d-flex align-items-end">
            <input name="ModuloIDxCerca" type="hidden" id="ModuloIDxCerca" value="<%= ModuloIDxCerca %>" />
            <input name="bolCerca" type="hidden" id="bolCerca" value="1" />
            <br>
            <button type="button" class="btn btn-secondary" onClick="clearForm(this.form);goToURL('parent','<%= ThisPage %>?reset=1');return false;"><i class="bi bi-recycle"></i> Reset</button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button class="btn btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>&nbsp; &nbsp;
                <div id="searchHelp" class="form-text">Azzera i filtri prima di effettuare una nuova ricerca</div>

          </div>
          </div><!--//row-->
      </form>
    </div><!--//collapse--> 
  </div>
</div>
<!--card-->
