<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/contatti/setup/cnfMappe_inc.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/contatti/setup/cnfContatti_inc.asp"-->
<% 
ModuloID = 1
ContSize = MenuDxSize + ContSize '+ MenuSxSize
MenuSxSize = 0
MenuDxSize = 0
'MostraTitoloPagina = False
MostraTopSlider = False

'*** mostra label nel form (se False compare placeholder)

FrmMessaggioTxt = ""
ImpostaCampiObbligatori()	

Dim PageAltLink, Visibile, bolPageCanc
Dim NomeSezione
Dim TitoloMessaggio
DIm SQL, rs
Dim bolModal
Dim colSize

PageID = FixNumInt(Request("PageID"),0)

If request("modal")="1" Then
  bolModal = true
  MostraTitoloPagina = False  
  MostraBoxCerca = False
  MostraBreadcrumbs = False
  MostraTopSlider = False
  MostraHeader = False
  MostraFooter = False
  FrmColLabel = "col-12"
  FrmColCampo = "col-12"
  FrmMostraEti = False			'Attiva Placeholder
  colSize = 12
Else
  bolModal = False
  FrmMostraEti = True
End If


ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
''***Dati generali pagina
If PageID>0 Then
	SQL = "SELECT PageCod, Titolo" & LangArea &", Anteprima" & LangArea &", Foto1, MenuPos, Visibile"
	If lang<>LangPred Then
		SQL = SQL & " , Titolo" & LangAreaPred &", Anteprima" & LangAreaPred 
	End If
	SQL = SQL & " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID) WHERE Pages.PageID=" & PageID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If not rs.EOF Then
		PageCod = rs("PageCod")
		PageTitolo = rs("Titolo"& LangArea)
		PagePreview = rs("Anteprima"& LangArea)
		If PageTitolo="" AND lang<>LangPred Then PageTitolo = rs("Titolo"& LangAreaPred)
		If PagePreview="" AND lang<>LangPred Then PagePreview = rs("Anteprima"& LangAreaPred)
		PageIco = rs("Foto1")
		SezioneAttiva = rs("MenuPos")
		Visibile = rs("Visibile")
	Else
		errore = errore + 1
	End If
	rs.close
	backpage = CreaLinkNews(PageTitolo, PageID, lang) 
End If

'***Icona pagina
If PageIco="" OR IsNull(PageIco) Then
	PageIco =  ""	'NoFoto
	colSize = 12
Else
	PageIco = eNImgPerc & PageIco
	colSize = 8
End If
bcLiv1 = PageTitolo
bclink1 = CreaLinkNews(PageTitolo, PageID,Lang)
backpage = CreaLinkNews(PageTitolo, PageID,Lang)
'If Left(PageCod,1)="4" Then		'Modelli
'	FrmMessaggioTxt = "Desidero prenotare un test drive per il modello: <strong>" & PageTitolo&"</strong><br>"
'	TitoloPagina = " Richiesta Test Drive " & PageTitolo
'	TitoloMessaggio = CDSN & " - Richiesta Test Drive " & PageTitolo
'Else
	TitoloPagina = PageTitolo
	TitoloMessaggio = CDSN & " - " & TitoloPagina
'End If

%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
		  <% If bolModal = False Then %>
          <div class="text-right mb-3">
            <button class="btn btn-secondary" type="button" onClick="goToURL('parent','<%= backpage %>');return false"><i class="fas fa-arrow-left" aria-hidden="true"></i> &nbsp;&nbsp;<%= BtnBack %></button>
          </div>
		   <% End If  %>
          <% If PageID=0 Then %>
          <div class="alert alert-warning">
            <p>La pagina selezionata non esiste</p>
          </div>
          <% Else %>
          <div class="row">
		   <% If bolModal = False AND PageIco<>"" Then %>
            <div class="col-lg-4 text-center">
              <a href="/easyPages/Page.asp?id=<%= PageID %>"><img class="img-fluid w-100 mb-3" src="<%= PageIco %>" alt="<%= PageTitolo %>" /></a>
            </div>
			<% End If ''PageIco %>
            <div class="col-lg-<%= colSize %>"> 
			<script>
			function onSubmit(token) { // invocata da g-recaptcha
				document.getElementById("FrmContatti").submit();
				//alert('Grazie ' + document.getElementById('cognome').value);
				}

			function validate(event) {
				event.preventDefault();
				
				var form = document.FrmContatti;
				var cognome = form.cognome;
				var email = form.email;
				var email_reg_exp = /^([a-zA-Z0-9_\.\-])+\@(([a-zA-Z0-9\-]{2,})+\.)+([a-zA-Z0-9]{2,})+$/;
				var privacy = form.PresaVisione;
				<% 
				If bolMessaggio = True Then Response.Write("var messaggio = form.messaggio;") & vbcrlf
				If bolazienda = True Then Response.Write("var azienda = form.azienda;") & vbcrlf
				If bolcitta = True Then Response.Write("var citta = form.citta;") & vbcrlf
				If bolprov = True Then Response.Write("var prov = form.prov;") & vbcrlf
				If boltel1 = True Then Response.Write("var tel1 = form.tel1;") & vbcrlf
				If bolMessaggio=True Then
				%>
				if (!document.getElementById('messaggio').value) {
					alert("<%= MsgCampoObbligatorio(lMessaggio) %>");
					messaggio.focus();
				}
				<% End If %>
				<% If bolRequired("cognome")=True Then %>
				else if ((cognome.value == "") || (cognome.value == "undefined")) {
				alert("<%= MsgCampoObbligatorio(lNomeCompleto) %>");
				cognome.focus();
				}	
				<% End If %>
				<% If bolRequired("citta")=True Then %>
				else if ((citta.value == "") || (citta.value == "undefined")) {
				alert("<%= MsgCampoObbligatorio(lCitta) %>");
				citta.focus();
				} 
				<% End If %>
				<% If bolRequired("azienda")=True Then %>
				else if ((azienda.value == "") || (azienda.value == "undefined")) {
				alert("<%= MsgCampoObbligatorio(lAzienda) %>");
				azienda.focus();
				} 
				<% End If %>
				<% If bolRequired("tel1")=True Then %>
				else if ((tel1.value == "") || (tel1.value == "undefined")) {
				alert("<%= MsgCampoObbligatorio(lTel1) %>");
				tel1.focus();
				}	
				<% End If %>

				else if ((email.value == "") || (email.value == "undefined")) {
				alert("<%= MsgCampoObbligatorio(lEmail) %>");
				email.focus();
				}		
				else if (!email_reg_exp.test(email.value) || (email.value == "") || (email.value == "undefined")) {
				alert("<%= MsgCampoVerifica(lEmail) %>");
				email.select();
				}
				
				else if (!privacy.checked) {
				alert("<%= MsgCampoObbligatorio(etiPrivacyPolicy) %>");
				privacy.focus();
				//return false;
				}
				else {
				<% If bolAttivaCaptcha = True AND recaptcha_public_key<>"" Then %>
					grecaptcha.execute();
				<% Else %>
					form.submit();
				<% End If %>
				}
			}
			function onload() { //non rimuovere: indispensabile per recaptcha??
				var element = document.getElementById('btnsubmit');
				element.onclick = validate;
			}
			</script>
              <p class="mb-3"><%= MsgScriviA %> <strong><%= st_ragsoc %></strong>&nbsp;<%= etiAbout %>: <strong><%= PageTitolo %></strong></p>
              <form action="/easyPages/Conferma.asp" method="post" name="FrmContatti" id="FrmContatti" accept-charset="UTF-8" >
                <fieldset>
                  
                  <!--#include virtual="/contatti/modulo_inc.asp"-->
                  <% RigaPrivacy() %>
                  <input name="oggetto" type="hidden" value="<%= TitoloMessaggio %>" />
                  <input name="PageID" type="hidden" value="<%= PageID %>" />
                  <input name="PageTitolo" type="hidden" value="<%= PageTitolo %>" />
                  <input name="PageIco" type="hidden" value="<%= PageIco %>" />
                  <br  class="clear" />
                  <div class="text-center"><br />
                    <button class="btn btn-lg btn-primary" id="btnsubmit" type="button" onclick="validate"><%= BtnSubmit %></button>
                    <script>onload();</script> 
                  </div>
                </fieldset>
              </form>
              <% End If 'SchedaID="" %>
            </div>
            <!--//col--> 
          </div>
          <!--//row--> 
          <!-- InstanceEndEditable --> </main>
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
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->