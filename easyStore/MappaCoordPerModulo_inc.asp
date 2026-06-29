<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<% 
Dim arrNazione, totNazione
'Dim arrProv, totProv

arrProv = CreaArrayProv("")
arrNazione = CreaArrayNazioni("")	
%>
<div class="h_title3">Posizionamento su mappa</div>

<div class="no-table-mobile">
<table class="table table-bordered">
  <tr>
    <th width="30" class="hidden-xs text-right"><%= rowCount %>
      <% rowCount=rowCount+1 %></th>
    <th class="th-label"><%= etiMappe %> / <%= etiZona %><br />
                  [ <a href="/easyStore/map/MappeMod.asp"><%= etiElenco %> <%= etiMappe %></a> ]</th>
    <th class="th-help" align="center">&nbsp;</th>
    <td colspan="2"><% CreaSelectElencoMappe 0, 2 'ModuloID, liv %></td>
    </tr>
  <% If OpzMappaStoreIndirizzo=True Then %>
  <tr>
    <th width="30" class="hidden-xs text-right"><%= rowCount %>
      <% rowCount=rowCount+1 %></th>
    <th class="th-label"><%= Lindirizzo %></th>
    <th width="30" class="th-help" align="center">&nbsp;</th>
    <td colspan="2"><input name="indirizzo" type="text" class="form-control" id="indirizzo" value="<%= indirizzo %>" size="50" /></td>
    </tr>
  <% End If ''OpzMappaIndirizzo %>
  <% If OpzMappaStoreCap = True Then %>
  <tr>
    <th width="30" class="text-right"><%= rowCount %>
      <% rowCount=rowCount+1 %></th>
    <th class="th-label"><%= LCap %></th>
    <th width="30" align="center" class="th-help">&nbsp;</th>
    <td colspan="2"><input name="cap" type="text" class="form-control" id="cap" value="<%= cap %>" size="10" /></td>
    </tr>
  <% End If'' OpzMappaIndirizzoFull %>
  <tr>
    <th width="30" class="hidden-xs text-right"><%= rowCount %>
      <% rowCount=rowCount+1 %></th>
    <th class="th-label"><%= LCitta %></th>
    <th width="30" class="th-help" align="center"><% MsgHelpTesto = "Il posizionamento automatico avverrà solo compilando i campi <strong>nella grafia conosciuta da Google Maps</strong>(verificare prima su Google Maps in caso di dubbi).<br />Esempio:<ul><li>scrivere <strong>London</strong> e non Londra</li><li>scrivere <strong>Sweden</strong> e non Svezia</li></ul>"
		Response.Write(FncIconHelp(MsgHelpTesto))%></th>
    <td colspan="2"><input name="Citta" type="text" class="form-control" id="Citta" value="<%= citta %>" size="40" /></td>
    </tr>
  <% If OpzMappaStoreProv=True Then %>
  <tr>
    <th width="30" class="text-right"><%= rowCount %>
      <% rowCount=rowCount+1 %></th>
    <th class="th-label"><span <%= MostraEtiProv %>> <%= LProv %></span></th>
    <th width="30" align="center" class="th-help">&nbsp;</th>
    <td colspan="2"><select size="1" name="prov" id="prov" class="form-control">
      <option value="" <%= selected(prov, "00") %>> <%= lscegli %> </option>
      <option value="0" <%= selected(prov, "0") %>>Outside Italy</option>
      <% For i=0 to TotProv %>
      <option value="<%= arrProv(0, i) %>" <%= selected(prov, arrProv(0,i)) %>><%= arrProv(1, i) %> </option>
      <% Next %>
    </select></td>
    </tr>
  <% End If %>
  <% If OpzMappaStoreNazione Then %>
  <tr>
    <th width="30" class="hidden-xs text-right"><%=rowCount%>
      <%rowCount=rowCount+1%></th>
    <th class="th-label"><%= LNazione %></th>
    <th class="th-help" width="30" align="center">&nbsp;</th>
    <td colspan="2"><select size="1" name="Nazione" id="Nazione" class="form-control">
      <option value="" <%= selected(Nazione, "") %> > <%= lscegli %> </option>
      <% For i=0 to UBOUND(arrNazione,2) %>
      <option value="<%= arrNazione(0,i) %>" <%= selected(Nazione, arrNazione(0,i)) %>> <%= FncDescrBreve(arrNazione(1,i),3) %> </option>
      <% Next %>
    </select></td>
    </tr>
  <% End If %>
</table>

</div>
<!--notablexs-->
