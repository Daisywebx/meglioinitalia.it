<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<%
If cint(tipoutente)<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2
bcliv2 = "Proprietà avanzate"


Dim ModelloID
Dim MarcaNome, VariantiIDsel
Dim arrMarche, TotMarche
Dim arrTipo(1,5)
Dim BolCancella
Dim IDmodificato, bgcolor ' segnala modifiche alla riga
Dim ord
Dim pg, pgTot, pgMaxRighe
Dim conta
Dim strLink, Link
Dim SQL, rs, SelectSQL, cong
Dim rowCount
Dim i
Dim Tabsel

Tabsel = 3

SelectSQL = ""
cong = " WHERE "
strLink = "&VediAdmin=1"
bolCancella = True			'da finire

IDmodificato = FixNumInt(Request("IDmodificato"),0)
VariantiIDsel = FixNumInt(Request("VariantiID"),0)
pg = FixNumInt(request("pg"),1)
ord = FixDatiInput(Request("o"))

If VariantiIDsel = 0 Then VariantiIDsel = FixNumInt(Session("SessionxModelli"),0)
VariantiID = VariantiIDsel

'***Lista manuale, da completare e/o perfezionare
If opzModelloxTipo=True Then
	arrTipo(0,0) = "1"
	arrTipo(1,0) = "Cani"
	arrTipo(0,1) = "2"
	arrTipo(1,1) = "Gatti"
	arrTipo(0,2) = "3"
	arrTipo(1,2) = "Pesci"
	arrTipo(0,3) = "4"
	arrTipo(1,3) = "Uccelli"
	arrTipo(0,4) = "5"
	arrTipo(1,4) = "Rettili"
	arrTipo(0,5) = "6"
	arrTipo(1,5) = "Piccoli animali"
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'*** creo array delle Marche
If opzModelloxVarianti=True Then 
	SQL = "SELECT DISTINCT(CatModelli.VariantiID), VarNome"& LangArea &" FROM Varianti"
	SQL = SQL & " INNER JOIN CatModelli ON Varianti.VariantiID=CatModelli.VariantiID"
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
	'If VariantiID=0 AND totMarche=>0 Then VariantiID=arrMarche(0,0)
End If

'*** FILTRO
If opzModelloxVarianti=True AND VariantiIDsel>0 Then 
  SelectSQL = cong & " CatModelli.VariantiID=" & VariantiIDsel
  cong = " AND "
  strLink = strLink & "&VariantiID=" & VariantiIDsel 
End If
'******* Conteggio schede
SQL = "SELECT COUNT(ModelloID) as conta "
SQL = SQL & " FROM CatModelli LEFT JOIN Varianti ON CatModelli.VariantiID=Varianti.VariantiID"
SQL = SQL & SelectSQL
'Response.Write(SQL)
'Response.End
rs.Open SQL, connection
conta = cdbl(rs("conta"))
rs.close




TitoloPagina = EtiElenco & " " & EtiModello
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
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
        <div class="tab-content">
          <% If opzModelloxVarianti = True Then %>
          <div class="text-center mb-3">
            <% 
			'**************** SELEZIONE MARCHE
			
			For i =0 to totMarche %>
            <a  class="btn btn-sm btn-info" href="<%= ThisPage %>?VariantiID=<%= arrMarche(0,i) %><%= ParamPagina(strLink,"VariantiID") %>"><%= UCASE(arrMarche(1,i)) %></a> &nbsp;&nbsp;
            <% Next %>
            <a class="btn btn-sm btn-warning" href="<%= ThisPage %>?VariantiID=0<%= ParamPagina(strLink,"VariantiID") %>">*</a> &nbsp;&nbsp; </div>
          <% End If 'opzModelloxVarianti = True %>
          <div class="panel panel-default">
            <div class="panel-heading bg-arancio">
              <h4 class="panel-title"><%= btnAdd %>&nbsp; <%= etiModello %></h4>
            </div>
            <form action="ModelloAgg.asp" method="post" name="NuovoModello" id="NuovoModello">
              <div class="table table-responsive">
                <table class="table table-bordered">
                  <tr>
                    <th><%= EtiModello %></th>
                    <td><input type="text" class="form-control" name="ModelloNome" size="25" /></td>
                    <% If opzModelloxVarianti=True Then %>
                    <th><%= etiVariante %></th>
                    <td><% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
                    <% End If %>
                    <% If opzModelloxTipo=True Then %>
                    <th>Tipo</th>
                    <td><select class="form-select" name="tipo" id="tipo">
                        <% For i=0 to UBOUND(arrTipo,2) %>
                        <option value="<%= arrTipo(0,i) %>"><%= arrTipo(1,i) %></option>
                        <% Next %>
                      </select></td>
                    <% End If %>
                    <td ><button type="submit" class="btn btn-sm btn-primary"><i class="bi bi-plus-lg"></i> &nbsp;<%= btnAdd %></button></td>
                  </tr>
                </table>
              </div >
            </form>
          </div>
          <%
If conta>0 Then
	'*** paginazione
	pgMaxRighe = StorePaging
	pgTot = conta \ pgMaxRighe
	If conta MOD pgMaxRighe>0 Then pgTot = pgTot + 1
	
	SQL = "SELECT CatModelli.*, Varianti.VarNome" & LangArea
	SQL = SQL & " FROM CatModelli LEFT JOIN Varianti ON CatModelli.VariantiID=Varianti.VariantiID"
	SQL = SQL & SelectSQL
	If ord="" Then
		SQL = SQL & " ORDER BY Tipo, ModelloNome"&LangAreaPred
	Else
		SQL = SQL & " ORDER BY " & ord 
	End If
	SQL = SQL & " LIMIT " & (pgMaxRighe*(pg-1))& ", " & pgMaxRighe
	'Response.Write(SQL)
	'Response.End
	rs.Open SQL, connection, adOpenStatic, adLockReadonly 
	
	If Not rs.EOF Then
		MarcaNome = rs("VarNome"& LangArea)
		If BaseDatiSito = "MSAccess" Then 
			rs.PageSize = pgMaxRighe        ' n&deg; items per ogni pagina
			rs.AbsolutePage = pg    ' definisce la pagina corrente di visualizzazione dei record
		End If
	End If

	Response.Write("<div class=""mb-3""><p>")
	If conta=0 Then 
		Response.Write msgNoRecords
	ElseIf conta=1 Then 
		Response.Write msgOneRecord
	Else 
		Response.Write msgNRecords & conta 
	End If
	Response.Write("</p></div>")
	CreaPaginazione pg, conta, StorePaging, 10, strLink 

%>
          <div class="panel panel-default">
            <div class="panel-heading bg-azzurro">
              <h4 class="panel-title"><%= etiElenco %> <%= etiModelli %></h4>
            </div>
            <div class="table table-responsive">
              <table class="table table-bordered">
                <tr >
                  <th width="50" class="text-right">ID</th>
                 
                  <th ><%= EtiModello %></th>
                   <% If opzModelloxVarianti=True Then %>
               
                  <th><%= etiVariante %></th>
                     <% End If %>
                  <% If opzModelloxTipo=True Then %>
                  <th >Tipo</th>
                  <% End If %>
                  <th colspan="2" class="text-center"><%= etiAzioni %></th>
                </tr>
                <%
  rowCount = 0
  Do WHILE NOT rs.EOF AND rowCount < pgMaxRighe
    rowCount = rowCount + 1
    ModelloID = rs("ModelloID")
	VariantiID = rs("VariantiID")
    If IDmodificato = ModelloID Then
        bgcolor = " class=""bg-success text-dark bg-opacity-10"""
    Else
        bgcolor = ""
    End If
  %>
                <form action="ModelloAgg.asp" method="post" name="ModificaModello" id="ModificaModello" onSubmit="onsubmit">
                  <tr <%= bgcolor%>>
                    <td class="text-right"><input type="hidden" name="ModelloID" value="<%= rs("ModelloID") %>" />
                      <%= rs("ModelloID") %>&nbsp;&nbsp;</td>
                    
                    <td ><input name="ModelloNome" class="form-control" type="text" value="<%= rs("ModelloNome"&LangAreaPred) %>" size="25" /></td>
                   <% If opzModelloxVarianti=True Then %>
                 
                    <td ><% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
                       <% End If %>
                    <% If opzModelloxTipo=True Then %>
                    <td ><select class="form-select" name="tipo">
                        <% For i=0 to UBOUND(arrTipo,2) %>
                        <option <%= selected(arrTipo(1,i),rs("tipo") ) %> value="<%= arrTipo(1,i) %>"><%= arrTipo(1,i) %></option>
                        <% Next %>
                      </select></td>
                    <% End If %>
                    <td width="40" class="text-center" ><button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                    <td width="40" class="text-center"><% If bolCancella = True Then %>
                      <a class="btn btn-sm btn-light" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="ModelloCanc.asp?ModelloID=<%= rs("ModelloID") %>&VariantiID=<%= VariantiID %>"><i class="bi bi-trash3 fa-lg text-danger"></i></a>
                      <% Else %>
                      <a class="btn btn-sm btn-light" title="Cancellazione non consentita" data-bs-toggle="tooltip" href=""><i class="fas fa-trash-alt fa-lg grigio"></i></a>
                      <% End If %></td>
                  </tr>
                </form>
                <% 
    rs.MoveNext
  Loop 
  %>
              </table>
            </div>
          </div>
          <%
  rs.Close


End If 'conta = 0

Set rs = Nothing 
ConnectionChiudi()
%>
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
