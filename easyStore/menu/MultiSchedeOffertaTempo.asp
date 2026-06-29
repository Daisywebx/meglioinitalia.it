<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

bcLiv2= "Operazioni Batch"
TitoloPagina = "Modifica multipla " & EtiVariante & " schede"

Dim SchedaID
Dim CBVarianti
Dim record, arrRecords, TotRecords
Dim stringa
Dim SQL, rs
Dim ArrDati, TotDati
Dim conferma
Dim i
Dim item
Dim strSchedeSel		'serve per TabBox
Dim ParamBack
Dim Tabsel

TabSel = 2

i = 0
stringa = ""
azione = "verifica"

CBVarianti = Trim(Request("CBVarianti"))
VariantiID = Trim(Request("VariantiID"))
conferma = Trim(Request("conferma"))

backpage = "SchedeElenco.asp?" & Request("Paramback")
strSchedeSel = CBVarianti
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
If CBVarianti<>"" Then
	arrRecords = split(CBVarianti,",",-1,1)
	TotRecords = UBound(arrRecords)
	For each record in arrRecords
		If stringa<>"" Then 
			stringa = stringa & " or "
		End If
		stringa = stringa & "SchedaID=" & record
	Next
	If conferma="True" AND VariantiID<>"" Then
		Set rs = Server.CreateObject("ADODB.Recordset")
		SQL = "UPDATE CatSchede SET "
		SQL = SQL & " VariantiID='"& VariantiID & "'"
		SQL = SQL & " WHERE " & stringa
'		Response.Write(SQl)
'		Response.End
		rs.Open SQL, Connection

		Set rs = Nothing
	Else 'conferma = False
	
	  Set rs = Server.CreateObject("ADODB.Recordset")
	  SQL = "SELECT CatSchede.SchedaID, CategoriaID , SchNome" & LangAreaPred
	  SQL = SQL & " FROM CatSchede"
	  SQL = SQL & " WHERE " & stringa
  '	Response.Write(SQl)
  '	Response.End
	  rs.Open SQL, Connection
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
          <form action="<%= ThisPage %>" method="post" name="cancella" id="cancella">
            <div class="alert alert-warning">
              <p>Stai per modificare l'attributo <strong> <%= etivariante %></strong>.<br />
                <%= MsgConfermaAzione %> La modifica verrà attribuita <strong>a tutte le schede selezionate</strong></p>
            </div>
            <table width="500" class="table table-sfondo"  align="center" cellpadding="4" cellspacing="1">
              <tr>
                <th align="left"  ><%= etiScheda %></th>
                <th ><%= EtiVariante %></th>
              </tr>
              <tr>
                <td width="50%" align="left"  ><% For i = 0 to TotDati %>
                  <em><%= ArrDati(0,i)%> - <%= ArrDati(2,i) %></em><br />
                  <% Next %></td>
                <td width="50%" ><% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
              </tr>
            </table>
            <div align="center"><br />

              <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
              <input type="hidden" name="CBVarianti" value="<%= CBVarianti %>" />
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><%= btnBack %></button>
              <button type="submit" class="btn btn-primary"><%= BtnSubmit %></button>
            </div>
          </form>
          <% End If '*** CONFERMA
Else  'CBVarianti<>"" 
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
<% 
If errore = 0 AND conferma="True" Then
	Response.Redirect backpage
End If
%>