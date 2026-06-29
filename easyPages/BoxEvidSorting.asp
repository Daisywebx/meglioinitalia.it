<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1

bcLiv2 = EtiAvanzate
TitoloPagina = etiOrdinamento & " Evidenza"

Dim arrRecord, TotRecord
Dim conta
Dim SQL, rs
Dim i
Dim TabSel

TabSel = 4		'Proprietà avanzate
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
      <div class="row">
        <% 
		ConnectionApri()
		For i=1 to 3
			  If eval("BoxMaxEvid"&i)>0 Then 
				  SQL = "SELECT Pages.PageID, MenuTit"& LangAreaPred &", Evid"&i&"_List"
				  SQL = SQL & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID"
				  SQL = SQL & " WHERE visibile='1' AND CategoriaID='"& CategoriaIDnavPred &"'"
				  SQL = SQL & " AND evid"&i&"='1' ORDER BY Evid"&i&"_list, PageCod"
				'  Response.Write(SQL)
				'  Response.End
				  set rs = GetRecordset(SQL,1)
				  If not rs.EOF Then %>
        <div class="col-sm-6">
          <div class="h_title3"><%= UCASE(eval("BoxEtiEvid"&i)) %></div>
          <table width="100%" class="table table-striped" align="center" >
            <tr>
              <th width="20"><%= EtiOrdina %></th>
              <th align="center">Escludi<%= FncIconHelp("Seleziona per escludere dall'evidenza") %></th>
              <th align="center">ID</th>
              <th><%= EtiTitolo %></th>
              <th>&nbsp;</th>
            </tr>
            <% Do While Not rs.EOF  %>
            <form action="/easyPages/BoxEvidList.asp" method="post" name="menunews<%= rs("PageID") %>" id="menunews<%= rs("PageID") %>">
              <tr>
                <td  ><input name="Evid<%= i %>_list" type="text" id="Evid<%= i %>_list" value="<%= rs("Evid"&i&"_list") %>" size="2" /></td>
                <td  align="left"><input name="escludi" type="checkbox" id="escludi" title="escludi dalla selezione" value="1" data-bs-toggle="tooltip"></td>
                <td  align="left"><strong><%= rs("PageID") %>&nbsp;</strong></td>
                <td  ><a href="/easyPages/Page.asp?pageid=<%= rs("PageID") %>" target="_blank"><%= rs("MenuTit"& LangAreaPred) %></a></td>
                <td align="center" ><input name="PageID" type="hidden" value="<%= rs("PageID") %>" />
                  <input name="campo" type="hidden" value="<%= "Evid" & i %>" />
                  <button class="btn btn-sm btn-primary" type="submit">ok</button></td>
              </tr>
            </form>
            <% rs.movenext
                      	  Loop %>
          </table>
          <br />
        </div>
        <% End If 'rs.EOF
				  rs.Close
			  End If 	''BoxMaxEvid
		   Next 
		  
		  If TipoUtente=999 Then
		  '****Ricette
		  SQL = "SELECT Pages.PageID, MenuTit"& LangAreaPred &", Evid1_List"
		  SQL = SQL & " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID) LEFT JOIN Categoria On Pages.CategoriaID=Categoria.CategoriaID"
		  SQL = SQL & " WHERE visibile='1' AND LEFT(CategoriaCOD,3)='009'"
		  SQL = SQL & " AND evid1='1' ORDER BY Evid1_list, PageCod"
'		  Response.Write(SQL)
'		  Response.End
		  set rs = GetRecordset(SQL,1)
		  If not rs.EOF Then %>
        <div class="col-sm-6">
          <div class="h_title3">Ricette</div>
          <table width="100%" class="table table-striped" align="center" >
            <tr>
              <th width="20"><%= EtiOrdina %></th>
              <th align="center">Escludi<%= FncIconHelp("Seleziona per escludere dall'evidenza") %></th>
              <th align="center">ID</th>
              <th><%= EtiTitolo %></th>
              <th>&nbsp;</th>
            </tr>
            <% Do While Not rs.EOF  %>
            <form action="/easyPages/BoxEvidList.asp" method="post" name="menunews<%= rs("PageID") %>" id="menunews<%= rs("PageID") %>">
              <tr>
                <td  ><input name="Evid<%= i %>_list" type="text" id="Evid<%= i %>_list" value="<%= rs("Evid"&i&"_list") %>" size="2" /></td>
                <td  align="left"><input name="escludi" type="checkbox" id="escludi" title="escludi dalla selezione" value="1" data-bs-toggle="tooltip"></td>
                <td  align="left"><strong><%= rs("PageID") %>&nbsp;</strong></td>
                <td  ><a href="/easyPages/Page.asp?pageid=<%= rs("PageID") %>" target="_blank"><%= rs("MenuTit"& LangAreaPred) %></a></td>
                <td align="center" ><input name="PageID" type="hidden" value="<%= rs("PageID") %>" />
                  <input name="campo" type="hidden" value="<%= "Evid" & i %>" />
                  <button class="btn btn-sm btn-primary" type="submit">ok</button></td>
              </tr>
            </form>
            <% rs.movenext
                      	  Loop %>
          </table>
          <br />
        </div>
        <% 
		End If 'rs.EOF
		rs.Close
		End If		'TipoUtente=999  
	   Set rs = Nothing 
	   ConnectionChiudi()
%>
        <div class="clear"></div>
      </div>
      <!--row--><!-- InstanceEndEditable --> </div>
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
