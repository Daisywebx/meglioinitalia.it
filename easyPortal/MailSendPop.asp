<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyAdmin/function/fncMail.asp"-->
<% 
'*** Layout
ContSize = ContSize + MenuSxSize + MenuDxSize
MenuSxSize = 0
MenuDxSize = 0
TopPaginaBasso = True 
%>
<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title>Invia una mail</title>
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
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" --> 
        <% 
Dim AnagraficaID
Dim SQL, rs
Dim conferma
Dim InviaMail
Dim messaggio, mittente, destinatario

azione = "verifica"
backpage = "javascript:close.window;"
AnagraficaID = Request("ID")
conferma = Request("conferma")
messaggio = Request("messaggio")
mittente = Request("mittente")
If AnagraficaID="" Then
	Response.Write "Manca l'ID dell'iscritto"
	Response.End
End If
If messaggio = "" Then
	errore = errore + 1
End If
If mittente = "" OR CheckMail(mittente)=False Then
	errore = errore + 1
End If
SQL="SELECT PortaleID, POemail, POAzienda FROM Portale  WHERE PortaleID=" & AnagraficaID
%>
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%  
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

If rs.EOF Then
	errorform "Siamo spiacenti ma l'indirizzo indicato non risulta nel nostro archivio", backpage
Else
	destinatario = rs("POemail")
	If destinatario = "" Then
		errore = errore + 1
	End If
	If cbool(conferma)=True AND errore = 0 Then
		'******invio mail per l'autore del brano commentato              
		Set InviaMail = CreateObject("CDONTS.NewMail")
		InviaMail.From = mittente
		InviaMail.To = destinatario
		InviaMail.Bcc = ""	'"test@aldersoft.com"
		InviaMail.Subject = "Messaggio da " & CDominio
		InviaMail.BodyFormat = 0 '1=formato testo
		InviaMail.MailFormat = 0 '1=formato testo
		InviaMail.Importance = 2 '0=priorit&agrave; bassa
		InviaMail.Body = messaggio
		InviaMail.Send
		Set InviaMail = Nothing
		Response.Write "La mail &egrave; stata inviata"
	Else
%>
        <form action="/easyPortal/MailSendPop.asp" method="post" name="scrivi" id="scrivi">
          <table width="100%" cellspacing="4" cellpadding="2" align="center">
            <tr> 
              <td colspan="2"><p><b>Scrivi a <%= rs("POazienda") %></b></p>
                <p>&nbsp;</p></td>
            </tr>
            <tr> 
              <td valign="top" class="label"> messaggio </td>
              <td>&nbsp; <textarea name="messaggio" cols="60" rows="4"><%= messaggio %></textarea>              </td>
            </tr>
            <tr> 
              <td valign="top" class="label">il tuo nome </td>
              <td>&nbsp; <input name="nome" type="text" value="<%= nomeutente %>" size="40" /></td>
            </tr>
            <tr> 
              <td valign="top" class="label">il tuo indirizzo email: </td>
              <td>&nbsp; <input name="mittente" type="text" value="<%= mittente %>" size="40" />              </td>
            </tr>
            <tr> 
              <td colspan="2" ><input name="conferma" type="hidden" value="True" /> 
                <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>" /> 
                <input type="submit" value="invia" /> &nbsp;</td>
            </tr>
          </table>
        </form>
        <%
	End If 'conferma
	If errore>0 AND cbool(conferma)=True Then
		errorform "<p>Si sono verificati degli errori. <br />Ricordati che non &egrave; possibile inviare la mail se il messaggio &egrave; vuoto o se non hai inserito il tuo indirizzo email.", backpage
	End If
End If 'rs.EOF
rs.Close
Set rs = Nothing
%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
        <!-- #EndEditable --> </main>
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
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
