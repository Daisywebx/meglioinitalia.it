<div class="h_title2"><a data-bs-toggle="collapse" data-bs-target="#CercaSEO"><i class="fas fa-lg fa-search-plus" aria-hidden="true"></i> &nbsp;&nbsp;&nbsp;&nbsp; <%= lCerca %></a></div>
<div id="CercaSEO" class="collapse <% If RilevaMobile()=False Then %> in<% End If %>">
  <form action="<%= ThisPage %>" method="post" name="FrmCerca" target="_self" id="FrmCerca">
    <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
    <div class="card-body bg-success mb-3">
      <div class="row flex-container">
        <div class="col-auto p-3 mb-2">
          <div class="piccolo">Preset</div>
          <select <%= strSelect_onChange %> name="PresetID" class="form-control">
            <option value="-1" <%= selected("-1",PresetID) %>>-</option>
            <option value="0" <%= selected("0",PresetID) %>>Default</option>
            <% For i_preset=0 to totPreset %>
            <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
            <% Next %>
          </select>
        </div>
        <% If ModMultiLingua=True Then %>
        <div class="col-auto p-3 mb-2">
          <div class="piccolo"><%= etiLang %></div>
          <select <%= strSelect_onChange %> name="IncipitLang" class="form-control">
           <option value="0" <%= selected(IncipitLang,0) %>>-</option>
            <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
            <option value="<%= lang_i %>" <%= selected(IncipitLang,lang_i) %>><%= ltxt(lang_i) %></option>
            <%
         End If 
      Next
%>
          </select>
        </div>
        <% End If %>
        <div class="col-auto p-3 mb-2"><br>
          <input name="bolCerca" type="hidden" value="1" />
          <button type="button" class="btn btn-sm btn-light" onClick="clearForm(this.form);return false;"><span class="fas fa-retweet"></span>&nbsp;&nbsp;Reset</button>
          &nbsp;&nbsp;&nbsp;&nbsp;
          <button class="btn btn-sm btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>
        </div>
      </div>
    </div>
    <!--//card-->
  </form>
</div>
<!--//collapse--> 
