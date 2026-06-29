<%
Function LinkPagamentoPayPal(RifID, strCausale, nAmount, strValuta)
  '*** valori PayPal definiti in cnfCommerce
  'Richiede: cnfCommerce con dati Paypal, ClienteEmail, ClienteLang +  billing_*
  Dim testo
  
  If strValuta = "" Then strValuta = "EUR" 
  If lang = 1 Then
	testo = "<p class=""text-center"" align=""center"">Se non ha già provveduto al pagamento" 
    If PagIBAN<>"" Then
        testo = testo & " può effetture un bonifico utilizzando le seguenti coordinate bancarie " & PagIBAN & "<br>oppure "
    End If
    testo = testo & " può pagare direttamente tramite PAYPAL: <br>per procedere clicchi sul link sottostante.<br><br>" 
  Else
	testo = "<p class=""text-center"" align=""center"" >If you haven’t completed your payment yet, please click on the link below.<br><br>" 
  End If
  testo = testo & "<a href=""https://www.paypal.com/cgi-bin/webscr?cmd=_xclick"
  testo = testo & "&business=" & PagCoordinate
  testo = testo & "&amount="& nAmount
  testo = testo & "&currency_code=" & UCASE(strValuta)
  testo = testo & "&item_name="& strCausale
  testo = testo & "&paymentaction=sale"
  testo = testo & "&return=https://www."& CDSN & "/pagamenti/confermata.asp"
  testo = testo & "&cancel_return=https://www."& CDSN &"/pagamenti/annullata.asp"
  testo = testo & "&email=" & email
  testo = testo & "&no_shipping=2&no_note=1&lc=it&charset=utf-8"
  testo = testo & """><img src=""https://www.paypalobjects.com/it_IT/i/btn/btn_paynowCC_LG.gif"" border=""0"" /></a>"& vbcrlf
  LinkPagamentoPayPal = testo
END Function

If errore=0 Then
	testo = testo & "<p><strong>"& UCASE(SchedaTitolo) &"</strong></p>" 
    testo = testo & "<p>"& LNomeCompleto &": " & cognome & " " & nome
	testo = testo & "<br>"& LCodFisc&": " & codfisc & "<br>"
    testo = testo & "<br>Email: " & email
	testo = testo & "<br>"& LIndirizzo&": " & indirizzo & " " & cap & " " & citta
	testo = testo & "<br>"& LTel1 &": " & tel1 & " " & tel2 
	testo = testo & "<hr><p>"& LMessaggio &": " & messaggio & "</p><hr>"
	'testo = testo & "<br>"& etiPagamentoModalita &": PAYPAL"
    testo = testo & "<p><strong>"& LImporto &":" & euro(ImportoTot) & " euro</strong></p>" 
	
	'*** MAIL 2 ADMIN
	Subject = "Acquisto " & UCASE(SchedaTitolo)
    fromWho = AdminMail
    toWho = cnfEmailCommerce
	toBcc = ""		'sviluppo@aldersoft.com
	Body = testo

	'toWho = "test@aldersoft.com"
    InviaMail fromWho, toWho, toBcc, Subject, Body   

	'*** MAIL CLIENTE
  	toWho = email
	'toBcc = ""		'silvia@aldersoft.com
    Body = "<p>Gent. " & nome & " " & cognome
    Body = Body & "<br>hai chiesto di acquistare <strong>"& UCASE(SchedaTitolo) &"</strong><br>" & SchedaDescr
	Body = Body & testo
	
	Body = Body & LinkPagamentoPayPal(SchedaID, SchedaTitolo, ImportoTot, "EUR")
	Body = Body & "<br><br>Cordiali Saluti<br>"
	
	'toWho = "silvia@aldersoft.com"
	InviaMail fromWho, toWho, toBcc, Subject, Body
    If errore = 0 Then 		  
	    Response.Write "<p align=""center"">La richiesta di acquisto è stata inoltrata, grazie per l'interesse dimostrato.</p>"
	    Response.Write "<p align=""center""><strong>L'importo da pagare  di " & euro(ImportoTot) & " Euro</strong>"
	    Response.Write "<p align=""center"">Per ogni dubbio o chiarimento contatta la Redazione.</p>"
		If PagIBAN<>"" Then
            Response.Write "<p class=""text-center"">E' possibile pagare tramite bonifico utilizzando le seguenti coordinate bancarie<br> <strong>" & PagIBAN & "</strong><br><br>oppure "
        End If
        Response.Write "<p class=""text-center"">Per procedere immediatamente con PayPal clicca qui sotto.<br><br></p>"
	    %>
        <form action="https://www.paypal.com/cgi-bin/webscr" method="post">
        <div class="text-center">
            <input type="hidden" name="cmd" value="_xclick" />
            <input type="hidden" name="item_name" value="<%= SchedaTitolo %>" />
            <input type="hidden" name="item_number" value="<%= SchedaID %>" />
            <input type="hidden" name="business" value="<%= PagCoordinate %>" />
            <input type="hidden" name="quantity" value="<%= copie %>" />
            <input type="hidden" name="amount" value="<%= FixDecimal4Calc(ImportoTot,-1) %>" />
            <input type="hidden" name="no_shipping" value="2" />
            <input type="hidden" name="no_note" value="1" />
            <input type="hidden" name="currency_code" value="EUR" />
            <input type="hidden" name="lc" value="IT" />
            <input type="hidden" name="bn" value="PP-BuyNowBF:btn_paynowCC_LG.gif:NonHostedGuest">
    		<input type="image" src="https://www.paypal.com/it_IT/IT/i/btn/btn_paynowCC_LG.gif" name="submit" alt="Paga con Paypal">
            <img align="center" alt="Paga con Paypal" src="https://www.paypal.com/it_IT/i/scr/pixel.gif" width="1" height="1">
        </div>
        </form>
     <%
	End If 'errore
End If
%>