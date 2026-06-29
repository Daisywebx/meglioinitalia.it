<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
ModuloID = 2
MostraTopSlider = False
MostraTitoloPagina = False
MostraBreadcrumbs = True
'*** Menu laterali
If StoreSchedaMenuSx = False Then MenuSxSize = 0
If StoreSchedaMenuDx = False Then MenuDxSize = 0
ContSize = ContSize + MenuSxSize + MenuDxSize
%>
<!--#include virtual="/easyStore/inc/SchedaDati_inc.asp"-->
<% 
'*** COLONNA IMMAGINE E DESCRIZIONE
If totFotoGruppo(1) = 0 Then
  SizeColImages = "hidden"
  SizeColDescr = "col-md-12"
Else
'  SizeColImages = "col-md-5 col-md-push-7 col-sm-6 col-sm-push-6"
'  SizeColDescr = "col-md-7 col-md-pull-5 col-sm-6 col-sm-pull-6"
SizeColImages = "col-lg-5 col-md-6"
SizeColDescr = "col-lg-7 col-md-6"
End If
'*** ELENCO DATI E CAMPI CUSTOM
'*** Definisce la dimensione di etichette e campi.
'FrmColLabel = "col-lg-4 col-sm-5"
'FrmColCampo = "col-lg-8 col-sm-7"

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
      <% If conta=-1 Then %>
      <div class="alert alert-warning">
        <p><i class="icon-warning-sign icon-large"></i><%= MsgNoRecords %></p>
      </div>
      <div class="text-center">
        <button type="button" class="btn btn-primary" onClick="goToURL('parent','/easyStore/index.asp');return false"><i class="fas fa-arrow-left" aria-hidden="true"></i> <%= EtiStore %></button>
      </div>
      <% Else %>
      <div id="scheda-cont">
        <% If bolcerca = True AND TipoUtente=999 Then %>
        <div class="float-end">
          <button class="btn btn-secondary" onClick="goToURL('parent','<%= returnpage %>');return false"><i class="fas fa-arrow-left"></i> <%= BtnBack %></button>
        </div>
        <% End If  'bolcerca = True %>
        <% TitoloScheda("xs") %>
        <div class="row">
          <section id="schedaimg-cont" class="<%= SizeColImages %>"><%= VarLogo  %> 
            <!--#include virtual="/easyStore/foto/SchedeFoto_inc.asp"--> 
            
            <!-- VIDEO da SCHEDA (OLD) -->
            <% If TotMedia>0 Then %>
            <div class="heading">
              <div class="heading">
                <h4>Video</h4>
              </div>
            </div>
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
            <% End If 'TotMedia>0 %>
            <!-- VIDEO-->
            
            <%  
	  If SchMediaTot>0 Then
		MostraVideo(SchedaID)
		MostraAudio(SchedaID)
	  End If 
	  %>
            
            <!-- **** barra bottoni contatti - INIZIO *****--> 
            <!--#include virtual="/pagine/inc/UserButtons_inc.asp"--> 
            <!-- **** barra bottoni contatti - FINE *****--> 
            
            <!--******* MAPPA -->
            <% If StoreOpzMappa=True AND PuntoCoordinate="True" AND MostraPuntoMappa<>"link" Then %>
            <div class="mappascheda">
              <% If MostraPuntoMappa = "iframe" Then %>
              <iframe src="/easyStore/SchedaMappa_inc.asp?SchedaID=<%= SchedaID %>"  style="width:100%; height:400px;" frameborder="0"></iframe>
              <% End If 'MostraPuntoMappa = "iframe" %>
              <% If MostraPuntoMappa = "popup" Then %>
              <a data-fancybox data-type="iframe" data-src="/easyStore/SchedaMappa_inc.asp?SchedaID=<%=SchedaID%>" href="javascript:;" class="btn btn-primary btn-block"><%= LVedi %> </a>
              <% End If 'MostraPuntoMappa = "popup" %>
            </div>
            <!--mappascheda-->
            <% End If 'StoreOpzMappa=True AND PuntoCoordinate="True" %>
            <!-- *******/ MAPPA --> 
          </section>
          <!-- // Colonna IMMAGINI --> 
          <!--Colonna DESCRIZIONE -->
          <section id="schedadescr-cont" class="<%= SizeColDescr %>">
          <% TitoloScheda("") %>
          <!-- *********************** DESCRIZIONE *********************** -->
          <% If AttivaDescrBreve = True AND len(SchDescr)>500 Then %>
          <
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
        <%= SchDescr %><%= VarLogo %>
        <% End If 'AttivaDescrBreve%>
        <br>
        <%
			  If SchCodVedi=True AND SchCod<>"" Then 
			  	CreaBgAlternato()%>
        <div class="row fullrow <%= bg %>"> <%= FncLabelMostra(etiCodice,"SchCod") %>
          <div id="SchCod" class="campo <%= FrmColCampo %>"><%= SchCod %></div>
        </div>
        <% End If 'SchCodVedi=True  %>
        <% 
          If opzComposizione=True AND ComposizNome<>"" Then 
		  	CreaBgAlternato()
			%>
        <div class="row fullrow <%= bg %>"><%= FncLabelMostra(EtiComposiz, "composiz") %>
          <div id="composiz" class="campo <%= FrmColCampo %>"><%= ComposizNome %></div>
        </div>
        <%  End If  'opzComposizione=True
          If opzColore=1 AND Len(SchColore)>0 Then 
		  	CreaBgAlternato()
			%>
        <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiColore, "colore") %>
          <div id="colore" class="campo <%= FrmColCampo %>"><%= Replace(SchColore,"|"," - ") %></div>
        </div>
        <% End If  'opzColore %>
        <% If opzTaglie=True AND Len(SchTaglie)>0 Then 
			  	CreaBgAlternato()
				%>
        <div class="row"><%= FncLabelMostra(LTaglie, "taglie") %>
          <div id="taglie" class="campo <%= FrmColCampo %>"><%= replace(SchTaglie,"|",", ") %> </div>
        </div>
        <% End If 'opzTaglie %>
        <% If SchNoteVedi=True AND SchNote<>"" Then 
			  	CreaBgAlternato()
				%>
        <div id="SchNote" class="row scheda-note <%= bg %>"><%= FncLabelMostra(etiNote, "SchNote") %>
          <div class="campo camponote <%= FrmColCampo %>"><%= SchNote %></div>
        </div>
        <!--//scheda-note-->
        <% End If '** Note %>
        <div class="text-center mb-3"><a class="goto" href="#fullpage-info"><i class="fas fa-chevron-down fa-3x" aria-hidden="true"></i></a></div>
        <%  '*** AVVISO DEMO CAtalogo
If Cdsn="aldersoft.com" AND ModuloID=2 Then
%>
        <div class="evidenza">
          <p><strong><span class="fas fa-warning-sign"></span>Attenzione !</strong> Il contenuto di questa pagina è la <strong>simulazione di un catalogo online</strong>, realizzata da Aldersoft Web Design al solo scopo di illustrare le funzionalità dei siti professionali Aldersoft.
            Pertanto eventuali <strong>marchi e/o prodotti realmente esistenti presenti in questa pagina non sono da considerarsi in vendita</strong> su questo sito.</p>
        </div>
        <!--/ evidenza-->
        
        <%
End If 'Cdsn="aldersoft.com" %>
        </section>
        <!-- sezione DESCRIZIONE - fine --> 
        
      </div>
      <!--row--> 
      
      <!--Inizio contenuto piena pagina -->
      <section>
        
        <% 
			If bolMostraDetails=True Then 
				contariga = 0
				%>
        <article id="SchedaDetails">
          <% If SchDescr<>"" Then %>
          <div class="heading">
            <div class="heading">
              <h4><%= etiDetails %></h4>
            </div>
          </div>
          <% End If %>
        <span id="fullpage-info" class="anchor"></span>
          <% If SchZonaNome<>"" Then
			  	CreaBgAlternato()
			  %>
          <div class="row fullrow <%= bg %>"> <%= FncLabelMostra(etizona,"SchZonaNome") %>
            <div id="SchZonaNome" class="campo <%= FrmColCampo %>"><%= SchZonaNome %></div>
          </div>
          <% End If 'SchZonaNome %>
          
          <!--#include virtual="/easyStore/custom/Cst_inc.asp"--> 
          
          <!--MAPPA - opzione LINK-->
          <% If StoreOpzMappa=True AND PuntoCoordinate="True" AND MostraPuntoMappa="link" AND pagMappa>0 Then 
			  CreaBgAlternato()
			  %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiMappa,"puntomappa") %>
            <div id="puntomappa" class="campo <%= FrmColCampo %>"><a href="/easyPages/Page.asp?pageid=<%= pagMappa %>&amp;CategoriaCOD=<%= CategoriaCOD %>&amp;SchedaID=<%= SchedaID %>&amp;MappaID=<%= MappaID %>" title="<%= lVedi %> <%= etiPuntoMappa %>" data-bs-toggle="tooltip"><i class="fas fa-2x fa-map-marker" aria-hidden="true"></i></a></div>
          </div>
          <% End If %>
          <%
			  If SchPrezzoVedi=True AND SchMultiProd=False AND SchPrezzo>0 Then 
			  CreaBgAlternato()
			  %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiPrezzo, SchPrezzo) %>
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
          <%  If SchCollezione<>"0" Then 
		  	CreaBgAlternato()
			%>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiCollezioni, "collezione") %>
            <div id="collezione" class="campo <%= FrmColCampo %>"><%= Capitalize(SchCollezione) %></div>
          </div>
          <%  End If  'SchCollezione %>
          <%  If SchStagione<>"0" Then 
				  CreaBgAlternato()
				  
				  %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiStagioni, "stagione") %>
            <div id="stagione" class="campo <%= FrmColCampo %>"><%= Capitalize(SchStagione) %></div>
          </div>
          <%  End If  'SchStagione %>
          <%
			  For i=1 to 3 
			  If CampoTesto(i)<>"" AND LSchTxt(i)<>"" AND SchTxtType(i)<>"hidden" Then 
			  CreaBgAlternato()
			  %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(LSchTxt(i), "CampoTesto"&i ) %>
            <div id="campotesto<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoTesto(i) %> </div>
          </div>
          <% End If 'LSchTxt(i)<>""
		  Next 
		  For i=1 to 3         
			If CampoNum(i)<>"0" AND LSchNum(i)<>"" Then 
			  If SchNumType(i)<>"hidden" Then
			  CreaBgAlternato()
              %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(LSchNum(i),"CampoNum"&i) %>
            <div id="CampoNum<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoNum(i) %> </div>
          </div>
          <% End If 'arrSchNum 
             End If 'CampoNum 
		   Next %>
          <% For i=1 to 3 %>
          <% If CampoBool(i)=bolTrue AND LSchBool(i)<>"" Then
			  CreaBgAlternato() %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(LSchBool(i),"CampoBool"&i) %>
            <div id="CampoBool<%= i %>" class="campo <%= FrmColCampo %>"><%= SchBolCampi(1,i) %></div>
          </div>
          <% End If 'CampoBool%>
          <% Next %>
          <%  
              For i=1 to 3 
                If CampoTestoML (i)<>"" AND LSchTxtML(1,lang)<>""  Then 
					CreaBgAlternato()
               %>
          <div class="heading">
            <h4><%= LSchTxtML(1,lang) %></h4>
          </div>
          <%= CampoTestoML (i) %>
          <% End If 'LSchTxt(i)<>""
              Next  
              %>
          <% If DescrParamOpz<>"" Then %>
          <div class="row fullrow <%= bg %>"><%= FncLabelMostra(etiCaratteristiche, "SchParam") %>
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
        <% If PageID<>"" AND PageID<>0 AND TitoloNews<>"" Then 
				CreaBgAlternato()
				%>
        <div class="row fullrow <%= bg %>"><%= FncLabelMostra(lVedi,"SchNewsID") %>
          <div id="SchNewsID" class="campo <%= FrmColCampo %>"><a href="/easyPages/Page.asp?pageid=<%= PageID %>" target="_blank"><%= TitoloNews %></a> </div>
        </div>
        <% End If 'PageID%>
        
        <!--#include virtual="/easyStore/colori/CartellaInc.asp"-->
        <% 
			  If opzAllegati>0 Then 
			  	CreaSezioneAllegati SchedaID, 2 
			  End If 'opzAllegati %>
      </section>
      
      <!-- SCHEDA RISERVATA -->
      <% If SchRiservato="1" AND TipoUtente=0 Then %>
      <div class="alert alert-info">
        <h3>ATTENZIONE!</h3>
        <p>Per visualizzare il prezzo dei prodotti devi essere un professionista registrato. <a href="/easyPages/Page.asp?pageid=<%= pagRegistrazione %>">Clicca qui per registrarti</a></p>
      </div>
      <% End If %>
      <!-- / SCHEDA RISERVATA -->
      <% If ModUsers=True AND opzUsersOpenRegistraz = True AND eSUtenteSchedeRis>0 Then %>
      <% If lang=1 Then %>
      <div class="evidenza">
        <p class="text-info">Registrati gratuitamente: potrai visualizzare i prezzi ed altre informazioni relative ai prodotti.</p>
      </div>
      <% Else 'lang %>
      <div class="evidenza">
        <p>Sign up free: you'll see prices an more info about products.</p>
      </div>
      <% End If 'lang 
		  
		  End If		'TipoUtente<eSUtentePrezzoVedi
         
         If CnfStoreTipo=0 Then		'Catalogo Prodotti
		  %>
      <!--#include virtual="/easyStore/inc/ProdSessionCart_inc.asp"--> 
      <!--#include virtual="/easyStore/inc/SchedeProdTable_inc.asp"-->
      
      <% If opzSchedeAccessori=True Then %>
      <!--#include virtual="/easyStore/inc/SchedaProdAccessori_inc.asp"-->
      <% End If %>
      <% End If 'CnfStoreTipo=0 %>
    </div>
    <!--//scheda-cont--> 
    
    <!--#include virtual="/easyStore/BoxSchedeCorr_inc.asp"--> 
    <!--#include virtual="/easyStore/BoxSchedeViste_inc.asp"-->
    <% 
	  
	  'If TipoUtente>=Redazione Then Response.Write(strQRCode)
      If opzStoreCommenti=True Then
	  	Server.Execute "/easyUsers/commenti/index.asp"
      End If  %>
    <%''''''*** Apertura finestra POPUP minicart  quando acquisto
	If ModCommerce=True AND AttivaPopUpCookies=True AND FixNumInt(Request("cart"),0)>0 Then %>
    <div id="popup" class="popup_block"> - Da completare con le informazioni necessarie - </div>
    <% 
	End If 'AttivaPopUpCookies=True %>
    <%  End If 'conta  %>
    <!-- #EndEditable -->
    </main>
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
<!-- #BeginEditable "fullwidth-bottom" --><!--#include virtual="/pagine/parallax_inc.asp"--><!-- #EndEditable -->
<div id="page-note"><!-- #BeginEditable "note" --> 
  <!--#include virtual="/pagine/inc/SocialBar_inc.asp"-->
  <% ContaVisiteScheda() %>
  <!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --> 
<script>
$(document).ready(function() {
 // Add smooth scrolling to all links
  $("click_details").on('click', function(event) {
    if (this.hash !== "") {
      event.preventDefault();
      var hash = this.hash;
      $('html, body').animate({
        scrollTop: $(hash).offset().top
      }, 800, function(){
        window.location.hash = hash;
      });
    } // End if
  });

<% If ModCommerce=True Then %>
 // ******* DETTAGLI PRODOTTI	
  MostraScheda('<%= ajxPageCont %>', '<%= ajxPageUrl %>', <%= ProdottoID %>);
  $(function(){
      // bind change event to select
      $('#dynamic_select').on('change', function () {
          var id = $(this).val(); // get selected value
          if (id) { // require a URL
            MostraScheda('<%= ajxPageCont %>', '<%= ajxPageUrl %>', id);
          }
//          var url = $(this).val(); // get selected value
//          if (url) { // require a URL
//              window.location = url; // redirect
//          }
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
		//error: function () {
//			alert("Error");
//		}

	 error: function(xhr, status, error){
		var errorMessage = xhr.status + ': ' + xhr.statusText
		<% If TipoUtente=100 Then %>
         alert('Error - ' + errorMessage);
		<% End If %>
		}
	});
  }
<% End If 'ModCommerce=True %>

<% If ModCommerce=True AND opzListaAcquisti=True Then %>
  // Serie di conferme per delle azioni del carrello e della lista di riserva
  function CartToDesideri(num){
	if( confirm ("Vuoi mettere questo oggetto nella <%= etiListaAcquisti %>?") ){
	  location.href='/easyCommerce/ListaAcquisti/ListaDesideriMod.asp?id='+num+'&conferma=1';
	}
	return false; //prevent the link's default behavior.
	}
<% End If %> 
  
<% If Request("GoBackDoc")<>"" Then %>
	window.open('/easyUp/file/<%= Request("GoBackDoc") %>','_blank')
<% End If %>
<% If StoreOpzMappa=True AND PuntoCoordinate="True" AND MostraPuntoMappa="link" Then %>
  //************* MAPPA POPUP
 $("#btn-mappapop").fancybox({
		'width'				: '75%',
		'height'			: '75%',
        'autoScale'     	: false,
        'transitionIn'		: 'none',
		'transitionOut'		: 'none',
		'type'				: 'iframe'
	});  
<% End If 'PuntoCoordinate="True" AND MostraPuntoMappa="link" %>

});  

</script> 
<!-- #EndEditable -->
</body>
<!-- #EndTemplate -->
</html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->