<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1
Const test = 0
bcLiv2= "Operazioni Batch"
TitoloPagina = "Modifica multipla posizione"

Dim CBselect, arrSelect
Dim MenuParent, MenuParent2
Dim MenuPos, list2
Dim record, arrRecord, TotRecord
Dim SQL, rs
Dim arrDati, totDati
Dim conferma
Dim i
'Dim item
Dim strNewsSel		'serve per TabBox
Dim ParamBack
Dim Tabsel

TabSel = 3

CBselect = Trim(Request("CBselect"))
MenuParent = FixNumInt(request("MenuParent"),0)
MenuParent2 = FixNumInt(request("MenuParent"),0)
conferma = Trim(Request("conferma"))
ParamBack = Request("Paramback")

backpage = "PagesElenco.asp?" & ParamBack

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
If conferma = "True" AND MenuParent>0 AND CBselect<>"" Then
	SQL = "SELECT CategoriaID, MenuPos, PageCod FROM Pages WHERE PageID=" & MenuParent
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If Not rs.EOF Then
		CategoriaID = rs("CategoriaID")
		MenuPos = rs("MenuPos")
		cod1 = left(rs("PageCod"),3)
	End If
	rs.close
	arrSelect = split(CBselect,",")
	For i=0 to UBOUND(arrSelect)
	  PageID = Trim(arrSelect(i))
	  If PageID<>MenuParent Then
		Liv = 2
		list2 = i +1 
		If list2>999 Then list2 = 999
		cod2 = CampiFixed(list2,3,"C")
		PageCod = ScriviCod
		SQL = "UPDATE Pages SET PageCod='" & PageCod & "', MenuPos='" & left(cod1,1) & "', MenuLiv=2, MenuList="& list2 &", MenuParent="& MenuParent &", MenuParent2=0, ContaSub=" & FncContaSubID( PageID) & ", CategoriaID="& CategoriaID &" WHERE PageID=" & PageID
		If test=0 Then 
			Connection.Execute SQL
		Else
			Response.Write(SQL & "<br>")
		End If
	  End If	'PageID<>MenuParent
	Next
End If

'Server.Execute "/easyPages/pagecod/CodRicrea.asp?back=1&CercaIDexact=" & PageID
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
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxBatch_inc.asp"-->
        <div class="tab-content">
<%
If CBselect = "" Then 
	errorform "Nessuna pagina selezionata", BackPage
Else
	If conferma = "" Then
	  SQL = "SELECT Pages.PageID, Pages.CategoriaID, Titolo" & LangAreaPred
	  SQL = SQL & " FROM (Pages LEFT JOIN PagesLang  ON Pages.PageID=PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
	  SQL = SQL & " WHERE Pages.PageID IN (" & CBselect & ",-1)"
  	  'Response.Write(SQl & " - 158<br>")
  	  'Response.End
	  rs.Open SQL, Connection
	  If rs.EOF then
		  rs.close
		  totDati = -1
		  TestoMessaggio = "Nessuna selezione valida  oppure non sei autorizzato alla cancellazione delle schede scelta."		'concludere procedua e pulizia pagina
		  errore = errore + 1
	  Else 
		  'Raccolta DatiSchede
		  arrDati = rs.GetRows()
		  totDati = UBOUND(ArrDati,2)
		  rs.close
	  End If
%>
          <form action="<%= ThisPage %>" method="post" name="FrmModifica" id="FrmModifica">
            <div class="alert alert-warning">
              <p>Stai per <strong> spostare</strong>  le pagine qui elencate.<br />
               <%= msgOperazioneIrreversibile %></p>
            </div>
            <div class="table-responsive">
            <table class="table table-bordered table-centered"  align="center" style="max-width:780px; margin:0 auto">
              <tr>
                <th align="left"  valign="top"><%= etiTitolo %></th>
                <th valign="top">Destinazione</th>
              </tr>
              <tr>
                <td width="50%" align="left"  valign="top"><ul class="list-unstyled"><% For i = 0 to TotDati %>
                  <li><input name="CBselect" value="<%= arrDati(0,i)%>" type="checkbox" checked>&nbsp; <%= arrDati(0,i)%> - <%= arrDati(2,i) %></li>
                  <% Next %></ul></td>
                <td width="50%" valign="top"><input placeholder="PageID liv. 1" class="form-control" name="MenuParent" type="text" value=""></td>
              </tr>
            </table></div><!--//table-responsive-->
            <div align="center"><br />
              <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><%= btnAnnulla %></button>
              <button type="submit" class="btn btn-primary"><%= BtnSubmit %></button>
            </div>
          </form>
          <% 
		  End If '*** CONFERMA

End If 'Checkbox	
set rs = Nothing
ConnectionChiudi()

%>
          <div class="clear"></div>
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
<% If errore = 0 AND conferma="True" Then
	Response.Redirect backpage
End If
%>