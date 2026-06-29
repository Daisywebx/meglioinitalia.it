<% 
ConfigMetaArr()

Dim metaInizioTitle, metaTitle, metaDescription, metaKeywords
Dim rsCnfMeta, SqlCnfMeta

Set rsCnfMeta = Server.CreateObject("ADODB.Recordset")
SqlCnfMeta = "SELECT metaInizioTitle, metaTitle, metaDescription, metaKeywords FROM cnfMetaTag WHERE metaLang=" & ActiveLang
rsCnfMeta.Open SqlCnfMeta, Connection, adOpenStatic, adLockReadOnly 
IF rsCnfMeta.EOF THEN
	metaInizioTitle = ""
	metaTitle = ""
	metaDescription = ""
	metaKeywords = ""
Else
	metaInizioTitle = rsCnfMeta("metaInizioTitle")
	metaTitle = rsCnfMeta("metaTitle")
	metaDescription = rsCnfMeta("metaDescription")
	metaKeywords = rsCnfMeta("metaKeywords")
End If
rsCnfMeta.close
Set rsCnfMeta = Nothing

'*** aggiorno variabili per Snippet con valori predefiniti
defaultTitle = metaTitle
defaultDescription = 	metaDescription
%>
<table width="98%" class="table" cellspacing="1" cellpadding="2" align="center">
  <tr>
    <td>Nome Azienda</td>
    <td><%= metaInizioTitle %></td>
  </tr>
  <tr>
    <td><span class="btn btn-danger" title="<%= etiSEO1 %>" style="padding:2px 4px;"><img src="/easyAdmin/dashboard/images/icoSEO1.png"></span></td>
    <td><%= metaTitle %></td>
  </tr>
  <tr>
    <td><span class="btn btn-warning" title="<%= etiSEO2 %>" style="padding:2px 4px;"><img src="/easyAdmin/dashboard/images/icoSEO2.png"></span></td>
    <td><%= metaDescription %></td>
  </tr>
</table>
<% If (metaTitle="" OR metaInizioTitle="" OR metaDescription="" OR metaKeywords="" OR (Len(defaultTitle)+Len(metaInizioTitle))<20) AND TipoUtente=100 Then %>
      <p><span class="evidword">&nbsp;<% If lang>1 Then %>Please note: default website keywords seem to be incomplete or missing<% Else %>Attenzione! Le parole chiave sembrano incomplete o mancanti
<% End If %></span></p>
<% End If %>
