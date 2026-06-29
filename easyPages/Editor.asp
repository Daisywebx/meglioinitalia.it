<!--#include virtual="/easyAdmin/ASPheader.asp" -->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = FixNumInt(Request("ModuloID"),1)
bcLiv2 = etiGestione & " " & lPagina

Dim AnagraficaID, SchedaID, PortaleID
Dim Titolo, MenuTit, TestoLat, testo
Dim txt(3), Url(3), Num(3)
Dim sottotitolo, occhiello, DataPub, AutoreNome, bozza
Dim PageVisibilita, PageVisibilitaLang
Dim arrAnag, i_anag
Dim MenuLiv
Dim PageTipo, LinkAlternativo
Dim EditorContSize
Dim NomeCampoID
Dim SQL, rs
Dim fs, nomeperc
Dim nomefile, textfile
Dim conta, totpag
Dim rowcount
Dim i, y
Dim ParamBack
Dim Tabsel
Dim GestoreMod
Dim MsgCase, MsgTipo, MsgTesto
Dim PagXSettoreNewsVedi
Dim back
Dim arrNum1
Redim PageVisibilitaLang(LangMax)

TabSel = 1
backpage = "/easyPages/PagesElenco.asp"
rowcount = 0

PageID = FixNumInt(Request("PageID"),0)
PortaleID = FixNumInt(Request("PortaleID"),0)
PagXSettoreNewsVedi = Request("PagXSettoreNewsVedi")
CategoriaCOD = Request("CategoriaCOD")
CategoriaID = Request("CategoriaID")
PageLayout = FixNumInt(Request("PageLayout"),0)
If len(CategoriaCOD)>6 Then
	SubcatCOD =  CategoriaCOD
	CategoriaCOD = left(CategoriaCOD,6)
Else
	SubcatID = 0
	SubcatCOD =  0
End If
ParamBack = Request.QueryString
back = Request("back")

If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = Request.Cookies("Pages")("CategoriaCOD")
If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = CategoriaCODNavPred
ParamBack = ParamPagina(ParamBack, "PageID")
ParamBack = ParamPagina(ParamBack, "ActiveLang")
ParamBack = ParamPagina(ParamBack, "save")
LangArea = suffix(ActiveLang)
If ActiveLang=6 OR ActiveLang=7 Then
	LatinAlfa = False  		'alfabeto non occidentale
Else
	LatinAlfa = True  		'alfabeto occidentale
End If

If request("error")=1 AND PageID>0 Then
	azione = "correggi"
Else
	If PageID=0 Then
		azione="inserisci"
	Else
		azione = "modifica"
	End If
End If

'*** Raccoglie i dati
ConnectionApri()

'***Portale - Regione
arrNum1 = CreaArrayRegione("")

Set rs = Server.CreateObject("ADODB.Recordset")
If azione = "modifica" Then
	If BaseDatiSito = "MSAccess" OR ModuloID=3 Then
		NomeCampoID = "ID"
	Else
		NomeCampoID = "CategoriaID"
	End If
	SQL = "SELECT Pages.PageID, Pages.PageCod, Pages.MenuLiv, NascondiMenuDx, NascondiMenuSx, Testo" & LangArea & ", TestoLat" & LangArea & ", MenuTit" & LangArea &", Titolo" & LangArea &", sottotitolo" & LangArea & ", occhiello" & LangArea & ", DataPubblicazione, PageLayout, PageTipo, Pages.AnagraficaID, Pages.GestoreMod, LinkAlternativo, Pages.num1, Pages.num2, Pages.num3, Pages.Txt1, Pages.Txt2, Pages.Txt3, Url1, Url2, Url3, bozza, Anagrafica.Nick, Categoria."& NomeCampoID&", Categoria.CategoriaCOD, Categoria.CatNome" & LangArea & ", visibile, TblRelazioni.PortaleID" 
	If cint(ActiveLang)<>cint(LangPred) Then
		SQL = SQL & ", Testo" & LangAreaPred & ", MenuTit" & LangAreaPred & ", Titolo" & LangAreaPred & ", CatNome" & LangAreaPred
	End If
	For y = 1 to LangMax
	  If eval("lang"& y)= True Then
	  	SQL = SQL & ", Lang" & suffix(y)
	  End If
	Next
	SQL = SQL & " FROM ((Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Anagrafica ON Pages.AnagraficaID = Anagrafica.AnagraficaID ) LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID LEFT JOIN TblRelazioni ON  Pages.PageID=TblRelazioni.PageID"
	SQL = SQL & " WHERE Pages.PageID=" & PageID
	If TipoUtente<Redazione Then
		SQL = SQL & " AND AnagraficaID=" & IDutente
	End If
	'Response.Write(SQL)
	'Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If rs.EOF Then
		conta = 0
		PageID = 0
	Else
		conta = 1
		PageCod = rs("PageCod") 
    PortaleID = rs("PortaleID")
		Titolo = rs("Titolo" & LangArea) 
		MenuTit = rs("MenuTit" & LangArea) 
		If Titolo="" OR IsNull(Titolo) Then Titolo = rs("Titolo"& LangAreaPred)
		If MenuTit="" OR IsNull(MenuTit) Then MenuTit = rs("MenuTit"& LangAreaPred)
		sottotitolo = rs("sottotitolo" & LangArea) 
		occhiello = rs("occhiello" & LangArea) 
		DataPub = rs("DataPubblicazione") 
		Testo = rs("Testo" & LangArea) 
		TestoLat = rs("TestoLat" & LangArea) 
		PageTipo = rs("PageTipo")
		PageLayout = FixNumInt(rs("PageLayout"),0)      
		CategoriaID = rs(NomeCampoID)
		CategoriaCOD = rs("Categoria" & extDB) 
		CategoriaNome = rs("CatNome" & LangArea) 
		MenuLiv =  rs("MenuLiv")
		AnagraficaID = rs("AnagraficaID")
		AutoreNome = rs("nick")
		'*** Calcolo editorcont
		If rs("NascondiMenuDx")=True OR rs("NascondiMenuDx")="1" Then
			EditorContSize = EditorContSize + MenuDxSize
		End If
		If rs("NascondiMenuSx")=True OR rs("NascondiMenuSx")="1" Then
			EditorContSize = EditorContSize + MenuSxSize
		End If
		GestoreMod = rs("GestoreMod")
		LinkAlternativo = rs("LinkAlternativo")
    For  i = 1 to 3
      txt(i) = rs("txt" & i)
      url(i) = rs("url" & i)
      num(i) = rs("num" & i)
    Next
		PageVisibilita = rs("visibile")
    bozza = FixNumInt(rs("bozza"), 0)
		For y = 1 to LangMax
		  If eval("lang"& y)= True Then
			  PageVisibilitaLang(y) = rs("lang" & suffix(y))
		  End If
		Next
	End If
	rs.Close
	'*** Per importazioni da sistemi vecchi
	If conta>0 AND (Testo="" OR IsNull(Testo)) AND opzLeggiFileNews = True Then
		Testo = LeggiFileNews(PageID)
	End If
	If sottotitolo<>"" Then sottotitolo = replace(sottotitolo,"<br>",vbcrlf, 1, -1, 0) 
	If occhiello<>"" Then occhiello = replace(occhiello,"<br>",vbcrlf, 1, -1, 0) 
End If

If PagXSettoreNewsVedi="1" AND CategoriaCOD<>"" Then 
	'***Nome della categoria preselezionata
	SQL = "SELECT CategoriaCOD,CatNome" & LangArea & " FROM Categoria WHERE Categoria"& extDB &"='" & CategoriaCOD & "'"
	'Response.Write(SQL)
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If NOT rs.EOF Then
		CategoriaNome = rs("CatNome" & LangArea) 
		CategoriaCOD = rs("CategoriaCOD") 

    If Titolo="" Then Titolo = CategoriaNome
	End If
	rs.Close
End If

PagesImpostaCampiOpz(CategoriaCOD)
'*** Verifica limite Pages
If azione="inserisci" AND TipoUtente<100 AND NewsMaxPage<1000 Then
	SQL = "SELECT COUNT(PageID) AS totale FROM Pages"
	SQL = SQL & " WHERE PageTipo<>3 " 'non conto le Pages "titolo"
	SQL = SQL & " AND PaginaWebmaster="& strFalse 'non conto le pagine contrattuali Aldersoft
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	totpag = cdbl(rs("totale"))
	rs.close
	If totpag >= NewsMaxPage Then
		errorform "<div class=""alert alert-warning""><p>Hai raggiunto il numero massimo di pagine che puoi creare</p></div>", backpage
	End If
End If	
Set rs = Nothing

If azione="inserisci" Then
  PageVisibilita = 1
  For y = 1 to LangMax
	If eval("lang"& y)= True Then
		PageVisibilitaLang(y) = 1
	End If
  Next
End If

If request("error")=1 Then	'correzione dati sbagliati
	testo = Request("testo")
	titolo = Request("titolo")
	MenuTit = Request("MenuTit")
	sottotitolo = Request("sottotitolo")
	occhiello = Request("occhiello")
	PageLayout = Request("PageLayout")
	PagXSettoreNewsVedi = Request("PagXSettoreNewsVedi")
	CategoriaCOD = Request("CategoriaCOD")
	CategoriaID = Request("CategoriaID")
  bozza = FxNumInt(Request("bozza"), 0)
  For  i = 1 to 3
    txt(i) = Request("txt" & i)
    url(i) = Request("url" & i)
    num(i) = Request("num" & i)
  Next
End If

'testo = REPLACE(testo, "&vbcrlf;", "<br />") 
'Dim item, form, value
'For each item in Request.form 
'	Response.Write(item & " = " & Request.form(item)& "<br />")
'Next
If EditorContSize>960 Then EditorContSize=960
If azione="inserisci" Then 
	TitoloPagina = "Nuova pagina"
Else
	TitoloPagina = Titolo
End If
TitoloPagina = "<em>"& MsgEditor &"</em> " & Titolo

If azione="inserisci" OR conta=0 Then TitoloPagina = arrModuloNuovo(1)

'*** Messaggi all'utente
If PageTipo=3 AND conta>0 Then MsgCase = "PaginaRaccordo"
If request("save")="1" Then MsgCase = "PaginaSalvata"
If conta = 0 AND azione<>"inserisci" Then MsgCase = "PaginaNonTrovata"
If conta>0 AND (GestoreMod=False OR GestoreMod="0") AND azione<>"inserisci" Then MsgCase = "PagNonModificabile"

SELECT CASE MsgCase
	CASE "PaginaRaccordo"	
	MsgTipo = "alert-primary"
	If LinkAlternativo<>"" Then
		MsgTesto = "Questa pagina è attualmente impostata come <br /><strong>Pagina di reindirizzamento verso l'URL: <strong>"& LinkAlternativo &"</strong> (URL alternativo)<br>Non è previsto l'inserimento di contenuti."
	Else
		MsgTesto = "Il parametro LAYOUT DI PAGINA di questa pagina è attualmente impostato come <br /><strong>Pagina di raccordo: nessun contenuto, solo anteprima delle pagine subordinate</strong>.<br /><br />Per questo motivo <strong>l'editor non è attivo</strong>.<br /><br />Se desideri aggiungere del contenuto, devi dapprima modificare il parametro LAYOUT DI PAGINA <br />nella sezione <a href=""/easyPages/DatiMod.asp?pageid="& PageID &  ParamBack&""">"&EtiPageDetails&"</a> [ LAYOUT DI PAGINA &gt;&gt; PageTipo ]"
	ENd If

	CASE "PaginaSalvata"	
	MsgTipo = "alert-success"
	MsgTesto = "<strong><i class=""fas fa-lg fa-check"" aria-hidden=""true""></i></strong> La pagina è stata salvata."
	
	CASE "PaginaNonTrovata"	
	MsgTipo = "alert-warning"
	MsgTesto = "<strong><i class=""fas fa-lg fa-bell"" aria-hidden=""true""></i> </strong> Pagina non trovata."
	
	CASE "PagNonModificabile"	
	MsgTipo = "alert-warning"
	MsgTesto = "<strong>ATTENZIONE!</strong> La pagina non è modificabile."
	
	CASE Else	'Messaggio generico
	MsgTipo = "alert-info"
	MsgTesto = MsgSaveNewData
END SELECT


arrAnag = CreaArrayNomi(50, 90, "")

TitoloPagina = "<em>"& EtiEditor &"</em>: " & Titolo
pageMetaTitle = CDSN & " "& etiPDC&": " & EtiEditor
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<script>
function submitform(lingua)
{
  document.EditorForm.newlang.value = lingua
  CKEDITOR.instances.testo.updateElement();
  document.getElementById("EditorForm").submit();
} 
</script>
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
      <% If PagXSettoreNewsVedi = "1" Then %>
      <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
      <% Else %>
      
      <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <% End If %>
      <div class="tab-content">
        <% If errore > 0 Then %>
        <% CreaAvviso MsgTipo, MsgTesto  %>
        <% Else errore = 0%>
        <% If PageTipo<>3 AND (GestoreMod=True OR GestoreMod="1" OR azione="inserisci") Then %>
        <form action="/easyPages/EditorAgg.asp" method="post" name="EditorForm" id="EditorForm" onClick="javascript:document.getElementById('avviso').className='hidden';">
          <div class="no-table-mobile">
            <table class="table tble-bordered table-sm" id="EditorNews">
              <% If PageID>0 Then %>
              <tr>
                <th class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th class="th-label"><%= LPagina %>&nbsp;ID</th>
                <td width="30" class="th-help">&nbsp;</td>
                <td colspan="2"><b><%= PageID %></b>
                  <% If TipoUtente=100 Then %>
                  &nbsp;&nbsp;&nbsp;[ <em>PageCod: <%= PageCod %></em> ]
                  <% End If %></td>
              </tr>
              <% End If %>
              <% If ModPortale = True Then %>
              <tr>
                <th class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th class="th-label">Collega all'azienda (PortaleID)</th>
                <td width="30" class="th-help">&nbsp;</td>
                <td colspan="2"><input type="text" name="PortaleID" id="PortaleID" value="<%= PortaleID %>">
                </td>
              </tr>
              <% End If %>
              <tr>
                <th class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th class="th-label"><%= EtiCategorie %></th>
                <td class="th-help">&nbsp;</td>
                <td colspan="2"><% If ModuloID>1 OR (ModuloID=1 AND (cnfNewsCategorieMax=1 OR MenuLiv>1)) Then 'Pagina Settori/Categorie etc. %>
                  <input name="CategoriaCOD" type="hidden" value="<%=CategoriaCOD%>" />
                  <strong><%= CategoriaNome %></strong>
                  <% Else %>
                  <% SelectCategoriaAll "CategoriaCod", ModuloID, True %>
                  <% End If 'ModuloID %></td>
                <td class="text-right"><% If ModLingue>1 Then %>
                  <% For i=1 to Langmax %>
                  <% If eval("lang"&i) Then %>
                  <a href="javascript:submitform(<%= i %>)"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" align="texttop" /></a>&nbsp;&nbsp;
                  <% End If %>
                  <% Next %>
                  &nbsp;&nbsp;&nbsp;<font color="#FF0000" size="6"><%= ucase(l(ActiveLang)) %></font>
                  <% End If 'opzlang %></td>
              </tr>
              <tr>
              <th class="hidden-xs"><% rowcount = rowcount+1 %><%= rowcount %></th>
                <th class="th-label"><%= etiRegione %></th>
                <td class="th-help">&nbsp;</td>
                <td colspan="2"><select class="form-select" name="num1" aria-label="<%= etiRegione %>">
                  <option <%= selected(0,num(1)) %>>-</option>
                   <% For i=0 to UBOUND(arrnum1,2) %>
                  <option value="<%= arrnum1(0,i) %>" <%= selected(arrnum1(0,i),num(1)) %>><%= arrnum1(1,i) %></option>
                  <% Next %>
                </select>
                </td>
              </tr>
              <% If opzPageOcchiello = True Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th nowrap="nowrap" class="th-label"><%= EtiOcchiello %></th>
                <td class="th-help"><%= FncIconHelp(MaxCharMsg & " 100") %></td>
                <td colspan="2"><textarea name="occhiello"  class="form-control multilang" cols="75" rows="2" id="occhiello"><%= occhiello %></textarea></td>
              </tr>
              <% End If %>
              <tr>
                <th class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th class="th-label"><%= EtiTitolo %></th>
                <td class="th-help"><%= FncIconHelp("Titolo esteso<br>" &MaxCharMsg & " 100") %></td>
                <td colspan="2"><input name="titolo" class="form-control multilang" type="text" id="titolo" value="<%= titolo %>" >
                  <% CheckLunghezzaTesto "titolo", 100 %></td>
              </tr>
              <tr>
                <th class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th class="th-label"><%= etiShortTitle %> </th>
                <td class="th-help"><%= FncIconHelp("Titolo breve per menu<br>" & MaxCharMsg & " 50") %></td>
                <td colspan="2"><input name="MenuTit" class="form-control multilang" type="text" id="MenuTit" value="<%= MenuTit %>" >
                  <% CheckLunghezzaTesto "MenuTit", 50 %></td>
              </tr>
              <% If opzPageSottotitolo = True  Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th nowrap="nowrap" class="th-label"><%= EtiSottoTitolo %> </th>
                <td class="th-help"><%= FncIconHelp(MaxCharMsg & " 300") %></td>
                <td colspan="2"><textarea name="sottotitolo"  class="form-control multilang" cols="75" rows="2" id="sottotitolo"><%= sottotitolo %></textarea></td>
              </tr>
              <% End If %>
              <% For i=1 to 3 
                If NewsTxt(i)<>"" Then %>
                <tr>
                  <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                    <%= rowcount %></th>
                  <th nowrap="nowrap" class="th-label"><%= NewsTxt(i) %></th>
                  <td></td>
                  <td colspan="2"><input class="form-control" name="txt<%= i %>" id="txt<%= i %>" value="<%= txt(i) %>"></td>
                </tr>
                <% End If %>
              <% Next %>
              <% For i=1 to 3 
			        If NewsUrl(i)<>"" Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th nowrap="nowrap" class="th-label"><%= NewsUrl(i) %></th>
                <td class="th-help"><%= FncIconHelp("Inserire Url di condivisione nel formato: <em>https://youtu.be/sOVUBsYHmLw</em>") %></td>
                <td colspan="2"><input class="form-control" name="Url<%= i %>" id="Url<%= i %>" value="<%= Url(i) %>"></td>
              </tr>
              <% End If %>
              <% Next %>
              <% If TipoUtenteNews<100 Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th nowrap="nowrap" class="th-label"><%= EtiAutore %></th>
                <td class="th-help">&nbsp;</td>
                <td colspan="2"><% If TipoUtente>=90 Then %>
                  <select name="AnagraficaID" id="AnagraficaID" class="form-control" style="width:auto;">
                    <option value="<%= IDUtente %>" <%= selected (AnagraficaID, IDUtente) %>><%= NomeUtente %></option>
                    <% 
                      For i_anag=0 to Ubound(arrAnag,2)	
                        RigaEti = arrAnag(1,i_anag)
                      If RigaEti="" Then RigaEti = arrAnag(2,i_anag)
                      %>
                    <option value="<%= arrAnag(0,i_anag) %>" <%= selected (AnagraficaID, arrAnag(0,i_anag)) %>><%= RigaEti %></option>
                    <% Next%>
                  </select>
                  <% Else %>
                  <%= AutoreNome %>
                  <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>">
                  <% End If %></td>
              </tr>
              <% End If %>
              <% If CnfMostraDataPub = True Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %>&nbsp;</th>
                <th nowrap="nowrap" class="th-label"><%= EtiDataPub %>&nbsp;</th>
                <td class="th-help"><% If LangPred=1 Then 
                  	MsgHelpTesto = "Data di composizione dell'articolo che si desidera mostrare al pubblico"
                  Else 
                  	MsgHelpTesto = "Date of composition of the article you would like to show publicly"
                  End If %>
                  <%= FncIconHelp(MsgHelpTesto) %>&nbsp;</td>
                <td colspan="2"><input type="text" name="DataPub" class="datepicker form-control" value="<%= DataPub %>" style="width:auto;">
                  &nbsp;</td>
              </tr>
              <% End If %>
              <% If PageID<>pagNewsHome  Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %>&nbsp;</th>
                <th nowrap="nowrap" class="th-label"><%= etiVisibilita %></th>
                <td class="th-help">&nbsp;</td>
                <td>
                  <div class="form-check form-check-inline form-switch">
                    <input class="form-check-input mt-2" title="<%= etiVisibilita %>" name="visibile" type="checkbox" value="1" <%= checked(1, PageVisibilita) %> />
                    <label for="visibile" class="form-check-label"><i class="bi bi-eye bi-lg link-dark" title="<%= etiVisibilita %>"></i> <label>
                  </div>
                  <div class="form-check form-check-inline form-switch">
                    <input class="form-check-input mt-2" title="Bozza" name="bozza" type="checkbox" value="1" <%= checked(1, bozza) %> />
                    <label for="visibile" class="form-check-label" title="Bozza"><i class="bi bi-lg bi-hourglass-split link-dark"></i><label>
                  </div>
                </td>
                <% If ModMultiLingua = True Then %>
                <td>Visibilità per lingua &nbsp;&nbsp;
                  <% 
                For y = 1 to LangMax
                  If eval("lang"& y)= True Then %>
                    <img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20" title="<%= ltxt(y) %>" >&nbsp;
                    <input name="Lang<%= suffix(y) %>" type="checkbox" value="1" <%= checked(1, PageVisibilitaLang(y)) %> />
                    &nbsp;&nbsp;&nbsp;&nbsp;
                    <% 
                  End If
                Next %></td>
                <% Else %>
                <td colspan="2">&nbsp;</td>
                <% End If %>
              </tr>
              <% End If %>
              <% If opzPageBgcolor = True Then %>
              <tr>
                <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                  <%= rowcount %></th>
                <th nowrap="nowrap" class="th-label">Background pagina</th>
                <td class="th-help">&nbsp;</td>
                <td colspan="2"><p>
                    <label>
                      <input type="radio" name="PageLayout" value="0" id="PageLayout_0" <%= checked(PageLayout,0)%>>
                      &nbsp;Bianco&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</label>
                    <label>
                      <input type="radio" name="PageLayout" value="1" id="PageLayout_1" <%= checked(PageLayout,1)%>>
                      &nbsp;Colore 1&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</label>
                    <label>
                      <input type="radio" name="PageLayout" value="2" id="PageLayout_2" <%= checked(PageLayout,2)%>>
                      &nbsp;Colore 2</label>
                  </p></td>
              </tr>
              <% End If %>
              <tr>
                <td colspan="5"><% CreaAvviso MsgTipo, MsgTesto  %>
                  <% If opzPageTestoLat = True Then %>
                  <div id="top"></div>
                  <div class="row">
                    <div class="col-sm-8">
                      <textarea id="testo" name="testo"><%= testo %></textarea>
                    </div>
                    <div class="col-sm-4">
                      <textarea id="testolat" name="testolat"><%= testolat %></textarea>
                    </div>
                  </div>
                  
                  <!--row-->
                  
                  <div id="bottom"></div>
                  <% Else %>
                  <textarea id="testo" name="testo"><%= testo %></textarea>
                  <% End If %></td>
              </tr>
              <tr>
                <td colspan="5" ><div class="text-center"><br />
                    <input type="hidden" name="PageID" value="<%= PageID %>" />
                    <input type="hidden" name="ActiveLang" value="<%= ActiveLang %>" />
                    <input type="hidden" name="newlang" value="" />
                    <input type="hidden" name="ModuloID" value="<%= ModuloID %>" />
                    <input type="hidden" name="CategoriaID" value="<%= CategoriaID %>" />
                    <input type="hidden" name="PagXSettoreNewsVedi" value="<%= PagXSettoreNewsVedi %>" />
                    <input type="hidden" value="<%= ParamBack %>" name="ParamBack" />
                    <input type="hidden" name="back" value="<%= back %>" />
                    <input type="hidden" name="SubcatCOD" value="<%= SubcatCOD %>" />
                    <button type="button" class="btn btn-secondary" onClick="window.location.href='<%= BackPage %>'"><%= EtiElenco%> <%= EtiPagine %></button>
                    &nbsp;&nbsp;&nbsp;
                    <button type="submit" class="btn btn-primary"><%= BtnSalvaDati %></button>
                  </div></td>
              </tr>
            </table>
          </div>
          <!--//class="no-table-mobile-->
        </form>
        <% End If 'PageTipo %>
        <% End If	'errore %>
        <% ConnectionChiudi() %>
      </div>
      <!-- content --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->
      <h5>NOTE</h5>
      <ul class="list-unstyled">
        <li><span class="btn btn-success" title="<%= etiSEO3 %>" style="padding:4px 6px;"><img src="/easyAdmin/dashboard/images/icoSEO1.png"></span>
          <% If langPred=1 Then %>
          Il testo della pagina deve contenere il maggior numero possibile di <%= etiKeywords %>.
          <% Else %>
          Please remember that page text must contain <%= etiKeywords %>.
          <% End If %>
        </li>
        <li class="hidden-xs"> ATTENZIONE!</strong> Se state copiando il testo da una sorgente esterna (Word o simili) è necessario copiare il contenuto usando gli appositi pulsanti (Incolla, Incolla come testo templice, Incolla da Word) oppure la funzione CTRL + V (CMD + V per sistemi Mac). <strong> NON trascinare il testo nel campo dell'editor</strong>: potrebbero verificarsi errori irreversibili. </li
                
                
      >
      </ul>
      <p class="info"><%= nomefile %></p>
      <!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script src="/ckeditor/ckeditor.js"></script> 
<script>
<% If opzPageTestoLat = True Then %>
CKEDITOR.replace( 'testo', {
	removePlugins: 'maximize,resize',
	height: 410,
	extraPlugins: 'sharedspace',
	sharedSpaces: {
		top: 'top',
		bottom: 'bottom'
	}
} );

CKEDITOR.replace( 'testolat', {
	removePlugins: 'maximize,resize',
	height: 410,
	extraPlugins: 'sharedspace',
	sharedSpaces: {
		top: 'top',
		bottom: 'bottom'
	}
} );
<% Else %>
CKEDITOR.replace( 'testo', {
	height: 410,
	<% If TipoUtente<100 Then %>
	customConfig: '/CKEditor/config_admin.js'
	<% End If %>
	
	
	
} );

<% End If %>

</script><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>