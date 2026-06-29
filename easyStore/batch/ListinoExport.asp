<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If Cint(TipoUtente)<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 5
Titolopagina = "Export data"

Dim SQL
Dim JoinSQL, SelectSQL, cong

'*** Filtro
SelectSQL = ""
cong = " WHERE "
If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then
	SelectSQL = SelectSQL & cong & " Categoria.CategoriaCOD='" & CategoriaCOD &"'"
	cong = " AND "
	strLink = strLink & " &CategoriaCOD=" & CategoriaCOD
End If
If VariantiID>0 Then
	SelectSQL = SelectSQL & cong & " CatSchede.VariantiID='" & VariantiID &"'"
	cong = " AND "
	strLink = strLink & " &VariantiID=" & VariantiID
End If

'**** JoinSQL
JoinSQL = "CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
If opzVarianti=True Then
	JoinSQL = " Varianti RIGHT JOIN (" & JoinSQL & ") ON Varianti.VariantiID = CatSchede.VariantiID"
End If

If CnfStoreCategorieParamOpz=True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexParametriOpz ON CatSchede.SchedaID = CatSchedexParametriOpz.SchedaID"
End If
'*** Categorie
If CnfStoreCategorieMulti = True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
'End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
JoinSQL = " FROM " & JoinSQL


SQL = "SELECT CatSchede.CategoriaID, Settore.SettoreNome"& LangAreaPred &", Categoria.CatNome"& LangAreaPred &", CatSchede.SchedaID, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchDescr"& LangAreaPred &", CatSchede.SchPrezzo, CatSchede.SchSconto, CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome"& LangAreaPred &", CatProdotti.ProdPrezzo, CatProdotti.ProdGiacenza, CatProdotti.ProdSconto, CatProdotti.ProdListino1, CatProdotti.ProdListino2, CatProdotti.ProdListino3"
SQL = SQL & JoinSQL & SelectSQL
SQL = SQL & " ORDER BY Settore.SettoreList, Categoria.CatList, CatSchede.SchList"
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
      <p><% If lang>1 Then %> Click on the button below to export Price lists (xls file)<% Else %>Clicca sul bottone sottostante per esportare i listini
<% End If %>
 </p>
      <form action="/easyAdmin/upload/Export2Excel.asp" method="post">
        <input name="exptipo" type="hidden" value="xls" />
        <input name="expnome" type="hidden" value="registrazione" />
        <input name="expSQL" type="hidden" value="<%= SQL %>" />
        <div class="text-center" align="center">
          <button class="btn btn-primary" type="submit">Esporta come XLS</button>
        </div>
      </form>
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
