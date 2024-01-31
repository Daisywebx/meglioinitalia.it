<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 3

bcLiv2 = "Operazioni batch"
TitoloPagina = "Modifica multischeda Categoria"

Dim PortaleID
Dim CBCategoria
Dim record, arrRecords, TotRecords
Dim stringa
Dim SQL, rs
Dim arrDati, totDati
Dim conferma
Dim i
Dim item
Dim TabSel
Dim Paramback
Dim strSchedeSel		'serve per TabBox

i = 0
stringa = ""
azione = "verifica"

CBCategoria = Trim(Request("CBCategoria"))
CategoriaCOD = Trim(Request("CategoriaCOD"))
conferma = Trim(Request.Form("conferma"))

backpage = "ePElenco.asp?" & Request("ParamPage")
strSchedeSel = CBCategoria

CategoriaCOD = replace(CategoriaCOD, "[","")
CategoriaCOD = replace(CategoriaCOD, "]","")
If Instr(CategoriaCOD,"|")>0 Then
	arrSubcat = split(CategoriaCOD,"|")
	CategoriaCOD = arrSubcat(0)
	If Ubound(arrSubcat)>0 Then SubCatCOD = arrSubcat(1)
Else
	If len(CategoriaCOD)=9 Then
		SubCatCOD = CategoriaCOD
		CategoriaCOD = left(CategoriaCOD,6)
	End If
End If
If SubCatCOD="" OR IsNull(SubCatCOD) Then SubCatCOD=0

'Response.Write(SubCatCOD & "//" & CategoriaCOD)
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

If CBCategoria<>"" Then
	'*** ELENCO Schede selezionate
	SQL = "SELECT PoFoto1, concat_ws('', PoAzienda, PoCitta) AS nome FROM portale WHERE PortaleID IN ("& strSchedeSel &")"
	rs.Open SQL, Connection
	If rs.EOF then
		totDati = -1
		TestoMessaggio = "Nessuna selezione valida  oppure non sei autorizzato alla cancellazione delle schede scelta."
		errore = errore + 1
	Else 
		arrDati = rs.GetRows()
		totDati = UBOUND(arrDati,2)
	End If
	rs.close
End If

'''SELEZIONO CATEGORIAID PER GLI AGGIORNAMENTI SU SITI MYSQL
If SubcatCOD<>0 Then
	Sql = "Select SubCatID FROM SottoCategoria Where SubCatCoD='" & SubcatCOD &"'"
	rs.Open SQL, Connection
	If NOT rs.EOF then
		SubcatID = rs("SubCatID")
	End if
	rs.close
	Sql = "Select CategoriaID FROM Categoria Where CategoriaCOD='" & CategoriaCOD &"'"
	rs.Open SQL, Connection
	If NOT rs.EOF then
		CategoriaID = rs("CategoriaID")
	End if
	rs.close	
	If SubcatID="" OR IsNull(SubcatID) Then SubcatID = 0
	
Else	
	SQL= " Select CategoriaID FROM Categoria Where CategoriaCOD='" & CategoriaCOD &"'"
	rs.Open SQL, Connection
	If NOT rs.EOF then
		CategoriaID = rs("CategoriaID")
		SubcatID = 0
	End if
	rs.close
End If

%>
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->
<div class="tabbox"> 
	<!--#include virtual="/easyPortal/menu/TabBoxBatch_inc.asp"-->
	<div class="tab-content">
		<div class="container">

    <%
	If CBCategoria<>"" Then
		arrRecords = split(CBCategoria,",",-1,1)
		TotRecords = UBound(arrRecords)
		For each record in arrRecords
			If stringa<>"" Then 
				stringa = stringa & " or "
			End If
			stringa = stringa & "PortaleID=" & record
		Next
	Else  'CBCategoria<>"" 
		errorform "Nessuna scheda selezionata", BackPage
	End If

	If errore=0 Then
		If conferma="True" AND CategoriaID>0 Then
		'	  SQL = "UPDATE Portale SET "
		'	  SQL = SQL & " CategoriaID="& CategoriaID 
		'	  SQL = SQL & ", SubcatID="& SubcatID 
		'	  SQL = SQL & " WHERE " & stringa
		'	  rs.Open SQL, Connection
		'	  
			SQL = "UPDATE PortaleXCategoria SET "
			SQL = SQL & " CategoriaID="& CategoriaID 
			SQL = SQL & ", SubcatID="& SubcatID 
			SQL = SQL & " WHERE " & stringa
			rs.Open SQL, Connection
		
			
		Else 'conferma = False
		%>
			<form class="form-inline" action="<%= ThisPage() %>" method="post" name="FormModifica" id="FormModifica">
				<div class="row">
					<div class="col-sm-6">
						<p>Scegli quale categoria attribuire alle schede selezionate:</p>
						<ul class="elenco">
						<% 
						For i=0 to totDati
							Response.Write( "<li>" & arrDati(1,i) & "</li>")
						Next
						%>
						</ul>
					</div>
					<div class="col-sm-6"><% SelectCategoriaAll "CategoriaCOD", ModuloID, True %></div>
				</div>
				
				
				
				<div class="msgwarning"><p class="text-center"><%= msgOperazioneIrreversibile %></p></div>
				<div class="text-center">
				<input type="hidden" name="ParamPage" value="<%= Request.Form("ParamPage") %>" />
				<input type="hidden" name="CBCategoria" value="<%= CBCategoria %>" />
				<input type="hidden" name="conferma" value="True" />
				&nbsp;
				<button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><%= btnAnnulla %></button>
				<button type="submit" class="btn btn-warning"><%= BtnSubmit %></button>
				</div>
			</form>
			<% End If '*** CONFERMA
	Else
		Response.Write( "<div class=""jumbotron text-center"">" & TestoMessaggio  & "</div>")
	End If 'errore=0	

	Set rs = Nothing
	ConnectionChiudi()

	If errore = 0 AND conferma="True" Then
		Response.Redirect backpage
	End If
	%>
		</div>
	</div><!-- tab-content-->
</div><!-- tabbox-->
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->