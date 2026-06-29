<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
ModuloID = 2
bcLiv2 = etiGestione & " " & lPagina
TitoloPagina = "QR Code"


Dim SchedaID
Dim SchCod, SchNome
Dim ContaCaratteri
Dim strQRCode, strPaginaCanonical
Dim SQL, rs, JoinSQL
Dim strLink, pg
Dim ParamBack
Dim i	
Dim TabSel

TabSel = 11

SchedaID = FixNumInt(Request.QueryString("SchedaID"),0)
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "pg")

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'*** Dati generali scheda
JoinSQL = "CatSchede"
If CnfStoreCategorieMulti = True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"


SQL = "SELECT Categoria.CategoriaCOD, Categoria.CatNome"& LangAreaPred &", Settore.SettoreNome"& LangAreaPred & ", SottoCategoria.SubCatNome"& LangAreaPred &", CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred 
SQL = SQL & " FROM " & JoinSQL
SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
'Response.Write SQL
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
If Not rs.EOF Then
	SchCod = rs("SchCod")
	SchNome = rs("SchNome" & LangAreaPred)
	CategoriaCOD = rs("CategoriaCOD")
	CategoriaNome = rs("CatNome" & LangAreaPred)
	SettoreNome = rs("SettoreNome" & LangAreaPred)
	SubCatNome = rs("SubCatNome"& LangAreaPred)
End If
rs.close
ConnectionChiudi()

NomeCategoriaFull = SettoreNome
If NomeCategoriaFull<>CategoriaNome Then  NomeCategoriaFull = NomeCategoriaFull & " - " & CategoriaNome
If CnfStoreCategorieLivMax=3 AND SubCatNome <>"" Then	
	NomeCategoriaFull = NomeCategoriaFull & " - " & SubCatNome
End If

IndicizzaMotori = "noindex, nofollow"
TitoloPagina = TitoloPagina &" - " & SchNome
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
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" --> <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <div class="alert alert-warning">
          <p>ATTENZIONE ! Testate accuratamente le funzionalità di questo QR Code prima di diffonderlo a terzi (tramite stampati, pagine web, ecc.)</p>
        </div>
        <div class="row">
          <% 
       For i = 1 to LangMax
		If eval("lang"& i)= True Then 
		  strPaginaCanonical = CreaLinkCompleto(CreaLinkStore (NomeCategoriaFull, CategoriaCOD, pg, SchNome, SchedaID, i))
		  '*** QRCode
		  strQRCode = "<img src=""https://chart.apis.google.com/chart?chs=450x450&cht=qr&chl="&  strPaginaCanonical &""" width=""450"" height=""450"" class=""img-fluid"" alt=""QR Code"" >"
		  %>
          <div class="col-md col-sm-4"><%= strQRCode %><br>
            <%= PaginaCanonical %></div>
          <%
		End If
	Next 
	%>
        </div>
        <!--//row--> 
      </div>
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
