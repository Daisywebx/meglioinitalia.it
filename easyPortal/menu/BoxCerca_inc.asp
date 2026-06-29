<div class="dxpcerca-cont"> 
  <!-- TAB NAV-->
  <ul class="nav nav-tabs" role="tablist">
    <li class="nav-item"><a class="nav-link active" href="#tab-cercacategorie" aria-controls="<%= etiCategorie %>" role="tab" data-toggle="tab"><%= etiCategorie %></a></li>
    <li class="nav-item"><a class="nav-link" href="#tab-cercaregioni" aria-controls="<%= etiRegioni %>" role="tab" data-toggle="tab"><%= etiRegioni %></a></li>
  </ul>
  
  <!-- TAB CONT-->
  <div class="tab-content mb-3">
    <div role="tabpanel" class="tab-pane active" id="tab-cercacategorie">
      <form action="/easyPortal/index.asp" method="post" name="frmCercaAdv" class="form-default" id="frmCercaAdv">
        <%
strSelect_onChange = " onChange=""document.frmCercaAdv.submit()"""
%>
        <div class="row">
          <div class="col-md-5"><%= SelectCheckBoxCategoria("CategoriaCOD", 3, True) %></div>
          <div class="col-md-5">
            <input <%= strSelect_onChange %> name="keywords" class="form-control" type="text" placeholder="nome o parola chiave" >
          </div>
          <div class="col-md-2">
            <input name="bolcerca" type="hidden" value="1">
            <button class="btn btn-warning" type="submit"><%= btnsubmit %></button>
          </div>
        </div>
      </form>
    </div>
    <div role="tabpanel" class="tab-pane" id="tab-cercaregioni">
      <form action="/easyPortal/index.asp" method="post" id="frmCercaAdv2" name="frmCercaAdv2" class="form-default">
        <%
        CreaRegioniAttiveArr()
        strSelect_onChange = " onChange=""document.frmCercaAdv2.submit()"""
        %>
        <div class="row">
          <div class="col-md-5">
            <select name="regione"  class="form-control" <%= strSelect_onChange %>>
              <option value="0">Scegli una regione</option>
              <% For i=0 to totRegioni %>
              <option value="<%= arrRegioni(2,i) %>"><%= arrRegioni(2,i) %></option>
              <% Next %>
            </select>
          </div>
          <div class="col-md-5">
            <input <%= strSelect_onChange %> name="keywords" class="form-control" type="text" placeholder="nome o parola chiave" >
          </div>
          <div class="col-md-2">
            <input name="bolcerca" type="hidden" value="1">
            <button class="btn btn-warning" type="submit"><%= btnsubmit %></button>
          </div>
        </div>
      </form>
    </div>
  </div>
  <!--tab-content--> 
  
</div>
<!--//dxpcerca-cont--> 
