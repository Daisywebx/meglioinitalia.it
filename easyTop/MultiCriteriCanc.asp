<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 100
ModuloConfigura(ModuloID)

bcLiv2= "Operazioni Batch"
TitoloPagina = "Cancellazione multipla " & etiKeywords

Dim CriterioID
Dim CBCancellaz
Dim arrRecord, totRecord
Dim TestoMessaggio
Dim SQL, rs, SelectSQL
Dim conferma
Dim i, item
Dim ParamBack
Dim Tabsel

TabSel = 6

i = 0
azione = "verifica"

CBCancellaz = Trim(Request("CBCancellaz"))
conferma = Trim(Request("conferma"))
ParamBack = Request("Paramback")
CriterioID = Request("CriterioID")

backpage = modHome & "?" & ParamBack

ConnectionApri()
If CBCancellaz<>"" Then
	SelectSQL = SelectSQL & " SEO_criteri.CriterioID IN (" & CBCancellaz &")"
	
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT CriterioID, CriterioNome, PresetNome FROM SEO_criteri LEFT JOIN SEO_Preset ON SEO_criteri.PresetID=SEO_Preset.PresetID"
	SQL = SQL & " WHERE " & SelectSQL
'	Response.Write(SQl)
'	Response.End
	rs.Open SQL, Connection
	If rs.EOF then
		rs.close
		totRecord = -1
		TestoMessaggio = msgPermessoNegato
		errore = errore + 1
	Else 
		'Raccolta DatiSchede
		arrRecord = rs.GetRows()
		totRecord = UBOUND(arrRecord,2)
		rs.close
	End If
	Set rs = Nothing
Else
	TestoMessaggio = MsgNoRecords
	errore = errore + 1
End If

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
        <!--include virtual="/easyStore/menu/TabBoxBatch_inc.asp"-->
        <div class="tab-content">
          <%
If errore>0 Then
	 Response.Write("<div class=""alert alert-danger""><p>" & TestoMessaggio & "</p></div>")
Else
	If conferma = "True" AND errore = 0 Then
	  SQL = "DELETE FROM SEO_criteri WHERE " & SelectSQL
	  'Response.Write(SQL & "<br />")
	  Connection.Execute SQL
	Else 'conferma = False %>
          <form action="<%= ThisPage() %>" method="post" name="FrmCancella" id="FrmCancella">
            <div class="msgerror text-center">
              <p><%= msgAvvisoCanc %>. <%= msgOperazioneIrreversibile %>
              </p>
            </div>
            <blockquote>
              <% For i = 0 to totRecord %>
              <em><%= arrRecord(1,i)%> (<%= arrRecord(2,i) %>)</em><br />
              <% Next %>
            </blockquote>
            <div align="center"><br />
              <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
              <input type="hidden" name="CBCancellaz" value="<%= CBCancellaz %>" />
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><%= btnAnnulla %></button>
              <button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
            </div>
          </form>
          <% 
	End If '*** CONFERMA
	
End If 'errore=0
ConnectionChiudi()	

If errore = 0 AND Conferma="True" Then
	Response.Redirect backpage
End If %>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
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
