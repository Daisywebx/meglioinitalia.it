<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If Cint(TipoUtente)<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If
ModuloID = 2

TitoloPagina = "Stampa elenco prodotti"

Dim prezzo, sconto
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
Dim SQL, rs, SelectSQL, cong
Dim pg, rowCount, i
Dim conta, contaprodotti
Dim bg
Dim categoriaBMK
Dim strLink

cong = " WHERE "
CategoriaCOD = Trim(Request.QueryString("CategoriaCOD"))
VariantiID = FixNumInt(Request("VariantiID"),0)
pg = FixNumInt(Request( "pg" ),1)

SettoreNome = ""
CategoriaNome = ""
strLink = "&VediAdmin=1"		'non serve: non c'è paginazione

'*** SelectSQL
SelectSQL = ""
If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then
	If len(CategoriaCOD)=9 Then
		SelectSQL = SelectSQL & cong & " SottoCategoria.SubcatCOD='" & CategoriaCOD &"'"
	Else
		SelectSQL = SelectSQL & cong & " Categoria.CategoriaCOD='" & CategoriaCOD &"'"
	End If
	cong = " AND "
	strLink = strLink & " &CategoriaCOD=" & CategoriaCOD
End If
If VariantiID>0 Then
	SelectSQL = SelectSQL & cong & " CatSchede.VariantiID=" & VariantiID 
	cong = " AND "
	strLink = strLink & " &VariantiID=" & VariantiID
End If


ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'******* Conteggio schede
If BaseDatiSito = "MSAccess" Then
	SQL = "SELECT COUNT(" & CnfCategorieTbl & ".SchedaID) as conta"
	SQL = SQL & eSJoinSQL & SelectSQL
	SQL = SQL & " GROUP BY  " & CnfCategorieTbl & ".SchedaID" 
Else
	SQL = "SELECT COUNT(DISTINCT(" & CnfCategorieTbl & ".SchedaID)) as conta"
	SQL = SQL & eSJoinSQL & SelectSQL
End If
'Response.Write(SQl)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If BaseDatiSito = "MSAccess" Then
	conta  = clng(rs.RecordCount)
Else
	conta  = clng(rs("conta"))
End If
rs.close

SQL = "SELECT COUNT(DISTINCT(Catprodotti.ProdottoID)) as conta"
SQL = SQL & eSJoinSQL & SelectSQL
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
contaprodotti  = clng(rs("conta"))
rs.close
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="panel panel-default noprint">
        <div class="panel-body">
          <form name="FrmCerca" id="FrmCerca" action="<%= ThisPage %>" >
            <div class="row">
              <div class="col-md-3 col-sm-6">
                <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
                <div class="piccolo"><%= EtiCategorie %></div>
                
                <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %> 
                
              </div>
              <% If opzVarianti=True Then %>
              <div class="col-md-3 col-sm-6">
                <div class="piccolo"><%= EtiVariante %></div>
                
                <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></div>
              <% End If %>
              <div class="col-md-3 col-sm-6 text-right">
                <button type="button" class="btn btn-warning" onClick="window.print()"><span class="bi bi-printer"></span> <%= etistampa %></button>
              </div>
            </div>
          </form>
        </div>
      </div>
      <%'''**** Lettura DB
SQL = "SELECT CatSchede.SchedaID, CatSchede.CategoriaID, Settore.SettoreNome"& LangAreaPred &", Categoria.CatNome"& LangAreaPred &", CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchDescr"& LangAreaPred &", CatSchede.SchPrezzo, CatSchede.SchSconto, CatSchede.SchVisibile, CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome"& LangAreaPred &", CatProdotti.ProdPrezzo, CatProdotti.ProdSconto, CatProdotti.ProdListino1, CatProdotti.ProdListino2, CatProdotti.ProdListino3, CatProdotti.ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione"
If opzVarianti = True Then
	SQL = SQL & ", VarNome_it"
End If
SQL = SQL & eSJoinSQL & SelectSQL
SQL = SQL & " ORDER BY Settore.SettoreList, Categoria.CatList, CatSchede.SchList"
'If BaseDatiSito = "MySql" Then
'	SQL = SQL & " LIMIT " & (StorePaging*(pg -1))& ", " & StorePaging
'End If
'Response.write sql
'Response.End
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 

If rs.EOF Then 
	Response.Write "<p>Non ci sono prodotti presenti per il settore richiesta o &egrave; stato cancellato l'ultimo prodotto contenuto in una categoria: occorre effettuare una nuova selezione</p>" 
Else
	If conta>1 Then 
		Response.Write "<p>Sono presenti " & conta & " schede  ("& contaprodotti &" righe prodotti)</p>"
	Else
		Response.Write "<p>&Egrave; presente una sola scheda ("& contaprodotti &" righe prodotti)</p>"
	End If
	If BaseDatiSito = "MSAccess" Then 
	    rs.PageSize = StorePaging      ' n&deg; items per ogni pagina
	    rs.AbsolutePage = pg    ' definisce la pagina corrente di visualizzazione dei record
	End If

	'CreaPaginazione pg, conta, StorePaging, 10, strLink  %>
      <table class="table table-bordered table-sm" width="100%" cellpadding="2" cellspacing="0" >
        <% '''Visualizza elenco
      categoriaBMK = ""
      WHILE NOT rs.EOF 'AND rowCount < rs.PageSize
          rowCount = rowCount + 1
          If (rowCount MOD 2)<> 0 Then ' colore righe alternate
              bg = "bg1"
          Else
              bg = "bg2"
          End If
          If SchMultiProd = False Then
              Prezzo = rs("SchPrezzo")
              Sconto = rs("SchSconto")
          Else
              Prezzo = rs("ProdPrezzo")
              Sconto = rs("ProdSconto")
          End If
          'RigaEti = rs("SchNome" & LangAreaPred)
          'If rs("ProdNome" & LangAreaPred)<>RigaEti Then
          '    RigaEti = RigaEti & " - " & rs("ProdNome" & LangAreaPred)
          'End If
		  RigaEti = rs("ProdNome" & LangAreaPred)
          If Request("ID")=rs("ProdottoID") Then bg="bg3"
          If categoriaBMK <> rs("CategoriaID") Then 
              categoriaBMK = rs("CategoriaID")
              SettoreNome = rs("SettoreNome" & LangAreaPred)
              CategoriaNome = rs("CatNome" & LangAreaPred) %>
        <thead>
          <tr>
            <th colspan="11" align="center"><strong><%= UCASE(SettoreNome) %> - <%= UCASE(CategoriaNome )%></strong></th>
          </tr>
          <tr>
            <th colspan="2" align="left">SchedaID</th>
             <% If opzVarianti = True Then %><th  align="left"><%= etiVarianti %></th><% End If %>
            <th  align="left">Scheda</th>
            <th  align="left">ProdCod</th>
            <th  align="left">Nome</th>
            <% If opzProdGiacenza=True Then %>
            <th width="80" align="center" >Giacenza</th>
            <th width="80" align="center" >Considera<br>
              giacenza</th>
            <th width="80" align="center" >Fine<br>
              Serie</th>
            <% End If %>
            <th width="80"  align="right">Prezzo&nbsp;</th>
            <% If ProdScontoVedi =True Then %>
            <th width="80"  align="right">Sconto&nbsp;</th>
            <% End If
				  If ProdListino1Utente<999 Then %>
            <th width="80"  align="right"><%= Listino1Eti %>&nbsp;</th>
            <% End If
				  If ProdListino2Utente<999 Then %>
            <th width="80"  align="right"><%= Listino2Eti %>&nbsp;</th>
            <% End If
				  If ProdListino3Utente<999 Then %>
            <th width="80"  align="right"><%= Listino3Eti %>&nbsp;</th>
            <% End If %>
          </tr>
          <% End If %>
        </thead>
        <tbody>
          <tr class="<%= bg %>">
            <td class="text-center" ><% If rs("SchVisibile")="1" Then %>
              <i class="bi bi-eye fa-lg link-dark"></i>
              <% Else  %>
              <i class="bi bi-eye-slash fa-lg grigio"></i>
              <% End If %></td>
            <td class="text-right" ><%= rs("SchedaID") %></td>
            
          <% If opzVarianti = True Then %><td ><%= rs("VarNome" & LangAreaPred) %></td><% End If %>

            
            <td ><%= rs("SchNome" & LangAreaPred) %></td>
            <td  ><strong><%= rs("ProdCOD") %></strong></td>
            <td ><%= RigaEti %></td>
            <% If opzProdGiacenza=True Then %>
            <td align="right" ><%= rs("ProdGiacenza") %></td>
            <td align="center"  ><input name="ProdGiacenzaVerifica" type="checkbox" value="1" <%= checked(rs("ProdGiacenzaVerifica"),1) %> /></td>
            <td align="center" ><input name="ProdFuoriProduzione" type="checkbox"  value="<%= ProdFuoriProduzione %>" <%= checked(rs("ProdFuoriProduzione"),1) %> /></td>
            <% End If 'opzProdGiacenza%>
            <td width="90"  align="right"><% If IsNumeric(Prezzo)  Then %>
              <b><%= Euro(Prezzo) %>&nbsp;&#8364;</b>
              <% End If %>
              &nbsp; </td>
            <% If ProdScontoVedi =True Then %>
            <td width="50"  align="right"><% If IsNumeric(Sconto)  Then %>
              <b><%= Sconto %>%</b>
              <% End If %>
              &nbsp; </td>
            <% End If %>
            <% If ProdListino1Utente<999 Then %>
            <td  align="right"><%= euro(rs("ProdListino1")) %>&nbsp;&#8364;</td>
            <% End If %>
            <% If ProdListino2Utente<999  Then %>
            <td  align="right"><%= euro(rs("ProdListino2")) %>&nbsp;&#8364;</td>
            <% End If %>
            <% If ProdListino3Utente<999  Then %>
            <td  align="right"><%= euro(rs("ProdListino3")) %>&nbsp;&#8364;</td>
            <% End If %>
          </tr>
          <% rs.MoveNext
      WEND %>
        </tbody>
      </table>
      <% End If 'rs.EOF
rs.Close
Set rs = Nothing
ConnectionChiudi()
%>
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
