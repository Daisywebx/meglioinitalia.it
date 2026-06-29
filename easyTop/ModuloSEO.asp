<!--

Modifiche:

Ultima modifica: 24/07/2024
Effettuata da: Davide

-->

<% If ModGoogle=True Then %>

<tr>
  <td class="text-center" colspan="5">
    <button id="btnAddSEO-<%= i %>" onclick="getAllValues(<%= i %>)" class="btn btn-success" type="button" style="margin-top:10px;"><%= etiCrea %> &nbsp;SEO</button>
  </td>
</tr>

<tr>
  <th ><% RowCounter rowcount, i %></th>
  <th><%= etiSEO1%>
  <br>
    <button id="btnAddSEO1-<%= i %>" onclick="getValues('<%'= Keywords(i) %>', '<%= etiSEO1 %>', <%= i %>, 'Keywords')" class="btn btn-danger" type="button" style="margin-top:10px;" title="Rigenera Title" ><i class="bi bi-arrow-repeat bi-lg"></i>&nbsp;&nbsp;<%= etiSEO1 %></button> 
  </th>

  <td width="25%" id="TitleContainer">

    <div class="input-group mb-3 titleInput<%= i %>" style="margin-bottom: 10px" id="Keywords1_Div<%= i %>">
      <input type="text" name="Keywords<%= i %>" cols="50" rows="2" id="Keywords1_<%= i %>" class="form-control text-danger" required>
    </div>
    <table>
      <tbody id="tbody-sortable1_lang<%= i %>" class="ui-sortable">
        <!-- Campi input Title -->
        <% For y=2 to 4 %>
        <tr class="ui-sortable-handle">
        <td class="input-group mb-1 titleInput<%= i %>" style="margin-bottom: 10px" id="Keywords<%= y %>_Div<%= i %>" ondrop="drop(event, <%= i %>)" ondragover="allowDrop(event)">
          <i class="bi bi-arrow-down-up p-2" style="cursor: grab"></i>
          <button class="btn btn-outline-secondary" type="button" id="button-addon2" onclick="getValues('<%'= Keywords(i) %>', '<%= etiSEO1 %>', <%= i %>, 'Keywords', '<%= y %>')"><i class="bi bi-arrow-repeat updateKeyBtn"></i></button>
          <input type="text" name="Keywords<%= i %>" cols="50" id="Keywords<%= y %>_<%= i %>" class="form-control snippet-titolo">
          <button class="btn btn-outline-danger" type="button" id="button-addon2" onclick='removeValue(<%= i %>, "Keywords", "<%= y %>")'><i class="bi bi-trash deleteKeyBtn"></i></button>
        </td>
        </tr>

        <% Next %>
        <% 'CheckLunghezzaTesto "Keywords"& i, 150 %>
      </tbody>
    </table>
  </td>

  <td rowspan="5">
    <!--  Select Preset -->

    <div class="dropdown">
      <input class="form-control mr-sm-2" type="text" name="cerca_<%= i %>" placeholder="Cerca il tuo Archivio SEO..." aria-label="cerca" id="cerca_<%= i %>" onkeyup="liveSearchList('cerca_<%= i %>', <%= i %>)">
      <ul id="SEOpreset_<%= i %>" style="width: 100%; max-height: 49vh; overflow-x: hidden; padding: 0; margin-top: 10px" class="dropdown-menu" aria-labelledby="dropdownMenuButton1" name="preset" id="listaLiveDropdown"></ul>
    </div>
    <!-- Lista criteri dai quali scegliere -->
    <div id="listCriteriSwap_<%= i %>" style="overflow-y: scroll; max-height: 300px">
    <!--  <table class="table" id="tabellaCriteri" style="max-height: 70vh; overflow: auto; width: 100%;">
        <thead style="width: 100% !important; display: table">Lista Criteri</thead>
        <tbody id="tbodyCriteri" style="display: block"></tbody>
      </table>
    -->
    </div>
  </td>
    <td width="30%" rowspan="2">
  <div class="text-center small">Simulazione dello <strong>snippet</strong></div>
  
  <br>
  <div class="border p-4 mx-3 border-dark" >
    <div><strong><%= cdsn %></strong></div>
    <div class="snippet-link" id="snippetLink_<%= i %>"><%= scrivipaginacanonical(1,lang) %></div>
    <div class="snippet-titolo"><p id="snippetTitle_<%= i %>"></p></div>
    <div class="snippet-testo"><p id="snippetDescr_<%= i %>"></p></div>
  </div>  
  <div class="text-center small"><button id="refreshSnippet" onclick="buildSnippet(<%= i %>)" class="btn btn-primary" type="button" style="margin-top:10px;" title="Aggiorna Snippet"><i class="bi bi-arrow-repeat bi-lg"></i>&nbsp;&nbsp;Snippet</button></div>


  </td>

  <!--
  <td nowrap="nowrap" >
    <% If tokenSEO<>"" Then %>
    <p id="SEOesito1_Keywords<%= i %>" class="bg-warning bg-opacity-25"></p>
    <% End If %>
  </td>
  -->
  <!--
  <td width="300" class="hidden-xs">
    <% If langPred=1 Then %>
    Questo testo compare nella <strong>prima riga dello snippet</strong>.<br>
    Usa sempre<strong> criteri suggeriti da Google</strong> !
    <% Else %>
    This criteria will be shown in the <strong>first line of the snippet</strong>.<br>
    Always use criteria <strong>as seen in Google </strong>!
    <% End If %>
  </td>
  -->
</tr>
<% End If 'ModGoogle=True%>
<tr>
  <th ><% RowCounter rowcount, i %></th>
  <th ><%= etiSEO2 %>
    <br>
    <button id="btnAddSEO2-<%= i %>" onclick="getValues('<%'= MetaDescr(i) %>', '<%= etiSEO2 %>', <%= i %>,'MetaDescr')" class="btn btn-warning" type="button" title="Rigenera Title" ><i class="bi bi-arrow-repeat bi-lg"></i>&nbsp;&nbsp;<%= etiSEO2 %></button> 
  </th>

  <!-- Campi input Description -->
  <td>
  
      <!-- Incipit -->
    <div class="input-group mb-3 descrInput<%= i %>" style="margin-bottom: 10px" id="MetaDescr99_Div<%= i %>">
      <button class="btn btn-outline-secondary" type="button" id="button-addon2" onclick="getValues('<%'= MetaDescr(i) %>', '<%= etiSEO2 %>', <%= i %>, 'MetaDescr', '99')"><i class="bi bi-arrow-repeat updateKeyBtn"></i></button>
      <input type="text" name="MetaDescr<%= i %>" cols="50" rows="2" id="MetaDescr99_<%= i %>" class="form-control text-danger">
      <button class="btn btn-outline-danger" type="button" id="button-addon2" onclick='removeValue(<%= i %>, "MetaDescr", 99)'><i class="bi bi-trash deleteKeyBtn"></i></button>
    </div>

    <table>
      <tbody id="tbody-sortable2_lang<%= i %>" class="ui-sortable">
        <!-- Campi Description dopo l'incipit -->
        <% For y=1 to 6 %>
        <tr class="ui-sortable-handle">
        <td class="input-group mb-1 descrInput<%= i %>" style="margin-bottom: 10px" id="MetaDescr<%= y %>_Div<%= i %>" ondrop="drop(event, <%= i %>)" ondragover="allowDrop(event)">
          <i class="bi bi-arrow-down-up p-2" style="cursor: grab"></i>
          <button class="btn btn-outline-secondary" type="button" id="button-addon2" onclick="getValues('<%'= MetaDescr(i) %>', '<%= etiSEO2 %>', <%= i %>, 'MetaDescr', '<%= y %>')"><i class="bi bi-arrow-repeat updateKeyBtn"></i></button>
          <input type="text" name="MetaDescr<%= i %>" cols="50" id="MetaDescr<%= y %>_<%= i %>" class="form-control">
          <button class="btn btn-outline-danger" type="button" id="button-addon2" onclick='removeValue(<%= i %>, "MetaDescr", "<%= y %>")'><i class="bi bi-trash deleteKeyBtn"></i></button>
        </td>
        </tr>
        <% Next %>
        <%' CheckLunghezzaTesto "MetaDescr"& i, 250 %>
      </tbody>
    </table>
  </td>
</tr>

