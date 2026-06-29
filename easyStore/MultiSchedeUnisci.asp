<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

bcLiv2= "Operazioni Batch"
TitoloPagina = "Raggruppa schede"

Dim SchedaID, SchCod, SchNome
Dim SchFoto, SchFotom
Dim SchedaIDnew
Dim CBGroup
Dim record, arrRecords, TotRecords
Dim stringa
Dim SQL, rs
Dim ArrDati, TotDati
Dim conferma
Dim i
Dim item
Dim strSchedeSel		'serve per TabBox
Dim ParamBack
Dim Tabsel

TabSel = 3

ReDim SchNome(LangMax)

i = 0
stringa = ""
azione = "verifica"

CBGroup = Trim(Request("CBGroup"))
conferma = Trim(Request("conferma"))
ParamBack = Request("ParamPage")

backpage = "SchedeElenco.asp?" & ParamBack
strSchedeSel = CBGroup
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
ConnectionApri()
If CBGroup<>"" Then
	arrRecords = split(CBGroup,",",-1,1)
	TotRecords = UBound(arrRecords)
	For each record in arrRecords
		If stringa<>"" Then 
			stringa = stringa & " or "
		End If
		stringa = stringa & "SchedaID=" & Trim(record)
	Next
	Set rs = Server.CreateObject("ADODB.Recordset")
	If conferma="True" Then
		'*** raccoglie i dati
		SchCod = request("SchCod")
		CategoriaCOD = request("CategoriaCOD")
		VariantiID = request("VariantiID")
		
		SchFoto = request("SchFoto")
		SchFotom = request("SchFotom")
		If SubcatID="" OR IsNull(SubcatID) Then SubcatID = 0
		For i = 1 to LangMax
			If eval("lang"& i)= True Then 
				SchNome(i) = SQL & request("SchNome"& i)
			End If
		Next

		''*** rilevo CategoriaID 
		SQL = "SELECT Categoria.CategoriaID, Sottocategoria.SubcatID, Categoria.CategoriaCOD, Sottocategoria.SubcatCOD FROM Categoria LEFT JOIN Sottocategoria ON Categoria.CategoriaID=Sottocategoria.CategoriaID WHERE "
		If len(CategoriaCOD)=9 Then
			SQL = SQL & " Sottocategoria.SubcatCOD='"& CategoriaCOD &"'"
		Else
			SQL = SQL & " Categoria.CategoriaCOD='"& CategoriaCOD &"' "
		End If
		'Response.Write(SQL & " - riga 357<br>")
		rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
		If not rs.Eof Then
		  CategoriaID = rs("CategoriaID")
		  If len(CategoriaCOD)=9 Then
			  SubcatID = rs("SubcatID")
		  Else
			  SubcatID = 0
		  End If
		End If	
		rs.close
		If IsNull(SubcatID) Then SubcatID = 0
		
		'*** 1- crea scheda
		SQL = " INSERT INTO CatSchede (SchCod,CategoriaID, SubcatID, VariantiID, SchFoto, SchFotom"
		For i = 1 to LangMax
			If eval("lang"& i)= True Then 
				SQL = SQL & ", SchNome"& suffix(i)
			End If
		Next'
		SQL = SQL & ") VALUES ('" & SchCod & "'," & CategoriaID & "," & SubcatID & "," & VariantiID & ",'" & SchFoto &"','" & SchFotom & "'"
		For i = 1 to LangMax
			If eval("lang"& i)= True Then 
				SQL = SQL & ", '" & SchNome(i) & "'"
			End If
		Next
		SQL = SQL & ")"
		
		'Response.Write(SQL)
		'Response.End
		rs.Open SQL, Connection
		
		'*** 2- SchedaID nuova scheda
		SQL = "SELECT @@identity"
		rs.Open SQL, Connection
		SchedaIDnew = rs(0)
		rs.Close
		'*** 3 - aggiorna prodotti
		SQL = "UPDATE CatProdotti SET "
		SQL = SQL & " SchedaID='"& SchedaIDnew &"'"
		SQL = SQL & " WHERE " & stringa
	'	Response.Write(SQL & "<br />")
	'	Response.End
		rs.Open SQL, Connection
		
		'*** 4 - aggiorna FotoExtra
		SQL = "UPDATE FotoExtra SET "
		SQL = SQL & " SchedaID='"& SchedaIDnew &"'"
		SQL = SQL & " WHERE " & stringa
		rs.Open SQL, Connection
		
		'*** 5 - Multicategoria
		If cnfStoreCategorieMulti=True Then
		  SQL = " INSERT INTO CatSchedexCategoria (SchedaID, CategoriaID, SubcatID)"
		  SQL = SQL & " VALUES ("& SchedaIDnew &", "& CategoriaID&", "&SubcatID&")"
		  'Response.Write(SQL & "<br />")
		  rs.Open SQL, Connection
		End If
		
		'*** 6 - cancella schede inutili
		SQL = " DELETE "& strCanc &" FROM CatSchede "
		SQL = SQL & " WHERE " & stringa
	'	Response.Write(SQL & "<br />")
		rs.Open SQL, Connection
		
		
	Else 'conferma = False
		SQL = "SELECT SchedaID, SchCod, CatSchede.CategoriaID, CategoriaCOD, SubcatCOD, CatSchede.SubcatID, VariantiID, SchFoto, SchFotom"
		For i = 1 to LangMax
			If eval("lang"& i)= True Then 
				SQL = SQL & ", SchNome"& suffix(i)
			End If
		Next
		SQL = SQL & " FROM (CatSchede LEFT JOIN Sottocategoria ON CatSchede.SubcatID=Sottocategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID=Categoria.CategoriaID WHERE " & stringa
		SQL = SQL & " ORDER BY SchList, SchNome"& LangAreaPred
		rs.Open SQL, Connection
		If not rs.EOF Then
%>
          <form action="<%= ThisPage %>" method="post" name="cancella" id="cancella">
            <div class="alert alert-warning">
              <p>Stai per <strong>unire le seguenti schede in un'unica scheda multiprodotto</strong>.<br />
               <%= msgOperazioneIrreversibile %></p>
            </div>
            <table class="table table-bordered" align="center">
              <tbody>
                <% 
	  i=0	
		Do While Not rs.EOF 
		  i = i + 1
		  If i=1 Then
			SubcatID = rs("SubcatID")
			CategoriaCOD = rs("SubcatCOD")
			If SubcatID=0 OR IsNUll(SubcatID) Then CategoriaCOD = rs("CategoriaCOD")	
			CategoriaID = rs("CategoriaID")
			VariantiID = rs("VariantiID")
		  	SchCod = rs("SchCod")
			For i = 1 to LangMax
				If eval("lang"& i)= True Then 
					SchNome(i) = rs("SchNome" & suffix(i))
				End If
			Next
		  End If
		  If SchFoto="" OR IsNull(SchFoto) Then SchFoto = rs("SchFoto")
		  If SchFotom="" OR IsNull(SchFotom) Then SchFotom = rs("SchFotom")
		  Response.Write("<tr><td>SchedaID "& rs("SchedaID") &"</td>")
		  Response.Write("<td>" & rs("SchNome" & suffix(LangPred)) & "</td></tr>")
		  rs.MoveNext
	  Loop
	  %>
                <tr>
                  <th nowrap="nowrap">Nuovo codice scheda</th>
                  <td><input name="SchCod" type="text" class="bordo" value="<%= SchCod  %>" size="20" /></td>
                </tr>
                <tr>
                  <th nowrap="nowrap">Nuovo Nome scheda</th>
                  <td><% For i = 1 to LangMax
					If eval("lang"& i)= True Then 
					%>
                    <input name="SchNome<%= i %>" type="text" class="bordo" id="SchNome<%= i %>" value="<%= SchNome(i) %>" size="50" />
                    <% If ModLingue>1 Then %>
                    <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" alt="<%= ltxt(i) %>" width="16" height="14" align="texttop" title="<%= ltxt(i) %>" /><br />
                    <% End If 'ModLingue %>
                    <% End If %>
                  <% Next %></td>
                </tr>
                <tr>
                  <th nowrap="nowrap"><%= EtiCategoria %></th>
                  <td><% SelectCategoriaAll "CategoriaCod", ModuloID, False %></td>
                </tr>
                <% If opzVarianti=True Then %>
                <tr>
                  <th nowrap="nowrap"><%= EtiVariante %></th>
                  <td><% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
                </tr>
                <% End If %>
              </tbody>
            </table>
            <div align="center"><br>
              <input type="hidden" name="ParamPage" value="<%= Request.Form("ParamPage") %>" />
              <input type="hidden" name="CBGroup" value="<%= CBGroup %>" />
              <input type="hidden" name="CategoriaID" value="<%= CategoriaID %>" />
              <input type="hidden" name="SchFoto" value="<%= SchFoto %>" />
              <input type="hidden" name="SchFotom" value="<%= SchFotom %>" />
              <input type="hidden" name="conferma" value="True" />
              &nbsp;
              <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><%= btnAnnulla %></button>&nbsp;&nbsp;&nbsp;&nbsp;
              <button type="submit" class="btn btn-primary"><%= BtnSubmit %></button>
            </div>
          </form>
          <% End If	'rs.EOF
	End If '*** CONFERMA
	Set rs = Nothing
Else  'CBGroup<>"" 
	errorform "Nessuna scheda selezionata", BackPage
End If 'Checkbox	
ConnectionChiudi()
If errore = 0 AND conferma="True" Then
	Response.Redirect backpage
End If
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
