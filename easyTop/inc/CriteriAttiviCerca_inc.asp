<div class="h_title2"><a data-bs-toggle="collapse" data-bs-target="#CercaNews"><i class="fas fa-lg fa-search-plus" aria-hidden="true"></i> &nbsp;&nbsp;&nbsp;&nbsp; <%= lCerca %></a></div>
<div id="CercaNews" class="collapse <% If RilevaMobile()=False Then %> show<% End If %> mb-3">
  <form action="<%= ThisPage %>" method="get" name="FrmCerca" id="FrmCerca">
    <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
    <div id="TblCerca" class="card">
      <div class="card-body">
        <div class="row flex-container">
          <% If ModLingue>1 Then %>
          <div class="col-auto p-3 mb-2">
            <label for="ActiveLang"><%= EtiLang %></label><br>
            <select name="ActiveLang" class="form-select float-start" <%= strSelect_onChange %> style="width:auto; float:left;">
              <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
              <option value="<%= lang_i %>" <%= selected(ActiveLang,lang_i) %>><%= ltxt(lang_i) %></option>
              <%
         End If 
      Next
%>
            </select>
            <img src="/easyAdmin/common/lang/flag_<%= l(ActiveLang) %>.gif" alt="<%= ltxt(ActiveLang) %>" class="float-start;" style="margin:0 0 0 10px;"> </div>
          <% End If 'ModLingue %>
          <div class="col-auto p-3 mb-2">
            <label for="statusKeywords">Status</label>
            <select name="statusKeywords" <%= strSelect_onChange %> class="form-select">
              <option value="0" <%= selected(statusKeywords, 0) %>><%= lScegli %></option>
              <option value="1" <%= selected(statusKeywords, 1) %>>Prive di <%= etiSEO1 %></option>
              <option value="2" <%= selected(statusKeywords, 2) %>>Complete di <%= etiSEO1 %></option>
            </select>
          </div>
          <div class="col-auto p-3 mb-2">
            <% If MostraModulo=99 Then 'Immagini  
            %>
            <label for="ModuloFoto">Modulo</label>
            <select class="form-select" name="ModuloFoto" <%= strSelect_onChange %> >
              <option value="1" <%= selected (ModuloFoto,1) %>><%= arrModuloNome(1) %></option>
              <% If ModStore = True Then %>
              <option value="2" <%= selected (ModuloFoto,2) %>><%= arrModuloNome(2) %></option>
              <% End If %>
              <% If ModPortale = True Then %>
              <option value="3" <%= selected (ModuloFoto,3) %>><%= arrModuloNome(3) %></option>
              <% End If %>
              <% If modEvents=True Then %>
              <option value="6" <%= selected (ModuloFoto,6) %>><%= arrModuloNome(6) %></option>
              <% End If %>
            </select>
            <% Else %>
            <label for="categoriaCOD"> <%= EtiCategorie %></label>
            <% if err then Response.Write("35___" & err.description) %>
            <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>

            <% End If 'MostraModulo=99 %>
          </div>

          <% If cnfStoreCollezioni = True AND TipoUtente=999 Then %>
          
          <div class="col-auto p-3 mb-2">
            <label for="SchCollezione"><%= etiCollezioni %></label>
          
            <select class="form-select" name="SchCollezione" <%= strSelect_onChange %>>
                <option value="0"><%= lScegli %></option>
                <% For y=0 to ubound(arrCollection,2) %>
                  <option value="<%= arrCollection(0,y) %>" <%= selected(SchCollezione, arrCollection(0,y)) %>><%= arrCollection(1,y) %></option>
                <% Next %>
            </select>
          </div>
          
          <% End If %>

          <div class="col-auto p-3 mb-2">
            <label for="strCerca">Verifica se hai inserito:</label>
            <input class="form-control" name="strCerca" type="text" id="strCerca" tabindex="1" value="<%= strCerca %>" size="30" />
            <% If strCerca<>"" Then %>
            <p class="info"><a href="https://www.google.it/#hl=it&amp;output=search&amp;q=<%= Server.UrlEncode(strCerca) %>" target="_blank"><i class="fab fa-2x fa-google" aria-hidden="true"></i> &nbsp;<strong class="text-info"><%= EtiVerificaGoogle %></strong></a><br />
              &nbsp; </p>
            <% End If %>
          </div>
          <div class="col-auto p-3 mb-2">
            <label><%= etiVisibilita %> al pubblico</label>
            <label>
              <input type="radio" name="visibilita" value="2" <%= checked(visibilita,2) %> id="visibilita_2">
              Tutti i risultati</label>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <label>
              <input name="visibilita" type="radio" id="visibilita_1" value="1" <%= checked(visibilita,1) %>>
              Solo visibili</label>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <label>
              <input type="radio" name="visibilita" value="0" <%= checked(visibilita,0) %> id="visibilita_0">
              Solo invisibili </label>
          </div>
          <div class="col-auto p-3 mb-2 text-right">&nbsp;<br>
            <input name="mod" type="hidden" value="<%= MostraModulo %>" />
            <input name="bolCerca" type="hidden" value="1" />
            <button type="button" class="btn btn-sm btn-light" onClick="clearForm(this.form);return false;"><span class="fas fa-retweet"></span>&nbsp;&nbsp;Reset</button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button class="btn btn-sm btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>
          </div>
        </div>
        <!--//row--></div>
    </div>
  </form>
</div>
<!--//collapse-->