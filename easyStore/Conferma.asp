<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/contatti/setup/cnfContatti_inc.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<!--#include virtual="/easyAdmin/function/fncMail.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 2
MostraTopSlider = False
'MostraTitoloPagina = False
If StoreSchedaMenuSx = False Then MenuSxSize = 0
If StoreSchedaMenuDx = False Then MenuDxSize = 0
ContSize = ContSize + MenuSxSize + MenuDxSize
IndicizzaMotori = "noindex, nofollow"

Titolopagina = etiLinkMail

Dim SchedaTitolo, SchedaID, SchedaIco, SchVisibile
Dim SettoreDescr, SettorePageID, CategoriaDescr, CatPageID, SubcatDescr, SubCatPageID 
Dim evid1, evid2, evid3
'riscrivere:inutili in questa pagina
Dim TitoloMessaggio, nome, email, tel1
DIm messaggio, destinatari
Dim fromWho, toWho, toBcc, Subject, Body 
Dim blnMail, PresaVisione
Dim i
Dim securityCode, Postback
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim SQL, rs
Dim LinkScheda
'''caso contatta per riga prodotto- in base alla disponibilità
Dim ProdottoID, ProdottoNome, ProdottoPrezzo, qta
Dim pg, strHttp

If ModHttpsAttivo=False Then 
	strHttp = "http"
Else
	strHttp = "https"
End If
backpage = "/easyStore/Contatti.asp"

SchedaID = FixNumInt(Request("SchedaID"),0)
ProdottoID = FixNumInt(Request("ProdottoID"),0)
destinatari = FixNumInt(Request("destinatari"),0)
SettoreNome = Trim(Request("SettoreNome"))
CategoriaNome  = Trim(Request("CategoriaNome"))
SchedaTitolo = Trim(Request("SchedaTitolo"))
CategoriaCOD = Request("CategoriaCOD")
TitoloMessaggio = Trim(Request.Form("oggetto"))
Nome = Trim(Request.Form("Nome") & " " & Request.Form("Cognome"))
email = Trim(Request.Form("Email"))
tel1 = Trim(Request.Form("Tel1"))
messaggio = Trim(Request.Form("Messaggio"))
SchedaIco = Trim(Request.Form("SchedaIco"))
''caso prodotto non disponibile/disp. su ordinazione
ProdottoNome = Trim(Request("ProdottoNome"))
ProdottoPrezzo = Trim(Request("ProdottoPrezzo"))
RigaNote = Trim(Request("RigaNote"))
qta = Trim(Request("qta"))
If qta="" OR IsNUll(qta) OR qta="0" Then qta = "1"
PresaVisione = request("PresaVisione")
securityCode = Trim(Request.Form("securityCode"))
Postback = Trim(Request.Form("CAPTCHA_Postback"))
recaptcha_response_field  = Trim(Request.Form("g-recaptcha-response"))
messaggio = REPLACE(messaggio, vbCrLf, "<br />", 1, -1, 0)  'mantiene "a capo" nel corpo del messaggio"

''*** verifica campi obbligatori
VerificaCampiObbligatori(0)

'*** Scelta destinatari
If bolSceltaDestinatari = True AND destinatari>0 Then
	toWho = arrDestinatari(2,destinatari)
End If
If destinatari = 0 Then toWho = FrmToWho
If CheckMail(toWho)=False Then toWho = cnfEmailCommerce
If lcase(email)="test@aldersoft.com" Then toWho = "test@aldersoft.com" 
toBcc = ""	'sviluppo@aldersoft.com

If messaggio="" OR IsNull(messaggio) OR email="" OR IsNull(email) Then response.redirect "/errore/error403.asp"
ConnectionApri()
If CategoriaCOD<>"" Then
	TrovaNomeCategoriaFull CategoriaCOD,lang
	LinkScheda = CreaLinkStore( NomeCategoriaFull, CategoriaCOD, 1, SchedaTitolo, SchedaID, lang ) 
Else
	LinkScheda = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaID
End If 'ModURLRewrite
LinkScheda = strHttp & "://www." & CDSN & LinkScheda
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
            If PresaVisione<>"True" Then
              errorForm MsgConsensoDati, backpage
            End If
            '*** Restituzione errori da invio file
            If MsgErrore<>"" Then 
              If errore>1 Then errore = 1 'serve per errorform
              MsgErrore = "Uno o più campi obbligatori(<strong>" & MsgErrore  & "</strong>) non sono stati completati"
              errorform MsgErrore, backpage
            End If
    
            '*** Verifica Recaptcha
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
                If TipoUtente>0 Then blnCAPTCHAcodeCorrect=True
                If bolAttivaCaptcha = False Then blnCAPTCHAcodeCorrect=True
                If blnCAPTCHAcodeCorrect=False Then
                  errorform RequiredMsgStr & "[ <strong>" & etiSecurityCode & "</strong> ]" , backpage
                End If
              End If		'Recaptcha
            End If		'*** bolAttivaCaptcha=True

            '*** Altre verifiche
            blnMail = FixBoolean(CheckMail(email))
            If blnMail=False Then
              errorform RequiredMsgStr &  "[ <strong>Email</strong> ] ", backpage
            End If
            If errore=0 Then
              subject = EtiAskInfo
              fromWho = cnfEmailCommerce 'controllo SPAM
              If IsNull(messaggio) OR messaggio="" Then
                  messaggio = " " 
              Else
                  messaggio = FixTesto(messaggio)
                  messaggio = replace(messaggio,vbcrlf,"<br />")
              End If
		          Body = "<p>" & lcase(LData) & ": <strong>" & Now() & "</strong><br />"
              If SchedaIco<>"" AND IsNull(SchedaIco)=False Then 
                Body = Body & "<img src="""& strHttp &"://www." & CDSN & SchedaIco & """ style=""width:200px; height:auto; float:right;"" /> <br /><br />"
              End If
              If nome<>"" AND len(nome)>1 Then Body = Body & "<br />" & lcase(LNomeCompleto) & ": <strong>" & nome & "</strong> <br />"
              Body = Body & "<br />" & "email: <strong>" & email & "</strong><br />"
              If Request.Form("Citta")<>"" Then
                  Body = Body & "<br />" & lcase(LCitta) & ": <strong>" & Trim(Request.Form("Citta")) & "</strong> "
                  If Request.Form("Prov")<>"" Then Body = Body & "<br />" & lcase(LProv) & ": <strong>" & Trim(Request.Form("Prov")) & "</strong> "
              End If
              If tel1<>"" Then
                  Body = Body & "<br />" & lcase(LTel1) & ": <strong>" & tel1 & "</strong><br /> "
              End If
              Body = Body & "<br /><strong>" & nome & "</strong> chiede informazioni sulla scheda: " & CategoriaNome & " - <strong>" & SchedaTitolo &"</strong>"
              '		If ProdottoID<>"" Then
              '			  Body = Body & "&nbsp;articolo: <strong>" & ProdottoNome & " (" & ProdottoID & ")</strong>" 
              '			  Body = Body & "<br />" & lcase(etiPrezzo) &" <strong>" & ProdottoPrezzo & "</strong>" 
              '			  Body = Body & "<br />" & lcase(lquantita) &" <strong>" & qta & "</strong>" 
              '			  Body = Body & "<br />" & lcase(etiNoteRiga) &" <strong>" & RigaNote & "</strong>" 
              '		End If

              Body = Body & "<br /><br />"& LMessaggio & ":  <strong>" & messaggio & "</strong> "
              Body = Body & "<br /><br />SchedaID: <strong>" & SchedaID & "</strong>"
              Body = Body & "&nbsp;<strong><a href=""" & LinkScheda & """>Vai alla scheda</a></strong>"
              Body = Body & "<br /><br />"
              Body = Body & "<br /><br /><br /><p class=""help-text piccolo"">Store "&  Now() & "</p>"
              'EmailApplicaCSS = 0 	'rimuove la formattazione CSS
              ArchiviaMail(email)
              InviaMail fromWho, toWho, toBcc, Subject, Body
              
              '*** Copia all'utente
              Body = "Gentile " & nome & " hai inviato il segunte messaggio:<br>" & Body
              InviaMail fromWho, email, toBcc, Subject, Body
              %>
              <div class="jumbotron"><%= MsgRingraziamentoContatti %><br />
                <div class="text-right"><em><%= st_ragsoc %></em></div>
              </div>
              <%
            End If 
            %>
          </div>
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