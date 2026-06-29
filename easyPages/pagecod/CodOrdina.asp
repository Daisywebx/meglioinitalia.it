<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<% 
'**** REV Silvia 2020-08-14
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If

Const test = 0
ModuloID = 1

Dim PageID2
Dim NewsCodeOrig, NewsCodeNew, MenuListOrig
Dim MenuPos, MenuLiv, MenuList, MenuParent,MenuParent2 
Dim list, VediCod
Dim ParamBack
Dim SQL, rs

PageID = FixNumInt(Request("id"),0)
If PageID = 0 Then PageID = FixNumInt(Request("PageID"),0)
list = FixNumInt(Request("list"),99)
CategoriaCOD = Fixtesto(Request("CategoriaCOD"))
VediCod = Request("VediCod")
MenuPos = Left(Vedicod,1)

ParamBack = Parampagina(Request.QueryString, "id")
ParamBack = Parampagina(ParamBack, "list")
ParamBack = Parampagina(ParamBack, "MenuPos")

If list = 0 OR list>99 Then errore = errore + 1
If PageID = 0 Then errore = errore + 1
If CategoriaCOD = "" Then CategoriaCOD = CategoriaCODNavPred

TitoloPagina = "Ordinamento pagine"
BackPage = "/easyPages/PagesElenco.asp?pageid=" & PageID & ParamBack 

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
<% 
If errore=0 Then
  ConnectionApri()

  clonaPages()
  
  NewscodOrdina PageID, List
  MenuListOrig = MenuList
  
  '*** correggo l'eventuale pagina sostituita
   SQL = "SELECT PageID FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID WHERE Categoria.CategoriaCOD='"& CategoriaCOD&"' AND PageCod='"& NewsCodeNew &"' AND PageID<>" & PageID
  If test=1 Then  Response.Write(SQL & " ----------pagina sostituita<br>")
  'Response.End
  Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
  If not rs.Eof Then
  	PageID2 = rs("PageID")
  Else
  	PageID2 = 0
  End If
  rs.close
  Set rs = Nothing

  If PageID2>0 Then NewscodOrdina PageID2, MenuListOrig		'MenuListOrig: posiz della pagina spostata
  ConnectionChiudi()
End If

If errore>0 Then
	MsgErrore =  "L'operazione non è consentita"
	RiepilogoErrori()
Else
	'BackPage = "/easyPages/pagecod/CodRicrea.asp?back=1&MenuPos=" & MenuPos & "&CategoriaCOD=" & CategoriaCOD 
	If test=0 Then Response.Redirect backpage & "#" & PageID
End If 	' errore>0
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
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>