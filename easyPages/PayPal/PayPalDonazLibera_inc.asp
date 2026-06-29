<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<% 
Dim prezzo, causale
Dim cartURLErrore

prezzo = 0
cartURLErrore = "www."& CDSN & "/easyPages/PayPal/EsitoKo.asp"
If ModHttpsAttivo=False Then 
	cartURLErrore = "http://" & cartURLErrore
Else
	cartURLErrore = "https://" & cartURLErrore
End If

PageID = FixNumInt(Request.QueryString("PageID"),0)

SELECT CASE PageID
	CASE 46
	causale = "Aiutare i bambini malati e le famiglie"
	
	CASE 47
	causale = "Proseguire la Ricerca contro le Malattie Renali"
END SELECT


%>
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title><%= causale %></title>
<link rel="stylesheet" type="text/css" href="/js/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/Pagine/css/stile.css">
</head>
<body>
<div class="paypal-cont">
  <form action="https://www.paypal.com/cgi-bin/webscr" method="post" target="_top">
    <input type="hidden" name="cmd" value="_donations" />
    <input type="hidden" name="cancel_return" value="<%= cartURLErrore %>">
    <input type="hidden" name="business" value="<%= cnfEmailCommerce %>" />
    <input type="hidden" name="item_name" value="<%= causale %>" />
    <input type="hidden" name="lc" value="IT">
    <input type="hidden" name="currency_code" value="EUR" />
    <div class="text-center">
    <input type="image" src="https://www.paypalobjects.com/it_IT/IT/i/btn/btn_donateCC_LG.gif" border="0" name="submit" title="PayPal - The safer, easier way to pay online!" alt="Donate with PayPal button" />
    <img alt="" border="0" src="https://www.paypal.com/it_IT/i/scr/pixel.gif" width="1" height="1" /></div>
  </form>
</div>
<!--paypal-cont-->
</body>
</html>