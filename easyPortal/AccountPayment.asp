<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<!--#include virtual="/easyCommerce/setup/CnfCommerce.asp"-->
<!--#include virtual="/easyCommerce/setup/fncOrdini.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3
TitoloPagina = "Paga con Paypal"
defaultTitle = TitoloPagina

Dim AnagraficaID, PortaleID, OrdineID, ProdottoID
Dim POAzienda, POdescr, POTipo
'Dim billing_address, billing_city, billing_country, billing_state,billing_zip, billing_phone_a
Dim billing_AnagraficaID, billing_Email', billing_first_name, billing_last_name
Dim SQL, rs
Dim nomeriga, importoriga
Dim conta
Dim i
Dim PagamentoCoord
	
PagamentoCoord = "paypal@mercatorionale.com"
If TipoUtente>=50 Then
	billing_AnagraficaID = FixNumInt(request("AnagraficaID"),0)
Else
	billing_AnagraficaID = IDUtente
End If
PortaleID = FixNumInt(request("PortaleID"),0)
ProdottoID = FixNumInt(request("ProdottoID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'*** Dati portale
SQL = "SELECT PortaleID, PoAzienda FROM Portale"
If PortaleID = 0 Then
	SQL = SQL &  " WHERE AnagraficaID=" & AnagraficaID 
Else
	SQL = SQL &  " WHERE PortaleID=" & PortaleID 
End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	errore = errore + 1
	msgErrore = etiPortaleAzienda & ": " & msgNoRecords
Else
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
End If
TitoloPagina = PoAzienda
rs.close

SQL = "SELECT ProdNome_it, `ProdPrezzo` FROM `catprodotti` WHERE ProdottoID=" & ProdottoID
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	nomeriga = rs("ProdNome_it")
	importoriga = rs("ProdPrezzo")
End If
rs.close

' Crea Ordine
'*** Begin A Transaction
If billing_AnagraficaID>0 AND importoriga>0 Then 
  Connection.BeginTrans
  '*** Crea un nuovo ordine
  SQL = "INSERT INTO ComOrdine(OrdAnagraficaID, OrdData, PagamentiID, SpedCostiID, Ordstatus, OrdTotMerce, OrdImpTot) VALUES ("&billing_AnagraficaID&",Now(),7,0,2,"&importoriga&","&importoriga&") "
  rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic  
  
  '*** Rileva l'ultimo ID
  SQL = "SELECT @@identity"
  rs.Open SQL, Connection
  OrdineID = cdbl(rs(0))
  rs.Close
  
  SQL = "INSERT INTO ComOrdineRighe (OrdineID,OrdProdottoID,OrdRDescr1,OrdRquantita,OrdRimporto, OrdRprezzo,OrdRImponibile,OrdRPercIvaApplicata,OrdRPrezzoListino ) VALUES("& OrdineID&","&ProdottoID&",'"&nomeriga&"',1,"&importoriga&","& importoriga&",'"& replace(calcolaimponibile(importoriga,22),",",".") &"',22,"&importoriga&")"
'  Response.Write(SQL)
'  Response.End
  rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic  

  If err>0 Then
	  Connection.RollBackTrans
	  errorForm "Si è verificato un errore: l'ordine non è stato registrato", backpage
  Else
	  Connection.CommitTrans 
  End If

  '***Billling
  SQL = "SELECT `Nome`, `Cognome`, `Azienda`, `AziendaCodFisc`, `AziendaPiva`, `Indirizzo`, `indirizzo2`, `Cap`, `Citta`, `Provincia`, `Nazione`, `Email`, tel1 FROM `anagrafica` WHERE AnagraficaID=" & billing_AnagraficaID
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  If rs.EOF Then
	  errore = errore + 1
	  msgErrore = etiPortaleAzienda &": " & msgNoRecords
  Else
	  billing_first_name = rs("Nome")
	  billing_last_name = rs("Cognome") & " " & rs("Azienda")
	  billing_Email = rs("Email")
	  billing_address = rs("Indirizzo")
	  billing_city = rs("Citta")
	  billing_country = rs("Nazione")
	  billing_state = rs("Provincia")
	  billing_zip = rs("Cap")
	  billing_phone_a= rs("tel1")
  End If
  rs.close
  Set rs = Nothing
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
          
            <!--#include virtual="/easyUsers/menu/breadcrumbs_inc.asp"--> 
          <div id="newscont">
          
         <div class="evidenza text-center">Stai pagando <strong><%= importoriga %>€</strong> a <%= ucase(CDSN) %> <br>per l'acquisto di <%= nomeriga %>
<br>&nbsp;</div>
          
          
<div class="text-center">

<form action="<%= cartPayPal_url %>" method="post" target="_blank">
  <input type="hidden" name="cmd" value="<%= cartPayPal_cmd %>" />
  <input type="hidden" name="business" value="<%= PagamentoCoord %>" />
  <input type="hidden" name="item_name" value="Acquisto Crediti" />
  <input type="hidden" name="invoice" value="<%= OrdineID %>" />
  <input type="hidden" name="amount" value="<%= importoriga %>" />
  <input type="hidden" name="no_shipping" value="1" />
  <input type="hidden" name="no_note" value="1" />
  <input type="hidden" name="currency_code" value="EUR" />
  <input type="hidden" name="charset" value="utf8" />
  <input type="hidden" name="paymentaction" value="<%= paymentaction_Value %>">
  <input type="hidden" name="notify_url" value="<%= cartURLEsito %>" />
  <input type="hidden" name="return" value="<%= cartURLConferma %>" />
  <input type="hidden" name="cancel_return" value="<%= cartURLErrore %>" />
  <input type="hidden" name="email" value="<%= billing_email %>" />
  <input type="hidden" name="address1" value="<%= billing_address %>" />
  <input type="hidden" name="address2" value="" />
  <input type="hidden" name="city" value="<%= billing_city %>" />
  <input type="hidden" name="country" value="<%= billing_country %>" />
  <input type="hidden" name="first_name" value="<%= billing_first_name %>" />
  <input type="hidden" name="last_name" value="<%= billing_last_name %>" />
  <input type="hidden" name="state" value="<%= billing_state %>" />
  <input type="hidden" name="zip" value="<%= billing_zip %>" />
  <input type="hidden" name="night_phone_a" value="<%= billing_phone_a %>" />
  <input type="hidden" name="lc" value="IT" />
  <input type="hidden" name="bn" value="PP-BuyNowBF:btn_paynowCC_LG.gif:NonHostedGuest">
  <input type="image" src="https://www.paypal.com/it_IT/IT/i/btn/btn_paynowCC_LG.gif" name="submit" alt="PayPal - Il sistema di pagamento online più facile e sicuro!">
  <img alt="" src="https://www.paypal.com/it_IT/i/scr/pixel.gif" width="1" height="1">
</form>
</div>
</div><!--//newscont-->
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