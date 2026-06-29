<table width="98%" align="center" cellpadding="2" cellspacing="0" id="centrale">
  <tr>
    <td><%
Dim AnagraficaID
Dim IDinserzioni
Dim SQLIns, rsIns

If TipoUtente>=Redazione Then
	AnagraficaID = request("AnagraficaID")
Else
	AnagraficaID = IDutente
End If

SQLIns = "SELECT Portaleinserzioni.InserzioniID, Portaleinserzioni.AnagraficaID, Portaleinserzioni.CategoriaID, Portaleinserzioni.PIdatains, Portaleinserzioni.PIdatamod, Portaleinserzioni.PIdescr, Portaleinserzioni.PItxt1, Portaleinserzioni.PItxt2, Portaleinserzioni.PItxt3, Portaleinserzioni.PInum1, Portaleinserzioni.PInum2, Portaleinserzioni.PInum3, Portaleinserzioni.PIfoto, Categoria.CatNome1, Settore.SettoreNome1, anagrafica.nome, anagrafica.cognome, anagrafica.azienda"
SQLIns = SQLIns & " FROM anagrafica RIGHT JOIN (Settore RIGHT JOIN (Portaleinserzioni LEFT JOIN Categoria ON Portaleinserzioni.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID) ON anagrafica.AnagraficaID = Portaleinserzioni.AnagraficaID"

If cint(TipoUtente)<90 Then
	SQLIns =SQLIns & " WHERE anagrafica.AnagraficaID=" & IDutente
End If
SQLIns =SQLIns & " ORDER BY SettoreNome1, CatNome1"
Set rsIns = Server.CreateObject("ADODB.Recordset")
rsIns.Open SQLIns, Connection, adOpenKeyset, adLockOptimistic 

If rsIns.EOF Then  
%>
      <p > Non sono state ancora pubblicate inserzioni: <br />
        clicca sul pulsante giallo &quot;nuova inserzione&quot; per iniziare
      <hr>
      </p>
      <%
Else
	'Variabili per il paging
	pg = TRIM( Request( "pg" ) )
	IF pg = "" THEN pg = 1
	rsIns.PageSize = 30          ' n° items per ogni pagina
	rsIns.AbsolutePage = pg    ' definisce la pagina corrente di visualizzazione dei record
	'conta=rsIns.RecordCount 
%>
      <TABLE width="100%" cellspacing="0" cellpadding="0">
        <TR>
          <TD valign="top"><%IF rsIns.PageCount > 1 THEN%>
            <blockquote>
              <p class="bkgPage">Pagina:&nbsp; <span class="colorPage">
                <%
	FOR i = 1 to rsIns.PageCount 
		IF i <> cINT( pg ) THEN
	%>
                <A href="/easyPortal/inserzioni/<%= ThisPage %>?pg=<%=i%>&AnagraficaID=<%=AnagraficaID%>"><%=i%></A>&nbsp;
                <% ELSE %>
                <%=i%>&nbsp;
                <% END IF %>
                <% NEXT %>
                </span></p>
            </blockquote>
            <%END IF %>
          </TD>
        </TR>
        <!--  <tr> 
          <td colspan="4"><%' If conta>1 Then %>
            sono presenti&nbsp;<%'= conta %>&nbsp; inserzioni.<br /> <% 'Else  %>
            e' presente una sola inserzione.<br /> <%'End If %> &nbsp; </td>
        </tr> -->
      </table>
      <TABLE width="100%" align="center" cellpadding="1" cellspacing="1" bgcolor="#FFFFFF" id="Elenco">
        <%
'Visualizza elenco
WHILE NOT rsIns.EOF AND rowCount < rsIns.PageSize
	rowCount = rowCount + 1
	IDinserzioni=rsIns("InserzioniID")
%>
        <tr>
          <td width="440"><% If IDutente>=90 Then %>
            <% If len(rsIns("azienda"))>1 Then %>
            <%= rsIns("azienda") %></a>&nbsp;&nbsp;
            <% End If %>
            <%= rsIns("cognome") %>&nbsp;<%= rsIns("nome") %></a><br />
            <% End If %>
            <b><%= rsIns("CatNome1") %></b> <%= rsIns("PIdescr") %> [ <a href="/easyPortal/inserzioni/InsScheda.asp?ID=<%=IDinserzioni%>" onClick="apriFinestra('/easyPortal/inserzioni/InsScheda.asp?ID=<%=IDinserzioni%>','scheda','width=700,height=500'); return false;">scheda</a> ] </td>
          <td width="40" align="center" valign="middle"><button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-toggle="tooltip"><i class="fa fa-refresh fa-lg"></i></button></td>
          <td width="40" align="center" valign="middle"><a href="/easyPortal/inserzioni/InsFotoUp01.asp?ID=<%=IDinserzioni%>"><img src="/easyAdmin/images/foto.gif" alt="Pubblica foto" width="24" height="24"></a></td>
          <td width="40" align="center" valign="middle"><A href="/easyPortal/inserzioni/InsCancella.asp?ID=<%=IDinserzioni%>"><img src="/easyAdmin/images/cancella.gif" alt="Cancella inserzione" width="24" height="24"></A></td>
        </tr>
        <%
	rsIns.MoveNext
WEND
%>
      </TABLE>
      <%
End If 'rsIns.EOF	  
rsIns.Close
Set rsIns = Nothing
%>
    </td>
  </tr>
</table>
