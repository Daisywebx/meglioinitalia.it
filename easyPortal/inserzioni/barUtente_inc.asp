<%  
Dim larg
'If Portaleins=True AND Portalenews=True Then
	larg = "20%"
'Else
	'larg = "33%"
'End If
%>
<table width="100%">
  <tr> 
    <td width="<%= larg %>" class="button"><a class="buttonlink" href="/easyUsers/UtentePdc.asp">Pannello 
      di controllo</a></td>
    <td width="<%= larg %>" class="button"><a class="buttonlink" href="/easyUsers/UtenteMod.asp">Dati 
      iscrizione</a></td>
    <% If Portaleins=True Then %>
    <td width="<%= larg %>" class="button"><a class="buttonlink" href="/easyPortal/inserzioni/InsModifica.asp">Nuova 
      inserzione</a></td>
    <% End If %>
    <% If Portalenews=True Then %>
    <td width="<%= larg %>" class="button"><a class="buttonlink" href="/easyPages/RdzCreaPagina.asp">Nuova 
      Pagina</a></td>
  </tr>
  <% End If %>
</table>

