<% 
Dim PortaleID, POAzienda, EsercenteID, POTipo
Dim bolAcconto, bolAcquisto, bolPagoBancomat
Dim Tel1, Tel2, Tel3, Fax, Email, Email2, Txt1, Bool1, Bool2, Bool3
Dim AccountPayPal, PercentPayPal
'Dim arrRecord, totRecord
Dim LinkMappa
Dim ContaProdotti

If RilevaMobile=True Then
	LinkMappa = "/easyPortal/AccountMappaSimple.asp"
Else
	LinkMappa = "/easyPortal/AccountMappa.asp"
End If


'POPeriodoProvaInizio
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT Portale.PortaleID, PoAzienda, PoTipo, POPeriodoProva, bolAcconto, bolAcquisto, bolPagoBancomat, Portale.AnagraficaID FROM Portale Left Join CatSchede on Portale.AnagraficaID=CatSchede.AnagraficaID"
SQL = SQL &  " WHERE CatSchede.SchedaID=" & SchedaID

'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If Not rs.EOF Then
  PortaleID = rs("PortaleID")
  POAzienda = rs("POAzienda")
  POTipo = rs("POTipo")
  bolAcconto = rs("bolAcconto")
  bolPagoBancomat = rs("bolPagoBancomat")
  bolAcquisto = rs("bolAcquisto")
  EsercenteID = rs("AnagraficaID")
  
Else
	PortaleID = 0
End If
rs.close
If portaleID<>49 Then
If PortaleID > 0 Then 
	'SQL = "SELECT ID, giorno, mercatonome, CONCAT_WS(' ', citta, indirizzo, indirizzo2) FROM portalexgiorni WHERE PortaleID=" & PortaleID & " ORDER BY list"
	SQL = "SELECT ID, giorno, mercatonome, citta FROM portalexgiorni WHERE PortaleID=" & PortaleID & " ORDER BY list"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		arrRecord = rs.GetRows()
		totRecord = ubound(arrRecord, 2)
	Else
		totRecord = -1
	End If	
	rs.close
	
	SQL = "SELECT Tel1, Tel2, Tel3, Fax, Email, Email2, Txt1, Txt2, Txt3, SitoWeb, Anagrafica.PercentPayPal, Anagrafica.Bool1, Anagrafica.Bool2, Anagrafica.Bool3, Anagrafica.AccountPayPal FROM anagrafica WHERE AnagraficaID=" & EsercenteID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		Tel1 = rs("Tel1")
		Tel2 = rs("Tel2")
		Tel3 = rs("Tel3")
		Bool1 = rs("Bool1")
		Bool2 = rs("Bool2")
		Bool3 = rs("Bool3")
		Fax = rs("Fax")
		Email = rs("Email")
		Email2 = rs("Email2")
		Txt1 = rs("Txt1")
		AccountPayPal = rs("AccountPayPal")
		PercentPayPal = rs("PercentPayPal")
		
		
		If Bool1 = "0" Then Tel3 = ""		'whatsApp
		If Bool3 = "0" Then Email = ""		'Email
		bolAcconto = "NO"
		If POTipo = 3 Then 
			bolAcquisto = "SI"
		Else
			bolAcquisto = "NO"
		End If
		If bolAcquisto = "SI" AND AccountPayPal<>"" Then
		  If PercentPayPal>0 Then bolAcconto = "SI"
		End If
	End If	
	rs.close
	
	SQL = "SELECT COUNT(SchedaID) as conta FROM CatSchede WHERE  SchVisibile='1' AND PortaleID=" & PortaleID
	rs.Open SQL, Connection
	ContaProdotti = cdbl(rs("conta"))
	rs.close

%>

<div class="clear"></div>
<div class="dati_esercente">
  <div class="row">
    <div class="col-md-12">
      <h3 >IN VENDITA PRESSO</h3>
      
      <h2><%= POAzienda %>&nbsp;&nbsp;&nbsp;
<button class="btn btn-sm btn-default" type="button" onClick="goToURL('parent','/easyPortal/Scheda.asp?ID=<%= PortaleID %>');return false">Vedi</button>
</h2>
      </div>
    <div class="col-md-6">
      <h3>Dove e quando</h3>
      <ul class="list-unstyled">
        <% For i=0 to TotRecord %>
        <li><span class="giorno" style="display: inline-block;width: 100px; height: 30px;"><%= UCASE(arrRecord(1,i)) %></span> <a href="#" data-fancybox data-type="iframe" data-src="<%= LinkMappa %>?PortaleID=<%= PortaleID %>&AddressID=<%= arrRecord(0,i) %>" target="_blank"><%= arrRecord(3,i) %> <strong><%= UCASE(arrRecord(2,i)) %></strong></a></li>
        <% Next %>
      </ul>
      <p><em>Clicca sull'indirizzo per vedere il percorso su mappa.</em></p>
    </div >
  <!--  <div class="col-md-4">
      <div>
        <h3 >CHIEDI INFORMAZIONI</h3>
        <ul class="list-unstyled">
          <% If Tel1<>"" AND Bool2 = "1" Then %>
          <li>TEL: <a href="tel:<%= Tel1 %>"><%= Tel1 %></a></li>
          <% End If %>
          <% If Tel2<>"" Then %>
          <li>TEL: <a href="tel:<%= Tel2 %>"><%= Tel2 %></a></li>
          <% End If %>
          <% If Bool1="1" Then %>
          <li>WHATSAPP: <a href="https://wa.me/<%= st_Whatsapp %>?text=<%= Server.urlEncode("Ho visto il tuo sito e volevo contattarti") %>" class="whatsapp_link"><i class="fa fa-lg fa-whatsapp" aria-hidden="true"></i> + <%= Tel1 %></a> </li>
          <% End If %>
          <% If Email<>"" Then %>
          <li>Email: <a href="mailto:<%= Email %>"><%= Email %></a></li>
          <% End If %>
          <% If Email2<>"" Then %>
          <li>Email: <a href="mailto:<%= Email2 %>"><%= Email2 %></a></li>
          <% End If %>
          <% If Txt1<>"" Then %>
          <li>Messenger: <a href="http://<%= Txt1 %>" target="_blank"><%= Txt1 %></a></li>
          <% End If %>
        </ul>
      </div>
    </div >-->
    <div class="col-md-6">
      <h3>ACCETTA</h3>
      <div >
        <table class="table table-striped">
          <tbody>
            <tr>
              <td>ACCONTO</td>
              <td><strong><%= bolAcconto %></strong></td>
            </tr>
            <tr>
              <td>ACQUISTO ONLINE</td>
              <td><strong><%= bolAcquisto %></strong></td>
            </tr>
            <tr>
              <td>PAGOBANCOMAT</td>
              <td><strong>
                <% If bolPagoBancomat="0" Then %>
                NO
                <% Else %>
                SI
                <% End If %>
                </strong></td>
            </tr>
          </tbody>
        </table>
      </div>
    </div >
  </div >
</div>
<% End If 'PortaleID <> 49 %>
<% End If 'PortaleID > 0%>