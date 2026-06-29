<% 
If TipoUtente = 0 OR Request.Cookies("user")("pdc")="0" Then
	Response.Redirect "/entra"
	Response.End
End If
MostraTopSlider = False
MostraFooter = False 
'If Request.Cookies("NuovoAccount")="1"  Then 
'MostraHeaderMenu = False
ContSize = MenuSxSize + ContSize + MenuDxSize
MenuSxSize = 0
MenuDxSize = 0

IndicizzaMotori = "noindex, nofollow"
%>
