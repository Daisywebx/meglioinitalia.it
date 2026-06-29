<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

bcLiv2= "Operazioni Batch"
TitoloPagina = "Modifica multipla " & etiVarianti & "/Filtri"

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
Vargruppo = FixNumInt(VarGruppo,0)    '0 = Marche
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

  '*** MODIFICA
	If conferma="True" AND (VariantiID<>"" OR Vargruppo>0) Then
    Set rs = Server.CreateObject("ADODB.Recordset")
		If VarGruppo=0 Then
      SQL = "UPDATE CatSchede SET "
      SQL = SQL & " VariantiID='"& VariantiID & "'"
      SQL = SQL & " WHERE " & stringa
      rs.Open SQL, Connection
    End If

    If VarGruppo=1 Then
      '*** alternativa 1 (uso SchTxt1 di CatSchede)
      SQL = "UPDATE CatSchede SET "
      SQL = SQL & " SchTxt1='"& SchTxt1 & "' WHERE SchedaID IN  (" & CBVarianti & ")"
      rs.Open SQL, Connection

      '*** alternativa 2 (Varianti multiple - uso tabella variantirelaz)
      If Schtxt1<>"" Then 
        arrFiltri = split(Schtxt1,",")
        '**** Varianti multiple
        SQL = "INSERT IGNORE INTO variantirelaz (VariantiID, RelazID, ModuloID) VALUES"
        For each record in arrRecords
          strSQL = ""
          cong = ", "
          For i_filtri=0 to UBOUND(arrFiltri)
            If i_filtri=UBOUND(arrFiltri) Then cong = ""
            strSQL = strSQL & "("& Trim(arrFiltri(i_filtri)) &","& record &","& ModuloID &")" & cong
          Next
          strSQL = SQL & strSQL
          Connection.Execute strSQL

          '**** Rimozione filtri non specificati
          SQL2 = "DELETE FROM variantirelaz WHERE ModuloID="& ModuloID & " AND RelazID="& record & " AND VariantiID NOT IN ("& Schtxt1 &")"
          Connection.Execute SQL2
        Next
      Else
        SQL2 = "DELETE FROM variantirelaz WHERE ModuloID="& ModuloID & " AND RelazID IN (" & CBVarianti & ")"
        Connection.Execute SQL2
      End If

    End If  ' VarGruppo=1
		Set rs = Nothing
	Else 'conferma = False
	  '*** LETTURA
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
    <div class="container">
      <div class="text-right margin-bottom-20">
        <button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><%= btnBack %></button>
      </div>
      <table class="table table-bordered">
        <tr>
          <td width="50%"><h1>Schede selezionate</h1>

          <% For i = 0 to TotDati %>
            <em><%= ArrDati(0,i)%> - <%= ArrDati(2,i) %></em><br />
            <% Next %></td>
          <td width="50%" >
          <form action="<%= ThisPage %>" method="post" name="FrmModifica_0" id="FrmModifica_0">
          <h1><%= etiVariante%></h1>
          <p>Il parametro selezionato verrà attribuito <strong>a tutte le schede selezionate</strong></p>
          <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %>

        <div class="text-left"><br />

          <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
          <input type="hidden" name="CBVarianti" value="<%= CBVarianti %>" />
          <input type="hidden" name="Vargruppo" value="0" />
          <input type="hidden" name="conferma" value="True" />

          <button type="submit" class="btn btn-primary"><%= etiModifica%></button>
        </div>
        </form>
        <% If LSchTxt(1)<>"" Then %>
        <hr>
        <form action="<%= ThisPage %>" method="post" name="FrmModifica_1" id="FrmModifica_1">
        <h1>Ricorrenze</h1>
        <p>Il parametro selezionato sostituirà   <strong>quello presente nelle schede selezionate</strong></p>
        <% CreaSelezioneVarianti ModuloID, 1, "SchTxt1", 0, "checkbox" %>
        <div class="text-left"><br />

        <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
        <input type="hidden" name="CBVarianti" value="<%= CBVarianti %>" />
        <input type="hidden" name="Vargruppo" value="1" />
        <input type="hidden" name="conferma" value="True" />

        <button type="submit" class="btn btn-primary"><%= etiModifica%></button>
        </div>
        </form>
        <% End If %>
          </td>
        </tr>
      </table>
    </div>
    <% 
  End If '*** CONFERMA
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