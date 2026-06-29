<!--#include virtual="/easyAdmin/ASPheader.asp" -->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 
ModuloID = 2
bcLiv2 = EtiAvanzate
TitoloPagina = "Esporta testi"


Dim arrRecord, totRecord
Dim SQL, rs, JoinSQL
Dim i

'*** JoinSQL
JoinSQL = " CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID "
If CnfStoreCategorieMulti = True  Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
If CnfStoreCategorieLivMax=3 Then 'Subcat attiva 
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"

SQL = "SELECT DISTINCT(CatSchede.SchedaID), CatSchede.SchNome" & LangAreaPred &", CatSchede.SchAnteprima" & LangAreaPred &",  CatSchede.Schdescr" & LangAreaPred & ", Settore.SettoreNome"& LangArea & ", Categoria.CatNome"& LangArea 
SQL = SQL & ", CatSchede.SchNome" & suffix(2) &", CatSchede.SchAnteprima" & suffix(2)  &",  CatSchede.Schdescr" & suffix(2)  
SQL = SQL & " FROM " & JoinSQL &" ORDER BY SettoreList, CatList, CatSchede.SchList"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then		
  arrRecord = rs.GetRows()
  totRecord = ubound(arrRecord, 2)
Else
  totRecord = -1
End If
rs.close
Set rs = Nothing
ConnectionChiudi()

pageMetaTitle = CDSN & " "& bcLiv2 &": " & TitoloPagina
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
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
	  <% 
	  If totRecord>=0 Then 
	  	For i=0 to totRecord
	  %>
	  <p style="font-size:x-large;"><strong class="text-danger">ID: </strong><%= arrRecord(0,i) %></p>
	  <p><strong class="text-danger">Categoria: </strong><%= arrRecord(4,i) %><% If arrRecord(4,i)<>arrRecord(5,i) Then %>&nbsp;<%= arrRecord(5,i) %><% End If %>
</p>
      <p><strong class="text-danger">Titolo: </strong><%= arrRecord(1,i) %></p>
      <p><strong class="text-danger">Anteprima: </strong><%= arrRecord(2,i) %></p><hr>
	  <%= arrRecord(3,i) %><%'= RemoveHtmlTag(arrRecord(3,i)) %><hr><br><br>
    p><strong class="text-danger">Titolo EN: </strong><%= arrRecord(6,i) %></p>
      <p><strong class="text-danger">Anteprima EN : </strong><%= arrRecord(7,i) %></p><hr>
	  <%= arrRecord(8,i) %>
	  <% 
	  	Next
	  End If 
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
