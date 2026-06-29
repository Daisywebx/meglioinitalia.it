<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/dashboard/index.asp"
End If 

ModuloID = 2

bcLiv2= etiElenco & " " & etiSchede

Dim SchedaID, SchIco
Dim CategoriaCODsel, MappaAreaIDsel
Dim vediList, List, newList
Dim bg
Dim SQL, rs
Dim SQL2
Dim selectSQL, joinSQL, JoinSQLbasic
Dim campo, visibilita
Dim NomeTbl
Dim ordina
Dim conta
Dim strLink

CategoriaCODsel = Trim(Request("CategoriaCOD"))

MappaAreaIDsel = FixNumInt(Request("MappaAreaID"),0)
campo = lcase(Trim(Request("campo")))
SchedaID = FixNumInt(Request("SchedaID"),0)
newList = FixNumInt(request("newList"),9999)
ordina = request("o")

If newList = 0 Then newList = 1
'***Verifica selezioni
If CategoriaCODsel="" AND IsNull(CategoriaCODsel) AND MappaAreaIDsel>0 Then CategoriaCODsel="002001"
If CategoriaCODsel<>"" AND CategoriaCODsel<>"0" AND Not IsNull(CategoriaCODsel) Then campo = ""

If IsNull(CategoriaCODsel) OR CategoriaCODsel="" Then CategoriaCODsel="0"
If request("bolCerca")="1" AND campo<>"" Then CategoriaCODsel="0"
CategoriaCOD = CategoriaCODsel
If ordina = "ABC" Then SchedaID = 0	'ordinamento globale


SELECT CASE campo
	CASE "home", "evid1"
		visibilita = etiStoreEvid1
	CASE "evid2"
		visibilita = etiStoreEvid2
	CASE "evid3"
		visibilita = etiStoreEvid3
	CASE "feedrss"
		visibilita = "FeedRSS"
	CASE "slideflash"
		visibilita = "Slide/Animazione"
	Case Else
		If CategoriaCODsel<>"0" Then 
			visibilita = "Categoria"
		Else
			visibilita = ""
		End If
END SELECT

If CategoriaCODsel<>"0" Then 
	strLink = "CategoriaCOD=" & CategoriaCODsel & "&campo=" & campo
Else
	strLink = "campo=" & campo
End If	


'*** Definisco quale tabella modificare
NomeTbl = "CatSchede"
If (CategoriaCODsel<>"0" AND IsNull(CategoriaCODsel)=False ) Then
	If CnfStoreCategorieMulti = True Then
		NomeTbl = "CatSchedexCategoria"
	End If
	' le righe sotto modificano CatSchede solo se necessario e in CatSchedexCategoria solo la categoria selezionata
	If Len(CategoriaCODsel)=9 Then
		selectSQL = " AND Sottocategoria.SubcatCOD='"& CategoriaCODsel &"'"
	Else
		selectSQL = " AND Categoria.CategoriaCOD='"& CategoriaCODsel &"'"
	End If
Else
	selectSQL = " AND Sch"& Campo & "='1'"
End If
If MappaAreaIDsel>0 Then
	selectSQL = selectSQL & " AND MappaAree.MappaAreaID=" & MappaAreaIDsel
End If

'**** JoinSQL - tutte le tabelle
If CnfStoreCategorieMulti = True Then
	JoinSQL = "CatSchede LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
Else
	JoinSQL = "CatSchede"
End If
'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
'End If
JoinSQL = "((" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID)"
If StoreOpzMappa=True Then 
	JoinSQL = "(((" & JoinSQL & " LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN MappaElenco ON MappaAree.MappaElencoID = MappaElenco.MappaElencoID"
End If
JoinSQL = " FROM " & JoinSQL

'****JoinSQLbasic - solo categorie o Mappe (x UPDATE) 
If MappaAreaIDsel>0 Then 
  campo = "Zona"
  JoinSQLbasic = "CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID=Categoria.CategoriaID"
  JoinSQLbasic = "(((" & JoinSQLbasic & " LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN MappaElenco ON MappaAree.MappaElencoID = MappaElenco.MappaElencoID"
Else
	If CnfStoreCategorieMulti = True Then
		JoinSQLbasic = "CatSchede LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
	Else
		JoinSQLbasic = "CatSchede"
	End If
	'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
		JoinSQLbasic = "(" & JoinSQLbasic & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
	'End If
	JoinSQLbasic = "(" & JoinSQLbasic & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
End If

'Response.Write(JoinSQLbasic)
'Response.End

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'*** Aggiorna elenco
If SchedaID>0 AND newList>0 Then
	'*** Aggiorna ordinamento scheda selezionata
	If SchedaID>0 Then
		SQL = "UPDATE "& JoinSQLbasic &" SET " & NomeTbl& ".Sch" & campo & "List=" & newList
		SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
		SQL = SQL & selectSQL
		'Response.Write(SQL & " 136<br />")
		'Response.End
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		If CnfStoreCategorieMulti = True AND CategoriaCODsel<>"0" Then
			SQL = "UPDATE " & JoinSQLbasic &" SET " & NomeTbl& ".Sch" & campo & "List=" & newList
			SQL = SQL & " WHERE "& NomeTbl& ".SchedaID=" & SchedaID
			SQL = SQL & selectSQL
			'Response.Write(SQL & " 143<br />")
'			Response.End
			rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		End If
	End If	'cdbl(SchedaID)>0
	
	If (campo<>"" AND IsNUll(campo)=False) OR (CategoriaCODsel<>"" AND CategoriaCODsel<>"0") Then
	''*** Riordina tutto
	SQL = "SELECT DISTINCT(CatSchede.SchedaID) " & joinSQL  
	SQL = SQL & " WHERE CatSchede.SchedaID<>" & SchedaID
	SQL = SQL & selectSQL
	If ordina = "ABC" Then
		SQL = SQL & " ORDER BY SchNome" & LangArea
	Else
		SQL = SQL & " ORDER BY "& NomeTbl& ".Sch"& campo & "List, CatSchede.SchedaID ASC"
	End If
'	Response.Write(SQL & " 157***********<br>")
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	list = 0
	Do while not rs.EOF
		list = list +1
		If cint(list)=cint(newList) Then list=list+1
		SQL2 = "UPDATE CatSchede SET Sch"& campo &"List = " & list
		SQL2 = SQL2 & " WHERE SchedaID=" & rs("SchedaID")
		'SQL2 = SQL2 & selectSQL
		Connection.Execute SQL2
'		Response.Write(SQL2 & " 170<br />")
		rs.MoveNext
	Loop
	rs.Close
	'Else
		'Response.Write("Occorre selezionare almeno uno dei due criteri: <strong>'Categoria'</strong> oppure <strong>'Visibilità'</strong>")
	End If
	
	If CnfStoreCategorieMulti = True AND CategoriaCODsel<>"0" Then
		SQL = "SELECT CatSchedexCategoria.SchedaID FROM " & JoinSQLbasic 
		SQL = SQL & " WHERE CatSchedexCategoria.SchedaID<>" & SchedaID
		If Len(CategoriaCODsel)=9 Then
			SQL = SQL & " AND SottoCategoria.SubcatCOD='"& CategoriaCODsel &"'"
		Else
			SQL = SQL & " AND Categoria.CategoriaCOD='"& CategoriaCODsel &"'"
		End If
		SQL = SQL & " GROUP BY "& NomeTbl &".SchedaID"
		If ordina = "ABC" Then
			SQL = SQL & " ORDER BY SchNome" & LangArea
		Else
			SQL = SQL & " ORDER BY CatSchedexCategoria.Sch"& campo & "List, CatSchedexCategoria.SchedaID ASC"
		End If
'		Response.Write(SQL & "<br /><br />")
'		Response.End
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		list = 0
		Do while not rs.EOF
			list = list +1
			If cint(list)=cint(newList) Then list=list+1
			SQL2 = "UPDATE "& JoinSQLbasic &" SET CatSchedexCategoria.Sch"& campo &"List = " & list
			SQL2 = SQL2 & " WHERE CatSchedexCategoria.SchedaID=" & rs("SchedaID")
			SQL2 = SQL2 & selectSQL
			Connection.Execute SQL2
			'Response.Write(SQL2 & " 203<br />")
			rs.MoveNext
		Loop
		rs.Close
	End If
End If

'***Seleziona elenco Schede da ordinare
If visibilita<>"" Then
	'***conta
	SQL = "SELECT count("& NomeTbl &".SchedaID) as conta " & JoinSQL
	If CategoriaCODsel<>"0" Then	'categoria
		If Len(CategoriaCODsel)=9 Then
			SQL = SQL & " WHERE Sottocategoria.SubcatCOD='"& CategoriaCODsel &"'"
		Else
			SQL = SQL & " WHERE Categoria.CategoriaCOD='"& CategoriaCODsel &"'"
		End If
		
		If MappaAreaIDsel>0 Then
			campo = "Zona"
			SQL = SQL &  " AND MappaAree.MappaAreaID="& MappaAreaIDsel
			TitoloPagina = TitoloPagina & " " & EtiZona
			strLink = strLink & "&MappaAreaID=" & MappaAreaIDsel
		End If
	Else	'''visibilita
		SQL = SQL & " WHERE Sch"& campo &"='1'"
	End If
'	Response.Write("<br />" & SQL)
'	Response.End	
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	conta = clng(rs("conta"))
	rs.close
	
	SQL = "SELECT "& NomeTbl &".SchedaID, SchCod, SchNome"& LangAreaPred &", CatSchede.SchFotoM,"& NomeTbl &".Sch"& campo &"List,CatSchede.SchVisibile " & JoinSQL
	
	If CategoriaCODsel<>"0" Then	'categoria
		If Len(CategoriaCODsel)=9 Then
			SQL = SQL & " WHERE Sottocategoria.SubcatCOD='"& CategoriaCODsel &"'"
		Else
			SQL = SQL & " WHERE Categoria.CategoriaCOD='"& CategoriaCODsel &"' AND "& NomeTbl &".SubcatID=0"
		End If
		If MappaAreaIDsel>0 Then
			SQL = SQL &  " AND MappaAree.MappaAreaID="& MappaAreaIDsel
		End If
	Else	'''visibilita
		SQL = SQL & " WHERE SettoreVisibilita=1 AND Sch"& campo &"='1'" 
	End If
	SQL = SQL & " GROUP BY "& NomeTbl &".SchedaID"
	SQL = SQL & " ORDER BY " & NomeTbl& ".Sch"& campo &"List, SchNome"& LangAreaPred&" ASC"
'	If tipoutente=100 Then 
'	Response.Write("<br />" & SQL)
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
Else
	conta = 0
End If
TitoloPagina = EtiOrdinamento & "  " & UCASE(visibilita)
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
      <div class="tabbox"> 
        <!--include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
			<div class="container">
          <form method="get" action="<%= ThisPage %>" id="FrmCerca" name="FrmCerca">
            <% strSelect_onChange = " onChange=""document.getElementById('campo').value=0; document.FrmCerca.submit()""" %>
            <table width="700" cellpadding="2" cellspacing="1" class="table" celpadding="2">
              <tr>
                <th >Seleziona per:&nbsp;&nbsp;&nbsp;&nbsp;</th>
                <td ><strong>Categoria</strong>:<br>
                  <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
                  
                  <!--include virtual="/easyAdmin/categorie/CategoriaCODList_sel.asp"--></td>
                <% If CnfStoreTipo=1 Then %>
                <td ><strong>Zona</strong>:<br>
                  
                  <!--#include virtual="/easyStore/menu/MappaAreaIDListSel.asp"--></td>
                <td >&nbsp;</td>
                <% Else %>
                <td >&nbsp;</td>
                <td >&nbsp;</td>
                <% End If %>
              </tr>
              <% If CnfStoreTipo=1 Then %>
              <tr>
                <th   nowrap="nowrap">&nbsp;</th>
                <td colspan="3" ><p><br>
                    <em>NOTA BENE: Per ordinare correttamente le schede occorre selezionare <strong>sia la categoria che la zona</strong>. Chiedere ad Aldersoft per modificare l'impostazione.</em></p></td>
              </tr>
              <% End If %>
              <tr>
                <th nowrap="nowrap">oppure per:</th>
                <td >
				<% strSelect_onChange = " onChange=""document.getElementById('CategoriaCOD').value=0; document.FrmCerca.submit()""" %>
				<select class="form-select" id="campo" name="campo" <%= strSelect_onChange %>>
                    <option value="" <%= selected("", campo)%>><%= lscegli %></option>
                    <% If Evid1Max>0 Then %>
                    <option value="evid1" <%= selected("evid1", campo)%>><%=etiStoreEvid1%></option>
                    <% End If %>
                    <% If Evid2Max>0 Then %>
                    <option value="evid2" <%= selected("evid2", campo)%>><%= etiStoreEvid2 %></option>
                    <% End If %>
                    <% If Evid3Max>0 Then %>
                    <option value="evid3" <%= selected("evid3", campo)%>><%= etiStoreEvid3 %></option>
                    <% End If %>
                    <% If cnfStoreSlideMax>0 Then %>
                    <option value="SlideFlash" <%= selected("slideflash", campo)%>>Slide Flash</option>
                    <% End If %>
                    <% If cnfStoreFeedRss=True Then %>
                    <option value="FeedRSS" <%= selected("feedrss", campo)%>>FeedRSS</option>
                    <% End If %>
                  </select>
                  &nbsp;&nbsp;</td>
                <td >&nbsp;</td>
                <td valign="middle" nowrap="nowrap"><input name="bolCerca" type="hidden" value="1" />
                  <button type="button" class="btn btn-sm btn-secondary" onClick="clearForm(this.form);goToURL('parent','<%= ThisPage %>');return false;"><i class="icon-undo icon-large"></i>&nbsp;&nbsp;Reset</button>
                  &nbsp;&nbsp;&nbsp;
                  <button type="submit" class="btn btn-sm btn-primary" ><i class="icon-undo icon-large"></i>&nbsp;&nbsp;<%= btnSubmit %></button>
                  &nbsp;</td>
              </tr>
            </table>
          </form>
          <br>
          <br>
          <% If TipoUtente=999 Then %>
          <div class="float-end"><br>
            <br>
            <button class="btn btn-sm btn-primary float-end" onClick="goToURL('parent','<%= ThisPage %>?o=ABC&<%= strLink %>');return false"><span class="fas fa-sort-by-attributes"></span>&nbsp; <%= EtiOrdinamento %> alfabetico</button>
            <br>
          </div>
          <% End If %>
          <table align="center" cellpadding="4" cellspacing="1" class="table table-striped table-hover" id="Ordina">
            <tbody>
              <tr>
                <th width="60" class="text-center"><%= etiIco %></th>
                <th width="20" class="text-right">SchedaID</th>
                <% If SchCodVedi=True  Then %>
                <th width="60"><%= etiCodice %></th>
                <% End If %>
                <th width="50%"><%= EtiScheda %></th>
                <th width="20" class="text-center"><%= etivisibilita %></th>
                <th width="40" class="text-center" nowrap="nowrap"><%= etiOrdinamento %>
                  <% If MappaAreaIDsel>0 Then %>
                  <br>
                  (x zona)
                  <% End If %>
                </th>
                <th width="30">&nbsp;</th>
              </tr>
              <%
'*** Elenco
If conta>0 Then
	Do While Not rs.EOF 
		If SchedaID= rs("SchedaID") Then 
			bg = " stile=""bg-success text-dark bg-opacity-10"""
		Else
			bg = ""
		End If
		SchedaID = rs("SchedaID")
		If bolEsisteImg(eSIcoPerc & rs("SchFotoM")) Then
			SchIco = eSImgPerc & "thumb/" & rs("SchFotoM")
		Else
			SchIco = EsisteImg(BoxIcoPerc & rs("SchFotoM"))
		End If
		vediList = rs("Sch"&campo &"List") 
		If vediList="9999" Then vediList = ""
	%>
            <form action="<%= ThisPage %>" method="post" name="Riga<%= SchedaID %>" id="Riga<%= SchedaID %>">
              <tr <%= bg %>>
                <td class="text-center"><a href="/easyStore/SchedeVedi.asp?SchedaID=<%=SchedaID%>" target="_blank"> <img src="<%= SchIco %>" alt="<%= rs("SchNome"& LangAreaPred) %>" title="<%= rs("SchNome"& LangAreaPred) %>" width="60" vspace="2" hspace="2" /></a></td>
                <td align="right"  ><%= SchedaID %></td>
                <% If SchCodVedi=True  Then %>
                <td  ><strong><%= rs("SchCod") %></strong>&nbsp;</td>
                <% End If %>
                <td  nowrap="nowrap" ><%= rs("SchNome"& LangAreaPred) %></td>
                <td class="text-center"><% If rs("SchVisibile")=bolFalse Then %>
                  <div title="<%= etiVisibileOFF %>" data-bs-toggle="tooltip" ><i class="bi bi-eye-slash fa-lg grigio"></i></div>
                  <% Else %>
                  <div title="<%= etiVisibileON %>" data-bs-toggle="tooltip"><i class="bi bi-eye fa-lg"></i></div>
                  <% End If %></td>
                <td   align="center"><input name="newList" type="text" id="newList" value="<%= vediList %>" size="4" /></td>
                <td width="60" align="center"  ><input name="SchedaID" type="hidden" value="<%= SchedaID %>" />
                  <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCODsel %>" />
                  <input name="MappaAreaID" type="hidden" value="<%= MappaAreaIDsel %>" />
                  <input name="campo" type="hidden" value="<%= campo %>" />
                  <input type="submit" class="btn btn-primary" name="Submit" value="ok" /></td>
              </tr>
            </form>
            <% 
		rs.movenext
		Loop  
	rs.Close
	Set rs = Nothing
End If
 %>
            <tr>
              <td></tbody>
          </table>
          </div>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->
      <h5>Note</h5>
      <ul>
        <li><strong>ATTENZIONE!</strong> Per selezionare la categoria, la visibilità deve essere impostata su "Scegli"</li>
        <li><strong>*</strong> L'azione avrà effetto su tutte le schede di questa selezione (<strong><%= visibilita %></strong>)</li>
      </ul>
      <!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->