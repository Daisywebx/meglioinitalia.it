<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

'***REV Silvia 2020/10/23
ModuloID = 1
bcLiv2 = "Operazioni Batch"
TitoloPagina = "Cancellazione pagine"


Dim CBCancellaz, CBselect
Dim TotFilexCanc
Dim record, arrRecords, TotRecords
Dim stringa
Dim arrFoto, TotFoto
Dim MenuParent, MenuParent2, ContaSub
Dim SQL, rs
Dim fs, nomefile
Dim arrDati, TotDati
Dim conferma
Dim i
Dim item
DIm Paramback
Dim Tabsel

i = 0
stringa = ""
azione = "verifica"
Tabsel = 1

CBCancellaz = Trim(Request("CBCancellaz"))
CBselect = CBCancellaz
conferma = Trim(Request.Form("conferma"))
backpage = "PagesElenco.asp?" & Request("Paramback")

If CBCancellaz<>"" Then
	arrRecords = split(CBCancellaz,",",-1,1)
	TotRecords = UBound(arrRecords)
	For each record in arrRecords
		If stringa<>"" Then 
			stringa = stringa & " or "
		End If
		stringa = stringa & "Pages.PageID=" & record
	Next
	If TotRecords=0 Then PageID = arrRecords(0)
End If

%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxBatch_inc.asp"-->
        <div class="tab-content">
		<div class="container">
          <%
ConnectionApri()

clonaPages()

If CBCancellaz<>"" Then
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT Pages.PageID, CategoriaID, Titolo" & LangAreaPred & ", Foto1, TblRelazioni.MappaCoordID, MenuParent, MenuParent2"
	SQL = SQL & " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID ) LEFT JOIN TblRelazioni ON Pages.PageID = TblRelazioni.PageID"
	SQL = SQL & " WHERE " & stringa
	If TipoUtente<100 Then
		SQL = SQL & " AND GestoreCanc='1'"
	End If
'	Response.Write(SQl)
'	Response.End
	rs.Open SQL, Connection
	If rs.EOF then
		rs.close
		TotDati = -1
		If lang=1 Then 
			errorform "La pagina selezionata non &egrave; presente nell'elenco oppure non sei autorizzato alla cancellazione della pagina scelta.", backpage
		Else
			errorform "Selected pages can't be found or you aren't allowed to delete it.", backpage
		End If
	Else 
		'Raccolta DatiSchede
		arrDati = rs.GetRows()
		TotDati = UBOUND(arrDati,2)
		rs.close
		'Raccolta Nomi foto
		SQL = "SELECT Foto, FotoM FROM FotoExtra LEFT JOIN Pages ON Pages.PageID = FotoExtra.PageID"
		SQL = SQL & " WHERE " & stringa
		rs.Open SQL, Connection
		If Not rs.EOF Then
			ArrFoto = rs.GetRows()
			TotFoto = UBOUND(ArrFoto,2)
		Else
			TotFoto = -1
		End If
		rs.close
	End If
	Set rs = Nothing
Else
	errorform "Nessuna pagina selezionata", BackPage
End If

If errore=0 Then
	If conferma = "True" AND errore = 0 Then
		Set fs = Server.CreateObject("Scripting.FileSystemObject")
		For i = 0 TO TotDati
			'cancella righe tabelle correlate
			SQL = "DELETE FROM FotoExtra WHERE PageID=" & arrDati(0,i)
			'Response.Write(SQL & "<br />")
			Connection.Execute SQL

			SQL = "DELETE PagesLang.* FROM PagesLang "
			SQL = SQL & " WHERE PageID=" & arrDati(0,i)
			Connection.Execute SQL
			
			If FixNumInt(arrDati(0,i),0)>0 Then 
				SQL = "DELETE FROM TblRelazioni WHERE PageID=" & arrDati(0,i)
				'Response.Write(SQL & "<br />")
				Connection.Execute SQL
			End If
			If PageID>0 Then 	
				SQL = "DELETE FROM TblMedia WHERE PageID=" & PageID
				Connection.Execute SQL 
				
				SQL = "DELETE TblDocumentiRelaz.*, TblDocumenti.* FROM TblDocumentiRelaz LEFT JOIN TblDocumenti ON  TblDocumentiRelaz.DocumentoID = TblDocumenti.DocumentoID WHERE TblDocumentiRelaz.PageID=" & PageID
				Connection.Execute SQL
			End If
			'***Aggiorna conteggio pagine parent
			MenuParent = arrDati(5,i)
			If MenuParent>0 Then
			  ContaSub = FncContaSubID(MenuParent)
			  If cint(Contasub)>0 Then ContaSub=cint(ContaSub)-1
			  SQL = "UPDATE Pages SET ContaSub=" & ContaSub 
			  SQL = SQL & " WHERE PageID="& MenuParent
			  'If test=0 Then 
			  Connection.Execute SQL
			End If
			
			
			If ModMap = True AND arrDati(4,i)>0 Then
				SQL = "DELETE  FROM MappaCoord WHERE MappaCoordID=" & arrDati(4,i)
				'Response.Write(SQL & "<br />")
				Connection.Execute SQL
			End If

			If errore=0 Then 
				SQL = "DELETE  FROM Pages WHERE PageID=" & arrDati(0,i)
				Connection.Execute SQL
			End If

			'Cancella il file delle Immagini
			NomeFile = arrDati(3,i)		'foto
			TotFilexCanc = ContaRicorrenze( "fotoextra", "Foto", NomeFile)
			If TotFilexCanc = 0 Then MultiFileCanc eNImgPerc, NomeFile 	
		Next	
		Set fs = Nothing
		
		
	Else 'conferma = False
%>
          <div class="jumbotron">
			<form action="<%= ThisPage() %>" method="post" name="cancella" id="cancella">
			<div style="max-width:640px; margin:0 auto;">
				<% If lang=1 Then %>
				<p class="lead">Stai per <strong>cancellare le seguenti pagine</strong><br><%= msgOperazioneIrreversibile %> </p>
				<% Else %>
				<p class="lead">You're about to delete the following pages: are you sure to proceed? This action cannnot be undone.</p>
				<% End If %>
				<hr>
				
				<ul class="list-unstyled">
					<% For i = 0 to TotDati %>
					<li><input name="CBCancellaz" value="<%= arrDati(0,i)%>" type="checkbox" checked> &nbsp;<%= arrDati(0,i)%> - <%= arrDati(2,i) %></li>
					<% Next %>
				</ul>
				<hr>
				</div>
				
				<div class="text-center"><br />
					<input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
					<input type="hidden" name="conferma" value="True" />
					&nbsp;
					<button onclick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><%= btnAnnulla %></button>
					<button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
				</div>
			</form>
		  </div>
          <% 
	End If '*** CONFERMA
End If 'errore=0
ConnectionChiudi()	

If errore = 0 AND Conferma="True" Then
	'Server.Execute "/easyPages/pagecod/CodRicrea.asp"		'NON USARE!!! azzera MEnuPos!!!
	Response.Redirect backpage
End If
%></div> <!-- container --> 
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
