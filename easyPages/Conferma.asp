<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/contatti/setup/cnfContatti_inc.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<!--#include virtual="/easyAdmin/function/fncMail.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
ModuloID = 1
'MostraTopSlider = False
'MostraTitoloPagina = False
'If StoreSchedaMenuSx = False Then MenuSxSize = 0
'If StoreSchedaMenuDx = False Then MenuDxSize = 0
'ContSize = ContSize + MenuSxSize + MenuDxSize
IndicizzaMotori = "noindex, nofollow"

Dim TitoloMessaggio, nome, email, tel1
DIm testo, destinatari
Dim fromWho, toWho, toBcc, Subject, Body 
Dim blnMail, PresaVisione
Dim i
Dim securityCode, Postback
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim SQL, rs
Dim LinkScheda, bolPageCanc
Dim visibile

PageTitolo = Trim(Request("PageTitolo"))
PageID = FixNumInt(Request("PageID"),0)
CategoriaCOD = Trim(Request("CategoriaCOD"))
TitoloMessaggio = Trim(Request.Form("oggetto"))
Nome = Trim(Request.Form("Nome")) & " " & Trim(Request.Form("Cognome"))
email = Trim(Request.Form("Email"))
tel1 = Trim(Request.Form("Tel1"))
testo = Trim(Request.Form("Messaggio"))
PageIco = Trim(Request.Form("PageIco"))
PresaVisione = request("PresaVisione")

securityCode = Trim(Request.Form("securityCode"))
Postback = Trim(Request.Form("CAPTCHA_Postback"))

testo = REPLACE(testo, vbCrLf, "<br />", 1, -1, 0)  'mantiene "a capo" nel corpo del messaggio"
LinkScheda = CreaLinkCompleto(CreaLinkNews(PageTitolo, PageID,Lang))


backpage = "/easyPages/Contatti.asp?pageid=" & PageID
Titolopagina = etiLinkMail

'*** Scelta destinatari
'If bolSceltaDestinatari = True AND destinatari>0 Then
'	toWho = arrDestinatari(2,destinatari)
'End If
If destinatari = 0 Then toWho = FrmToWho
If CheckMail(toWho)=False Then toWho = cnfEmailContatti
If lcase(email)="test@aldersoft.com" Then toWho = "test@aldersoft.com" 
If lcase(email)="silvia@aldersoft.com" Then toWho = "silvia@aldersoft.com" 
toBcc = ""	'sviluppo@aldersoft.com

If testo="" OR IsNull(testo) OR email="" OR IsNull(email) Then response.redirect "/errore/error403.asp"
ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= Titolopagina %></title>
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
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
<div class="page-cont">
	<%
    '***Verifica Campi obbligatori
    azione = "verifica"
'    For i = 0 to Ubound(arrCampiObbligatori,2)-1
'        If Trim(Request.Form(arrCampiObbligatori(0,i)))="" Then
'            errorform RequiredMsgStr & "[ <strong>" & arrCampiObbligatori(1,i) &"</strong> ] " , backpage
'        End If
'    Next
    
	 If bolAttivaCaptcha=True  Then  '***CAPTCHA Controllo
	  If recaptcha_public_key<>"" Then		'Google Recaptcha attivo
		If INSTR(server_response,"false")>0 OR recaptcha_response_field="" OR IsNull(recaptcha_response_field) Then
		  errorform RequiredMsgStr & "[ <strong>" & etiSecurityCode & "</strong> ]", backpage
		End if		'Server_response
	  Else		'WebWiz
	   %>
	  <!-- #include virtual="/contatti/CAPTCHA/CAPTCHA_configuration.asp" --> 
	  <!-- #include virtual="/contatti/CAPTCHA/CAPTCHA_process_form.asp" -->
	  <%
		If bolAttivaCaptcha = False Then blnCAPTCHAcodeCorrect=True
		If blnCAPTCHAcodeCorrect=False Then
			errorform RequiredMsgStr & "[ <strong>" & etiSecurityCode & "</strong> ]" , backpage
		End If
	  End If		'Recaptcha
  End If		'*** bolAttivaCaptcha=True
  If PresaVisione<>"True" Then
	   errorForm MsgConsensoDati, backpage
    End If
    '*** Altre verifiche
    blnMail = FixBoolean(CheckMail(email))
    If blnMail=False Then
        errorform RequiredMsgStr &  "[ <strong>Email</strong> ] ", backpage
    End If

    If errore=0 Then
		subject = EtiAskInfo
        '*** Invio mail al gestore
		If EmailMittentePred=0 Then
			fromWho = AdminMail 'controllo SPAM
		Else
			fromWho = email		'email utente
		End If
        If IsNull(testo) OR testo="" Then
          testo = " " 
        Else
          testo = FixTesto(testo)
			    testo = replace(testo,vbcrlf,"<br />")
        End If
        Body = "<p>" &lcase(LData) & ": <strong>" & Now() & "</strong> "
        If PageIco<>"" AND IsNull(PageIco)=False AND TipoUtente=999 Then 
       	  Body = Body & "<img src=""" & CreaLinkCompleto(PageIco) & """ border=""0"" style=""max-width:200px; margin-bottom:20px;"" />"
        End If
        Body = Body & "<br />" & lcase(LNomeCompleto) & ": <strong>" & nome & "</strong> "
        Body = Body & "<br />" & "email: <strong>" & email & "</strong> "
        If Request.Form("Citta")<>"" Then
            Body = Body & "<br />" & lcase(LCitta) & ": <strong>" & Trim(Request.Form("Citta")) & "</strong> "
             If Request.Form("Prov")<>"" Then Body = Body & "<br />" & lcase(LProv) & ": <strong>" & Trim(Request.Form("Prov")) & "</strong> "
        End If
        If tel1<>"" Then
            Body = Body & "<br />" & lcase(LTel1) & ": <strong>" & tel1 & "</strong> "
        End If
        Body = Body & "<br /><strong>" & nome & "</strong> chiede informazioni su: " & "<strong>" & PageTitolo &"</strong>"
		

        Body = Body & "<br /><br />"& LMessaggio & ":  <strong>" & testo & "</strong> "
        

		'Body = Body & "<br /><br />PageID: <strong>" & PageID & "</strong>"
        Body = Body & "&nbsp;<strong><a href=""" & LinkScheda & """>"& LVedi&"</a></strong>"
        Body = Body & "<br /><br />"
        'EmailApplicaCSS = 0 	'rimuove la formattazione CSS
        InviaMail fromWho, toWho, toBcc, Subject, Body
		
		If lcase(email)<>"test@aldersoft.com" Then
			'*** Creo copia messaggio
			FileTxtFolder = "/easyUp/archivio/Contatti_bak/"
			FileTxtNome = Right(Year(Now),4) & CampiFixed(Month(Now),2,"D") & CampiFixed(Day(Now),2,"D") &"_"& CampiFixed(Hour(Now),2,"D") & CampiFixed(Minute(Now),2,"D") &"_store.htm"
			FileTxtTesto = email & vbcrlf
			FileTxtTesto = FileTxtTesto & Subject & vbcrlf
			FileTxtTesto =  FileTxtTesto & Body
			ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 1
		End If
      %>
    <div class="jumbotron">
      <p><%= MsgRingraziamentoContatti %></p>
      <div class="text-right"><em><%= cnfEmailFirma %></em></div>
    </div>
      <%
    End If 
      %>
</div>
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
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
