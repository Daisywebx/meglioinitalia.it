<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<%
'***REV. Silvia 2020-08-13
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1  'Pages

bcLiv2 = etiElenco & " " & etiPagine
TitoloPagina = etiElenco & " " & etiPagine
UrlTutorial = "https://www.aldersoft.com/it/Pages-794/easypages"

Const NewsPagingGestione = 100

Dim AutoreID, AutoreTipo
Dim AnagraficaIDsel, MenuPosSel
Dim AnagraficaID, TipoAnagrafica
Dim ContaSub
Dim MenuParent, MenuParent2
Dim ModuloIDxCerca, CategoriaBmk
Dim MenuPos, MenuList
Dim scegliliv
Dim vedicod, titolo, Keywords
Dim PageTipo, FotoTot, AllegatiTot, MediaTot
Dim visibile, riservato, bozza
Dim tit1, tit2, FotoM, stileico
Dim VediPagine
Dim strLink, Link
Dim GestoreMod, GestoreCanc
Dim SQL, rs
Dim JoinSQL, JoinSQLext, selectSQL, cong
Dim conta, ContaPagineUtente
Dim ContaCelle, ContaCelleOpz, ContaCelleAzioni
Dim CercaID1, CercaID2, CercaIDexact
Dim bolMostraParent
Dim LinkVisibilita, LinkPagina, strLinkVediSub, strLinkVediLiv
Dim stileArrowUp, stileArrowDown
Dim PageHit, PageHitMobile
Dim i
'*** paginazione
Dim pg', PgTot, pgMaxRighe
Dim rowCount
Dim campo
Dim strDisabled
Dim arrPg
Dim Tabsel
Dim stile
Dim MostraLingue


TabSel = 2
strLink = "&VediAdmin=1"
selectSQL = ""
cong = " WHERE "
MenuPos = ""
bolMostraParent = False		'attiva JoinExt per mostrare nei risultati le pagine Parent

'**** ContaCelle
ContaCelleOpz = 0
'If ModPortale=True  OR TipoUtente=100 Then ContaCelleOpz = ContaCelleOpz + 1 'IDUtente -
If BoxMaxEvid1>0 Then ContaCelleOpz = ContaCelleOpz + 1
If BoxMaxEvid2>0 Then ContaCelleOpz = ContaCelleOpz + 1
If BoxMaxEvid3>0 Then ContaCelleOpz = ContaCelleOpz + 1
If OpzNewsRss=True Then ContaCelleOpz = ContaCelleOpz + 1

'ContaCelle = ContaCelleOpz + 9 'ID, keywords, ordinamento, SUB, Titolo + 4 azioni
'If opzNewsCalendario = True Then ContaCelle = ContaCelle + 1

ContaCelleAzioni = 4
If NewsSliderGruppiMax>0 Then ContaCelleAzioni = ContaCelleAzioni + 1
If opzNewsAllegati >0 Then ContaCelleAzioni = ContaCelleAzioni + 1
If opzNewsMultimedia = True Then ContaCelleAzioni = ContaCelleAzioni + 1
If eNUtenteRis>0 Then ContaCelleAzioni = ContaCelleAzioni + 1
If opzNewsCommenti = True Then ContaCelleAzioni = ContaCelleAzioni + 1

'*** Seleziona per parametri specifici
CategoriaCOD = Request("CategoriaCOD")
MenuPosSel = Request("MenuPos")
AnagraficaIDsel = FixnumInt(Request("AnagraficaID"),0)
VediCod = Trim(Request("vedicod"))
MenuParent = FixNumInt(Request("MenuParent"),0)
MenuParent2 = FixNumInt(Request("MenuParent2"),0)
VediPagine = Request("visibilita")
ScegliLiv = FixNumInt(Request("liv"),1)
titolo = FixTesto(Request("titolo"))
CercaID1 = FixNumInt(Request("CercaID1"),0)
CercaID2 = FixNumInt(Request("CercaID2"),0)
CercaIDexact = FixNumInt(Request("CercaIDexact"),0)
ModuloIDxCerca = Request("ModuloIDxCerca")
pg = FixNumInt(Request( "pg" ),1)
MostraLingue = FixNumInt(Request( "MostraLingue" ),0)
'*** Verifica parametri
If ModuloIDxCerca = "" OR IsNull(ModuloIDxCerca) Then 
	ModuloIDxCerca=1
Else
	ModuloIDxCerca = cint(ModuloIDxCerca)
End If
If ModuloIDxCerca>1 Then CategoriaCOD = "0"

'***reset (clearform annulla anche hidden: perchè??)
If request("reset")="1" Then
	CategoriaCOD = "0"
	VediPagine = "all"
	ScegliLiv = 3
End If
If CercaID1>0 OR CercaID2>0 OR CercaIDexact>0 Then ScegliLiv = 3
'**** bolCerca - attenzione!! Quando True annulla la possibilità di ordinamento
bolCerca = False

'****NON RIMUOVERE RIGA SOTTOSTANTE!!!!
If (CategoriaCOD="" OR IsNull(CategoriaCOD))  Then CategoriaCOD = CategoriaCODNavPred
'If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD="0"

If (VediPagine="" OR IsNull(VediPagine) OR CercaIDexact>0) Then
	VediPagine = "all"		'si vedono tutte le pagine
'	VediPagine = "menu"		'siti grandi, meno intuitivo
'	If CategoriaCOD<>CategoriaCODNavPred AND CategoriaCOD<>"0" Then VediPagine = "online"	'
End If
If MenuPosSel<>"" Then
	If CategoriaCOD="0" Then bolCerca = True
	selectSQL = selectSQL & cong & " Pages.MenuPos=" & MenuPosSel
	cong = " AND "
	strLink = strLink & "&MenuPos=" & MenuPosSel
End If

If (CercaID1>0 OR CercaID2>0 OR CercaIDexact>0) Then scegliliv = 3
If titolo<>"" Then scegliliv = 3

''*** Filtro
If MostraLingue = 1 Then strLink = strLink & "&MostraLingue=1"
'If ModuloIDxCerca>0 Then
'	selectSQL = selectSQL & cong & " Pages.ModuloID=" & ModuloIDxCerca
'	cong = " AND "
'	strLink = strLink & "&ModuloIDxCerca="& ModuloIDxCerca
'End If
If CategoriaCOD<>"0" Then 
	selectSQL = selectSQL & cong & " Categoria.CategoriaCOD='"& CategoriaCOD& "'"	
	cong = " AND "
End If
strLink = strLink & "&CategoriaCOD="& CategoriaCOD

'***Cerca
If titolo<>"" Then
	bolCerca = True
	If LangPred>1 Then		
		selectSQL = selectSQL & cong & "(PagesLang.titolo"& LangAreaPred &" LIKE '%" & titolo & "%' OR PagesLang.MenuTit"& LangAreaPred &" LIKE'%" & titolo & "%'"
		' If OpzNewsCorrelate=True Then
		' 	selectSQL = selectSQL & " OR PagesLang.Keywords"& LangAreaPred &" LIKE'%" & titolo & "%'"
		' End If
		selectSQL = selectSQL & ")"
	Else
		selectSQL = selectSQL & cong & "(Pages.titolo"& LangAreaPred &" LIKE '%" & titolo & "%' OR Pages.MenuTit"& LangAreaPred &" LIKE'%" & titolo & "%'"
		' If OpzNewsCorrelate=True Then
		' 	selectSQL = selectSQL & " OR Pages.Keywords"& LangAreaPred &" LIKE'%" & titolo & "%'"
		' End If
		selectSQL = selectSQL & ")"
	End If
	cong = " AND "
	strLink = strLink & "&titolo="& titolo
	TitoloPagina = TitoloPagina & " " & btnCerca & " : " & titolo 
	bolMostraParent = True
End If
If CercaID1>0 Then
	bolCerca = True
	selectSQL = selectSQL & cong & "Pages.PageID>="& CercaID1
	cong = " AND "
	strLink = strLink & "&CercaID1="& CercaID1
	TitoloPagina = TitoloPagina & " " & btnCerca & " PageID: " & CercaID1
	bolMostraParent = True 
End If
If CercaID2>0 Then
	bolCerca = True
	selectSQL = selectSQL & cong & " Pages.PageID<=" & CercaID2 
	cong = " AND "
	strLink = strLink & "&CercaID2="& CercaID2
	TitoloPagina = etiElenco & " " & etiPagine & " - "&btnCerca&" PageID: " & CercaID1 & " - " & CercaID2 
	bolMostraParent = True
End If
If AnagraficaIDsel>0 Then
	bolCerca = True
	selectSQL = selectSQL & cong & "Pages.AnagraficaID = "& AnagraficaIDsel  
	cong = " AND "
	strLink = strLink & "&AnagraficaID="& AnagraficaIDsel
End If

If MenuParent>0 Then
	selectSQL = selectSQL & cong & "(Pages.PageID="&MenuParent&" OR Pages.MenuParent=" & MenuParent &")"
	CercaIDexact = MenuParent
	cong = " AND "
	TitoloPagina = TitoloPagina & " - PageID " & MenuParent 
	strLink = strLink & "&MenuParent="& MenuParent
End If

If vediCod<>"" Then
	scegliliv = 3
	selectSQL = selectSQL & cong & " (Pages.MenuLiv=1 OR left(Pages.PageCod,3)='" & vediCod &"')"
	cong = " AND "
	TitoloPagina = TitoloPagina & " - cod. " & vedicod
	strLink = strLink & "&vedicod="& vedicod
End If

If MenuParent=0 AND vediCod="" Then
  If scegliliv = 1 Then	''***Visualizzazione "compatta": vedi solo liv1 (+ difficile x utente)
	  selectSQL = selectSQL & cong & " Pages.MenuLiv=1"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " (" & etiLivello & " 1)"
  Else
	  scegliliv = 3
	  TitoloPagina = TitoloPagina & " (tutti i livelli)"	
  End If
  strLink = strLink & "&liv="& scegliliv
End If

SELECT CASE VediPagine
	CASE "online"
		selectSQL = selectSQL & cong & " Pages.visibile="& strTrue
		If opzNewsCalendario=True Then
		selectSQL = selectSQL & cong &" (IsNull(Pages.DataInizio) OR Pages.DataInizio<= Curdate() ) AND (Pages.DataFine> Curdate()  OR IsNull(Pages.DataFine) OR Pages.DataFine='0000-00-00 00:00:00')"
		End If
		TitoloPagina = TitoloPagina & " ( pagine online )"
	CASE "hidden"
		selectSQL = selectSQL & cong & " (Pages.visibile="& strFalse 
		selectSQL = selectSQL & " OR Pages.datainizio> Curdate()  OR Pages.datafine< Curdate() )"
		TitoloPagina = TitoloPagina & " ( scadute / non visibili )"
	CASE "riservate"
		selectSQL = selectSQL & cong & " Pages.riservato="& strTrue 
		TitoloPagina = TitoloPagina & " ( pagine riservate )"
	CASE "evid1"
		selectSQL = selectSQL & cong & " Pages.evid1="& strTrue
		TitoloPagina = TitoloPagina & " ( " & BoxEtiEvid1 &" )"	
	CASE "evid2"
		selectSQL = selectSQL & cong & " Pages.evid2="& strTrue
		TitoloPagina = TitoloPagina & " ( " & BoxEtiEvid2 &" )"		
	CASE "evid3"
		selectSQL = selectSQL & cong & " Pages.evid3="& strTrue
		TitoloPagina = TitoloPagina & " ( " & BoxEtiEvid3 &" )"
'	For i=1 to 3
'	CASE "evid" & i
'		selectSQL = selectSQL & cong & " evid"&i&"="& strTrue
'		TitoloPagina = TitoloPagina & " ( " & eval("BoxEtiEvid"&i) &" )"
'	Next		
	CASE "FeedRSS"
		selectSQL = selectSQL & cong & " Pages.FeedRSS="& strTrue
		TitoloPagina = TitoloPagina & " ( Feed RSS )"
	CASE "utenti"
		selectSQL = selectSQL & cong & "anagrafica.<" & Redazione
		AutoreTipo = 10
		TitoloPagina = TitoloPagina & " ( UTENTI )"
	CASE "redazione"
		selectSQL = selectSQL & cong & "anagrafica.=" & Redazione
		AutoreTipo = Redazione
		TitoloPagina = TitoloPagina & " ( REDAZIONE )"
	CASE "alder"
		selectSQL = selectSQL & cong & "PaginaWebmaster=" & strTrue
		AutoreTipo = 100
		TitoloPagina = TitoloPagina & " ( pagini istituzionali )"
END SELECT
strLink = strLink & "&visibilita=" & VediPagine

selectSQL = selectSQL & " AND Pages.MenuPos<>'z'"		'esclude pagine di categoria
'***cerca pagina esatta
If CercaIDexact>0 Then
	selectSQL = " WHERE (Pages.PageID="& CercaIDexact & " OR Pages.MenuParent="& CercaIDexact &" OR Pages.MenuParent2=" & CercaIDexact & ")"
	strLink = strLink & "&CercaIDexact="& CercaIDexact
	TitoloPagina = TitoloPagina & " " & btnCerca & " PageID: " & CercaIDexact 
End If

'*** JoinSQL sperimentale per avere il percorso delle Pages - Silvia 23-05-2015
JoinSQLext = "((Anagrafica RIGHT JOIN ((Pages LEFT JOIN Pages AS News_1 ON Pages.MenuParent = News_1.PageID) LEFT JOIN Pages AS News_2 ON Pages.MenuParent2 = News_2.PageID) ON Anagrafica.AnagraficaID = Pages.AnagraficaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID" & _
" LEFT JOIN listprovince ON Pages.num1 = listprovince.RegioneID"

'*** join standard
JoinSQL = " ((Pages LEFT JOIN anagrafica ON Pages.AnagraficaID = anagrafica.AnagraficaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID "
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID )" & _
" LEFT JOIN listprovince ON Pages.num1 = listprovince.RegioneID"

ConnectionApri()
SezioniMenuArr() 
Set rs = Server.CreateObject("ADODB.Recordset")

'*** CONTA PAGINE SELEZIONATE
SQL = "SELECT COUNT(DISTINCT(Pages.PageID)) as conta"
SQL =  SQL & " FROM " & JoinSQL & selectSQL
rs.Open SQL, connection
If not rs.EOF Then 
	conta = cint(rs("conta"))
Else
	conta = 0
End If
rs.close
'Response.Write(SQL & " - **********83<br>")
'Response.End
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<script>
function CambiaCategoria() {
   var form = document.FrmElencoPagine;
   var success = true;
   form.action ="/easyPages/MultiPagesCategoria.asp";
   form.submit();
}
function CancellazMultipla() {
   var form = document.FrmElencoPagine;
   form.action ="/easyPages/MultiPagesCanc.asp";
   form.submit();
}

function CambiaPosiz() {
   var form = document.FrmElencoPagine;
   form.action ="/easyPages/MultiPagesPosiz.asp";
   form.submit();
}

</script>
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <%'= SQL %>
      <div class="tab-content" id="tabr1">
        <%'= SQL %>
        <!-- ///////  RICERCA /////// -->
		<!--#include virtual="/easyPages/inc/PagesCerca_inc.asp"-->
       
	<!-- ///////  FILTRA  /////// -->
    <div class="row justify-content-start align-items-center gx-1 mb-3">
        <div class="col p-1">
			<form name="FrmFiltra" class="form-inline" action="<%= ThisPage()%>" method="post">
				<div class="row">
					<div class="col">
						<div class="input-group">
							<span class="input-group-text" title="<%= etiCategoria %>"><i class="bi bi-diagram-3 float-start"></i></span>
							<%
							strSelect_onChange = " onChange=""document.FrmFiltra.submit()""" 
							SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
						</div>
					</div>
					<div class="col">
						<div class="input-group">
							<span class="input-group-text" title="<%= etiSezione %>"><i class="bi bi-diagram-2 float-start"></i></span>
							<select class="form-control form-control-sm" name="menupos" id="menupos" <%= strSelect_onChange %>>
								<option value="" <%= selected("", MenuPosSel) %>><%= etiSezione %></option>
								<option value="0" <%= selected("0", MenuPosSel) %>><%= etiOutOfMenu %></option>
								<% 
								For i=3 To UBound(LabelMenu) 
									If LabelMenu(i)<>"" Then
									%>
									<option value="<%= i %>" <%= selected(MenuPosSel,i) %>><%= LabelMenu(i) %></option>
									<% 
									End If
								Next %>
							</select>
						</div>
						
					</div>
				</div>
			</form>
		</div>
		<div class="col p-1">
            <p>
              <% If ScegliLiv=3 Then %>
              Sono state selezionate <strong><%= conta %> pagine</strong>.
              <% Else %>
              <strong><%= conta %> pagine</strong> (Liv1) per la selezione attuale
              <% End If %>
            </p>
        </div>
        <div class="col p-1">
            <% CreaPaginazione pg, conta, NewsPagingGestione, 10, strLink %>
        </div>
        <div class="col p-1 text-end" >
            <button class="btn btn-warning" onClick="goToURL('parent','/easyPages/PagesSorting.asp?pg=<%= pg %><%= strLink %>');return false"><span class="fas fa fa-sort-amount-down"></span>&nbsp; <%= EtiOrdinamento %></button>
        </div>
    </div>
	 <%
'**** ELENCO SCHEDE
' Response.Write("<br />" & SQL)
If conta=0 Then     
	Response.Write("<div class=""alert alert-warning""><p>" & MsgNoRecords& "</p></div>")
Else   
	%>
	<!-- ///////  ELENCO PAGINE  /////// -->
    <%
	SQL = "SELECT DISTINCT(Pages.PageID), Categoria.CategoriaCOD, Pages.PageCod, Pages.AnagraficaID, Pages.DataMod,  Pages.DataIns, Pages.DataInizio, Pages.DataFine, Pages.Titolo"& suffix(1)&", Pages.MenuTit"& suffix(1)&", Pages.MenuPos, Pages.MenuList, Pages.MenuLiv, Pages.MenuParent, Pages.MenuParent2, Pages.ContaSub, Pages.Foto1, Pages.FotoTot, Pages.AllegatiTot, Pages.MediaTot, Pages.PageTipo, Pages.LinkAlternativo, Categoria.CatNome" & LangAreaPred
	SQL = SQL & ", Pages.visibile, Pages.bozza, Pages.riservato, Pages.evid1, Pages.evid2, Pages.evid3, Pages.FeedRss"
	SQL = SQL & ", Pages.GestoreCanc, Pages.GestoreMod, Pages.PaginaWebmaster, anagrafica.TipoUtente, Pages.Hit, Pages.HitMobile, RegioneNome"
	If bolMostraParent=True Then
		SQL = SQL & ", Pages.PageID as parent1, Pages.Titolo"& suffix(1)&" as parentTit1, Pages.PageID as parent2, Pages.Titolo"& suffix(1)&" as parentTit2"
	End If
	For i=2 to Langmax			'ATTENZIONE! per usare il joinext ho dovuto riscriverlo così
		If Eval("lang"&i)=True Then
			SQL = SQL & " , PagesLang.Titolo"& suffix(i)
		End If
	Next
	If bolMostraParent=True Then
		SQL = SQL & " FROM " & JoinSQLext
	Else
		SQL = SQL & " FROM " & JoinSQL
	End If
	SQL = SQL & selectSQL
	If CategoriaCOD="0" Then		'Categoria non selezionata
		SQL = SQL & " ORDER BY Categoria.CategoriaCOD, Pages.PageCod"
	Else 
		If CategoriaCOD=CategoriaCODNavPred Then
			SQL = SQL & " ORDER BY Pages.PageCod, Pages.Titolo" & suffix(1)
		Else
			SQL = SQL & " ORDER BY Categoria.CategoriaCOD, Pages.MenuPos, Pages.PageCod, Pages.MenuLiv, Pages.MenuList"
		End If
	End If
	SQL = SQL & " LIMIT " & (NewsPagingGestione*(pg-1))& ", " & NewsPagingGestione
	'Response.Write(SQL & " - 407<br>")
	'Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	
	%>

        <!-- ELENCO PAGINE -->
        <form method="post" name="FrmElencoPagine" id="FrmElencoPagine">
          <input name="Paramback" type="hidden" value="pg=<%= pg %><%= strLink %>" />
          <%
'*** Visualizza elenco
rowCount = 0
CategoriaBmk = 0
WHILE NOT rs.EOF 
	rowcount = rowcount + 1
	PageID = rs("PageID")
	PageCod = rs("PageCod")
	CategoriaCOD = rs("Categoria" & extDB)
	titolo = rs("Titolo" & LangAreaPred)
	titolo = titolo & "<br>" & rs("MenuTit" & LangAreaPred)
	AutoreID = rs("AnagraficaID")
	AutoreTipo = rs("TipoUtente")
	ContaSub = rs("ContaSub")
	FotoTot = FixNumInt(rs("FotoTot"),0)
	AllegatiTot = FixNumInt(rs("AllegatiTot"),0)
	MediaTot = FixNumInt(rs("MediaTot"),0)
	PageTipo = rs("PageTipo")
	FotoM = rs("foto1")
	PageHit = rs("Hit")
	PageHitMobile = rs("HitMobile")
	RegioneNome = rs("RegioneNome")
	If FotoM="" OR IsNUll(FotoM) Then
		FotoM = "/easyUp/Nofoto.jpg"
	Else
		FotoM = eNImgPerc & "thumb/" & replace(FotoM,".","_m.")
	End If
	visibile = rs("visibile")
	riservato = rs("riservato")
	bozza = FixNumInt(rs("bozza"),0)
	If PageCod<>"000000000" Then Leggicod(PageCod) 'crea cod1, cod2, cod3 e legge liv
	MenuList = rs("MenuList")
	If MenuList="" OR MenuList=0 Then MenuList = rowcount
	
	'*** Link elenco
	LinkVisibilita = "/easyPages/PageVisibilita.asp?pageid=" & PageID & strLink &"&pg="& pg&"&campo="
	
	'*** AUTORIZZAZIONE ALLA MODIFICA
	If IsNull(AutoreID) Then AutoreID=2	'corregge alcuni errori di inserimenti/importazione
	
	'** Modifiche consentite Autore, Gestore e Redazione (tutti paritetici)
	If TipoUtente>=90 OR TipoUtente>=AutoreTipo OR IDUtente=cint(AutoreID) Then
		GestoreMod = True
		GestoreCanc = True
	Else
		GestoreMod = False
		GestoreCanc = False
	End If
'	'*** Abilito la redazione 
'	If (TipoUtente>=Redazione AND TipoUtente>=AutoreTipo) Then		
'		GestoreCanc = True
'		GestoreMod = True
'	End If
	'	Response.Write(SQL & "*****")
'	Response.Write(AutoreTipo & "*****")
'	Response.End

	If rs("GestoreCanc")=bolFalse OR rs("GestoreCanc")=strFalse Then GestoreCanc=False 
	If (rs("GestoreMod")=bolFalse OR rs("GestoreMod")=strFalse) AND TipoUtente<100 Then GestoreMod=False 

	If (rs("PaginaWebmaster")=bolTrue OR rs("PaginaWebmaster")=strTrue) AND TipoUtente<100 Then 	'Pagine istituzionali: le modifica SOLO alder
		'GestoreMod = False
		GestoreCanc = False
	End If
	If cstr(PageID)=cstr(pagNewsHome) Then GestoreCanc = False
	
	If TipoUtente<UtenteMinNews Then 'utente non autorizzato alla pubblicazione immediata
		strDisabled =" disabled=""disabled"""
	Else
		strDisabled = ""
	End If
	'''*** FINE AUTORIZZAZIONE ALLA MODIFICA
	
	'''*** icona subordinata
	strLinkVediSub = ParamPagina(strLink,"vedicod")
	strLinkVediSub = ParamPagina(strLinkVediSub,"VediAdmin")
	strLinkVediSub = ParamPagina(strLinkVediSub,"liv")
	strLinkVediSub = ParamPagina(strLinkVediSub,"CercaIDexact")
	strLinkVediSub = ParamPagina(strLinkVediSub,"MenuParent")
	If left(strLinkVediSub,1)<>"&" Then strLinkVediSub="&" & strLinkVediSub
	strLinkVediLiv = strLinkVediSub
	If ContaSub>0 Then
		If (vedicod<>"" AND cod1 = vedicod) OR (MenuParent>0 AND PageID=MenuParent) Then
			stileico = "<a class=""text-danger page-liv1"" name="""& cod1 & """ data-bs-toggle=""tooltip""  title="""& ContaSub &" pagine subordinate"" href="""& Thispage &"?liv=1"& strLinkVediSub & "#menu"&  left(PageCod,1) &"""><i class=""bi bi-stack-overflow""></i></a>"
		Else 
			If bolMostraParent=True AND PageID>0 Then
				strLinkVediSub = "?CercaIDexact="& PageID & strLinkVediSub 
			Else
				strLinkVediSub = "?MenuParent="& PageID & strLinkVediSub 
			End If
			stileico = "<a class=""link-dark page-liv1"" name="""& cod1 & """ data-bs-toggle=""tooltip""  title="""& ContaSub &" pagine subordinate"" href="""& Thispage & strLinkVediSub & "#menu"&  left(PageCod,1) & """><i class=""bi bi-stack""></i></a>"
		End If
	Else
		If liv=1 Then
			stileico = "<div title=""Liv 1"" class=""page-liv1 link-dark""><i class=""bi bi-layers""></i></div>"
		ElseIf liv=2 Then
			stileico = "<div title=""Liv 2"" class=""text-danger page-liv2""><i class=""bi bi-stickies""></i></div>"
		Else
			stileico = "<div title=""Liv 3"" class=""text-success page-liv3""><i class=""bi bi-sticky""></i></div>"	
		End If
	End If
	
	'*** STILE RIGA
	If liv=1 Then
		stile = "bgliv1"
	Else '*** livello 2 e livello 3
		stile = "bgliv" & liv
	End If 'liv=1
	'*** fine STILE RIGA
	'*** Frecce
	stileArrowUp = ""
	stileArrowDown = ""
	If MenuList = 1 Then stileArrowUp = "hidden"
	If bolcerca=True Then 
	  stileArrowUp = "hidden"
	  stileArrowDown = "hidden"
	End If
	'*** fine Frecce
	If Request("PageID") = cstr(PageID) Then stile = "bg-success text-dark bg-opacity-10"
	'**** intestazione tabella
	If rowCount = 1 OR (CategoriaCOD=CategoriaCODNavPred AND MenuPos<>left(PageCod,1)) OR CategoriaBmk<>CategoriaCOD Then 
		If MenuPos<>rs("Menupos") OR CategoriaBmk<>CategoriaCOD Then	'blocco menu - solo per pagine navigazione
		   If MenuPos<>"" Then 	'chiude tab precedente, escluso primo ciclo 
				Response.Write("</table> </div><!--//table-responsive-->")
		   End If 'MenuPos<>""
		   MenuPos = rs("Menupos")
		   CategoriaBmk = CategoriaCOD
		   rowcount = 1
		   %>
          <div class="bg-primary bg-gradient h_title3" id="menu<%=MenuPos %>"><%= rs("CatNome"& LangAreaPred) %>
            <% If (MenuPos<>"" AND MenuPos<>"z" AND MenuPos>"2") OR CategoriaCOD=CategoriaCODNavPred Then %>
            - <%= LabelMenu(MenuPos) %>
            <% End If %>
            <% If CategoriaCOD<>CategoriaCODNavPred Then %>
            <div class="float-end">&nbsp;&nbsp;&nbsp;<a class="bianco" href="/easyPages/index.asp?CategoriaCOD=<%=CategoriaCOD %>" target="_blank"><i class="fas fa-external-link fa-lg fa-fw"></i> &nbsp;&nbsp;<%= lVedi %></a></div>
            <% Else %>
            <div class="float-end">&nbsp;&nbsp;&nbsp;<a class="bianco" href="/easyPages/index.asp?sez=<%=MenuPos %>" target="_blank"><i class="fas fa-external-link fa-lg fa-fw"></i> &nbsp;&nbsp;<%= lVedi %></a></div>
            <% End If %>
            <% If (MenuPos<>"0" AND MenuPos<>"z") Then %>
            <div class="float-end"><a class="bianco" href="/easyAdmin/menu/SezioniMenuTesto.asp?MenuSezPos=<%=MenuPos %>&ModuloID=1"><i class="bi bi-pen fa-lg fa-fw"></i> &nbsp;&nbsp;<%= etimodifica %></a></div>
            <% End If 'MenuPos %>
          </div>
          <% End If %>

          <div class="table-responsive">
            <table cellpadding="0" cellspacing="0" class="table table-bordered table-hover" id="TblElenco">
              <tbody>
                <tr>
                  <th  width="30" class="bg-danger text-center" ><a class="text-white" href="#" data-bs-toggle="tooltip"  title="<strong>ATTENZIONE !!!</strong><br>Cancellazione multipla" onClick="javascript:CancellazMultipla();return false;"><i class="bi bi-lg bi-trash"></i></a></th>
                  <% If cnfNewsCategorieMax>2 Then %>
                  <th  width="30" class="bg-warning bg-opacity-25 text-dark text-center" ><a title="<%= etiModifica %>&nbsp;<%= etiCategoria %>" data-bs-toggle="tooltip"  onClick="javascript:CambiaCategoria();return false;"><i class="bi bi-lg bi-diagram-3"></i></a></th>
                  <% End If %>
                  <% If OpzNewsRss=True Then %>
                  <th  width="30" class="text-center" data-bs-toggle="tooltip"  title="<%= etiRss %>"><i class="bi bi-lg bi-rss link-dark"></i></th>
                  <% End If 'OpzNewsRss %>
                  <% If BoxMaxEvid1>0 Then %>
                  <th  width="30" class="text-center" data-bs-toggle="tooltip"  data-html="true" title="<%= UCase(BoxEtiEvid1) %>">
				  <i class="bi bi-bookmark-fill text-danger"></i></th>
                  <% End If 'BoxMaxEvid %>
                  <% If BoxMaxEvid2>0 Then %>
                  <th  width="30" title="<%= UCase(BoxEtiEvid2) %>" class="text-center" data-bs-toggle="tooltip"  data-html="true"><i class="bi bi-bookmark-fill text-primary"></i></th>
                  <% End If 'BoxHomeMax %>
                  <% If BoxMaxEvid3>0 Then %>
                  <th  width="30" class="text-center" title="<%=UCase(BoxEtiEvid3) %>" data-bs-toggle="tooltip"  data-html="true"><i class="bi bi-bookmark-fill text-success"></i></th>
                  <% End If 'BoxHomeMax %>
                  <th width="80" class="text-right" with="40">PageID</th>
                  <th  width="80" class="text-center"><%= etiIcona %></th>
                  <th width="80" class="text-center" ><a class="text-danger" href="/easyPages/pagecod/CodRicrea.asp?back=1&pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip"  title="Ricrea codice pagine"><i class="bi bi-arrow-clockwise"></i></a></th>
                  <th width="60" class="text-center"><% If scegliliv=3 Then %>
                    <a class="link-dark" href="<%= ThisPage %>?liv=1&amp;pg=<%= pg %><%= strLinkVediLiv %>" data-bs-toggle="tooltip"  title="Nascondi pagine subordinate"><i class="bi bi-stack-overflow "></i></a>
                    <% Else %>
                    <a class="text-danger" href="<%= ThisPage %>?liv=3&amp;pg=<%= pg %><%= strLinkVediLiv %>" data-bs-toggle="tooltip"  title="Mostra pagine subordinate"><i class="bi bi-stack "></i></a>
                    <% End If %></th>
                 
                  <th class="bg-info bg-info text-dark bg-opacity-25 text-center" width="30" title="<%= lSeleziona %>"><a href="#"  data-bs-toggle="tooltip"  title="<%= etiSeleziona %>" onClick="javascript:CambiaPosiz(); return false;"><i class="bi bi-check-square "></i></a></th>
                  <th width="40%" class="left"><% If ModLingue>1 AND MostraLingue=0 Then %>
                    <img src="/easyAdmin/common/lang/flag_<%= l(LangPred) %>.png" style="width:14px; padding-top:5px;" alt="<%= ltxt(LangPred) %>" title="<%= ltxt(LangPred) %>" class="float-start">
                    <% End If %>
                    &nbsp; <%= EtiTitolo %> </th>
                  <th  nowrap="nowrap" class="text-center" ><%= ldata %></th>
                  <th colspan="<%= ContaCelleAzioni %>" class="text-center" >&nbsp;<%= EtiAzioni %>&nbsp; </th>
                </tr>
                <% End If 'rowCount=1 OR MenuPos<>left(PageCod,1) %>
                <tr class="<%= stile %>">
                  <td class="bg-danger text-center"><% If GestoreCanc=True Then %>
                    <input type="checkbox" data-bs-toggle="tooltip"  name="CBCancellaz" value="<%=PageID%>" title="<%= etiCancella %>" />
                    <% Else %>
                    <img src="/easyAdmin/common/images/spacer.gif"  width="24" height="24" />
                    <% End If 'GestoreCanc %></td>
                  <% If cnfNewsCategorieMax>2 Then %>
                  <td class="text-center bg-warning bg-opacity-25 text-dark"><% If liv=1 Then %>
                    <input type="checkbox" name="CBCategoria" value="<%=PageID%>" title="Multi <%= etiModifica %>&nbsp;<%= etiCategoria %>"  data-bs-toggle="tooltip" >
                    <% End If %></td>
                  <% End If %>
                  <% If PageID=pagNewsHome Then %>
                  <td colspan="<%= ContaCelleOpz %>" class="text-center"><strong>HOME PAGE</strong></td>
                  <% Else %>
                  <% If OpzNewsRss=True Then %>
                  <td class="text-center"><input name="FeedRss" data-bs-toggle="tooltip"  type="checkbox" id="FeedRss" title="<%= EtiRSS %>" onClick="goToURL('parent','<%= LinkVisibilita %>FeedRss&amp;v=<%= rs("FeedRss") %>');return false" value="<%= bolTrue %>" <%= checked(bolTrue, rs("FeedRss")) %> <%= strDisabled %> /></td>
                  <% End If 'OpzNewsRss %>
                  <% If BoxMaxEvid1>0 Then %>
                  <td class="text-center"><input name="evid1" data-bs-toggle="tooltip"  type="checkbox" id="evid1" title="<%= BoxEtiEvid1 %>" onClick="goToURL('parent','<%= LinkVisibilita %>evid1&amp;v=<%= rs("evid1") %>');return false" value="<%= bolTrue %>" <%= checked(bolTrue, rs("evid1")) %> <%= strDisabled %> /></td>
                  <% End If 'BoxMaxEvid %>
                  <% If BoxMaxEvid2>0 Then %>
                  <td class="text-center"><input name="evid2" data-bs-toggle="tooltip"  type="checkbox" id="evid2" title="<%= BoxEtiEvid2 %>" onClick="goToURL('parent','<%= LinkVisibilita %>evid2&amp;v=<%= rs("evid2") %>');return false" value="<%= bolTrue %>" <%= checked(bolTrue, rs("evid2")) %> <%= strDisabled %> /></td>
                  <% End If 'BoxHomeMax %>
                  <% If BoxMaxEvid3>0 Then %>
                  <td class="text-center"><input name="evid3" data-bs-toggle="tooltip"  type="checkbox" id="evid3" title="<%= BoxEtiEvid3 %>" onClick="goToURL('parent','<%= LinkVisibilita %>evid3&amp;v=<%= rs("evid3") %>');return false" value="<%= bolTrue %>" <%= checked(bolTrue, rs("evid3")) %> <%= strDisabled %> /></td>
                  <% End If 'BoxHomeMax %>
                  <% End If 'PageID=pagNewsHome %>
                  <td class="text-right" value="<%= PageID %>"><a name="<%= PageID %>" id="<%= PageID %>"></a><span data-bs-toggle="tooltip"  title="<%= PageCod %>"><%= PageID %></span></td>
                  <td class="text-center"><img src="<%= EsisteImg(FotoM) %>" class="img-fluid" style="max-width:80px;"></td>
                  <td class="text-center badge-cont" nowrap="nowrap">
					<a class="<%= stileArrowUp %>" href="/easyPages/pagecod/CodOrdina.asp?MenuPos=<%= MenuPos %>&amp;list=<%= MenuList-1 %>&amp;id=<%= PageID %>&amp;pg=<%= pg %><%= ParamPagina(strlink,"MenuPos") %>" data-bs-toggle="tooltip"  title="<%= EtiPortaSu %>"><span class="fas fa-arrow-up text-danger page-liv<%= liv %>"></span></a>
					&nbsp;<a class="<%= stileArrowDown %>" href="/easyPages/pagecod/CodOrdina.asp?MenuPos=<%= MenuPos %>&amp;list=<%= MenuList+1 %>&amp;id=<%= PageID %>&amp;pg=<%= pg %><%= ParamPagina(strlink,"MenuPos") %>" data-bs-toggle="tooltip"  title="<%= EtiPortaGiu %>"><span class="fas fa-arrow-down text-danger page-liv<%= liv %>"></span></a>
                   </td>
                  <td class="text-center">
                   <div class="badge-cont"><%= stileico %><% If ContaSub>0 Then %><span class="badge position-absolute top-0 start-50"><%= ContaSub %></span><% End If %></div></td>
                  <td class="bg-info text-dark bg-opacity-25 text-center"><div class="badge-cont"><input name="CBselect" data-bs-toggle="tooltip"  title="<%= etiSeleziona %>" type="checkbox" value="<%= PageID %>" id="checkbox<%= PageID %>" ></div></td>
                  <td>
                    <% If MostraLingue = 1 Then
						For i=1 To LangMax 
						  If eval("lang"&i)=True Then 
							LinkPagina = CreaLinkNews(titolo, PageID, i)
							If PageID=pagNewsHome Then LinkPagina = CreaLinkHome(i)
							If rs("LinkAlternativo")<>"" Then LinkPagina = rs("LinkAlternativo")
							If ModLingue>1 Then %>
                    <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" style="width:14px; padding-top:5px;" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" class="float-start"> &nbsp;
                    <%  End If %>
                    <a href="<%= LinkPagina %>" target="_blank"><%= rs("Titolo" & suffix(i)) %></strong></a><br />
                    <% End If %>
                    <% Next %>
                    <% 
					Else 'MostraLingue
						LinkPagina = CreaLinkNews(titolo, PageID, LangPred)
						If PageID=pagNewsHome Then LinkPagina = CreaLinkHome(LangPred)
						If rs("LinkAlternativo")<>"" Then LinkPagina = rs("LinkAlternativo")
					%>
                    <p>
					<% If bozza = 1 Then %>
					<span class="text-danger float-start"><i class="bi bi-hourglass-split"></i></span>
					<% End If %>
					<% If RegioneNome<>"" Then %>
					<span class="text-primary small"><%= UCASE(RegioneNome) %></span><br>
					<% End If %>
					<a href="<%= LinkPagina %>" target="_blank" class="link-dark"  data-bs-toggle="tooltip"  title="ultima modifica <%= rs("DataMod") %>"><strong><%= rs("Titolo" & suffix(LangPred)) %></strong><br><%= rs("MenuTit" & suffix(LangPred)) %></a></p>
                    <% End If 'MostraLingue%>
                    <% If rs("LinkAlternativo")<>"" Then %>
                    <em><%= etiURLDiretto %>: <%= rs("LinkAlternativo") %></em>
                    <% End If %>
					
					
					
					
					
					</td>
                 
                  <td width="50" nowrap="nowrap" class="text-center">
				  	<% If Not IsNull(rs("DataMod")) Then %><% If lang=2 Then %><abbr title="Last update">UPD: </abbr><% Else %>
						 <!--/// DATA AGGIORNAMENTO	  -->
						<abbr title="Ultimo aggiornamento">Agg.: </abbr><% End If %>
						<%= FormatDateTime(rs("DataMod"),2) %> <br><% End If %>

					<% If opzNewsCalendario = True Then %><% If rs("DataIns")<>rs("DataInizio") Then %>
					<!--/// DATA VISIBILITA?	  -->
                    <%= lInizio %>&nbsp;<%= FormatDateTime(rs("datainizio"),2) %>
                    <% End If 'opzNewsCalendario %>
                    <% If rs("datafine")<>"" Then %>
                    <br />
                    <%= LFine %>&nbsp;<%= FormatDateTime(rs("datafine"),2) %>
                    <% End If 'datafine %><% End If ' opzNewsCalendario %>
					<!--/// HIT	  -->
					<span title="Visite Desktop" data-bs-toggle="tooltip"  class="badge rounded-pill text-bg-success"><%= PageHit %></span>&nbsp;&nbsp;<span title="Visite Mobile" data-bs-toggle="tooltip"  class="badge rounded-pill text-bg-success"><%= PageHitMobile %></span>
					
					</td>
                  
                  <td width="50" class="text-center"><% If GestoreMod=False Then %>
                    <div title="<%= EtiPaginaBloccata %>" data-bs-toggle="tooltip" ><span class="fa-stack fa-lg fa-fw"><i class="bi bi-pen fa-stack-1x"></i> <i class="fas fa-ban fa-stack-2x text-danger"></i> </span> </div>
                    <% Else %>
                    <% If PageTipo=3 Then %>
                    <% If rs("LinkAlternativo")<>"" Then %>
                    <div class="badge-cont" title="<%= etiURLDiretto %>" data-bs-toggle="tooltip" ><i class="fas fa-external-link-square fa-lg link-dark"></i></div>
                    <% Else 'LinkAlternativo %>
                    <div class="badge-cont" title="Pagina contenitore (non modificabile)" data-bs-toggle="tooltip" ><i class="bi bi-pen fa-lg link-dark"></i></div>
                    <% End If 'LinkAlternativo %>
                    <% Else %>
                    <a class="badge-cont" data-bs-toggle="tooltip"  title="<%= EtiModifica %>" href="Editor.asp?pageid=<%=PageID%><%=strLink%>"><i class="bi bi-pen fa-lg link-dark"></i></a>
                    <% End If 'PageTipo %>
                  <% End If 'GestoreMod %></td>
                  <td width="50" class="text-center"><a class="badge-cont" data-bs-toggle="tooltip"  title="<%= EtiPageAttrib %>" href="/easyPages/DatiMod.asp?pageid=<%= PageID %>&amp;pg=<%= pg %><%= strLink %>"><i class="bi bi-info-circle fa-lg link-dark"></i></a></td>
                  <% If PageID=pagNewsHome Then %>
                  <td width="50" class="text-center"><% If opzSliderHomeAdmin=True Then %>
                    <a class="badge-cont" data-bs-toggle="tooltip"  title="Cover Home<br><strong>HOME PAGE</strong><br><strong><%= FotoTot %> foto</strong>" href="/easyPages/foto/CoverMod.asp?pageid=<%= PageID %><%= strLink %>"><i class="bi bi-card-image bi-lg text-danger"></i><span class="badge position-absolute top-0 start-50"><%= FotoTot %></span></a>
                    <% Else %>
                    <i class="bi bi-card-image fa-lg link-dark"></i>
                    <% End If %></td>
                  <% Else 'Pagina <> Home %>
                  <td width="50" class="text-center"><% If NewsSliderGruppiMax>0 Then %>
                    <a class="badge-cont" data-bs-toggle="tooltip"  title="<%= etiContiene %><%= FotoTot %>&nbsp; <%= etiImmagini %>" href="/easyPages/foto/FotoMod.asp?pageid=<%= PageID %><%= strLink %>">
                    <% If FotoTot=0 Then %>
                    <i class="bi bi-camera fa-lg link-dark"></i>
                    <% Else %>
                    <i class="bi bi-camera fa-lg link-dark"></i><span class="badge position-absolute top-0 start-50"><%= FotoTot %></span>
                    <% End If %>
                    </a>
                    <% End If 'NewsSliderGruppiMax %></td>
                  <% End If 'pagNewsHome %>
                  <td width="50" class="text-center"><a class="badge-cont" data-bs-toggle="tooltip"  title="<%= etiContiene %><br><strong><%= MediaTot %>&nbsp; media</strong>" href="/easyAdmin/media/VideoMod.asp?pageid=<%= PageID %><%= strLink %>">
                    <% If MediaTot=0 Then %>
                    <i class="bi bi-camera-reels fa-lg link-dark"></i>
                    <% Else %>
                    <i class="bi bi-camera-reels fa-lg link-dark"></i><span class="badge position-absolute top-0 start-50"><%= MediaTot %></span>
                    <% End If %>
                    </a></td>
                  <td width="50" class="text-center"><a class="badge-cont" data-bs-toggle="tooltip"  title="<%= etiContiene %><br><strong><%= AllegatiTot %>&nbsp; <%= etiAllegati %></strong>" href="/easyPages/PagesAllegati.asp?pageid=<%= PageID %><%= strLink %>">
                    <% If AllegatiTot=0 Then %>
                    <i class="bi bi-paperclip fa-lg link-dark"></i>
                    <% Else %>
                    <i class="bi bi-paperclip fa-lg link-dark"></i><span class="badge position-absolute top-0 start-50"><%= AllegatiTot %></span>
                    <% End If %>
                    </a></td>
                  <td width="30" class="text-center"><% If PageID<>pagNewsHome Then %><% If visibile="1" Then %>
                    <a class="badge-cont" href="<%= LinkVisibilita %>visibile&amp;v=<%= visibile%>"  data-bs-toggle="tooltip"  title="<%= etiVisibileON %>"> <i class="bi bi-eye fa-lg link-dark"></i></a>
                    <% Else  %>
                    <a class="badge-cont" href="<%= LinkVisibilita %>visibile&amp;v=<%= visibile%>" data-bs-toggle="tooltip"  title="<%= etiVisibileOFF %>"> <i class="bi bi-eye-slash fa-lg link-dark"></i></a>
                    <% End If %><% End If %></td>
                  <% If eNUtenteRis > 0 Then %>
                  <td width="30"><% If PageID<>pagNewsHome Then %><a class="badge-cont" href="<%= LinkVisibilita %>riservato&amp;v=<%= riservato %>" data-bs-toggle="tooltip"  title="<%= etiriservato %>">
                    <% If riservato="1"  Then %>
                    <i class="bi bi-lock fa-lg link-dark"></i>
                    <% Else  %>
                    <i class="bi bi-unlock fa-lg link-dark"></i>
                    <% End If %>
                    </a><% End If %></td>
                  <% End If %>
                </tr>
                <% 
	rs.MoveNext
WEND
rs.close
%>
              </tbody>
            </table>
          </div>
          <!--//table-responsive-->
        </form>
        <% 
		CreaPaginazione pg, conta, NewsPagingGestione, 10, strLink 
		
		End If ' conta>0 %>
      </div>
      <!-- content --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->
      <% If OpzNewsRss = True Then %>
      <p> L'indirizzo del <strong>Feed RSS delle Pagine Redazionali</strong> è: <i class="bi bi-rss"></i> <a href="/easyPages/FeedRss.asp" target="_blank"><strong>http://www.<%= CDSN %>/easyPages/FeedRss.asp</strong></a>.</p>
      <% End If %>
      <!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<% 
Set rs = Nothing 
ConnectionChiudi()
%>