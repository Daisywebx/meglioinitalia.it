<!--#include virtual="/easyAdmin/ASPheader.asp"-->

<% 
ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina
TitoloPagina = "QR Code"


Dim NewsTitolo, NewsAnteprima, NewsAnteprimaIco
Dim NewsVisibile, MenuParent, MenuParent2
Dim ContaCaratteri
Dim strQRCode, strHttp, strDominio
Dim strPaginaCanonical
Dim SQL, rs
Dim strLink
Dim ParamBack
Dim i	
Dim TabSel

TabSel = 9

PageID = FixNumInt(Request.QueryString("PageID"),0)
If PageID = 0 Then PageID = FixNumInt(Request("ID"),0)

ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "pg")

''***Dati generali pagina
ConnectionApri()
NewsInfo(PageID) 
ConnectionChiudi()

IndicizzaMotori = "noindex, nofollow"
pageMetaTitle = TitoloPagina &": " & NewsTitolo
TitoloPagina = "<em>" & TitoloPagina&"</em>: " & NewsTitolo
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
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" --><!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <div class="alert alert-warning">
          <p>ATTENZIONE ! Testate accuratamente le funzionalità di questo QR Code prima di diffonderlo a terzi (tramite stampati, pagine web, ecc.)</p>
        </div>
        <div class="row">
        
       
        <% 
       For i = 1 to LangMax
		If eval("lang"& i)= True Then 
		  
		  If PageID=pagNewsHome Then
		  	strPaginaCanonical = CreaLinkCompleto(CreaLinkHome(i))
		  Else
		  	strPaginaCanonical = CreaLinkCompleto(CreaLinkNews(NewsTitolo, PageID, i))
		  End If
		  '*** QRCode
		  strQRCode = "<img src=""//chart.apis.google.com/chart?chs=450x450&cht=qr&chl="&  strPaginaCanonical &""" width=""450"" height=""450"" alt=""QR Code"" >"
		  %>
        <div class="col-sm text-center"><h5><%= strPaginaCanonical %></h5>
		<%= strQRCode %>
        </div>
        <%
		End If
	Next 
	%>
      </div><!--//row--> </div>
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
