<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
ModuloID = 2
MostraTopSlider = False
MostraTitoloPagina = False
MostraBreadcrumbs = False
'*** Menu laterali
If StoreSchedaMenuSx = False Then MenuSxSize = 0
If StoreSchedaMenuDx = False Then MenuDxSize = 0
ContSize = ContSize + MenuSxSize + MenuDxSize

collezione = FixNumInt(request("collezione"),0)
%>
<!--#include virtual="/easyStore/inc/SchedaDati_inc.asp"-->
<% 
'*** COLONNA IMMAGINE E DESCRIZIONE
'SizeColImages = "col-md-5 col-md-push-7 col-sm-6 col-sm-push-6"
'SizeColDescr = "col-md-7 col-md-pull-5 col-sm-6 col-sm-pull-6"
SizeColImages = "col-lg-5 col-md-6"
SizeColDescr = "col-lg-7 col-md-6"
'*** ELENCO DATI E CAMPI CUSTOM
'**** dimensione etichette e campi 
'*** Definisce la dimensione di etichette e campi.
FrmColLabel = "col-lg-4 col-12"
FrmColCampo = "col-lg-8 col-12"

JSLibAttive = JSLibAttive & ", slick"
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#">
<!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= SnippetTitolo %></title>
<!-- #EndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- #BeginEditable "head" -->
<!--#include virtual="/pagine/inc/metaOG_inc.asp"-->
<script>
	<% If opzListaAcquisti=True Then %>
	  // Serie di conferme per delle azioni del carrello e della lista di riserva
	  function CartToDesideri(num)
		{
		if( confirm ("Vuoi mettere questo oggetto nella <%= etiListaAcquisti %>?") )
		  location='/easyCommerce/ListaAcquisti/ListaDesideriMod.asp?id='+num+'&conferma=1';
		}
	<% End If %> 
	  
	<% If Request("GoBackDoc")<>"" Then %>
		window.onload=function(){
		window.open('/easyUp/file/<%= Request("GoBackDoc") %>','_blank')
		}
	<% End If %>
</script>
<!-- #EndEditable -->
</head>
<!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" -->
<% 
'*** Header: Gallery 
If StoreSlideGruppiMax>1 AND conta>0 Then
	GalleryCreaSQL "FotoGruppo=2 AND FotoExtra.SchedaID=" & SchedaID, "", SchedaID	'RAND()
	MostraGalleryAlt "slidetop-cont", SchedaID, 2,""	
	
	If MostraTopSlider = False AND cnfTitolohover = True Then 
		ContaFotoxGallery SchedaID, 2
		For i=0 to totGallery
			If arrGallery(1,i)=2 AND arrGallery(0,i)>"0" Then TitoloPaginaClass = " class=""titolohover"""
		Next
	 End If
	
	
End If 
%>
<!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
        <% If conta = -1 Then %>
        <div class="alert alert-warning">
          <p><i class="icon-warning-sign icon-large"></i><%= MsgNoRecords %></p>
        </div>
        <div class="text-center">
          <button type="button" class="btn btn-primary" onClick="goToURL('parent','/easyStore/index.asp');return false"><i class="icon-reply"></i> <%= EtiStore %></button>
        </div>
        <% Else %>
        <div id="scheda-cont">
        <div class="float-end">
           <button class="btn btn-primary" onClick="goToURL('parent','<%= returnpage %>');return false"><i class="fas fa-arrow-left"></i> <%= BtnBack %></button>
              </div>
          <% 
			MostraBreadcrumbs = True
			TitoloScheda("xs")
			%>
          <div class="row">
            <!--Colonna IMMAGINI -->
            <section id="schedaimg-cont" class="<%= SizeColImages %>">
              <% If bolcerca = True AND TipoUtente=999 Then %>
              
              <% End If ' bolcerca = True %>
              <!--#include virtual="/easyStore/foto/SchedeFoto_inc.asp"--> 
              
              <!--******* MAPPA -->
              <% If StoreOpzMappa=True AND PuntoCoordinate="True" AND MostraPuntoMappa<>"link" Then %>
              <div class="mappascheda">
                <% If MostraPuntoMappa = "iframe" Then %>
                <iframe src="/easyStore/SchedaMappa_inc.asp?SchedaID=<%= SchedaID %>"  style="width:100%; height:400px;" frameborder="0"></iframe>
                <% End If 'MostraPuntoMappa = "iframe" %>
                <% If MostraPuntoMappa = "popup" Then %>
                <a data-fancybox data-type="iframe" data-src="/easyStore/SchedaMappa_inc.asp?SchedaID=<%=SchedaID%>" href="javascript:;" class="btn btn-primary btn-block "><%= LVedi %></a>
                <% End If 'MostraPuntoMappa = "popup" %>
              </div>
              <!-- mappascheda -->
              <% End If 'StoreOpzMappa=True AND PuntoCoordinate="True" %>
              <!-- *******/ MAPPA -->
            </section>
            
            <!-- Colonna DESCRIZIONE -->
            <section id="schedadescr-cont" class="<%= SizeColDescr %>">
              <% TitoloScheda("") %>
              <p class="scheda-anteprima"><%= Trim(SchAnteprima) %></p>
              <% If SchLayout=1 Then 'Tabella dettagli %>
                  <% If SchCod<>"" Then %>
                  <div class="row fullrow <%= bg %>"> <%= FncLabelMostra(etiCodice,"SchCod") %>
                    <div id="SchCod" class="campo <%= FrmColCampo %>"><%= SchCod %></div>
                  </div>
                  <% End If 'SchCodVedi=True  %>
                  <% 
                    If opzComposizione=True AND ComposizNome<>"" Then 
                    %>
                  <div class="row fullrow <%= bg %>"><%= FncLabelMostra(EtiComposiz, "composiz") %>
                    <div id="composiz" class="campo <%= FrmColCampo %>"><%= ComposizNome %></div>
                  </div>
                  <%  End If  'opzComposizione=True
                   If opzColore=1 AND Len(SchColore)>0 Then 
                    %>
                      <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiColore, "colore") %>
                        <div id="colore" class="campo <%= FrmColCampo %>"><%= Replace(SchColore,"|"," - ") %></div>
                      </div>
                      <% End If  'opzColore %>
                      <% If opzTaglie=True AND Len(SchTaglie)>0 Then  %>
                      <div class="row"><%= FncLabelMostra(LTaglie, "taglie") %>
                        <div id="taglie" class="campo <%= FrmColCampo %>"><%= replace(SchTaglie,"|",", ") %> </div>
                      </div>
                      <% End If  'opzTaglie %>



              <div class="text-center mb-5">
                <div class="animated delay2s bounce"><a class="goto" href="#fullpage-info"><i class="fas fa-angle-down fa-3x" aria-hidden="true"></i></a></div>
              </div>
              <% Else %>
              <!--#include virtual="/easyStore/inc/ProdSessionCart_inc.asp"--> 
              <!--#include virtual="/easyStore/inc/SchedaProd_inc.asp"-->
              <% End If %>
            </section>
            <!-- sezione DESCRIZIONE - fine --> 
          </div>
          <!--row--> 
          
          <!--Inizio contenuto piena pagina -->
          <section class="pagina-piena">
            <% If SchLayout=1 Then 'Tabella dettagli %>
            <!--#include virtual="/easyStore/inc/SchedeProdTable_inc.asp"-->
            <% End If %>
            <div id="fullpage-info" class="anchor"></div>
            
            <!--/////////*************** Nav tabs INIZIO ***************/////////-->
            <ul class="nav nav-tabs noprint" role="tablist">
              <% If SchDescr<>SchAnteprima AND SchDescr<>"" Then %>
              <li class="nav-item"><a class="nav-link active" href="#tab-descrizione" aria-controls="<%= etiDescr %>" role="tab" data-bs-toggle="tab"><%= etiDescr %></a></li>
              <% End If %>
              <% If opzColore>=2 AND CartellaID>0 AND CartellaID<>999 Then %>
              <li class="nav-item"><a class="nav-link" href="#tab-colori" aria-controls="<%= etiColori %>" role="tab" data-bs-toggle="tab"><%= etiColori %></a></li>
              <% End If %>
              <% If TotMedia>0 OR SchMediaTot>0 Then %>
              <li class="nav-item"><a class="nav-link<% If TotMedia=0 AND SchMediaTot=0 Then %> disabled hidden<% End If %>" href="#tab-video" aria-controls="Video" role="tab" data-bs-toggle="tab">Video</a></li>
              <% End If %>
              <% If opzAllegati>0  Then %>
              <li class="nav-item"><a class="nav-link <% If SchAllegatiTot=0 Then %> disabled hidden<% End If %>"  href="#tab-allegati" aria-controls="allegati" role="tab" data-bs-toggle="tab">Download</a></li>
              <% End If %>
              <% If opzStoreCommenti=True Then %>
              <li class="nav-item"><a class="nav-link"  href="#tab-commenti" aria-controls="commenti" role="tab" data-bs-toggle="tab"><%= etiCommenti %></a></li>
              <% End If %>
            </ul>
            
            <!-- Tab panels -->
            <div class="tab-content mb-3">
              <% If SchDescr<>"" OR SchNote<>"" Then %>
                  <div role="tabpanel" class="tab-pane active" id="tab-descrizione">
                    <% If SchDescr<>"" Then %>
                    <div class="heading hidden">
                      <h4><%= etiDescr %></h4>
                    </div>
                    <% End If 'SchDescr<>""%>
                    <% If AttivaDescrBreve = True AND len(SchDescr)>500 Then %>
                    <div id="schAnteprima" class="clearfix mb-3"><%= Trim(SchAnteprima) %>
                      <div class="text-right pt-1">
                        <button class="btn btn-primary" type="button" data-bs-toggle="collapse" data-bs-target="#collapseDescription" aria-expanded="false" aria-controls="collapseDescription"> <i class="bi bi-caret-down-square"></i>&nbsp; <%= BtnLeggiTutto %> </button>
                      </div>
                    </div>
                    <div class="collapse mb-3" id="collapseDescription">
                      <div class="card card-body"><%= SchDescr %></div>
                    </div>
                    <!--collapseDescription-->
                    <div class="only4print"><%= VarLogo %><%= SchDescr %></div>
                    <% Else 'AttivaDescrBreve = False %>
                    <%= SchDescr %>
                    <% End If 'AttivaDescrBreve%>
                    <br>
                    <% If SchNoteVedi=True AND SchNote<>"" Then %>
                    <div class="scheda-note">
                      <div class="heading">
                        <h4><%= EtiNote %></h4>
                      </div>
                      <p class="text-justify"><%= SchNote %></p>
                    </div>
                    <% End If '** Note %>
                    
                    <!-- **** barra bottoni contatti - INIZIO *****--> 
                    <!--#include virtual="/pagine/inc/UserButtons_inc.asp"--> 
                    <!-- **** barra bottoni contatti - FINE *****--> 
                    <% If TipoUtente>=Redazione Then Response.Write("<div class=""noprint float-end"">Vedi su mobile: " & strQRCode & "</div><div class=""clear""></div>") %>
                  </div>
                <% End If '** tab-descrizione %>
              
              <div role="tabpanel" class="tab-pane" id="tab-video"><!--ICONA VIDEO-->
                <div class="heading">
                  <h4>Video</h4>
                </div>
                <% MostraVideo(SchedaID) %>
                <div id="scheda-media" class="row mb-3">
                  <% For i=1 to 3 %>
                  <% If CodiceVideo(i)<>"" Then %>
                  <div class="col-sm-4">
                    <article class="box boxmedia">
                      <div class="boxico"><img src="<%= MediaIco(i) %>" class="img-fluid"><a class="fancybox-media"  data-fancybox="media-gallery" data-fancybox-group="media-gallery" title="<%= LSchUrl(i) %>" target="_blank" href="//youtu.be/<%= CodiceVideo(i) %>"><i class="fas fa-play-circle"></i></a></div>
                    </article>
                  </div>
                  <!--col-->
                  <% End If 'CodiceVideo(i)<>"" %>
                  <% Next %>
                </div>
                <!--row-->
              </div>
              <!--//tab-video-->
              
              <div role="tabpanel" class="tab-pane" id="tab-allegati">
                <% If opzAllegati>0 AND SchAllegatiTot>0 Then
				  	CreaSezioneAllegati SchedaID, 2
				  End If 'opzAllegati %>
              </div>
              <!--//tab-allegati-->
              
              <div role="tabpanel" class="tab-pane" id="tab-commenti">
                <% If opzStoreCommenti=True Then
                    Server.Execute "/easyUsers/commenti/index.asp"
                  End If 
                  %>
              </div>
              <!--//tab-commenti-->
              
              <div role="tabpanel" class="tab-pane" id="tab-colori"> 
                <!--#include virtual="/easyStore/colori/CartellaInc.asp"--> 
              </div>
              <!--//tab-colori--> 
              
            </div>
            <!--//tab-content--> 
            <!--/////////*************** Nav tabs FINE ***************/////////-->
            
            <% If bolMostraDetails=True Then 
				contariga = 0
				%>
            <article id="SchedaDetails">
              <div class="heading">
                <h4><%= etiDetails %></h4>
              </div>
              <!--#include virtual="/easyStore/custom/Cst_inc.asp"-->
              
              <% If SchPrezzoVedi=True AND SchMultiProd=False AND SchPrezzo>0 Then %>
              <div class="row"><%= FncLabelMostra(etiPrezzo, SchPrezzo) %>
                <div id="SchPrezzo" class="campo <%= FrmColCampo %> prezzo">
                  <% If SchSconto>0 Then %>
                  <span class="barrato">&#8364; <%= Euro(SchPrezzo) %></span>&nbsp;&nbsp;
                  &#8364;&nbsp;<%= Euro(SchPrezzo-(SchPrezzo*SchSconto)/100) %>
                  <% Else 'SchSconto = 0%>
                  <% If SchPrezzo<>"" Then %>
                  &#8364;&nbsp;<%= Euro(SchPrezzo) %>
                  <% End If 'SchPrezzo %>
                  <% End If 'SchSconto %>
                </div>
              </div>
              <% End If 'SchPrezzoVedi %>
              <%
			  For i=1 to 3 '''****Manca il CampoTestoML 
			  If CampoTesto(i)<>"" AND LSchTxt(i)<>""  Then %>
              <div class="row"><%= FncLabelMostra(LSchTxt(i), "CampoTesto"&i ) %>
                <div id="campotesto<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoTesto(i) %> </div>
              </div>
              <% End If 'LSchTxt(i)<>""
		  Next 
		  For i=1 to 3         
			If CampoNum(i)<>"0" AND LSchNum(i)<>"" Then 
			  If SchNumType(i)<>"hidden" Then
			  contariga = contariga + 1
			  If (contariga MOD 2)<> 0 Then ' colore righe alternate
				  bg = "bg1"
			  Else
				  bg = "bg2"
			  End If
              %>
              <div class="row <%= bg %>"><%= FncLabelMostra(LSchNum(i),"CampoNum"&i) %>
                <div id="CampoNum<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoNum(i) %> </div>
              </div>
              <% End If 'arrSchNum 
             End If 'CampoNum 
		   Next %>
              <% For i=1 to 3 %>
              <% If CampoBool(i)=bolTrue AND LSchBool(i)<>"" Then %>
              <div class="row"><%= FncLabelMostra(LSchBool(i),"CampoBool"&i) %>
                <div id="CampoBool<%= i %>" class="campo <%= FrmColCampo %>"><%= SchBolCampi(1,i) %></div>
              </div>
              <% End If 'CampoBool%>
              <% Next %>
              <% If DescrParamOpz<>"" Then %>
              <div class="row"><%= FncLabelMostra(etiCaratteristiche, "SchParam") %>
                <ul id="SchParam" class="campo <%= FrmColCampo %>">
                  <% arrDescrParamOpz = split(DescrParamOpz,",")
                    For i=0 TO UBOUND(arrDescrParamOpz) 
                        Response.Write("<li>"&arrLabel(i,ParamAttivi) & "</li>")
                    Next %>
                </ul>
              </div>
              <% End If ''DescrParamOpz%>
            </article>
            <!--// SchedaDetails -->
            <% End If 'bolMostraDetails=True %>
            <% If PageID<>"" AND PageID<>0 AND TitoloNews<>"" Then %>
            <div class="row"><%= FncLabelMostra(lVedi,"SchNewsID") %>
              <div id="SchNewsID" class="campo <%= FrmColCampo %>"><a href="/easyPages/Page.asp?pageid=<%= PageID %>" target="_blank" rel="noopener"><%= TitoloNews %></a> </div>
            </div>
            <% End If 'PageID%>
            <% If VarTesto<>"" Then 'completare con VarPageID %>
            <div class="scheda-marca bg-grigio cleascont"><%= VarTesto %></div>
            <% End If %>
          </section>
          
          <!-- SCHEDA RISERVATA -->
          <% If SchRiservato="1" AND TipoUtente=0 Then %>
          <div class="alert alert-info">
            <h3>ATTENZIONE!</h3>
            <p>Per visualizzare il prezzo dei prodotti devi essere un professionista registrato. <a href="/easyPages/Page.asp?pageid=<%= pagRegistrazione %>">Clicca qui per registrarti</a></p>
          </div>
          <% End If %>
          <!-- / SCHEDA RISERVATA -->
          <% If ModUsers=True AND opzUsersOpenRegistraz = True AND TipoUtente<eSUtentePrezzoVedi Then %>
          <% If lang=1 Then %>
          <div class="evidenza">
            <p>Registrati gratuitamente: potrai visualizzare i prezzi ed altre informazioni relative ai prodotti.</p>
          </div>
          <% Else 'lang %>
          <div class="evidenza">
            <p>Sign up free: you'll see prices an more info about products.</p>
          </div>
          <% End If 'lang 
		  
		  End If		'TipoUtente<eSUtentePrezzoVedi
		  %>
          <% If opzSchedeAccessori=True Then %>
          <!--#include virtual="/easyStore/inc/SchedaProdAccessori_inc.asp"-->
          <% End If %>
        </div>
        <!--scheda-cont-->
  <%
  If TipoUtente=999 Then 'NON FUNZIOSNZIONA!!!
    %>
    <div class="d-none d-sm-block text-center"><%= strQRCode %> Vedi su smartphone</div>
    <% 
  End If

  CartMessaggiCliente()
  If request("msg")<>"" Then 
	  Dim popupnome, popuptesto
	  popupnome = "popCartBack"
	  popuptesto = TestoMsgCliente
	  CreaPopupInfo popupnome, "warning", etiCart, popuptesto
	  strJavascriptOnInit = strJavascriptOnInit & vbcrlf & "$(""#"& popupnome &""").modal('show');"
  End If 
End If 'conta  
%>
        <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- #BeginEditable "fullwidth-bottom" -->
  <div class="container">
    <%  
	'*** AVVISO DEMO CAtalogo
	If Cdsn="aldersoft.com" Then
		JumbotronAlder()
	End If 'Cdsn="aldersoft.com" 
	%>
    <!--#include virtual="/easyStore/BoxSchedeCorr_inc.asp"--> 
    <!--#include virtual="/easyStore/BoxSchedeViste_inc.asp"--> 
    <!--#include virtual="/easyPages/BoxPagesCorr_inc.asp"--> 
  </div>
  <!--//container--> 
  <!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" --><div class="<%= cnfStileGriglia %>">
    <!--#include virtual="/pagine/inc/SocialBar_inc.asp"-->
    <% If cdsn="aldersoft.com" Then %>
    
      <h6>CREDITS</h6>
      <p><em>Tutti i marchi riportati, citati e presenti nella pagina appartengono ai legittimi proprietari; marchi di terzi, nomi di prodotti, nomi commerciali e di corporazioni sono eventualmente utilizzati a puro scopo esplicativo od illustrativo del software Aldersoft senza alcun fine di violazione dei diritti di Copyright vigenti. Se fossero presenti materialie che violino diritti vantati da terzi, non esitate a contattarci per provvedere alla loro rimozione.</em></p>
    
    <% End If %>
    <% ContaVisiteScheda() %></div>
    <!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --> 
<script src="/js/slick/slick.min.js"></script> 
<script>
$(document).ready(function() {
  $('[data-fancybox]').fancybox({  image : {protect: true }, iframe : { css: { width: '90%', height: '600px'}}});
  $('.slider-for').slick({
	slidesToShow: 1,
	slidesToScroll: 1,
	arrows: true,
	dots:false,
	fade: true,
	focusOnSelect: true,
	lazyLoad: 'ondemand',
  speed: 1000,
  cssEase: 'linear',
	asNavFor: '.slider-nav'
  });
  
  $('.slider-nav').slick({
	slidesToShow: 7,
	slidesToScroll: 1,
  infinite: true,
	asNavFor: '.slider-for',
	dots: false,
	arrows: false,
	vertical: false,
	verticalSwiping: true,
	centerMode: false,
	focusOnSelect: true,
	responsive:[
		{
		  breakpoint: 1024,	  /* fino a massimo 1024px !! */
		  settings:{
			slidesToShow: 8,
			slidesToScroll: 8,
			dots: true
		  }
		},
		{
		  breakpoint: 800,
		  settings:{
			slidesToShow: 4,
			slidesToScroll: 4
		  }
		},
		{
		  breakpoint: 480,
		  settings:{
			slidesToShow: 3,
			slidesToScroll: 3
		  }
		}
	  ]
  });

<% If ModCommerce=True Then %>
 // ******* DETTAGLI PRODOTTI	
  var id = $('#dynamic_select').val(); 
  MostraScheda('<%= ajxPageCont %>', '<%= ajxPageUrl %>', id);
  $(function(){
      // bind change event to select
      $('#dynamic_select').on('change', function () {
          var id = $(this).val(); // get selected value
//          if (id) { // require a URL
//            MostraScheda('<%'= ajxPageCont %>', '<%'= ajxPageUrl %>', id);
//          }
          var url = $(this).val(); // get selected value
          if (url) { // require a URL
              window.location = url; // redirect
          }
          return false;
      });
   });
   
  function MostraScheda(strContent, strUrl, nID) {
    $.ajax({
      type: "GET",
      url: strUrl, 
      data: "{ProdottoID:" + nID + ",json:1,SchedaID:<%= SchedaID %>}",
      contentType: "text/html;",
      cache: false,
      success: function (content) {
        $(strContent).html(content);
      },
      error: function () {
        alert("Error");
      }
    });
  }

  /// PULSANTI PLUS / MINUS multipli (table prodotti)
  $('.input-qta button').click(function(e){
    e.preventDefault();
    var _this=$(this);
    var id = _this.closest('.input-qta').data('id');
    var way = _this.data("way");
    var min = _this.data("min");
    var max = _this.data("max");

    quantity_change(way, id, min, max);
  });

  function quantity_change(way, id, min, max){
    quantity = $('#q'+id).val();
    if(way=='up'){
      quantity++;
        } else {
        quantity--;
    }
    if(quantity<min){
      quantity = 1;
    }
    if(quantity>max){
      quantity = max;
    }
    $('#q'+id).val(quantity);
    $('#qta'+id).val(quantity);
  }

<% End If 'ModCommerce=True %>
<% If StoreOpzMappa=True AND PuntoCoordinate="True" AND MostraPuntoMappa="link" Then %>
  //************* MAPPA POPUP
 $("#btn-mappapop").fancybox({
		'width'				: '75%',
		'height'			: '75%',
        'autoScale'     	: false,
        'transitionIn'		: 'none',
		'transitionOut'		: 'none',
		'type'				: 'iframe'
<% End If 'PuntoCoordinate="True" AND MostraPuntoMappa="link" %>

});   
</script>
<% If ConsentStatistics = "true" AND cnfGoogleAnalytics<>"0" AND cnfGoogleAnalytics<>"" Then %>
<script>
<% 
Crea_gtag_store "view_item", FixNumInt(ProdottoID,0)
%>
</script>
<% End If %>
<!-- #EndEditable -->
</body>
<!-- #EndTemplate -->
</html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->