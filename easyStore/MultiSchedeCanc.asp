<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

bcLiv2= "Operazioni Batch"
TitoloPagina = "Cancellazione multipla Schede"

Dim SchedaID
Dim CBCancellaz, bolCancellazSingola
Dim record, arrRecords, TotRecords
Dim stringa
Dim TestoMessaggio
Dim arrFoto, TotFoto
Dim SQL, rs
Dim fs, nomefile
Dim ArrDati, TotDati
Dim conferma
Dim i
Dim item
Dim strSchedeSel		'serve per TabBox
Dim ParamBack
Dim Tabsel
Dim TotFilexCanc

TabSel = 6

i = 0
TotFilexCanc = 0
stringa = ""
azione = "verifica"
bolCancellazSingola = False
CBCancellaz = Trim(Request("CBCancellaz"))
conferma = Trim(Request("conferma"))
ParamBack = Request("Paramback")
SchedaID = Request("SchedaID")

If request("back")="pub" Then
	backpage = "SchedeVedi.asp?SchedaID" & SchedaID
Else
	backpage = "SchedeElenco.asp?" & ParamBack
End If
'*** Cancellazione singola
If CBCancellaz="" OR IsNull(CBCancellaz) Then 
	CBCancellaz = SchedaID
	If CBCancellaz<>"" Then
	  bolCancellazSingola = True
	  ParamBack = ParamPagina(Request.QueryString, "SchedaID")
	  If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")
	  backpage = "/easyStore/SchedeMod.asp?SchedaID=" & SchedaID &  ParamBack
	End If
End If

If CBCancellaz<>"" Then
	ConnectionApri()
	arrRecords = split(CBCancellaz,",",-1,1)
	TotRecords = UBound(arrRecords)
	strSchedeSel = CBCancellaz
	For each record in arrRecords
		If stringa<>"" Then 
			stringa = stringa & " or "
		End If
		stringa = stringa & "CatSchede.SchedaID=" & record
	Next
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT CatSchede.SchedaID, CategoriaID , SchNome" & LangAreaPred & ", SchFoto, SchFotom, TblRelazioni.MappaCoordID"
	SQL = SQL & " FROM CatSchede LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID"
	SQL = SQL & " WHERE " & stringa
'	Response.Write(SQl)
'	Response.End
	rs.Open SQL, Connection
	If rs.EOF then
		rs.close
		TotDati = -1
		TestoMessaggio = "Nessuna selezione valida  oppure non sei autorizzato alla cancellazione delle schede scelta."
		errore = errore + 1
	Else 
		'Raccolta DatiSchede
		ArrDati = rs.GetRows()
		TotDati = UBOUND(ArrDati,2)
		rs.close
		'Raccolta Nomi foto
		SQL = "SELECT Foto, FotoM FROM FotoExtra LEFT JOIN CatSchede ON CatSchede.SchedaID = FotoExtra.SchedaID"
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
	TestoMessaggio = "Nessuna scheda selezionata"
	errore = errore + 1
	TotFoto = -1
End If

If bolCancellazSingola = True AND TotDati>-1 Then 
	TitoloPagina = arrDati(2,0)
	bcLiv2 = etiCancella
End if

pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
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
        <% If SchedaID<>"" Then %>
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <% Else %>
         <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxBatch_inc.asp"-->
		<% End If %>

        <div class="tab-content">
          <%
If errore>0 Then
	 Response.Write("<div class=""alert alert-danger""><p>" & TestoMessaggio & "</p></div>")
Else
	If conferma = "True" AND errore = 0 Then
		Set fs = Server.CreateObject("Scripting.FileSystemObject")
		For i = 0 TO TotDati
			'cancella righe tabelle correlate
			SQL = "DELETE  FROM CatProdotti WHERE SchedaID=" & ArrDati(0,i)
			'Response.Write(SQL & "<br />")
			Connection.Execute SQL
			
			'''conto le ricorrenze del file nella tabella per decidere cosa cancellare
			TotFilexCanc = cint(ContaRicorrenze ("fotoextra", "Foto", ArrDati(3,i)))
			If TotFilexCanc=0 Then 
				SQL = "DELETE  FROM FotoExtra WHERE SchedaID=" & ArrDati(0,i)
				Connection.Execute SQL
			End If
			SQL = "DELETE  FROM TblRelazioni WHERE SchedaID=" & ArrDati(0,i)
			'Response.Write(SQL & "<br />")
			Connection.Execute SQL

'			SQL = "DELETE CatCustom.* FROM CatCustom "
'			SQL = SQL & " INNER JOIN TblRelazioni ON CatCustom.CustomID=TblRelazioni.CustomID"
'			SQL = SQL & " WHERE CatCustom.SchedaID=" & ArrDati(0,i)

			If opzTabCustom=True Then
			  SQL = "DELETE CatCustom.* FROM CatCustom "
			  SQL = SQL & " WHERE SchedaID=" & ArrDati(0,i)
			  Connection.Execute SQL
			End if
			
			If opzModelli=True Then
			  SQL = "DELETE catschedexmodelli.* FROM catschedexmodelli "
			  SQL = SQL & " WHERE SchedaID=" & ArrDati(0,i)
			  Connection.Execute SQL
			End if
			
			If CnfStoreCategorieParamOpz=True Then
			  SQL = "DELETE Catschedexparametriopz.* FROM Catschedexparametriopz "
			  SQL = SQL & " WHERE SchedaID=" & ArrDati(0,i)
			  Connection.Execute SQL
			End if
			
			If StoreOpzMappa = True AND ArrDati(5,i)<>"" Then
				SQL = "DELETE  FROM MappaCoord WHERE MappaCoordID=" & ArrDati(5,i)
				'Response.Write(SQL & "<br />")
				Connection.Execute SQL
			End If
			
			If opzAllegati>0 Then
				SQL = "DELETE  FROM tbldocumentirelaz WHERE SchedaID=" & ArrDati(0,i)
				'Response.Write(SQL & "<br />")
				Connection.Execute SQL
			End If

			If errore=0 Then 
				SQL = "DELETE  FROM CatSchede WHERE SchedaID=" & ArrDati(0,i)
				Connection.Execute SQL
			End If
			
			If CnfStoreCategorieMulti = True Then
				SQL = "DELETE  FROM CatSchedexCategoria WHERE SchedaID=" & ArrDati(0,i)
				'Response.Write(SQL & "<br />")
				Connection.Execute SQL
			End If
			
			'*** Mappa
			If StoreOpzMappa=True Then 
				SQL = "DELETE TblRelazioni.* FROM (TblRelazioni LEFT JOIN CatSchede ON TblRelazioni.SchedaID = CatSchede.SchedaID) LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID WHERE IsNull(MappaCoord.MappaCoordID) OR IsNull(CatSchede.SchedaID)"
				Connection.Execute SQL
			End If
			
			''Cancella il file delle Immagini
			If TotFilexCanc = 1 Then 
				MultiFileCanc eSImgPerc, ArrDati(3,i) 	
			End If
		Next	
		
		'''' ma serve questa parte????
		If TotFoto>=0 AND TotFilexCanc=1 Then
			For i=0 to TotFoto
				nomefile = Server.MapPath(eSImgPerc  & arrfoto(0,i))	'foto
				If fs.FileExists(nomefile) Then 
					fs.Deletefile nomefile
				End If 
				nomefile = Server.MapPath(eSIcoPerc  & arrfoto(1,i))	'Fotom
				If fs.FileExists(nomefile) Then 
					fs.Deletefile nomefile
				End If 
			Next
		End If
		Set fs = Nothing
	Else 'conferma = False %>
        <form action="<%= ThisPage() %>" method="post" name="cancella" id="cancella">
          <div class="alert alert-danger">
            <p>Stai per <strong>cancellare <% If bolCancellazSingola=True Then %>la seguente scheda<% Else %>
le seguenti schede<% End If %> e i materiali correlati (immagini, allegati etc.)
</strong><br><%= msgOperazioneIrreversibile %>
              <% If CnfStoreCategorieMulti=True Then %>
              <br />
              Ogni scheda <strong>sarà cancellata in TUTTE LE CATEGORIE</strong> in cui compare
              <% End If %>
            </p>
          </div>
          <blockquote>
            <% For i = 0 to TotDati %>
            <em><%= ArrDati(0,i)%> - <%= ArrDati(2,i) %></em><br />
            <% Next %>
          </blockquote>
          <div align="center"><br />
            <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
            <input type="hidden" name="CBCancellaz" value="<%= CBCancellaz %>" />
            <input type="hidden" name="conferma" value="True" />
            &nbsp;
            <button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><%= btnAnnulla %></button>
            <button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
          </div>
        </form>
          <% 
	End If '*** CONFERMA
	ConnectionChiudi()
End If 'errore=0
	

If errore = 0 AND Conferma="True" Then
	Response.Redirect backpage
End If %>
  <div class="clear"></div>
</div><!-- content -->
</div><!-- tabbox -->
        <!-- content -->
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
