<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<%
'*** Update silvia 02-01-2022
If TipoUtente< Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 1

bcLiv2 = etiAvanzate
Const test = 0

Dim ModuloIDxCerca
Dim MenuPos, MenuLiv, MenuList, MenuParent, MenuParent2
Dim TitMenuParent, TitMenuParent2
'Dim tmpcode
Dim VediCod, VediPagine
Dim NewsCodeOrig, NewsCodeNew
Dim arrRecord, totRecord
Dim vediList, List
Dim newList, LivSelezione, btnLink
Dim bg, conta
Dim SQL, rs, SQL2, joinSQL, selectSQL, strOrderBy
Dim strLink, strVisibilita, LinkPagina
Dim ordina, bolOrdina
Dim visibilita
Dim i

PageID = FixNumInt(Trim(Request("PageID")),0)
'PageCod = Trim(Request("PageCod"))
ModuloIDxCerca = FixNumInt(Request("ModuloIDxCerca"),1)
CategoriaCOD = Request("CategoriaCOD")
VediCod = Trim(Request("vedicod"))
VediPagine = Request.form("visibilita")
If VediPagine="" OR IsNull(VediPagine) Then VediPagine = Request.querystring("visibilita")
MenuParent = FixNumInt(Request("MenuParent"),0)
MenuParent2 = FixNumInt(Request("MenuParent2"),0)
newList = FixNumInt(request("newList"),9999)
MenuPos = Trim(Request("MenuPos"))
bolOrdina = FixNumInt(request("bolOrdina"),0)
ordina = Request("o")

If MenuParent=0 AND MenuParent2=0 Then  LivSelezione = 1
If MenuParent>0 AND MenuParent2=0 Then  LivSelezione = 2
If MenuParent>0 AND MenuParent2>0 Then  LivSelezione = 3
'**** verifica 
If bolOrdina = 0 Then   'imposto valori predefiniti solo per primo accesso
  If CategoriaCOD = "" OR IsNull(CategoriaCOD) Then CategoriaCOD = CategoriaCODNavPred
  If MenuPos = "" OR IsNull(MenuPos) AND CategoriaCOD=CategoriaCODNavPred Then MenuPos = 3
  If CategoriaCOD<>CategoriaCODNavPred Then MenuPos = 0
End If
If ordina<>"ABC" AND ordina<>"data" Then ordina="list"

'If ordina = "ABC" Then PageID = 0	'ordinamento globale
'If IsNull(MenuParent) OR IsNumeric(MenuParent)=False OR MenuParent="0" Then MenuParent=""
If bolOrdina = 1 AND ordina="list" AND (NewList=0 OR PageID=0) Then bolOrdina = 0

'***strOrderBy
If ordina = "ABC" Then
	strOrderBy = " ORDER BY Titolo" & LangAreaPred
ElseIf ordina = "data" Then
	strOrderBy = " ORDER BY DataInizio Desc"
ElseIf ordina = "datapub" Then
	strOrderBy = " ORDER BY DataPub Desc"
ELse	
  'strOrderBy = " ORDER BY MenuList"
  If CategoriaCOD=CategoriaCODNavPred Then
	  strOrderBy = " ORDER BY Pages.PageCod, Pages.Titolo" & suffix(1)
  ElseIF CategoriaCOD<>CategoriaCODNavPred Then
	  strOrderBy = " ORDER BY Pages.PageCod,Pages.MenuList, Pages.PageID" 
  'ElseIf CategoriaCOD<>CategoriaCODNavPred AND CategoriaCOD<>"0" Then
  '	'strOrderBy = " ORDER BY Pages.MenuList, Pages.DataPubblicazione DESC" 
  '	strOrderBy = " ORDER BY Pages.MenuList, Pages.Titolo" & suffix(1)
  Else		'DATA CREAZIONE
	  'strOrderBy = " ORDER BY Categoria.CategoriaCOD, Pages.MenuPos, Pages.PageCod, Pages.MenuList"
	  strOrderBy = " ORDER BY Pages.PageID DESC"
  End If

End If

'*** FILTRO VISIBILITA' (comune per lettura e modifica)
strVisibilita = ""
SELECT CASE VediPagine
  CASE "online"
	strVisibilita = strVisibilita &  " AND Pages.visibile='1'"
	If opzNewsCalendario = True Then
		strVisibilita = strVisibilita & " AND  (Not IsNull(Pages.datainizio) AND Pages.datainizio<= Curdate() ) AND (Pages.datafine> Curdate()  OR IsNull(Pages.datafine))"
	End If
	TitoloPagina = TitoloPagina & " ( pagine online )"
  CASE "hidden"
	If opzNewsCalendario = True Then
		strVisibilita = strVisibilita & " AND (IsNull(Pages.datainizio) OR Pages.datainizio<= Curdate() ) AND (Pages.datafine> Curdate()  OR IsNull(Pages.datafine) OR Pages.DataFine='0000-00-00 00:00:00')"
	Else
		strVisibilita = strVisibilita & " AND Pages.visibile='0'"
	End If
	TitoloPagina = TitoloPagina & " ( scadute / non visibili )"
END SELECT

''*** Filtro per la lettura (x modificaè diverso)
selectSQL = " WHERE Pages.ModuloID=" & ModuloIDxCerca
strLink = strLink & "&amp;ModuloIDxCerca="& ModuloIDxCerca

selectSQL = selectSQL & strVisibilita
strLink = strLink & "&visibilita=" & VediPagine

If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then 
	selectSQL = selectSQL & " AND Categoria.CategoriaCOD='"& CategoriaCOD& "'"	
	strLink = strLink & "&amp;CategoriaCOD="& CategoriaCOD
End If
If MenuPos<>"" AND CategoriaCOD = CategoriaCODNavPred Then		
	selectSQL = selectSQL & " AND MenuPos='"& MenuPos &"'"
	strLink = strLink & "&amp;MenuPos=" & MenuPos 
End If
selectSQL = selectSQL & " AND MenuParent="& MenuParent & " AND MenuParent2="& MenuParent2 

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'*** Modifica elenco
If bolOrdina = 1 AND errore = 0 Then
	If ordina="list" AND newlist>0 Then
		NewscodOrdina PageID, newList
    If Test = 1 Then 
      Response.write "Eseguito NewscoOrdina - riga 108 <br>"
      Response.End
    End If
	End If
	SQL = "SELECT PageID FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID " &_
  " WHERE Categoria.CategoriaCOD='"& CategoriaCOD &"' AND MenuPos='"& MenuPos &"'" & strVisibilita &_
	" AND MenuParent="& MenuParent &" AND MenuParent2=" & MenuParent2 
	If PageID>0 Then
		SQL = SQL & " AND Pages.PageID<>" & PageID
	End If
	SQL = SQL & strOrderBy
	If test=1 Then Response.Write(SQL & " - 119<br />")
  'Response.Write(SQL & " - 149<br />")
  'Response.End
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	If not rs.Eof Then
		arrRecord = rs.GetRows()
		totRecord = ubound(arrRecord, 2)
	Else
		totRecord = -1
	End If
	rs.Close
	
	list = 0
	For i=0 to totRecord
	  list = list + 1
	  If List = newList Then list = list + 1
	  NewscodOrdina arrRecord(0,i), list
    If Test = 1 Then 
      Response.write "Eseguito NewscodOrdina - riga 133 <br>"
      Response.End 
    End If
	Next

End If

If errore=0 Then
  '*** INFO <br>
  If LivSelezione>1 Then
  	SQL = " SELECT Titolo" & LangAreaPred&", MenuLiv FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID WHERE Pages.PageID="& MenuParent& " OR Pages.PageID="& MenuParent2
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
    'Response.Write SQL
    Do while not rs.EOF 
      If rs("MenuLiv") = 1 Then TitMenuParent = rs("Titolo" & LangAreaPred)
      If rs("MenuLiv") = 2 Then TitMenuParent2 = rs("Titolo" & LangAreaPred)
      rs.MoveNext
    Loop
    rs.close
  End If	'LivSelezione
  'Response.End
  '*** CONTA PAGINE SELEZIONATE
  JoinSQL = " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID "
  SQL = "SELECT COUNT(Pages.PageID) as conta " & JoinSQL & selectSQL
  'Response.Write(SQL & " - **********279<br>")
  'Response.End
  rs.Open SQL, connection
  If not rs.EOF Then 
    conta = cint(rs("conta"))
  Else
    conta = 0
  End If
  rs.close

  '***Seleziona elenco pagina da ordinare
  SQL = "SELECT Pages.PageID, PageCod, Titolo"& LangAreaPred &", MenuList, MenuParent, MenuParent2, DataInizio, visibile, riservato, LinkAlternativo, ContaSub,CatNome"& LangAreaPred & joinSQL & selectSQL & " ORDER BY Pages.PageCod, MenuList"
  If test=1 Then Response.Write("<br />" & SQL)
  'Response.Write("<br />" & SQL)
  'Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If rs.EOF Then
	  MsgErrore = msgNoRecords
  Else
	  CategoriaNome = rs("CatNome" & LangAreaPred)
  End If
End If

TitoloPagina = etiOrdinamento & ": " & CategoriaNome
If CategoriaCOD = CategoriaCODNavPred Then TitoloPagina = TitoloPagina & " (" &  LabelMenu(MenuPos)  &")"

'*** Genero array sezioni
SezioniMenuArr()
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tab-content" id="tabr1">
        <%'= SQL %>
      <div class="row mb-1">
          <div class="col-sm-6">
           <!-- RICERCA -->
        <div id="TblCerca" class="card mb-1">
          <div class="card-header bg-success bg-gradient ">
            <h5 title="<%= btnToggle %>" class="card-title">
              <a class="text-white" data-bs-toggle="collapse" data-bs-target="#cerca-cont" role="button" aria-expanded="false" aria-controls="cerca-cont">
              <i class="bi bi-search"></i> <%= lCerca %> o Seleziona</a>
              <span class="float-end"> <a class="text-white" data-bs-toggle="collapse" data-bs-target="#cerca-cont" role="button" aria-expanded="false" aria-controls="cerca-cont"><i class="bi bi-arrow-bar-down bi-lg"></i> </a></span>
            </h5>
          </div>
            <div class="card-body pb-0">
              <div id="cerca-cont" class="collapse<% If RilevaMobile()=False Then %> show<% End If %>">
                <form action="<%= ThisPage() %>" methot="get" name="FrmCerca" id="FrmCerca">
                    <% 
                      strInput_onClick = " onClick=""document.FrmCerca.submit()""" 
                      strSelect_onChange = " onChange=""document.FrmCerca.submit()""" 
                    %>
                  <div class="row justify-content-start align-items-start">
                    <div class="col-auto p-1 mb-1">
                      <% If  ModuloIDxCerca>1 Then %>
                      <label>Modulo</label>
                      <strong><%= arrModuloNome(ModuloIDxCerca) %></strong>
                      <% Else %>
                      <% If cnfNewsCategorie=True Then %>
                      <label><%= EtiCategorie %></label>
                      <% SelectCategoria "CategoriaCOD", ModuloID, False  %>
                      <% Else %>
                      <label>&nbsp;</label>
                      <strong>Pagine Redazionali </strong>
                      <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCODNavPred %>" />
                      <% End If %>
                      <% End If %>
                    </div>
                    <div class="col-auto p-1 mb-1">
                      <label>Sezione/Menu</label>
                      <select name="menupos" id="menupos" class="form-select form-select-sm" <%= strSelect_onChange %>>
                        <option value="">-</option>
                        <% If CategoriaCOD = CategoriaCODNavPred Then %>
                        <option value="0" <%= selected(MenuPos,0) %>>escluse dai menu</option>
                        <% Else %>
                        <option value="0" <%= selected(MenuPos,0) %>>default</option>
                        <% End If %>
                        <% 
                        For i=3 To UBound(LabelMenu) 
                          If LabelMenu(i)<>"" Then  %>
                            <option value="<%= i %>" <%= selected(MenuPos,i) %>><%= LabelMenu(i) %></option>
                            <% 
                          End If
                        Next 'For i=0 To UBound(LabelMenu)%>
                      </select>
                    </div>
                    <div class="col-auto p-1 mb-1">
                      <label><%= etiVisibilita %></label>
                      <select name="visibilita" id="visibilita" class="form-select form-select-sm" <%= strSelect_onChange %>>
                        <option value="all" <%= selected("all", VediPagine) %>>Tutte le pagine</option>
                        <option value="online" <%= selected("online", VediPagine) %>>Solo pagine visibili online</option>
                        <option value="hidden" <%= selected("hidden", VediPagine) %>><%= EtiExpiredHidden %></option>
                      </select>
                    </div>
                    <div class="col-auto p-1 mb-1 ms-5">
                      <input name="ModuloIDxCerca" type="hidden" id="ModuloIDxCerca" value="<%= ModuloIDxCerca %>" />
                      <input name="bolCerca" type="hidden" id="bolCerca" value="1" />
                      <br>
                      <button type="button" class="btn btn-sm btn-secondary" onClick="clearForm(this.form);goToURL('parent','<%= ThisPage %>?reset=1');return false;"><i class="bi bi-arrow-clockwise"> </i> Reset</button>
                      &nbsp;&nbsp;&nbsp;&nbsp;
                      <button class="btn btn-sm  btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>
                          <div id="searchHelp" class="form-text">Azzera i filtri prima di effettuare una nuova ricerca</div>

                    </div>
                    </div><!--//row-->
            </form>
          </div><!--//collapse--> 
        </div>
      </div>
      <!--cerca-->
          </div>
          <div class="col-sm-6"><div class="card">
          <div class="card-header bg-warning bg-gradient">
            <h5 ctitle="<%= btnToggle %>" class="card-title">
              <a class="link-dark" data-bs-toggle="collapse" data-bs-target="#ordina-cont" role="button" aria-expanded="false" aria-controls="ordina-cont">
              <i class="bi bi-list-nested"></i> Ordinamento rapido</a>
              <span class="float-end"> <a class="link-dark" data-bs-toggle="collapse" data-bs-target="#ordina-cont" role="button" aria-expanded="false" aria-controls="ordina-cont"><i class="bi bi-arrow-bar-down bi-lg"></i> </a></span>
            </h5>
          </div>
          <div id="ordina-cont" class="card-body pb-0 collapse<% If RilevaMobile()=False Then %> show<% End If %>">
            <p>I bottoni in questa sezione avranno effetto solo sulla selezione in corso:</p>
              <ul>
                <li>Categoria: <strong><%= CategoriaNome %></strong></li>
                <% If FixNumInt(MenuPos,0)>0 Then %>
                <li>Sezione: <strong><%= LabelMenu(MenuPos) %></strong></li>
                <% End If %>
              </ul>
                <% 
              If opzNewsCalendario = True Then %>
              <button class="btn btn-secondary mb-1 me-3" onClick="goToURL('parent','<%= ThisPage %>?o=data&amp;bolOrdina=1<%= strLink %>');return false"><i class="bi bi-sort-down"></i>&nbsp; <%= EtiOrdina %> x <%= ldata %> visibilità</button>
              <% 
              End If
              If CnfMostraDataPub = True Then 
              %>
              <button class="btn btn-secondary mb-1 me-3" onClick="goToURL('parent','<%= ThisPage %>?o=datapub&amp;bolOrdina=1<%= strLink %>');return false"><i class="bi bi-sort-down"></i>&nbsp; <%= EtiOrdina %> x <%= EtiDataPub %></button>
             
              <% End If 'CnfMostraDataPub %>
              <button class="btn btn-secondary mb-1 me-3" onClick="goToURL('parent','<%= ThisPage %>?o=ABC&amp;bolOrdina=1<%= strLink %>');return false"><span class="bi bi-sort-alpha-down"></span>&nbsp; <%= EtiOrdina %>&nbsp;x <%= etiTitolo %></button>
            </div>
          </div><!--//card--> 
          
          
          </div>
      </div>

       

      <%
      If errore>0 Then
        Response.Write("<div class=""alert alert-warning""><p>" & MsgErrore & "</p></div>")
      Else 
        '***Seleziona elenco Pagina da ordinare
      %>
      <div class="container">
        <div class="h_title3">
          <% 
		  If CategoriaCOD = CategoriaCODNavPred Then 
        Response.Write( LabelMenu(MenuPos))
      Else
        Response.Write(CategoriaNome)
      End If 
      
		  %>
        </div>
        <p>Hai selezionato <strong><%= conta %></strong> pagine della categoria: <strong><%= CategoriaNome %></strong> 
        <% 
        If CategoriaCOD = CategoriaCODNavPred OR MenuPos>0 Then
          Response.write " (sezione "& LabelMenu(MenuPos) &")"
        End if
        If TitMenuParent<>"" Then Response.Write(" <a href="""& ThisPage() &"?CategoriaCOD="& CategoriaCOD &"&MenuPos="& MenuPos &"""><i class=""bi bi-arrow-90deg-up""></i> " & TitMenuParent & "</a>") 
        If TitMenuParent2<>"" Then Response.Write(" <a href="""& ThisPage() &"?MenuParent="& MenuParent &"""><i class=""bi bi-arrow-90deg-up""></i> " & TitMenuParent2 & "</a>")
        %>
        <br>Per modificare la selezione usa la sezione verde "Cerca o Seleziona".</p>
        <div class="table-responsive">
          <table class="table table-bordered table-hover  table-sm" id="Ordina">
            <tr>
              <th width="20" class="text-right">ID</th>
              <th width="100"><a class="text-danger" href="/easyPages/pagecod/CodRicrea.asp?back=3<%= strLink %>" data-bs-toggle="tooltip" title="Ricrea codice pagine">Codice <i class="bi bi-arrow-clockwise"></i></a> </th>
              <th>Titolo</th>
              <th width="80">Visibile dal</th>
              <th width="120" colspan="2" class="text-center"><%= etiOrdinamento %></th>
              <% If LivSelezione<3 Then %>
              <th width="200" class="text-center">Subordinate</th>
              <% End If %>
            </tr>
            <%
  '*** Elenco
  'If conta>0 Then
	  Do While Not rs.EOF 
		  If PageID = rs("PageID") Then 
			  bg = " class=""bg-success bg-opacity-25"""
		  Else
			  bg = ""
		  End If
		  vediList = rs("MenuList") 
		  If vediList="9999" Then vediList = ""
		  LinkPagina = CreaLinkNews(rs("Titolo"& LangAreaPred), rs("PageID"), LangPred)
		  If PageID=pagNewsHome Then LinkPagina= CreaLinkHome(Lang)
		  If rs("LinkAlternativo")<>"" Then LinkPagina = rs("LinkAlternativo")
		  PageCod = rs("PageCod")
      Leggicod(PageCod) 
      If liv = 1 Then btnLink = ThisPage() & "?MenuParent=" & rs("PageID") 
      If liv = 2 Then btnLink = ThisPage() & "?MenuParent=" & rs("MenuParent") & "&MenuParent2=" & rs("PageID") 
      %>
            <form action="<%= ThisPage %>" method="post" name="Riga<%= rs("PageID") %>" id="Riga<%= rs("PageID") %>">
              <tr <%= bg %>>
                <td class="text-right"  ><%= rs("PageID") %></td>
                <td  ><%= PageCod %>&nbsp;</td>
                <td  nowrap="nowrap" ><% If rs("visibile")=bolFalse Then %>
                  <div title="pagina invisibile" data-bs-toggle="tooltip" class="float-end icona16 grigio"><span class="bi bi-eye-close"></span></div>
                  <% End If %>
                  <% If rs("riservato")=bolTrue Then %>
                  &nbsp;
                  <div title="pagina riservata" data-bs-toggle="tooltip" class="float-end icona16 rosso"><span class="bi bi-lock"></span>&nbsp;</div>
                  <% End If %>
                  <% If rs("LinkAlternativo")<>"" Then %>
                  <div title="URL sostitutivo" data-bs-toggle="tooltip" class="float-end icona16 grigio"><span class="fas fa-new-window"></span></div>
                  <% End If %>
                  <a class="link-dark" href="<%= LinkPagina %>" target="_blank"><%= rs("Titolo"& LangAreaPred) %></a><br>
                 </td>
                <td  ><% If rs("DataInizio")<>"" Then %><%= FormatDateTime(rs("DataInizio"),2) %><% End If %></td>
                <td width="40" class="bg-warning bg-opacity-25 text-right"><input name="newList" type="text" id="newList" value="<%= vediList %>" size="4" /></td>
                <td width="60" class="bg-warning bg-opacity-25 text-left"><input name="PageID" type="hidden" value="<%= rs("PageID") %>" />
                  <input name="PageCod" type="hidden" value="<%= rs("PageCod") %>" />
                  <input name="MenuParent" type="hidden" value="<%= rs("MenuParent") %>" />
                  <input name="MenuParent2" type="hidden" value="<%= rs("MenuParent2") %>" />
                  <input name="MenuPos" type="hidden" value="<%= MenuPos %>" />
                  <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>" />
                  <input name="visibilita" type="hidden" value="<%= VediPagine %>" />
                  <input name="bolOrdina" type="hidden" value="1" />
                  <button type="submit" class="btn btn-sm btn-primary">ok</button></td>
                <% If LivSelezione<3 Then %>
                <td class="text-center"><% If rs("ContaSub")>0 Then %>
                  <a href="<%= btnLink %><%= strLink %>" class="btn btn-primary"><i class="fas fa-sort" aria-hidden="true"></i> apri e ordina (<%= rs("ContaSub") %>)</a>
                  <% End If 'ContaSub %></td>
                <% End If %>
              </tr>
            </form>
            <% 
		  rs.movenext
		  Loop   %>
          </table>
        </div>
        <!--//table-responsive"-->
        </div>
        <%
  rs.Close
End If		'errore=0
Set rs = Nothing
ConnectionChiudi()
%>
      </div>
      <!-- content --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>