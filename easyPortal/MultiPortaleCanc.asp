<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 3

bcLiv2 = "Operazioni batch"
TitoloPagina = "Cancellazione multipla"

Dim PortaleID
Dim CBCancellaz
Dim record, arrRecords, TotRecords
Dim stringa
Dim arrFoto, TotFoto
Dim SQL, rs
Dim fs, nomefile
Dim ArrDati, TotDati
Dim conferma
Dim i
Dim item
Dim TabSel
Dim Paramback
Dim strSchedeSel		'serve per TabBox


TabSel = 3 
i = 0
stringa = ""
azione = "verifica"

CBCancellaz = Trim(Request.Form("CBCancellaz"))
If CBCancellaz="" Then CBCancellaz = Request("PortaleID")
conferma = Trim(Request.Form("conferma"))
Paramback = Request("ParamPage")

backpage = "ePElenco.asp?" & Paramback
If request("back")="pub" Then backpage = "/easyPortal/Scheda.asp?PortaleID=" & CBCancellaz

strSchedeSel = CBCancellaz
ConnectionApri()
%>
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->
<div class="tabbox"> 
	<!--#include virtual="/easyPortal/menu/TabBoxBatch_inc.asp"-->
	<div class="tab-content">
	<%
	If CBCancellaz<>"" Then
		arrRecords = split(CBCancellaz,",",-1,1)
		TotRecords = UBound(arrRecords)
		For each record in arrRecords
			If stringa<>"" Then 
				stringa = stringa & " or "
			End If
			stringa = stringa & "Portale.PortaleID=" & record
		Next
		Set rs = Server.CreateObject("ADODB.Recordset")
		SQL = "SELECT Portale.PortaleID, PoAzienda, POUrl, POFoto1, TblRelazioni.MappaCoordID"
		SQL = SQL & " FROM Portale LEFT JOIN TblRelazioni ON Portale.PortaleID = TblRelazioni.PortaleID"
		SQL = SQL & " WHERE " & stringa
	'	Response.Write(SQl)
	'	Response.End
		rs.Open SQL, Connection
		If rs.EOF then
			rs.close
			TotDati = -1
			errorform "La pagina selezionata non &egrave; presente nell'elenco oppure non sei autorizzato alla cancellazione della pagina scelta.", backpage
		Else 
			'Raccolta DatiSchede
			ArrDati = rs.GetRows()
			TotDati = UBOUND(ArrDati,2)
			rs.close
		End If
		Set rs = Nothing
	Else
		errorform "Nessuna scheda selezionata", BackPage
	End If

	If errore = 0 Then
		If conferma = "True" Then
			Set fs = Server.CreateObject("Scripting.FileSystemObject")
			For i = 0 TO TotDati
				'cancella righe tabelle correlate
				SQL = "DELETE FROM TblRelazioni WHERE PortaleID=" & ArrDati(0,i)
	'			Response.Write(SQL & "<br />")
	'			Response.End
				Connection.Execute SQL
				
				
				SQL = "DELETE FROM portalexcategoria WHERE PortaleID=" & ArrDati(0,i)
				Connection.Execute SQL
				
				SQL = "DELETE FROM portalexgiorni WHERE PortaleID=" & ArrDati(0,i)
				Connection.Execute SQL
				
				SQL = "DELETE FROM CatSchede WHERE PortaleID=" & ArrDati(0,i)
				Connection.Execute SQL
				SQL = "DELETE catProdotti.* FROM catProdotti LEFT JOIN CatSchede ON CatProdotti.SchedaID=CatSchede.SchedaID  WHERE IsNull(CatSchede.SchedaID)"
				Connection.Execute SQL
				
				
				SQL = "DELETE Mappacoord.* FROM MappaCoord LEFT JOIN TblRelazioni ON Mappacoord.MappaCoordID=TblRelazioni.MappaCoordID WHERE TblRelazioni.PortaleID=" & ArrDati(0,i)
				Connection.Execute SQL
				
				If ArrDati(4,i)<>"" AND Not IsNull(ArrDati(4,i)) Then
					SQL = "DELETE FROM MappaCoord WHERE MappaCoordID=" & ArrDati(4,i)
					'Response.Write(SQL & "<br />")
					Connection.Execute SQL
				End If
				If errore=0 Then 
					SQL = "DELETE FROM Portale WHERE PortaleID=" & ArrDati(0,i)
					Connection.Execute SQL
				End If
				
				If CnfCategorieMultiple = True Then
					SQL = "DELETE FROM PortalxCategoria WHERE PortaleID=" & ArrDati(0,i)
					'Response.Write(SQL & "<br />")
					Connection.Execute SQL
				End If
				
				'SQL = "DELETE anagrafica.* FROM `anagrafica` left join portale ON anagrafica.`AnagraficaID`=portale.`AnagraficaID` WHERE TipoUtente=30 AND IsNull(PortaleID)"
				'Connection.Execute SQL
				
				'Cancella il file delle Immagini
				nomefile = Server.MapPath(ePImgPerc  & ArrDati(3,i))	'foto
				If fs.FileExists(nomefile) Then 
					'Response.Write(nomefile & "<br />")
					fs.Deletefile nomefile
				End If 
				'Cancella il file delle Immagini
				nomefile = Server.MapPath(ePIcoPerc  & ArrDati(3,i))	'foto
				If fs.FileExists(nomefile) Then 
					'Response.Write(nomefile & "<br />")
					fs.Deletefile nomefile
				End If 
			Next	
			Set fs = Nothing
		Else 'conferma = False
	%>
			<div class="container">
			<form action="<%= ThisPage() %>" method="post" name="cancella" id="cancella">
				<div class="jumbotron">
				<p>Stai per cancellare le seguenti schede. <br>
					ATTENZIONE! <strong>L'azione non può essere annullata</strong>: sei sicuro di volere procedere?</p>
				
					<ul>
					<% For i = 0 to TotDati %>
					<li><%= ArrDati(0,i)%> - <%= ArrDati(1,i) %>&nbsp;<%= ArrDati(2,i) %></li>
					<% Next %>
					</ul>
					<div class="text-center"><br />
					<input type="hidden" name="ParamPage" value="<%= Request.Form("ParamPage") %>" />
					<input type="hidden" name="CBCancellaz" value="<%= CBCancellaz %>" />
					<input type="hidden" name="conferma" value="True" />
					&nbsp;
					<button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><%= btnAnnulla %></button>
					<button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
					</div>
				</div>
			</form>
			</div>
			<% 
		End If '*** CONFERMA
	End If
	ConnectionChiudi()
		
	If errore = 0 AND Conferma="True" Then
		Response.Redirect backpage
	End If
	%>
	</div><!-- tab-content-->
</div><!-- tabbox-->
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->
