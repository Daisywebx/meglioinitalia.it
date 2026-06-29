<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

bcLiv2= "Operazioni Batch"
TitoloPagina = "Modifica multipla " & EtiOfferteATempo & " schede"

Dim SchedaID
Dim strVariantiID, strCategoriaCOD
Dim sconto
Dim CBGroup
Dim arrProdotti, totProdotti, i_prodotti
Dim stringa
Dim SQL, rs, selectSQL, JoinSQL, cong
Dim arrDati, TotDati
Dim conferma
Dim i, item
Dim strSchedeSel		'serve per TabBox
Dim ParamBack
Dim Tabsel
Dim DataInizio, DataFine
Dim bmk

TabSel = 7

i = 0
stringa = ""
azione = "verifica"
selectSQL = ""
cong = " WHERE "

CBGroup = Trim(Request("CBOffer"))
If CBGroup = "" Then CBGroup = Trim(Request("CBGroup"))
strVariantiID = Trim(Request("VariantiID"))
strCategoriaCOD = Trim(Request("CategoriaCOD"))
SchDataInizio = Request("DataInizio")
SchDataFine = Request("DataFine")
sconto = FixNumInt(Request("sconto"),0)
conferma = Trim(Request("conferma"))

backpage = "SchedeElenco.asp?" & Request("Paramback")
strSchedeSel = CBGroup
TotDati = -1

'*** JoinSQL
JoinSQL = "CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
If CnfStoreCategorieMulti = True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
'End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"

'*** selezione manuale
selectSQL = " WHERE SchSlide='0'"
cong = " AND "

If CBGroup<>"" Then
  SelectSQL = SelectSQL & cong & CnfCategorieTbl & ".SchedaID IN (" & CBGroup &")" 
  stringa = SelectSQL
  cong = " AND " 
End If

If strVariantiID<>"" Then
	selectSQL = selectSQL & cong & " VariantiID IN ("& strVariantiID &")" 
	cong = " AND "
End If
If strCategoriaCOD<>"" Then
	SelectSQL = SelectSQL & cong & "Categoria.CategoriaCOD IN ('" & replace(strCategoriaCOD,",","','") &"')" 
	cong = " AND " 
End If
'Response.Write(SelectSQL)
'Response.End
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
          <div class="text-right"> <a class="btn btn-danger" href="/easyCommerce/batch/SvuotaOfferte.asp?back=multi&CBGroup=<%= CBGroup %>"><i class="fas fa-trash-alt" aria-hidden="true"></i> &nbsp; Cancella <%= etiOfferteATempo %> precedenti</a> </div>
          <%
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
If conferma="True" Then
	If SchDataInizio = "" Then 
		errore = errore + 1
		MsgErrore = MsgErrore & "<br>- occorre specificare la data di inizio"
	End If
	If SchDataFine = "" Then 
		errore = errore + 1 
		MsgErrore = MsgErrore & "<br>- occorre specificare la data di fine"
	End If
	If sconto = 0 Then 
		errore = errore + 1 
		MsgErrore = MsgErrore & "<br>- occorre specificare lo sconto"
	End If
'	If strCategoriaCOD = "" AND strVariantiID = "" Then 
'		errore = errore + 1 
'		MsgErrore = MsgErrore & "<br>- occorre specificare un filtro per i prodotti"
'	End If
	If errore>0 Then Response.Write("<div class=""alert alert-danger""><p>ATTENZIONE! Si sono verificati uno o più errori:" & MsgErrore & "</p></div>")
End If

If conferma="True" AND errore = 0  Then
	'***Schede
	SQL = "UPDATE "& JoinSQL 
	SQL = SQL & " SET SchDataInizio='"& FixDateTime(SchDataInizio) & "', SchDataFine='" & FixDateTime(SchDataFine) & "'"
	SQL = SQL & SelectSQL
'	Response.Write(SQl & "<br>")
'	Response.End
	Connection.Execute SQL

	'**Prodotti
	SQL = "SELECT ProdottoID, ProdPrezzo FROM " & JoinSQL & SelectSQL
	SQL = SQL & " AND Not IsNull(ProdPrezzo)"
'	Response.Write(SQL & "<br>")
'	Response.End
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	If not rs.Eof Then
		arrProdotti = rs.GetRows()
		totProdotti = ubound(arrProdotti, 2)
	Else
		totProdotti = -1
	End If	
	rs.close
	
	For i_prodotti = 0 TO totProdotti
		SQL = "UPDATE CatProdotti SET " & ListinoOffertaTemp & "='"& Replace(CalcolaPrezzoScontato(arrProdotti(1,i_prodotti), sconto),",",".") &"' WHERE ProdottoID=" & arrProdotti(0,i_prodotti)
		Connection.Execute SQL
'		Response.Write(SQl & "<br>")
'		Response.End
	Next
	Server.Execute "/easyStore/batch/batch_AggiornaCatschedeDatiProdotti.asp"
	If errore = 0 Then
		Response.Write("<p>La modifica è stata effettuata</p>")
	End If
Else 'conferma = False
	If CBGroup<>"" Then 
	  
	  SQL = "SELECT DISTINCT(CatSchede.SchedaID), SchNome" & LangAreaPred
      SQL = SQL & " FROM CatSchede LEFT JOIN "& CnfCategorieTbl &" ON CatSchede.SchedaID = "& CnfCategorieTbl &".SchedaID" & stringa
'  	  Response.Write(SQl)
'	  Response.End
	  rs.Open SQL, Connection
	  arrDati = rs.GetRows()
	  totDati = UBOUND(ArrDati,2)
	  rs.close
   End If		'CBGroup<> ""
%>
          <form class="form-inline" action="<%= ThisPage %>" method="post" name="FrmOfferte" id="FrmOfferte">
            <div>
              <p>Stai stai per selezionare i prodotti per <strong> <%= etiOfferteATempo %></strong>.<br />
                <%= MsgConfermaAzione %> La modifica verrà attribuita <strong>a tutte le schede selezionate (escluse quelle selezionate come <strong>Outlet</strong>)</strong></p>
            </div>
            <table width="500" class="table table-sfondo"  align="center" cellpadding="4" cellspacing="1">
              <tr class="bg-warning bg-opacity-25">
                <th width="200"><%= etiSconto %></th>
                <td width="30" align="center"><%= FncIconRequired%></td>
                <td><input type="text" name="sconto" value="<%= sconto %>" size="10"  class="form-control">
                  %</td>
              </tr>
              <tr class="bg-warning bg-opacity-25">
                <th>Periodo offerta</th>
                <td width="30" align="center"><%= FncIconRequired%></td>
                <td><table cellpadding="4">
                    <tr>
                      <td>dal:</td>
                      <td><!-- inizio -->
                        
                        <input type="text" name="DataInizio" class="datepicker" value="<%= DataInizio %>" size="16" /></td>
                      <td>&nbsp;&nbsp;al:</td>
                      <td><!-- fine -->
                        
                        <input type="text" name="DataFine" class="datepicker" value="<%= DataFine %>" size="16" /></td>
                    </tr>
                  </table></td>
              </tr>
              <tr>
                <% If TotDati>=0 Then %>
                <th><%= etiScheda %></th>
                <td>&nbsp;</td>
                <td><% 
				
					For i = 0 to TotDati 
					%>
                  <em><%= ArrDati(0,i)%> - <%= ArrDati(1,i) %></em><br />
                  <%
				   Next 
				
				 %></td>
              </tr>
              <% End If  %>
              <tr>
                <th><%= EtiVariante %></th>
                <td>&nbsp;</td>
                <td id="VariantiRow"><input type="checkbox" title="<%= etiSelezionaTutto %>"  data-bs-toggle="tooltip" onchange="checkAll(this)" id="VariantiID-All" name="chk1">
                  &nbsp;
                  <label for="VariantiID-All"><%= etiSelezionaTutto %></label>
                  <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", split(strVariantiID,","), "checkbox" %>
                  </td>
              </tr>
              <tr>
                <th><%= EtiCategoria %></th>
                <td>&nbsp;</td>
                <td><input type="checkbox" title="<%= etiSelezionaTutto %>"  data-bs-toggle="tooltip" onchange="checkAll2(this)" id="CategoriaCOD-All" name="chk2">
                  &nbsp;
                  <label for="CategoriaCOD-All"><%= etiSelezionaTutto %></label>
                  <% 
				MenuCategorieArr(2)
				'Response.Write("<div class=""row flex-container"">")
		bmk = ""
		For i =0 to TotMenuCategoria
			If bmk<>left(arrMenuCategoria(0,i),3) Then
				If bmk<>"" Then Response.Write("</div>")
				Response.Write("<h5>"& UCASE(arrMenuCategoria(2,i))  &"</h5>")
				Response.Write("<div class=""row flex-container"">")
				bmk = left(arrMenuCategoria(0,i),3) 
			End If
			Response.Write("<div class=""col-sm-2 col-xs-6"">")
			If Not IsNull(arrMenuCategoria(7,i)) Then  'SUBCAT
			%>
			<input name="CategoriaCOD" type="checkbox" value="<%= arrMenuCategoria(7,i) %>"  <%= SimpleArrayChecked(arrMenuCategoria(7,i), split(strCategoriaCOD,",")) %>/>
      <%= arrMenuCategoria(4,i) %> - <%= arrMenuCategoria(6,i) %>
			<%
			Else 'CATEGORIA - SETTORE

	  %>
          <input name="CategoriaCOD" type="checkbox" value="<%= arrMenuCategoria(0,i) %>"  <%= SimpleArrayChecked(arrMenuCategoria(0,i), split(strCategoriaCOD,",")) %>/>
      <% If len(arrMenuCategoria(0,i))=3  Then %><%= UCASE(arrMenuCategoria(2,i)) %><% Else %>
<%= arrMenuCategoria(4,i) %><% End If %> &nbsp;<%= arrMenuCategoria(6,i) %>
            <% 
			End If 	  
			Response.Write("</div>")
		Next 
		Response.Write("</div>")
				
				
				
				%></td>
              </tr>
            </table>
            <div align="center"><br />
              <input type="hidden" name="Paramback" value="<%= Request.Form("Paramback") %>" />
              <input type="hidden" name="CBGroup" value="<%= CBGroup %>" />
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><%= btnBack %></button>
              <button type="submit" class="btn btn-primary"><%= BtnSubmit %></button>
            </div>
          </form>
          <% 
End If '*** CONFERMA
Set rs = Nothing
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
<!-- #BeginEditable "scripting" --><script>
function checkAll(ele) {
     var checkboxes = document.getElementsByName('VariantiID');
     if (ele.checked) {
         for (var i = 0; i < checkboxes.length; i++) {
             if (checkboxes[i].type == 'checkbox') {
                 checkboxes[i].checked = true;
             }
         }
     } else {
         for (var i = 0; i < checkboxes.length; i++) {
             console.log(i)
             if (checkboxes[i].type == 'checkbox') {
                 checkboxes[i].checked = false;
             }
         }
     }
 }
 function checkAll2(ele) {
     var checkboxes = document.getElementsByName('CategoriaCOD');
     if (ele.checked) {
         for (var i = 0; i < checkboxes.length; i++) {
             if (checkboxes[i].type == 'checkbox') {
                 checkboxes[i].checked = true;
             }
         }
     } else {
         for (var i = 0; i < checkboxes.length; i++) {
             console.log(i)
             if (checkboxes[i].type == 'checkbox') {
                 checkboxes[i].checked = false;
             }
         }
     }
 }
</script><!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
