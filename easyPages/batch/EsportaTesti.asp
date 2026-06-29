<!--#include virtual="/easyAdmin/ASPheader.asp" -->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 
ModuloID = 1
bcLiv2 = EtiAvanzate
GestMenusxSize = 0
TitoloPagina = "Esporta testi"

Dim LangSel
Dim arrRecord, totRecord
Dim SQL, rs
Dim i

LangSel = FixNumInt(request("Langsel"), LangPred)
SQL = "SELECT Pages.PageID, Titolo_" & l(LangSel) &", Anteprima_" & l(LangSel) &", Testo_" & l(LangSel) & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID ORDER BY PageCod"
'Response.Write(SQL)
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
      <div class="text-left mb-3">
        <div class="panel panel-default"><div class="panel-body">
          <form  class="form-inline" action="<%= ThisPage %>" method="get">
           <label class="float-start">Scegli lingua&nbsp;&nbsp;&nbsp;&nbsp; </label> <select name="langsel" <%= strSelect_onChange %> class="form-control">
              <%  For lang_i=1 to LangMax  
       If eval("lang"& lang_i) Then %>
              <option value="<%= lang_i %>" <%= selected(lang,lang_i) %>><%= ltxt(lang_i) %></option>
              <% End If
        Next %>
            </select>&nbsp;&nbsp;&nbsp;&nbsp;
            <button class="btn btn-primary" type="submit"><%= btnsubmit %></button>
          </form>
        </div> </div>
        <!--//panel--> 
      </div>
      <% 
	  If totRecord>=0 Then 
	  	For i=0 to totRecord
	  %>
      <p style="font-size:x-large;"><strong class="text-danger">ID: </strong><%= arrRecord(0,i) %></p>
      <p><strong class="text-danger">Titolo: </strong><%= arrRecord(1,i) %></p>
      <p><strong class="text-danger">Anteprima: </strong><%= arrRecord(2,i) %></p>
      <%= arrRecord(3,i) %>
      <%'= RemoveHtmlTag(arrRecord(3,i)) %>
      <br>
      <hr>
      <br>
      <hr>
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
