<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 
ModuloID = 3 

ConnectionApri()
ModuloConfigura(ModuloID)
TitoloPagina = EtiAvanzate
%>
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->

      <div id="tabs">
      <ul class="nav nav-tabs">
        <li class="nav-item"> <a class="nav-link active" href="#tabs-1" data-bs-toggle="tab" data-bs-target="#tabs-1" role="tab" aria-controls="tabs-1"><%= etiAvanzate %></a> </li>
        <li class="nav-item"> <a class="nav-link link-dark" href="#tabs-2" data-bs-toggle="tab" data-bs-target="#tabs-2" role="tab" aria-controls="tabs-2"><%= etiManutenzione %></a> </li>
      </ul>
      
      <div class="tab-content mb-3">
        <div role="tabpanel" class="tab-pane active" id="tabs-1">
          
        <div class="boxmoduli shadow boxportal  mb-5">
          <div class="row">
            <div class="col-sm-4">
              <h5>easyPORTAL</h5>
              <p>
                <strong>Portale</strong><br />
                Gestione del Portale
              </p>
            </div>
            <div class="col-sm-4"></div>
            <div class="col-sm-4">
              <div class="boxico">
                <div class="boxicotit"><span>easy</span>Portal</div>
                <div class="boxicon">
                  <i class="fa fa-globe fa-3x" aria-hidden="true"></i>
                </div>
              </div>
            </div>
          </div>
        </div>

          <div class="row">
            <div class="col-sm-4">
              <h5>Configurazione generale</h5>
              <ul class="elenco">
                <li><a href="/easyAdmin/categorie/SettoreMod.asp?ModuloID=<%= ModuloID %>"><%= EtiSettori %> e <%= EtiCategorie %></a></li>
              </ul>
            </div>
            <div class="col-sm-4">
              <h5>Manutenzione</h5>
              <ul class="elenco">
                <li><a href="/easyAdmin/categorie/CategoriaSpostaTutti.asp?ModuloID=<%= ModuloID %>">Sposta di <b>Settore/Categoria</b></a></li>
              </ul>
            </div>
            <div class="col-sm-4">
              <h5>Cerca</h5>
              <form action="/easyPortal/ePElenco.asp" method="post" name="cerca_ID" id="cerca_ID">
                <label>PortaleID:</label>
                <input name="PortaleID" type="text" id="AnagraficaID" size="6" />
                <br />
                <label> Azienda:</label>
                <input type="text" name="POazienda" size="16" />
                <button type="submit" class="btn btn-primary"><%= Lcerca %></button>
                </li>
                </ul>
              </form>
            </div>
          </div>
          <!--//row--> 
          
        </div>
        <!-- //tabs-1-->
      <div role="tabpanel" class="tab-pane" id="tabs-2">   
        <h5>Strumenti di marketing</h5>
        <ul class="elenco">
          <li><a href="/easyPortal/ContaClick/CampagneElenco.asp">ContaClick</a></li>
          <li><a href="/easyPortal/ContaClick/Aggiungi.asp">Aggiungi una campagna</a><br/>
            <span class="piccolo">Inserisci un nuovo link da monitorare</span> <br/>
          </li>
        </ul>
      </div>
      <!-- //tabs-2--> 
  </div>
      <!-- //tabs--> 
</div>
<!-- //tabs--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->
