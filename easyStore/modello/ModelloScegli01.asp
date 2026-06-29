<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 2 

TitoloPagina = "Abbinamento Scheda - " & etiModelli

Dim MarcaNome
Dim arrMarche, totMarche
'Dim totModelli, arrmodelli
Dim modelloID
Dim MarcaSel, ModelloSel
Dim arrRecords, TotRecords, record
Dim arrSchede, totSchede
Dim tipo
Dim SQL, rs
Dim strLink
Dim col
Dim i
Dim Paramback
Dim CBModello
Dim stringa
Dim Tabsel
Dim strSchedeSel

Tabsel = 4


tipo = ""
totModelli = 0
CBModello = Trim(Request("CBModello"))
strSchedeSel = CBModello
VariantiID = FixNumInt(Request("VariantiID"),0)

Paramback = ParamPagina(Request("Paramback"),"VariantiID")
If Instr(Paramback,"?")>0 Then Paramback = right(Paramback,len(Paramback)-1)
strLink = "&CBModello=" & CBModello & Paramback

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

If opzModelloxVarianti=True Then 
	'creo array delle Marche
	SQL = "SELECT DISTINCT(CatModelli.VariantiID), VarNome"& LangArea &" FROM Varianti"
	SQL = SQL & " LEFT JOIN CatModelli ON Varianti.VariantiID=CatModelli.VariantiID"
	SQL = SQL & " GROUP BY VarNome"& LangArea & ", CatModelli.VariantiID"
	SQL = SQL & " ORDER BY VarNome" & LangArea
	rs.Open SQL, Connection 
	If Not rs.EOF Then
		arrMarche = rs.GetRows()
		totMarche = UBOUND(arrMarche,2)
	Else
		totMarche = -1
	End If
	rs.Close
	
	For i=0 to totMarche
	If arrMarche(0,i)=VariantiID Then
		MarcaNome = arrMarche(1,i)
		TitoloPagina = TitoloPagina & " - " & UCASE(MarcaNome)
		Exit For
	End If
Next
End If

If CBModello<>""  Then
	'***'creo array delle Schede selezionate
	arrRecords = split(CBModello,",",-1,1)
	TotRecords = UBound(arrRecords)
	For each record in arrRecords
		If stringa<>"" Then 
			stringa = stringa & " or "
		End If
		stringa = stringa & "SchedaID=" & Trim(record)
	Next
	SQL = "SELECT SchNome" & LangAreaPred & ", VariantiID FROM CatSchede"
	SQL = SQL & " WHERE " & stringa
'	Response.Write(SQl & "<br />")
'	Response.End
	rs.Open SQL, Connection 
	If Not rs.EOF Then
		arrSchede = rs.GetRows()
		totSchede = UBOUND(arrSchede,2)
		If VariantiID="" OR ISNull(VariantiID) Then VariantiID=arrSchede(1,0)
	Else
		totSchede = -1
	End If
	rs.Close
	
	'*** creo array dei modelli salvati per scheda
	SQL = "SELECT DISTINCT(ModelloID) FROM CatSchedexModelli"
	SQL = SQL & " WHERE " & stringa
'	Response.Write(SQl & "")
'	Response.End
	rs.Open SQL, Connection 
	If Not rs.EOF Then
		arrModelli = rs.GetRows()
		totModelli = UBOUND(arrModelli,2)
	Else
		totModelli = 0
	End If
	rs.Close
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
<script>
function submitform(dove)
{
  document.FrmModelli.backpage.value = dove
  document.FrmModelli.submit();
} 
</script>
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
          <% If CBModello="" OR IsNull(CBModello) Then %>
          <p class="evidenza">Non è stato selezionato nessun prodotto da abbinare</p>
          <% Else %>
          <% If opzModelloxVarianti=True Then  %>
          <table width="100%" cellspacing="0" cellpadding="2" align="center">
            <tr>
              <td><% For i =0 to totMarche %>
                <% If arrMarche(0,i)=VariantiID Then MarcaSel=arrMarche(1,i) %>
                <a href="<%= ThisPage %>?VariantiID=<%= arrMarche(0,i) %><%= strLink %>"><%= UCASE(arrMarche(1,i)) %></a> |
                <% Next %>
                <% If TotSchede>=0 Then %>
                <p>Stai associando il modello alle seguenti schede:</p>
                <ul>
                  <% For i =0 to UBOUND(arrSchede,2) %>
                  <li><%= arrSchede(0,i) %></li>
                  <% Next %>
                </ul>
                <% End If %></td>
            </tr>
          </table>
          <h2 align="center"><%= MarcaNome %></h2>
          <% End If 'opzModelloxVarianti %>
          <% 
'elenco modelli x marca
SQL = "SELECT * FROM CatModelli "
'SQL = SQL & " WHERE VariantiID=" & VariantiID
SQL = SQL & " ORDER BY tipo, ModelloNome"&LangAreaPred
rs.Open SQL, Connection, adOpenStatic, adLockReadonly 
If not rs.EOF Then
%>
          <div class="text-center mb-3">
            <button class="btn btn-sm btn-light" onClick="goToURL('parent','<%= ThisPage %>?c=1&amp;VariantiID=<%= VariantiID %><%= strLink %>');return false"><i class="fas fa-plus-square" aria-hidden="true"></i> Seleziona Tutto</button>
            &nbsp;&nbsp;&nbsp;
            <button class="btn btn-sm btn-light" onClick="goToURL('parent','<%= ThisPage %>?c=0&amp;VariantiID=<%= VariantiID %><%= strLink %>');return false"><i class="fas fa-minus-square" aria-hidden="true"></i> Deseleziona tutto</button>
            <% If CBModello<>"" Then %>
            &nbsp;&nbsp;&nbsp;
            <button class="btn btn-sm btn-light" onClick="goToURL('parent','<%= ThisPage %>?c=<%= strLink %>');return false"><i class="fas fa-repeat" aria-hidden="true"></i> Ripristina</button>
            <% End If %>
          </div>
          <% End If %>
          <form action="ModelloScegli02.asp" method="post" name="FrmModelli" id="FrmModelli">
            <% 
Response.Write("<div class=""row mb-3"">")
Do While Not rs.EOF
	If tipo<>rs("Tipo") Then
		If tipo<>"" Then Response.Write("</div><!--row-->")
		tipo = rs("tipo")
		Response.Write("<h2>"& UCASE(tipo) &"</h2>")
		Response.Write("<div class=""row mb-3"">")
	End If 'tipo<>rs("Tipo")
	modelloID = rs("modelloID")
	'ModelloSel = arrmodelli(i)
	If ModelloSel = modelloID  Then
		i = i+1
	End If
%>
            <div class="col-sm-2">
              <% If Request("c")="1" Then %>
              <input type="checkbox" name="modelloID" value="<%= modelloID %>" checked="checked" />
              <% ElseIf request("c")="0" Then %>
              <input type="checkbox" name="modelloID" value="<%= modelloID%>" />
              <% Else %>
              <input type="checkbox" name="modelloID" value="<%= modelloID%>" <%= ArrayChecked(modelloID, arrModelli) %> />
              <% End If %>
              &nbsp;<%=rs("ModelloNome"&LangAreaPred)%></div>
            <%
	rs.MoveNext
Loop
Response.Write("</div><!--row-->")

rs.Close
Set rs = Nothing
ConnectionChiudi()
%>
            <div align="center"><br />
              <br>
              <input name="CBModello" type="hidden" id="CBModello" value="<%= CBModello %>" />
              <input name="VariantiID" type="hidden" id="VariantiID" value="<%= VariantiID %>" />
              <input name="Paramback" type="hidden" id="Paramback" value="<%= Paramback %>" />
              <input name="backpage" type="hidden" id="backpage" value="elenco" />
              <button name="Submit2" class="btn btn-secondary" onClick="javascript:submitform('modelli')">Salva e verifica</button>
              <button type="submit" class="btn btn-primary" name="Submit">Salva e indietro</button>
            </div>
          </form>
          <% End If %>
          <div class="clear"></div>
          </div><!-- container --> 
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
