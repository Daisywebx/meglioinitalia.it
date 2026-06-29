<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<div id="TblCerca" class="card mb-3">
<h5 class="card-header bg-success bg-gradient clearfix">
 
    <a class="text-white" data-bs-toggle="collapse" data-bs-target="#cerca-cont" role="button" aria-expanded="false" aria-controls="cerca-cont">
    <i class="bi bi-search"></i> <%= lCerca %></a>
    

    <span class="float-end"> <a class="text-white" data-bs-toggle="collapse" data-bs-target="#cerca-cont" role="button" aria-expanded="false" aria-controls="cerca-cont"><i class="bi bi-arrow-bar-down bi-lg"></i> </a></span>

</h5>
  <div class="card-body py-0">
    <div id="cerca-cont" class="collapse<% If RilevaMobile()=False Then %> show<% End If %>">
      <form action="<%= ThisPage() %>" methot="get" name="FrmCerca" id="FrmCerca">
          <% 
            strInput_onClick = " onClick=""document.FrmCerca.submit()""" 
            strSelect_onChange = " onChange=""document.FrmCerca.submit()""" 
          %>
          <div class="row justify-content-start align-items-start">
          <div class="col-auto p-1 bg-warning bg-opacity-25">
            <label class="form-label form-label-sm" for="SchedaIDsel">SchedaID</label>
            <input type="text" class="form-control form-control-sm" name="SchedaIDsel" size="6" <% If SchedaIDsel>0 Then %>value="<%= SchedaIDsel %>" <% End If %> />
          </div>
          <div class="col-auto p-1"><% 
            If CategoriaCOD<>"0" OR VariantiID>0 Then 
              strLinkVedi = "/easyStore/index.asp?"
              If CategoriaCOD<>"0" Then strLinkVedi = strLinkVedi & "CategoriaCOD=" & CategoriaCOD & "&"
              If VariantiID>0 Then strLinkVedi = strLinkVedi & "VariantiID=" & VariantiID
            %>
            
            <% End If 'CategoriaCOD %>
            <label class="form-label form-label-sm" for="CategoriaCOD"><i class="bi bi-diagram-3"></i> <%= EtiCategorie %> </label><a class="text-dinfonger ms-1" href="<%= strLinkVedi %>" target="_blank" title="Vedi al pubblico" data-bs-toggle="tooltip"><i class="bi bi-arrow-up-right-square-fill"></i></a>
            <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
            <% If TipoUtente=100 Then %>
            <div id="searchHelp" class="form-text">Configurazione: <strong><%= strConfCategorieStore %></strong></div>
            <% End If %>
            
            <% If opzRaggruppaSchede=True Then %>
            <div class="col-auto p-1 mb-1">
              <label class="form-label form-label-sm" for="SchedaParent">Raggruppa</label>
              <select name="SchedaParent" class="form-select form-select-sm" <%= strSelect_onChange %>>
                <option value="0" <%= selected(SchedaParent,0) %>>Tutte le proposte</option>
                <option value="1" <%= selected(SchedaParent,1) %>>Solo scheda principale</option>
                <option value="2" <%= selected(SchedaParent,2) %>>Solo subordinate</option>
              </select>
            </div>
            <% End If %>
            
          </div>
          <% If opzVarianti=True Then %>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm" for="VariantiID"><i class="bi bi-tag"></i> <%= EtiVariante %></label>
            <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></div>
          <% End If %>
          <div class="col-auto p-1 mb-1">
            <% If SchCodVedi=True OR ProdCodVedi=True Then %>
            <label class="form-label form-label-sm" for="SchCod">SKU</label>
            <input name="SchCod" type="text" class="form-control form-control-sm" id="schCod" value="<%= schCod%>" size="6" />
            <% End If %>
          </div>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm" for="SchNome"><%= etiScheda %></label>
            <input type="text" class="form-control form-control-sm" name="SchNome" size="16" value="<%= SchNome %>" />
          </div>
          <% If StoreOpzMappa=True Then %>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm" for="">Località</label>
            <!--#include virtual="/easyStore/menu/ZoneListAdmin.asp"--></div>
          <% End If %>
          <div class="col-auto p-1 mb-1">
            <label class="form-label form-label-sm" for="visibilita">Status</label>
            <select class="form-select form-select-sm" name="visibilita"  <%= strSelect_onChange %>>
              <option value="" <%= selected("", visibilita)%>><%= lscegli %></option>
              <% If Evid1Max>0 Then %>
              <option value="evid1" <%= selected("evid1", visibilita)%>><%=etiStoreEvid1%></option>
              <% End If %>
              <% If Evid2Max>0 Then %>
              <option value="evid2" <%= selected("evid2", visibilita)%>><%= etiStoreEvid2 %></option>
              <% End If %>
              <% If Evid3Max>0 Then %>
              <option value="evid3" <%= selected("evid3", visibilita)%>><%= etiStoreEvid3 %></option>
              <% End If %>
              <% If opzProdGiacenza = True Then %>
              <option value="sottoscorta" <%= selected("sottoscorta", visibilita)%>>Sottoscorta</option>
              <option value="giacenza0" <%= selected("giacenza0", visibilita)%>>Giacenza = 0</option>
              <% End If %>
              <% If cnfStoreSlideMax>0 Then %>
              <option value="SlideFlash" <%= selected("SlideFlash", visibilita)%>><%= etiStoreSlide %></option>
              <% End If %>
              <option value="visibile" <%= selected("visibile", visibilita)%>>Visibili online</option>
              <option value="nonvisibile" <%= selected("nonvisibile", visibilita)%>>Non visibili online</option>
              <% If CnfStoreTipo=0  Then 'catalogo prodotto %>
              <option value="priceYes" <%= selected("priceYes", visibilita)%>>Con prezzi</option>
              <option value="priceNo" <%= selected("priceNo", visibilita)%>>Senza prezzi</option>
              <option value="sconto" <%= selected("sconto", visibilita)%>>Prezzo scontato</option>
              <% If cnfStoreTipo = 0 Then %>
              <option value="detailsNo" <%= selected("detailsNo", visibilita)%>>Senza righe dettaglio</option>
              <% End If %>
              <% If SchDataVedi=True Then %>
              <option value="offertetemp" <%= selected("offertetemp", visibilita)%>>Offerte temporizzate</option>
              <% End If 'SchDataVedi %>
              <% End If 'CnfStoreTipo %>
              <option value="attachYes" <%= selected("attachYes", visibilita)%>>Con allegati</option>
              <option value="attachNo" <%= selected("attachNo", visibilita)%>>Senza allegati</option>
              <% If cnfStoreFeedRss=True Then %>
              <option value="FeedRSS" <%= selected("FeedRSS", visibilita)%>>FeedRSS</option>
              <% End If %>
              <% If eSUtenteSchedeRis > 0 Then %>
              <option value="riservato" <%= selected("riservato", visibilita)%>>Schede Riservate</option>
              <% End If %>
              <option value="daclassificare" <%= selected("daclassificare", visibilita)%>>Da classificare</option>
              <% If ModMultiLingua = True Then %>
              <option value="noinglese" <%= selected("noinglese", visibilita)%>>Inglese da compilare</option>
              <% End If %>
            </select>
          </div>
          <div class="col-auto p-1 mb-1 ms-5">
            <input name="bolCerca" type="hidden" id="bolCerca" value="1" />
            <br>
            <button type="button" class="btn btn-secondary" onClick="clearForm(this.form);goToURL('parent','<%= ThisPage %>?reset=1');return false;"><i class="bi bi-recycle"></i> Reset</button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button class="btn btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>
                <div id="searchHelp" class="form-text">Azzera i filtri prima di effettuare una nuova ricerca</div>

          </div>
          </div><!--//row-->
      </form>
    </div><!--//collapse--> 
  </div>
</div>
<!--card-->
