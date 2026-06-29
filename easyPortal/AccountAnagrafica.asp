<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3

''FrmMostraEti = False
'If FrmMostraEti = False Then FrmStile = " form-nolabel"

pb_step = 4		'Progress bar
PageID = 12
TipoRegistrazione = "news12"
TitoloPagina = "I miei dati"
TitoloPaginaBreve = "I miei dati"

Dim PortaleID
Dim PoAzienda, POTipo
Dim SQL, rs
Dim arrRecord,totRecord
Dim i

etiDatiPersonali ="Dati Titolare / Rappresentante"
lContatti = "Contatti alla clientela"
msgDatiNonVisibili ="<div class=""form-group clearcont"">&nbsp;&nbsp;&nbsp;<em>non saranno visibili sul sito</em></div>"

PortaleID = FixNumInt(request("PortaleID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'***Trova PortaleID
SQL = "SELECT PortaleID, PoAzienda, POTipo FROM Portale"
If PortaleID = 0 Then
	SQL = SQL & " WHERE AnagraficaID=" & IDUtente 
Else
	SQL = SQL & " WHERE PortaleID=" & PortaleID 
End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
'	errore = errore + 1
'	msgErrore = etiPortaleAzienda & ": " & msgNoRecords
Else
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
	POTipo = rs("POTipo")
End If
TitoloPagina = PoAzienda 
rs.close

bolAttivaCaptcha = False
If POTipo=1 OR Request.Cookies("NuovoAccount")="1" Then
	TipoRegistrazione = "bancoprova"
Else
	'TipoRegistrazione = "news12"
	TipoRegistrazione = "bancoprova" 'TEMP
End If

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
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
<% 
	If errore>0 Then 
		If MsgErrore<>"" Then 
			RiepilogoErrori()
		Else
			Response.Write(err.description)
		End If
    Else 
	%>
          <!--include virtual="/easyUsers/menu/breadcrumbs_inc.asp"-->
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <% 
		  LeggiNews(PageID) 
		  %>
          <script>
function onSubmit(token) { // invocata da g-recaptcha
	document.getElementById("FrmDatiUtente").submit();
	}

  function validate(event) {
	event.preventDefault();
	
	var form = document.FrmDatiUtente;
	var cognome = form.cognome;
	var email = form.email;
	var email_reg_exp = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
	var decimal= /[-+][0-9]+\.[0-9]+$/; 
	<% 
	'If opzAccountPayPal = True Then 
	Response.Write("var PercentPayPal = form.PercentPayPal;") & vbcrlf
	If opzIndirizzo = True Then Response.Write("var citta = form.citta;") & vbcrlf
	If opzIndirizzo = True Then Response.Write("var prov = form.prov;") & vbcrlf
'	If bolAttivaCaptcha = True AND azione ="inserisci" Then 
'		If recaptcha_public_key<>"" Then
'		  Response.Write("var checkcode = document.getElementById(""g-recaptcha-response"");") & vbcrlf
'	  	Else
'		  Response.Write("var checkcode = document.getElementById(""recaptcha_response_field"");") & vbcrlf
'		End If
'	End If
	%>
	if ((email.value == "") || (email.value == "undefined")) {
		 alert("Per proseguire, digita la tua e-mail.");
		 email.focus();
		 return false;
	  }		
	   else if (!email_reg_exp.test(email.value) || (email.value == "") || (email.value == "undefined")) {
		 alert("L'indirizzo email inserito non sembra corretto.");
		 email.select();
		 return false;
	  }
	<% If bolRequired("cognome")=True Then %>
	if ((cognome.value == "") || (cognome.value == "undefined")) {
	   alert("Per proseguire, digita il tuo nome completo.");
	   cognome.focus();
	   return false;
	}	
	<% End If %>

	<% If bolRequired("citta")=True Then %>
	else if ((citta.value == "") || (citta.value == "undefined")) {
	   alert("Il campo Comune è obbligatorio.");
	   citta.focus();
	   return false;
	} 
	<% End If %>

//	else if ((prov.value == "") || (prov.value == "undefined")) {
//	   alert("Il campo Prov. è obbligatorio.");
//	   form.prov.focus();
//	   return false;
//	} 
//	else if(txt1.selectedIndex==0){
//	  alert('Occorre selezionare una voce in <%'= LFormTxt(1) %>');
//	  txt1.focus();
//	  return false;
//	 }
	<% 'If opzAccountPayPal = True Then %>
//	else if not(PercentPayPal.value.match(decimal)) { 
//	   alert("Nel campo Percentuale pagamento Paypal occorre inserire solo numeri.");
//	   PercentPayPal.focus();
//	   return false;
//	 }
	<% 'End If %>
	<% If bolAttivaCaptcha = True AND azione ="inserisci"  Then %>
//	else if (checkcode.value == "" || checkcode.value == "undefined") {
//	  alert("Per proseguire è necessario inserire il codice di sicurezza");
//	  checkcode.focus();
//	  return false;
//	}
	<% End If %>
	

	 //INVIA IL MODULO
	  else {
		  <% If bolAttivaCaptcha = True AND recaptcha_public_key<>"" Then %>
		grecaptcha.execute();
	  <% Else %>
		form.submit();
	  <% End If %>
	  }
  }
  function abilitaInputAltro(){
	var form = document.FrmDatiUtente;
	var index = form.attivita.selectedIndex;
	var valore = form.attivita.options[index].value;
	if (valore != "0"){
	//document.getElementById('SettoreAttivitaAltro').style.display='none';
	document.getElementById('AttivitaCont').style.display='none';
	}
	if (valore == "0"){
	//document.getElementById('SettoreAttivitaAltro').style.display='block';
	document.getElementById('AttivitaCont').style.display='block';
	document.getElementById('AttivitaAltro').focus();
	}
}
 function onload() { //non rimuovere: indispensabile per recaptcha??
	var element = document.getElementById('btnsubmit');
	element.onclick = validate;
  }

</script>
<div class="evidenza">
<strong>Per aumentare la clientela è fondamentale farsi rintracciare nel modo migliore.</strong><br>
Potrebbero contattarti per informazioni riguardanti un prodotto, chiederti l'orario di apertura e/o chiusura, una disponibilità di articolo o magari se sei presente in una giornata di pioggia ...

</div>
<form action="/easyUsers/UtenteAgg.asp" method="post" role="form" name="FrmDatiUtente" id="FrmDatiUtente" accept-charset="UTF-8" class="<%= FrmStile %>">

  <!--#include virtual="/easyUsers/UtenteMod_inc.asp"-->

  <div class="<%= UsersCol2Size %>">
    <%
	  If bolAttivaCaptcha = True Then 
		  If recaptcha_public_key<>"" Then
			  RigaForm "", "" , "Recaptcha",""
		  Else
			  RigaForm etiSecurityCode, "" , "WebWizCaptcha",""
		  End If
	  End If 'bolAttivaCaptcha 
	  %>
    <div class="text-center">
      <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
      <input name="ModuloID" type="hidden" value="<%= ModuloID %>">
      <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
      <input type="hidden" name="TitoloModulo" value="<%= TitoloPagina %>" />
      <input type="hidden" name="TipoRegistrazione" value="<%= TipoRegistrazione %>" />
      <button class="btn btn-lg btn-primary" id="btnsubmit" type="button" onclick="validate"><%= BtnSubmit %></button>
      <script>onload();</script> 
    </div>
  </div>
  <!--text-center + UsersCol2Size-->
</form>
<div class="clear"></div>

          <!--//table-responsive-->

          
          <% End If 'errore %>
          <!-- InstanceEndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menudx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- InstanceBeginEditable name="fullwidth-bottom" -->&nbsp;<!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>