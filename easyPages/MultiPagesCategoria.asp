<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1
Const test = 0

bcLiv2= "Operazioni Batch"
TitoloPagina = "Modifica multipla categoria pagine"

Dim CBCategoria, CBselect
Dim record, arrRecords, TotRecords
Dim stringa, strCategoria
Dim SQL, rs
Dim ArrDati, TotDati
Dim conferma
Dim i
Dim item
Dim strNewsSel		'serve per TabBox
Dim ParamBack
Dim Tabsel

TabSel = 2

i = 0
stringa = ""
azione = "verifica"
CBCategoria = Trim(Request("CBCategoria"))
CBselect = CBCategoria
strCategoria = Trim(Request("CategoriaCOD"))
conferma = Trim(Request("conferma"))
ParamBack = Request("Paramback")

backpage = "PagesElenco.asp?" & ParamBack
strNewsSel = CBCategoria
strCategoria = replace(strCategoria, "[","")
strCategoria = replace(strCategoria, "]","")
If Instr(strCategoria,"|")>0 Then
	arrSubcat = split(strCategoria,"|")
	CategoriaCOD = arrSubcat(0)
	If Ubound(arrSubcat)>0 Then SubcatCOD = arrSubcat(1)
Else
	If len(strCategoria)=9 Then
		SubcatCOD = strCategoria
		CategoriaCOD = left(strCategoria,6)
	End If
End If
If (CategoriaCOD="" OR IsNull(CategoriaCOD)) AND strCategoria<>"" Then CategoriaCOD=strCategoria
If SubcatCOD="" OR IsNull(SubcatCOD) Then SubcatCOD=0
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
          <%
ConnectionApri()
If CBCategoria<>"" Then
'	arrRecords = split(CBCategoria,",",-1,1)
'	TotRecords = UBound(arrRecords)
'	For each record in arrRecords
'		If stringa<>"" Then 
'			stringa = stringa & " or "
'		End If
'		stringa = stringa & "Pages.PageID=" & Trim(record)
'	Next
	If Instr(CBCategoria,",")>0 Then
		stringa = " Pages.PageID IN (" & CBCategoria & ")"
	Else
		stringa =  " Pages.PageID = " & CBCategoria
		CBCategoria = CBCategoria & ",-1"
	End If
	
	If conferma="True" AND CategoriaCOD<>"" Then
	
'	Response.Write(strCategoria & " strCategoria<br>")
'	Response.Write(CategoriaCOD & " CategoriaCOD<br>")
'	Response.Write(SubcatCOD & " SubcatCOD<br>")
		Set rs = Server.CreateObject("ADODB.Recordset")
		'''SELEZIONO CATEGORIAID PER GLI AGGIORNAMENTI SU SITI MYSQL
		If SubcatCOD<>"" Then
			Sql = "Select SubCatID FROM SottoCategoria Where SubCatCOD='" & SubcatCOD &"'"
			rs.Open SQL, Connection
			If NOT rs.EOF then
				SubcatID = rs("SubCatID")
			End if
			rs.close
			Sql= "Select CategoriaID FROM Categoria Where CategoriaCOD='" & CategoriaCOD &"'"
			rs.Open SQL, Connection
			If NOT rs.EOF then
				CategoriaID = rs("CategoriaID")
			End if
			rs.close	
			If SubcatID="" OR IsNull(SubcatID) Then SubcatID = 0
'			ElseIf len(CategoriaCOD)=3  Then
'				Sql = "Select SettoreID FROM Settore Where SettoreCOD='" & CategoriaCOD &"'"
'				rs.Open SQL, Connection
'				If NOT rs.EOF then
'					SettoreID = rs("SettoreID")
'				End if
'				rs.close

		End If

		SQL = "UPDATE Pages SET "
		SQL = SQL & " CategoriaID="& CategoriaID 
		SQL = SQL & ", SubcatID="& SubcatID  
		SQL = SQL & " WHERE PageID IN (" & CBCategoria & ") OR menuParent IN (" & CBCategoria & ") OR menuParent2 IN (" & CBCategoria & ")"
		If test = 1 Then
			Response.Write(SQL & " - 140<br>")
		Else
			rs.Open SQL, Connection
		End If
		Set rs = Nothing
	Else 'conferma = False
	
	  Set rs = Server.CreateObject("ADODB.Recordset")
	  SQL = "SELECT Pages.PageID, Pages.CategoriaID, Titolo" & LangAreaPred
	  SQL = SQL & " FROM (Pages LEFT JOIN PagesLang  ON Pages.PageID=PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
	  SQL = SQL & " WHERE " & stringa
	  If test = 1 Then
		  Response.Write(SQL & " - 152<br>")
	  Else
		  rs.Open SQL, Connection
	  End If
	  If rs.EOF then
		  rs.close
		  TotDati = -1
		  TestoMessaggio = "Nessuna selezione valida  oppure non sei autorizzato alla cancellazione delle schede scelta."		'concludere procedua e pulizia pagina
		  errore = errore + 1
	  Else 
		  'Raccolta DatiSchede
		  ArrDati = rs.GetRows()
		  TotDati = UBOUND(ArrDati,2)
		  rs.close
	  End If
%>
          <form action="<%= ThisPage %>" method="post" name="FrmModifica" id="FrmModifica">
            <div class="alert alert-warning">
              <p>Stai per<strong> modificare la categoria</strong> di tutte le pagine selezionate.<br />
               <%= msgOperazioneIrreversibile %></strong></p>
            </div>
            <div class="table-responsive">
            <table class="table table-bordered table-centered"  align="center" style="max-width:780px; margin:0 auto">
              <tr>
                <th><%= etiTitolo %></th>
                <th ><%= etiCategorie %></th>
              </tr>
              <tr>
                <td width="50%" align="left"  ><ul class="list-unstyled"><% For i = 0 to TotDati %>
                  <li><input name="CBCategoria" value="<%= arrDati(0,i)%>" type="checkbox" checked> &nbsp;<%= arrDati(0,i)%> - <%= arrDati(2,i) %></li>
                  <% Next %></ul></td>
                <td width="50%" ><% SelectCategoriaAll "CategoriaCOD", ModuloID, False  %></td>
              </tr>
            </table></div><!--//table-responsive-->
            <div align="center"><br />
              <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><%= btnAnnulla %></button>
              <button type="submit" class="btn btn-primary"><%= BtnSubmit %></button>
            </div>
          </form>
          <% End If '*** CONFERMA
Else  'CBCategoria<>"" 
	errorform "Nessuna scheda selezionata", BackPage
End If 'Checkbox	
ConnectionChiudi()

%>
          <div class="clear"></div>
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
<% If errore = 0 AND conferma="True" Then
	If test = 0 Then Response.Redirect backpage
End If
%>