<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

TitoloPagina = "Rimuovi Categoria"

Dim SchedaID
Dim CancID
Dim SQL, rs
Dim conferma
Dim ParamBack
Dim i
Dim item
Dim TotDati
Dim Sql2, TotCategorieMultiple

i = 0
azione = "verifica"

CancID = FixNumInt(Request("cid"),0)
SchedaID  = FixNumInt(Request("SchedaID"),0)
conferma = Trim(Request("conferma"))
backpage = "/easyStore/SchedeMod.asp?SchedaID=" & SchedaID
ParamBack = Request("ParamBack")
If ParamBack<>"" Then backpage = backpage &  ParamBack

conferma = "True"		'TEMP!!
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
      <%

If SchedaID>0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT SubCatNome" & LangAreaPred &", CatNome" & LangAreaPred 
	SQL = SQL & " FROM (CatSchedexCategoria  LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID=Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN SottoCategoria ON CatSchedexCategoria.SubcatID=SottoCategoria.SubcatID"
	SQL = SQL & " WHERE CatSchedexCategoria.ID=" & CancID 
'	Response.Write(SQl)
'	Response.End
	rs.Open SQL, Connection
	If rs.EOF then	
		TotDati = -1
		errorform "La categoria selezionata non è stata trovata", backpage
	Else
		CategoriaNome = Trim(rs("CatNome" & LangAreaPred) & " " &  rs("SubCatNome" & LangAreaPred))
	End If
	rs.close
	If errore=0 Then
		If conferma = "True" Then
			Sql2 = "Select count(CatschedexCategoria.ID) as contaCategorieMultiple  From CatschedexCategoria Where SchedaID=" & SchedaID
			rs.Open Sql2, Connection, adOpenStatic, adLockReadOnly 
			If rs.EOF Then
				TotCategorieMultiple  = 0
			Else
				TotCategorieMultiple  = cint(rs("contaCategorieMultiple"))
			End If
			rs.close
			
			If TotCategorieMultiple>1 Then
			  SQL = "DELETE  FROM CatSchedexCategoria "
			  SQL = SQL & " WHERE ID=" & CancID 
			  SQL = SQL & " AND SchedaID=" & SchedaID
			  Connection.Execute SQL
			ElseIf TotCategorieMultiple=1 Then
    			errorform "Non è possibile cancellare la categoria selezionata, poichè è obbligatoria almeno una categoria per scheda", BackPage
			End If

		Else 'conferma = False
	%>
	<div class="container">
    	<div class="jumbotron">
			<form action="<%= ThisPage() %>" method="post" name="cancella" id="cancella">
				<p class="leading text-center">Stai per rimuovere la scheda selezionata dalla categoria: <br />
					<strong><%= CategoriaNome %></strong> <br><%= msgOperazioneIrreversibile %></p>
				</p>
				<div class="text-center">
				<input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
				<input type="hidden" name="SchedaID" value="<%= SchedaID %>" />
				<input type="hidden" name="cid" value="<%= CancID %>" />
				<input type="hidden" name="conferma" value="True" />
				<button onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><%= btnAnnulla %></button>
				&nbsp; &nbsp;
				<button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
				</div>
			</form>
		</div>
	</div>
      <% 
		End If '*** CONFERMA
	End If 'errore=0
    Set rs = Nothing
    ConnectionChiudi()
Else
    errorform "Nessuna categoria selezionata", BackPage
End If 'Checkbox	
If errore = 0 AND Conferma="True" Then
    Response.Redirect backpage
End If

%>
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
