<% 
If TipoUtente>50 Then 
    Dim mdltesto
    Dim mdlcart

    mdlcart = FixNumInt(request("cart"),0)      '*** articolo messo in carrello
    If mdlcart>0 AND DateDiff("D","28/08/2023", Date())<0  Then     '*** data di scadenza

        mdltesto = "<p>Vi comunichiamo che a causa delle temperature elevate&nbsp;</p>"&_
        "<p ><strong>le spedizioni verranno sospese da mercoledì 2/8 al 27/8. </strong></p>" &_
        "<p>Il servizio verrà regolarmente riattivato da lunedì 28/8.</p>" 

        CreaPopupInfo "mdlSummer2023", "danger", "Agosto 2023", mdltesto
        strJavascriptOnInit = strJavascriptOnInit & "$(""#mdlSummer2023"").modal('show');"
    End If
End If
%>