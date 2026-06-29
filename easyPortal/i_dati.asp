<%
Dim PortaleID

PortaleID = rs("PortaleID")
If cbool(rs("POvisibile")) = True Then   
%>
<p class="testo">
  <% If CategoriaID="" OR CategoriaID<>rs("CategoriaID") Then %>
  <a href="/easyPortal/index.asp?CategoriaID=<%= rs("CategoriaID") %>"><b><%= rs("SettoreNome1") %>&nbsp;&raquo;&nbsp;<%= rs("CatNome1") %></b></a><br />
  <% End If %>
  <% If cint(TipoUtente)>90 Then %>
  <a href="/easyPortal/ePMod.asp?ID=<%= PortaleID %>&back=POcerca"><img src="/easyAdmin/images/modifica.gif" alt="Modifica dati" width="16" height="16" align="middle"></a>&nbsp;&nbsp;<a href="/easyPortal/MultiPortaleCanc.asp?PortaleID=<%= PortaleID %>&amp;back=ePcerca"><img src="/easyAdmin/images/cancella.gif" alt="Cancella" width="16" height="16" align="middle"></a>&nbsp;&nbsp;
  <% End If %>
  <b><%= rs("POazienda") %></b> <br />
  <% If len(rs("POdescr"))>0 Then %>
  <%= rs("POdescr") %>
  <% End If %>
  <% If IsNumeric(rs("IDPortaleMappaDett")) AND rs("IDPortaleMappaDett")>0 Then %>
  <br />
  <a href="#" onClick="apriFinestra('/easyPortal/mappa.asp?ID=<%=rs("IDPortaleMappaDett")%>','mappa','width=440,height=440')">mappa</a>
  <% End If %>
  <%= rs("POind") %>&nbsp;<%= rs("POcap") %>&nbsp;<%= rs("POcitta") %>&nbsp;(<%= rs("POprov") %>)<br />
  <% If len(rs("POtel1"))>1 Then %>
  tel: <%= rs("POtel1") %>&nbsp;<%= rs("POtel2") %>&nbsp;<%= rs("POtel3") %>&nbsp;
  <% End If %>
  <% If len(rs("POFax"))>3 Then %>
  fax: <%= rs("POFax") %>
  <% End If %>
  <% If len(rs("POurl"))>1 Then %>
  <a href="http://<%= rs("POurl") %>" target="_blank"><%= rs("POurl") %></a>&nbsp;&nbsp;
  <% End If %>
  <% If len(rs("POemail"))>1 Then %>
&nbsp;&nbsp;&nbsp; <a  href="/easyPortal/MailSendPop.asp?ID=<%=PortaleID%>" onClick="apriFinestra('/easyPortal/MailSendPop.asp?ID=<%=PortaleID%>','scrivi','width=700,height=500'); return false;">invia un'email</a>
  <% End If %>
  <% End If 'VISIBILE %>
</p>
