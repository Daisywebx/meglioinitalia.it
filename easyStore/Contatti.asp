<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/contatti/setup/cnfContatti_inc.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
ModuloID = 2
ContSize = MenuDxSize + ContSize + MenuSxSize
MenuSxSize = 0
MenuDxSize = 0
MostraTitoloPagina = False
'MostraTopSlider = False

'*** mostra label nel form (se False compare placeholder)
FrmMostraEti = True
FrmMessaggioTxt = ""		'MsgScriviA
ImpostaCampiObbligatori()	

Dim SchedaTitolo, SchedaIco
Dim SchedaID, SchCod, SchNome, SchVisibile, VarNome
Dim evid1, evid2, evid3
Dim TitoloMessaggio
Dim prezzo, sconto, ProdIva
Dim ProdottoID, ProdottoNome 
Dim ProdPrezzo, ProdSconto,ProdNonScontabile
Dim ProdListino1, ProdListino2, ProdListino3
Dim ProdListino1Sconto, ProdListino2Sconto, ProdListino3Sconto
Dim ProdMinord, ProdMaxOrd, ProdDisponibilita
Dim SQL, rs, SqlElencoCampi
Dim pg
Dim bolModal

SchedaID = FixNumInt(Request("SchedaID"),0)
ProdottoID = FixNumInt(Request("ProdottoID"),0)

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
  FrmMostraEti = False
Else
  bolModal = False
  FrmMostraEti = True
End If


ConnectionApri()
If SchedaID>0 OR ProdottoID>0 Then
  SqlElencoCampi = " CatSchede.SchNome"& LangArea & ", SchAnteprima"& LangArea & ", SchFotom, ProdNome"& LangArea & ", ProdDisponibilita, ProdPrezzo, ProdSconto, ProdListino1, ProdListino2, ProdListino3, ProdSconto1, ProdSconto2, ProdSconto3, ProdMinord, ProdMaxOrd"
  If opzVarianti=True Then
	  SqlElencoCampi = SqlElencoCampi & ", VarNome"& LangArea 
  End If
  SqlElencoCampi = SqlElencoCampi &", Categoria.CategoriaCOD, Categoria.CatNome"&LangArea &", Settore.SettoreNome"& LangArea
  If CnfStoreCategorieLivMax=3 Then 
	  SqlElencoCampi = SqlElencoCampi &", SottoCategoria.SubCatNome" & LangArea 
  End If
  SQL = "SELECT "& SqlElencoCampi & eSJoinSQL
  SQL = SQL & eSSelectSQL & " AND CatSchede.SchedaID="& SchedaID
  If ProdottoID>0 Then 
  	SQL = SQL & " AND CatProdotti.ProdottoID=" & ProdottoID
  End If
'  Response.Write(SQL)
'  Response.End
  Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If Not rs.EOF Then
  	CategoriaCOD = rs("CategoriaCOD")
	CategoriaNome = rs("CatNome"& LangArea)
	SettoreNome = rs("SettoreNome"& LangArea)
	If opzVarianti=True Then VarNome = rs("VarNome"&LangArea)
	SchedaTitolo = rs("SchNome"& LangArea)
	SchedaIco = rs("SchFotom")
	SchNome = rs("SchNome"& LangArea)
	ProdottoNome = rs("ProdNome"& LangArea)
	ProdSconto = rs("ProdSconto")
	ProdPrezzo = rs("ProdPrezzo")
	ProdListino1 = rs("ProdListino1")
	ProdListino2 = rs("ProdListino2")
	ProdListino3 = rs("ProdListino3")
	ProdListino1Sconto = rs("ProdSconto1")
	ProdListino2Sconto = rs("ProdSconto2")
	ProdListino3Sconto = rs("ProdSconto3")
	ProdMinord = rs("ProdMinord")
	ProdMaxOrd = rs("ProdMaxOrd")
	ProdDisponibilita = rs("ProdDisponibilita")
  End If
  rs.close
  Set rs = nothing
  
  MostraPrezzoProdotto()
  PageCod = CategoriaCOD
  TitoloPagina =  SchNome 'etiLinkMail
End If

If SchedaIco<>"" Then SchedaIco = eSIcoPerc & SchedaIco
NomeCategoriaFull = SettoreNome
If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
If SubcatNome<>"" Then NomeCategoriaFull = NomeCategoriaFull & "-" & SubcatNome
	  
''*** RICHIESTA INFO
'If opzChiediInfoxProdDisponibilita = True Then TitoloPagina = etiLinkMail
''*** ORDINE
'If opzProdDisponibilita=True AND ProdDisponibilita=2 Then TitoloPagina = BtnProcediOrdine
backpage = CreaLinkStore (NomeCategoriaFull, CategoriaCOD, 1, SchNome, SchedaID, lang)
TitoloMessaggio = CDSN & " - " & TitoloPagina
pageMetaTitle = CDSN & " - " & TitoloPagina
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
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
          <!--'***************** VERIFICA FORM *****************--> 
<script>
  function onSubmit(token) { // invocata da g-recaptcha
    document.getElementById("FrmContatti").submit();
	//alert('Grazie ' + document.getElementById('cognome').value);
  	}

  function validate(event) {
    event.preventDefault();
	
	var form = document.FrmContatti;
	var messaggio = form.messaggio;
	var cognome = form.cognome;
	var email = form.email;
	var email_reg_exp = /^([a-zA-Z0-9_\.\-])+\@(([a-zA-Z0-9\-]{2,})+\.)+([a-zA-Z0-9]{2,})+$/;
	var privacy = form.PresaVisione;
	<% 
	If bolazienda = True Then Response.Write("var azienda = form.azienda;") & vbcrlf
	If bolcitta = True Then Response.Write("var citta = form.citta;") & vbcrlf
	If bolprov = True Then Response.Write("var prov = form.prov;") & vbcrlf
	If boltel1 = True Then Response.Write("var tel1 = form.tel1;") & vbcrlf
	%>
    if (!document.getElementById('messaggio').value) {
    	alert("<%= MsgCampoObbligatorio(lmessaggio) %>");
		messaggio.focus();
	}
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
          <div class="page-cont">
            <% If SchedaID=0 Then %>
            <div class="alert alert-warning">
              <p>Nessuna scheda trovata</p>
            </div>
            <% Else %>
            <% If bolModal = False Then %>
            <div class="text-right"> <button type="button" class="btn btn-secondary" onClick="window.location.href='<%= BackPage %>'"><i class="fa fa-arrow-left" aria-hidden="true"></i> <%= btnBack %></button></div>
            <% End If %>
            <form action="/easyStore/Conferma.asp" method="post" name="FrmContatti" id="FrmContatti" accept-charset="UTF-8">
              
              <div class="row mb-5">
                <div class="col-lg-4 text-center">
                  <% If SchedaTitolo<>"" Then %>
                  <h2><%= SchedaTitolo %></h2>
                    <% End If ''SchedaTitolo%>
                    <div class="d-none d-lg-block">
                      <% If ProdottoID>0 Then %>
                      <%= ProdottoNome %>
                      <% If TipoUtente>=eSUtentePrezzoVedi AND PrezzoPub>0 Then %>
                      <br />
                      <%= etiPrezzo %>: <span class="prezzo"><strong><%= euro(PrezzoPub) %></strong></span><br />
                      <% End If 'PrezzoPub %>
                      <br />
                      </span> </p>
                    <% End If %>
                    <% If Trim(Request("VarNome"))<>"" Then %>
                    <p class="info"><%= EtiVarianti %>:&nbsp;&nbsp;<strong><%= VarNome %></strong></p>
                    <% End If ''SchedaTitolo %>
                  </div>
                  <% If bolModal = False AND SchedaIco<>"" Then %>
                  <div class="img-thumbnail mb-3"><a href="/easyStore/SchedeVedi.asp?id=<%= SchedaID %>"><img class="img-fluid" src="<%= SchedaIco %>" alt="<%= SchedaTitolo %>" /></a></div>
                  <% End If ''SchedaIco %>
                </div>
                <div class="col-lg-8">
                <p class="mb-3"><%= MsgScriviA %> <strong><%= st_ragsoc %></strong>&nbsp;<%= etiAbout %>: <%= SchNome %></p>
                  <fieldset>
                    <!--#include virtual="/contatti/modulo_inc.asp"-->
                    <% RigaPrivacy() %>
                    <input name="oggetto" type="hidden" value="<%= TitoloMessaggio %>" />
                    <input name="SchedaID" type="hidden" value="<%= SchedaID %>" />
                    <input name="SettoreNome" type="hidden" value="<%= SettoreNome %>" />
                    <input name="CategoriaNome" type="hidden" value="<%= CategoriaNome %>" />
                    <input name="SchedaTitolo" type="hidden" value="<%= SchedaTitolo %>" />
                    <input name="SchedaIco" type="hidden" value="<%= SchedaIco %>" />
                    <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>" />
                    <input name="ProdottoNome" type="hidden" value="<%= ProdottoNome %>" />
                    <input name="ProdottoID" type="hidden" value="<%= ProdottoID %>" />
                    <input name="ProdPrezzo" type="hidden" value="<%= PrezzoPub %>" />
                    <br  class="clear" />
                    <div class="text-center"><br />
                      <button class="btn btn-lg btn-primary" id="btnsubmit" type="button" onclick="validate"><%= BtnSubmit %></button>
                      <script>onload();</script> 
                    </div>
                  </fieldset>
                </div>
              </div>
              <!--row-->
            </form>
            <% End If 'SchedaID="" %>
          </div>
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
  <div id="page-note"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->