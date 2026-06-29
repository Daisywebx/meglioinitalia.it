<%
'Response.Write(msgErrore & "<br>")
'Response.Write(TipoUtente & "<br>")
'Response.Write(PortaleID & "---<br>")
If TipoUtente=30 Then
'If request.cookies("AggiornaHit")<>"1" Then
  Set rs = Server.CreateObject("ADODB.Recordset")
  '*** Calcola visualizzazioni prodotto
  SQL = "SELECT sum(`Hit` + `HitMobile`) AS POTotalHit FROM `catschede`"
  If PortaleID>0 Then
  	SQL = SQL & " WHERE PortaleID=" & PortaleID
  Else
   	SQL = SQL & " WHERE AnagraficaID=" & IDUtente
  End If
'  Response.Write(SQL)
'  Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  If Not rs.EOF Then
	  POTotalHit = rs("POTotalHit")
	  Response.cookies("AggiornaHit") = "1"
  End If
  rs.close
  Set rs = Nothing
  
  If FixNumInt(POTotalHit,0)>0 Then 
	SQL = "UPDATE portale SET POHit=" & POTotalHit & " WHERE PortaleID=" & PortaleID
	Connection.Execute SQL
  End If
End If


If POTipo=1 Then ' TipoUtente Prova
Dim ggProva

  If POPeriodoProva="1" AND POPeriodoProvaInizio<>"" Then 
	ggProva = DATEDIFF("D", POPeriodoProvaInizio, Date())<GiorniProva
	If ggProva<0 Then ggProva = 0
  Else
	ggProva = GiorniProva
  End If 
End If 
%>

<!--intestazione-->

<div class="row grande clearcont" style="margin-bottom:50px">
  <div class="col-sm-6 clearcont">
    <p>
    <div class="pull-left" style="margin:0 20px 20px 20px">
      <div class="socialmediaicons round account-user"><i class="fa fa-lg fa-user" aria-hidden="true"></i></div>
    </div>
    Ciao <%= NomeUtente %>! <br>
    Da quando ti sei iscritto hai ricevuto <br><strong><%= POTotalHit %>&nbsp;visualizzazioni prodotto</strong> e <strong><%= POContattiCounter %>&nbsp;
    <% If POContattiCounter=1 Then %>
    richiesta
    <% Else %>
    richieste
    <% End If %>
    di contatto</strong>!
    </p>
  </div>
  <div class="col-sm-6 clearcont">
    <p>
    <div class="pull-left" style="margin:0 20px 20px 20px">
      <div class="socialmediaicons round account-portal"><i class="fa fa-lg fa-star" aria-hidden="true"></i></div>
    </div>
    <p class="vetrina-basic">ABBONAMENTO: VETRINA BASIC</p>
    <!-- <br>
    <i class="fa fa-long-arrow-right" aria-hidden="true"></i>&nbsp;&nbsp; Aumenta le vendite ! Passa a <a href="#" data-toggle="modal" <% If POTipo = 3 Then %>data-target="#ModalRinnovo"<% Else %>data-target="#ModalAbbonamento"<% End If %>></a>vetrina plus !</a>-->
    </p>
  </div>
</div>
<!--//intestazione-->
<div class="row flex-container">
  <div class="col-md-4 col-sm-6 margin-bottom-20">
    <div class="card">
      <% If PortaleID=0 Then %>
      <div class="card-title"><a href="#" data-toggle="modal" data-target="#ModalIscrizioneIncompleta">Aggiungi un prodotto</a> </div>
      <a href="#" data-toggle="modal" data-target="#ModalIscrizioneIncompleta">
      <div class="card-ico"><i class="fa fa-camera-retro fa-3x" aria-hidden="true"></i></div>
      </a>
      <% Else %>
      <div class="card-title"><a href="/easyPortal/CatalogoMod.asp">Aggiungi un prodotto</a> </div>
      <a href="/easyPortal/CatalogoMod.asp">
      <div class="card-ico"><i class="fa fa-camera-retro fa-3x" aria-hidden="true"></i></div>
      </a>
      <% End If %>
    </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6 margin-bottom-20">
    <div class="card">
      <% '/easyPortal/AccountEvidenza.asp?ID=<%= PortaleID %>
      <div class="card-title"><a href="/easyPages/Page.asp?pageid=37">Metti in evidenza un prodotto</a> </div>
      <a href="/easyPages/Page.asp?pageid=37">
      <div class="card-ico"><i class="fa fa-mobile fa-3x" aria-hidden="true"></i></div>
      </a> </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6 margin-bottom-20">
    <div class="card">
      <div class="card-title"><a href="/easyPages/Page.asp?pageid=36">Metti in evidenza il vetrina</a> </div>
      <a href="/easyPages/Page.asp?pageid=36">
      <div class="card-ico"><i class="fa fa-id-badge fa-3x" aria-hidden="true"></i></div>
      </a> </div>
  </div>
  <!--//col-->
  <% If TipoUtente=999 Then %>
  <div class="col-md-4 col-sm-6 col-xs-6">
    <div class="card">
      <div class="card-title"><a href="#?ID=<%= PortaleID %>">Editor Foto Prodotti</a> </div>
      <a href="#?ID=<%= PortaleID %>">
      <div class="card-ico"><i class="fa fa-file-image-o fa-3x" aria-hidden="true"></i></div>
      </a> </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6 col-xs-6">
    <div class="card">
      <div class="card-title"><a href="#?ID=<%= PortaleID %>">Crea brand aziendale</a> </div>
      <a href="#?ID=<%= PortaleID %>">
      <div class="card-ico"><i class="fa fa-bar-chart fa-3x" aria-hidden="true"></i></div>
      </a> </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6 col-xs-6">
    <div class="card">
      <% 'If POTipo>1 Then %>
      <div class="card-title"><a href="/easyPortal/AccountCrediti.asp?ID=<%= PortaleID %>">Acquista crediti</a> </div>
      <a href="/easyPortal/AccountCrediti.asp?ID=<%= PortaleID %>">
      <div class="card-ico"><i class="fa fa-diamond  fa-3x" aria-hidden="true"></i></div>
      </a> </div>
    <% 'End If %>
  </div>
  <!--//col-->
  <% End If 'TipoUtente=999 %>
</div>
<!--//row-->

<hr>
<h2>Pannello di controllo</h2>
<div class="row flex-container" style="margin-bottom:50px">
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="/easyPortal/AccountAnagrafica.asp">
      <div class="card-title">I miei dati</div>
      </a> </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="/easyPortal/AccountDove.asp">
      <div class="card-title">Geolocalizzazione </div>
      </a> </div>
  </div>
  <!--//col-->
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="/easyPortal/AccountAzienda.asp">
      <div class="card-title"><%= etiPortaleAzienda %></div>
      </a> </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico">
      <% If PortaleID=0 Then %>
      <div class="card-title"><a href="#" data-toggle="modal" data-target="#ModalIscrizioneIncompleta">Catalogo Prodotti</a></div>
      <% Else %>
      <a href="/easyPortal/AccountCatalogo.asp">
      <div class="card-title">Catalogo Prodotti</div>
      </a>
      <% End If %>
    </div>
  </div>
  <!--//col-->
  <% If TipoUtente=999 Then %>
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="#">
      <div class="card-title">Ricezione dati da Amministrazione</div>
      </a> </div>
  </div>
  <!--//col-->
  <% End If 'TipoUtente=999%>
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="/contatti">
      <div class="card-title">Contattaci</div>
      </a> </div>
  </div>
  <!--//col-->
  <% If TipoUtente=999 Then %>
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="#">
      <div class="card-title">Distruggi la concorrenza</div>
      </a> </div>
  </div>
  <!--//col-->
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="#">
      <div class="card-title">Post pubblicitario Facebook</div>
      </a> </div>
  </div>
  <!--//col-->
  
  <div class="col-md-4 col-sm-6">
    <div class="card card-noico"><a href="#">
      <div class="card-title">Esperto in Marketing</div>
      </a> </div>
  </div>
  <!--//col-->
  <% End If 'TipoUtente=999 %>
</div>
<!--//row--> 
<!-- Modal -->
<div class="modal fade right" id="ModalAbbonamento" tabindex="-1" role="dialog" aria-labelledby="ModalAbbonamento" aria-hidden="true">
  <div class="modal-dialog modal-lg modal-full-height modal-right" role="document">
    <div class="modal-content">
      <div class="modal-header">
        <h2 class="modal-title text-center">Passa a Vetrina PLUS
          <div class="pull-right">
            <button type="button" class="close" data-dismiss="modal" aria-label="Close"> <span aria-hidden="true">&times;</span> </button>
          </div>
        </h2>
      </div>
      <div class="modal-body text-center">Aumenta le vendite ! Passa a vetrina plus !</div>
      <div class="modal-footer text-center">
        <form action="/easyCommerce/CheckoutAcconto.asp" method="post">
          <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
          <input id="POTipo" name="POTipo" type="hidden" value="<%= POTipo %>">
          <button type="submit" class="btn btn-lg btn-warning"><i class="fa fa-paypal" aria-hidden="true"></i> &nbsp;&nbsp;Paga adesso con PayPal</button>
        </form>
      </div>
    </div>
  </div>
</div>
<!-- Modal --> 
<!-- Iscrizione non completa -->
<div class="modal fade right" id="ModalIscrizioneIncompleta" tabindex="-1" role="dialog" aria-labelledby="ModalIscrizioneIncompleta" aria-hidden="true">
  <div class="modal-dialog modal-lg modal-full-height modal-right" role="document">
    <div class="modal-content">
      <div class="modal-header">
        <h2 class="modal-title text-center">Dati non completi
          <div class="pull-right">
            <button type="button" class="close" data-dismiss="modal" aria-label="Close"> <span aria-hidden="true">&times;</span> </button>
          </div>
        </h2>
      </div>
      <div class="modal-body text-center">Attenzione: la tua iscrizione non è ancora completa!<br>
        <br>
        Prima di inserire prodotti occorre completare i dati del tuo vetrina</div>
      <div class="modal-footer text-center">
        <button type="button" onClick="goToURL('parent','/easyPortal/AccountAzienda.asp');return false" class="btn btn-lg btn-warning">vetrina</button>
        </form>
      </div>
    </div>
  </div>
</div>
<!-- Modal --> 