<!--#include virtual="/easyAdmin/ASPheader.asp" -->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = FixNumInt(Request("ModuloID"),1)
bcLiv2 = etiGestione & " " & lPagina


TitoloPagina = "Crea backup DB"
pageMetaTitle = CDSN & " "& etiPDC&": " & EtiEditor

Dim arrTable

'*** SISTEMA
'Settore, Categoria, Sottocategoria, Varianti
'menu, menusezioni, cnfmetatag
'anagrafica, listtipoutente
'*** Pages
'Pages, PagesLang, fotoextra, tblmedia, tblbanner,tblbannerrelaz, tblrelazioni
'tbldocumenti, tbldocumentirelaz, tbldocumentisez, tblmedia 
'*** CATALOGO
'catcustom, catmisure, catmodelli, catschedexmodelli, catparametriopz, catschedexparametriopz
'catschede, catschederelaz, catschedexcategoria, catprodotti, catprodottixdisp
'coloricartella, coloridef, coloridefxscheda
'*** COMMERCE
'comcarrello, comcodicisconto, comdesideri
'comordine, comordineregalo, comordinerighe, comordinexordinistatus, comspedindirizzi, comcodiciscontoxordine
'compagamenti, comspedcosti, comspedarea, comformule, comformuleassocia

Function CreaBackUp(oldTbl, strPrefisso)
	Dim strData
	Dim SQL
	
	strData = Year(Now()) & CampiFixed(Month(Now()),2,"D") & CampiFixed(Day(Now()),2,"D") 
	newTbl = strPrefisso & strData & "_" & oldTbl
'	SQL = "DROP TABLE IF EXISTS " & newTbl
'	Connection.Execute SQL
	
	SQL = "CREATE TABLE IF NOT EXISTS "& newTbl & " LIKE " & oldTbl
	Connection.Execute SQL
	
	SQL = "INSERT IGNORE  "& newTbl & " SELECT * FROM " & oldTbl
	Connection.Execute SQL
End Function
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
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->&nbsp;<!-- InstanceEndEditable --> </div>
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
