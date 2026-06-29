<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<%
If TipoUtente<30 Then
	Response.Redirect "/entra"
End If 

TitoloPagina = "Catalogo"
TitoloPaginaBreve = "Catalogo"
pb_step = 5		'Progress bar

Const icoAdmin = True 

Dim SchedaID, SchedaIDSel, PortaleID, PoAzienda
Dim SchCod, SchNome, SchIco
Dim AnagraficaID, AnagraficaTipo
Dim MappaCoordID
Dim PuntoCoordinate, CoordLat, CoordLng
Dim MisureID
Dim SchPrezzoScontato
Dim visibilita, StrVisibilita   ' funzione di ricerca
Dim SchClassSpecial
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim conta
Dim pg, ordina, iniz
Dim strLink, LinkFoto
Dim ColR1, ColR2 			'numero delle colonne riservate alle azioni/icone
Dim i, rowCount, bg
Dim percIco
Dim strConfCategorieStore	'descrive configuraz. categorie x il catalogo
Dim strLinkVisibilita
Dim strDisabled
Dim Tabsel
Dim TotaleCommenti
Dim PageHit, PageHitMobile

TabSel = 2
'*** configuraz. categorie x il catalogo (vedi cnfstore)
If CnfStoreCategorieMulti = True Then
'	ModTab = "CatSchedexCategoria"
	strConfCategorieStore = "categorie multiple "
'Else
'	ModTab = "CatSchede"
End If
strConfCategorieStore = strConfCategorieStore & " max liv=" & CnfStoreCategorieLivMax
If CnfStoreCategorieLiv1Attivo = True Then strConfCategorieStore = strConfCategorieStore & " attiva selez. liv1"

 
SelectSQL = " WHERE CatSchede.anagraficaID=" & IDUtente
cong = " AND "
HavingSQL = ""
strLink = "&VediAdmin=1"
linkFoto = "/easyPortal/CatalogoFoto.asp?ID="

PortaleID = FixNumInt(Request("PortaleID"), 0)
CategoriaCOD = Trim(Request("CategoriaCOD"))
If CategoriaCOD="" Then CategoriaCOD = Trim(Request("Categoria" & extDB))
SchedaIDSel = FixNumInt(Request("SchedaIDsel"),0)
SchCod = Trim(Request("SchCod"))
SchNome = FixTesto(Request("SchNome"))
AnagraficaID = FixNumInt(Request("AnagraficaID"), IDUtente)
AnagraficaTipo = Trim(Request("AnagraficaTipo"))
VariantiID = FixNumInt(Request("VariantiID"),0)
MisureID = FixNumInt(Request("MisureID"),0)
ZonaCodsel = Request("ZonaCod")
visibilita = lcase(Request("visibilita"))
ordina = Request("o")
pg = FixNumInt(Request( "pg" ),1)
bolCerca = Request("bolCerca")

If BolCerca="1" Then
	strLink = strLink & "&bolCerca=1"
	TitoloPagina = lCerca
End If

If SchedaIDSel<>0 AND BolCerca="1" Then strLink = strLink & "&SchedaIDSel="& SchedaIDSel


'***ordinamento
If ordina<>"" Then
  If ordina="ABC" Then ordina="SchNome" & LangArea
  If ordina="hit" Then 
	  strLink = strLink & "&o=" & ordina
	  OrdinaSQL = " ORDER BY (Hit + HitMobile)"
  Else
	  OrdinaSQL = " ORDER BY " & ordina
	  strLink = strLink & "&o=" & ordina
  End If
Else
	OrdinaSQL = " ORDER BY " & CnfCategorieTbl & ".SchList, CatSchede.SchCod, CatSchede.SchNome" & LangAreaPred
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
 

SQL = "SELECT PortaleID, PoAzienda FROM Portale"
If PortaleID = 0 Then
	SQL = SQL &  " WHERE AnagraficaID=" & AnagraficaID 
Else
	SQL = SQL &  " WHERE PortaleID=" & PortaleID 
End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	errore = errore + 1
	msgErrore = etiPortaleAzienda & ": non trovato"
Else
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
End If
TitoloPagina = PoAzienda & " - " & TitoloPagina
rs.close

 
 
'*** FILTRO
If SchedaIDSel<>0 AND bolCerca="1" Then	'attivo solo per la ricerca (altrimenti escludo tutti gli altri risultatiI
	SelectSQL = SelectSQL & cong & CnfCategorieTbl & ".SchedaID=" & SchedaIDSel
	cong = " AND " 
	TitoloPagina = TitoloPagina & " SchedaID: "& SchedaIDSel
Else
  If SchNome<>"" Then
	  SelectSQL = SelectSQL & cong & " CatSchede.SchNome"& LangAreaPred &" LIKE '%"& SchNome &"%'"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " "& EtiScheda & " " & SchNome
	  strLink = strLink & "&SchNome=" & SchNome
  End If
  
  If SchCod<>"" Then
	  '*** SelectSQL = SelectSQL & cong &" CatSchede.SchCod LIKE '" & SchCod & "%'"
	  SelectSQL = SelectSQL & cong &" (CatSchede.SchCod LIKE '" & SchCod & "%' OR InSTR(CatSchede.SchCod, '"& SchCod &"')>0 OR CatProdotti.ProdCod LIKE '" & SchCod & "%' OR InSTR(CatProdotti.ProdCod, '"& SchCod &"')>0)"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " Cod " & SchCod
	  strLink = strLink & "&SchCod=" & SchCod
  End If
  
  If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then
	  If len(CategoriaCOD)=9 Then 
		  SelectSQL = SelectSQL  & cong & " SottoCategoria.SubCat"& extDB &"='"& CategoriaCOD &"'"
	  Else
		  SelectSQL = SelectSQL  & cong & " Categoria.Categoria"& extDB &"='"& CategoriaCOD &"'"
		  SelectSQL = SelectSQL  & " AND (SottoCategoria.SubCat"& extDB &"='0' OR SottoCategoria.SubCat"& extDB &"='' OR IsNull(SottoCategoria.SubCat"& extDB &")) "
	  End If
	  cong = " AND "
	  If bolCerca = "1" Then TitoloPagina = TitoloPagina & " " & EtiCategorie
	  strLink = strLink & "&CategoriaCOD=" & CategoriaCOD
  End If
  
  If VariantiID<>"" AND IsNull(VariantiID)=False AND VariantiID<>"0" Then
	  VariantiID = cint(VariantiID)
	  SelectSQL = SelectSQL  & cong & " CatSchede.VariantiID="& VariantiID
	  cong = " AND "
	  If bolCerca = "1" Then TitoloPagina = TitoloPagina & " " & EtiVarianti
	  strLink = strLink & "&VariantiID=" & VariantiID
  End If
  
  If MisureID<>"" AND IsNull(MisureID)=False AND MisureID<>"0" Then
	  SelectSQL = SelectSQL  & cong & " CatSchede.MisureID="& MisureID
	  cong = " AND "
	  If bolCerca = "1" Then TitoloPagina = TitoloPagina & " " & LMisure
	  strLink = strLink & "&MisureID=" & MisureID
  End If
  
  '****Zona
  If MappaElencoID>0 Then
	  SelectSQL = SelectSQL & cong & " MappaCoord.MappaElencoID = "& MappaElencoID
	  strLink = strLink & "&MappaElencoID="& MappaElencoID
	  cong = " AND "
  End If
  If MappaAreaID>0 Then
	  SelectSQL = SelectSQL & cong & " MappaCoord.MappaAreaID = "& MappaAreaID
	  strLink = strLink & "&MappaAreaID="& MappaAreaID
	  cong = " AND "
  End If
  
  If visibilita<>"" Then
	  Select Case visibilita
		  Case "riservato"
			  StrVisibilita = "solo utenti abilitati"
			  SelectSQL = SelectSQL & cong & " Sch"& visibilita &"=" & strTrue
		  Case "home", "evid1"
			  visibilita = "evid1"	'serve per il Back da SchedeVisibilita.asp - verificare???????????????
			  StrVisibilita = etiStoreEvid1
			  SelectSQL = SelectSQL & cong & " SchEvid1=" & strTrue
		  Case "evid2"
			  StrVisibilita = etiStoreEvid2
			  SelectSQL = SelectSQL & cong & " SchEvid2=" & strTrue
		  Case "evid3"
			  StrVisibilita = etiStoreEvid3
			  SelectSQL = SelectSQL & cong & " SchEvid3=" & strTrue
		  Case "nonvisibile"
			  StrVisibilita = "non visibili"
			  SelectSQL = SelectSQL & cong & " (SchVisibile=" & strFalse & " OR SettoreVisibilita=0 OR SettoreVisibilita=3 OR CatVisibilita=0"
			  If CnfStoreCategorieLivMax=3 AND len(CategoriaCOD)=9 Then 
				  SelectSQL = SelectSQL & " AND (SubCatVisibilita=0 OR IsNull(SubCatVisibilita))"
			  End If
			  If SchDataVedi = True Then
				SelectSQL = SelectSQL & " OR SchDataFine<Curdate()"
			  End If
			  SelectSQL = SelectSQL & ")"
		  Case "visibile"
			  StrVisibilita = "visibili"
			  SelectSQL = SelectSQL & cong & " SchVisibile=" & strTrue & " AND SettoreVisibilita=1 AND CatVisibilita=1"
			  If CnfStoreCategorieLivMax=3 AND len(CategoriaCOD)=9 Then 
				  SelectSQL = SelectSQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
			  End If
			  If SchDataVedi = True Then
				SelectSQL = SelectSQL & " AND (SchDataFine>=Curdate() OR IsNull(SchDataFine))"
			  End If
		  Case "SlideFlash"
			  StrVisibilita = "Slide Flash"
			  SelectSQL = SelectSQL & cong & " SchSlideFlash="& strTrue 	
		  Case "feedrss", "FeedRSS"
			  StrVisibilita = "FeedRss"
			  SelectSQL = SelectSQL & cong & " SchFeedRss="& strTrue 	
		  Case "attachyes"
			  StrVisibilita = "Con allegati"
			  'HavingSQL = " HAVING Count(TblDocumentiRelaz.DocumentoID)>0"
			  SelectSQL = SelectSQL & cong & " SchAttachTot>0" 	
		  Case "attachno"
			  StrVisibilita = "Senza allegati"
			  'HavingSQL = " HAVING Count(TblDocumentiRelaz.DocumentoID)=0"
			  SelectSQL = SelectSQL & cong & " SchAttachTot=0" 
		  Case "daclassificare"
			  SelectSQL = SelectSQL & cong & " CatSchede.CategoriaID=0" 
		  Case "priceyes"
			  StrVisibilita = "Con prezzo attribuito"
			  SelectSQL = SelectSQL & cong & " ProdPrezzo>0" 	
		  Case "priceno"
			  StrVisibilita = "Senza prezzo attribuito"
			  SelectSQL = SelectSQL & cong & " ProdPrezzo=0" 
		  Case "sconto"
			  StrVisibilita = "Prezzo scontato (Promo)"
			  SelectSQL = SelectSQL & cong & " ProdSconto>0"
		  Case "offertetemp"	
			StrVisibilita = "Offerte temporizzate"
			SelectSQL = SelectSQL & cong & " SchDataInizio>'0000-00-00 00:00:00'"
		  Case "noinglese"
			  StrVisibilita = "Inglese da completare"
			  SelectSQL = SelectSQL & cong & " (SchDescr_en='' OR IsNull(SchDescr_en))" 	
	  End Select 
	  cong = " AND "
	  TitoloPagina = TitoloPagina & ": "& StrVisibilita
	  strLink = strLink & "&visibilita=" & visibilita
  End If
  
  If AnagraficaTipo<>"" Then
	  SelectSQL = SelectSQL  & cong & " anagrafica.TipoUtente<=" & AnagraficaTipo 
	  cong = " AND "
  End If
  If AnagraficaID<>"" Then
	  SelectSQL = SelectSQL  & cong & " CatSchede.AnagraficaID=" & AnagraficaID 
	  cong = " AND "
  End If
End If		'SchedaIDsel
'*** FILTRO - Fine

'**** JoinSQL
JoinSQL = "CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
If opzVarianti=True Then
	JoinSQL = " Varianti RIGHT JOIN (" & JoinSQL & ") ON Varianti.VariantiID = CatSchede.VariantiID"
End If
If opzMisure=True Then
	JoinSQL = " CatMisure RIGHT JOIN (" & JoinSQL & ") ON CatMisure.MisureID = CatSchede.MisureID"
End If
If CnfStoreCategorieParamOpz=True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexParametriOpz ON CatSchede.SchedaID = CatSchedexParametriOpz.SchedaID"
End If
'*** Categorie
If CnfStoreCategorieMulti = True Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
'If CnfStoreCategorieLivMax=3 Then 'Subcat attiva e CategoriaID non selezionata
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
'End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
If opzAllegati>0 Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN TblDocumentiRelaz ON CatSchede.SchedaID = TblDocumentiRelaz.SchedaID"
End If
If StoreOpzMappa=True Then 
	JoinSQL = "((" & JoinSQL & ") LEFT JOIN (((TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN MappaElenco ON MappaAree.MappaElencoID = MappaElenco.MappaElencoID) ON CatSchede.SchedaID = TblRelazioni.SchedaID) "
End If
JoinSQL = " FROM " & JoinSQL

'******* Conteggio schede
If BaseDatiSito = "MSAccess" Then
	SQL = "SELECT COUNT(" & CnfCategorieTbl & ".SchedaID) as conta"
	SQL = SQL & JoinSQL
	SQL = SQL & SelectSQL 
	SQL = SQL & " GROUP BY  " & CnfCategorieTbl & ".SchedaID" 
Else
	SQL = "SELECT COUNT(DISTINCT(" & CnfCategorieTbl & ".SchedaID)) as conta"
	SQL = SQL & JoinSQL
	SQL = SQL & SelectSQL 
End If
'Response.Write(SQl)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If BaseDatiSito = "MSAccess" Then
	conta  = clng(rs.RecordCount)
Else
	conta  = clng(rs("conta"))
End If
rs.close

If conta>0 Then
	''*** selezione schede
	SQL = "SELECT DISTINCTROW CatSchede.SchedaID, CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", Categoria.Categoria"& extDB &", CatSchede.VariantiID, CatSchede.Schvisibile, CatSchede.SchRiservato, CatSchede.AnagraficaID, CatSchede.SchPrezzo, SchSconto, TotRigheProdotti, SchClassSpecial, SchAttachTot, SchDAtaMod, SchDataIns, SchDataInizio, SchDataFine, SchKeywords" & LangAreaPred', count(TblDocumentiRelaz.DocumentoID) as TotAllegati
	If opzVarianti=True Then
		SQL = SQL & ", VarNome"& LangAreaPred
	End if
	SQL = SQL & ", Categoria.CatNome"& LangAreaPred &", Settore.SettoreNome"& LangAreaPred
	If CnfStoreCategorieLivMax=3 Then	
		SQL = SQL & ", SottoCategoria.SubCatNome"& LangAreaPred 
	End If
	'SQL = SQL & ", SchTxt1_"&LangAreaPred&", SchTxt2_"&LangAreaPred&", SchTxt3_"&LangAreaPred&", CatSchede.SchNum1 " 
	If StoreOpzMappa=True Then 
		SQL = SQL &", TblRelazioni.MappaCoordID, MappaCoord.CoordLat, MappaCoord.CoordLng, AreaNome_it, MappaNome_it" 
	End If
	SQL = SQL & ", CatSchede.SchEvid1, CatSchede.SchEvid2, CatSchede.SchEvid3, CatSchede.SchSlideFlash, CatSchede.SchFeedRss, Hit, HitMobile"
	SQL = SQL & JoinSQL
	SQL = SQL & SelectSQL 
	SQL = SQL & " GROUP BY CatSchede.SchedaID"
	SQL = SQL & OrdinaSQL
	If BaseDatiSito = "MySql" Then
		SQL = SQL & " LIMIT " & (StorePaging*(pg -1))& ", " & StorePaging
	End If
'	Response.Write SQL
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then 'attenzione! serve per i back da cancellazione multipla!!!
		If BaseDatiSito = "MSAccess" Then 
		  rs.PageSize = StorePaging      ' n&deg; items per ogni pagina
		  rs.AbsolutePage = pg    ' definisce la pagina corrente di visualizzazione dei record
		End If
		CategoriaNome = rs("CatNome" & LangAreaPred)
		SettoreNome = rs("SettoreNome" & LangAreaPred)
	End If
	If LatinAlfa = True Then SettoreNome = UCASE(SettoreNome)
	If bolCerca<>"1" AND CategoriaCOD<>"" AND Not IsNull(CategoriaCOD)Then
		TitoloPagina = SettoreNome & " " & CategoriaNome
	End If
End If


defaultTitle = CDSN & " "& etiPDC&": " & TitoloPagina
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= defaultTitle %></title>
<!-- #EndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- #BeginEditable "head" -->
<script>
<!--

function CancellazMultipla() {
   var form = document.FrmSelezionaSchede;
   form.action ="/easyStore/MultiSchedeCanc.asp";
   form.submit();
}

//-->
</script>
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" --> 
          <!--include virtual="/easyUsers/menu/breadcrumbs_inc.asp"--> 
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <div class="tab-content"> 
            <!--include virtual="/easyStore/inc/SchedeCerca_inc.asp"-->
            
            <%
	If conta = 0 Then 
        Response.Write("<p class=""margin-bottom-20 text-center"">Non vi sono prodotti in catalogo</p>")
		If PortaleID=0 Then
		
		  %>
		
		<div class="text-center">Attenzione: la tua iscrizione non è ancora completa!<br>
        Prima di inserire prodotti occorre completare i dati della tua azienda<br>
<br>

     
        <button type="button" onClick="goToURL('parent','/easyPortal/AccountAzienda.asp');return false" class="btn btn-lg btn-warning"><%= etiPortaleAzienda %></button></div>
		
		<%
		Else

		Response.Write("<div class=""text-center""><a href=""/easyPortal/CatalogoMod.asp"" class=""btn btn-lg btn-primary""><i class=""fa fa-lg fa-plus"" aria-hidden=""true""></i>&nbsp;Nuovo Prodotto</a></div")
		End If		'PortaleID=0
    Else
        Response.Write("<p class=""margin-bottom-20"">Prodotti in catalogo: " & conta & "</p>")
		%>
            <div class="row margin-bottom-20">
              <div class="col-sm-12">
                <% 
			'CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
			CreaPaginazione pg, conta, StorePaging, 6, strLink %>
              </div>
              <div class="col-sm-12 text-center"> <a href="/easyPortal/CatalogoMod.asp" class="btn btn-lg btn-primary"><i class="fa fa-lg fa-plus" aria-hidden="true"></i> &nbsp;Nuovo Prodotto</a> </div>
            </div>
            <!--//row-->
            <form method="post" name="FrmSelezionaSchede" id="FrmSelezionaSchede">
              <input name="Paramback" type="hidden" value="pg=<%= pg %><%= strLink %>" />
              <div class="table-responsive">
              <table width="100%" cellspacing="1" align="center" cellpadding="1" class="table table-bordered">
                <tr>
                  <td width="40" align="center" ><a href="#" data-toggle="tooltip" title="<strong>ATTENZIONE !!!</strong><br>Cancellazione multipla" onClick="javascript:CancellazMultipla();"><i class="fa fa-trash-o fa-2x rosso"></i></a></td>
                  <% If icoAdmin =True Then %>
                  <th width="120" align="center"><%= etiIcona %></th>
                  <% End If %>
                  <th width="30" class="text-right hidden-xs" nowrap="nowrap"><%= FncIcoOrdina("CatSchede.SchedaID","ID", "n") %></th>
                  <% If SchCodVedi = True Then %>
                  <th nowrap="nowrap"><%= FncIcoOrdina("CatSchede.SchCod",lcodice, "t") %></th>
                  <% End If %>
                  <% If opzVarianti=True Then %>
                  <th width="100" nowrap="nowrap"><%= FncIcoOrdina("VarNome"&LangArea,EtiVarianti, "t") %></th>
                  <% End If %>
                  <th nowrap="nowrap" class="td-xs-30"><%= FncIcoOrdina("SchNome"&LangArea,"Nome prodotto",  "t") %></th>
                  <% If SchDataVedi = True Then %>
                  <th class="text-left"><a href="/easyStore/MultiSchedeOffertaTempo.asp"><%= etiOfferteATempo %></a></th>
                  <% End If %>
                  <% If StoreOpzMappa=True Then %>
                  <th nowrap="nowrap" class="text-left"><%= FncIcoOrdina("MappaNome"&LangArea,"Zona",  "t") %></th>
                  <% End If %>
                  <% If TipoUtente=999 Then %>
                  <th width="60" class="text-center hidden-xs"><%= etiUltimoAggiornamento %></th>
                  <% End If %>
                  <th width="60" class="text-center hidden-xs"><%= FncIcoOrdina("hit","Visite", "n") %></th>
                  <% If SchMultiProd=True Then %>
                  <th width="20" class="text-center hidden-xs"> <a title="Righe dettaglio/prezzi presenti nella scheda" data-toggle="tooltip" data-placement="top"><i class="fa fa-list fa-lg grigioscuro"></i></a> </th>
                  <% End If %>
                  <th colspan="4" class="text-center"><%= EtiAzioni %></th>
                </tr>
                <%
'Visualizza elenco
'SELECT CASE cnfIcoStore
'  CASE "IcoSquare", "IcoRect", "IcoThumb"
'  percIco = eSImgPerc & replace(cnfIcoStore,"Ico","") & "/"
'  CASE Else
'  percIco = eSIcoPerc
'End SELECT
percIco = eSImgPerc & "thumb/"
WHILE NOT rs.EOF AND rowCount < StorePaging
	rowCount = rowCount + 1
	SchedaID = rs("SchedaID")
	CategoriaCOD = rs("Categoria"& extDB)
	NomeCategoriaFull = rs("SettoreNome" & LangAreaPred ) & " - " & rs("CatNome" & LangAreaPred )
	If CnfStoreCategorieLivMax=3 Then	
		If rs("SubCatNome"& LangAreaPred)<>"" Then NomeCategoriaFull = NomeCategoriaFull & " - " & rs("SubCatNome"& LangAreaPred)
	End If
	SchNome = rs("SchNome" & LangAreaPred)
	'If rs("SchCod")<>"" Then
	'	SchNome = rs("SchCod") & " " & SchNome
    'End If 
	If StoreOpzMappa=True Then 
		MappaCoordID = rs("MappaCoordID")
		CoordLat = rs("CoordLat")
		CoordLng = rs("CoordLng")
		If CoordLat<>"" AND CoordLng<>"" AND MappaCoordID<>""  Then 
			PuntoCoordinate="True"
		Else
			PuntoCoordinate=""
		End If
    End If
	SchIco = percIco & rs("SchFotoM")
	If bolEsisteImg(SchIco)=false Then
		SchIco = "/easyAdmin/images/spacer.gif"
	End If
	SchPrezzo = rs("SchPrezzo")
	SchSconto = rs("SchSconto")
	If SchPrezzo<>"" AND (SchSconto)>0 Then SchPrezzoScontato = formatNumber((((100-SchSconto)*SchPrezzo)/100),2,-2,0,-1)
	SchClassSpecial = rs("SchClassSpecial")
	'strLinkVisibilita = ParamPagina(strlink,"visibilita")
	strLinkVisibilita = replace(strlink,"visibilita=","visibilitasel=")
	If strLinkVisibilita<>"" Then
		strLinkVisibilita = replace(strLinkVisibilita,"?","&")
	End If
	If left(CategoriaCOD,3)=opzModelliCategoriaCOD OR opzModelliCategoriaCOD=0 Then	'categoria dei Ricambi/Accessori
		strDisabled = ""
	Else
		strDisabled = " disabled"
	End If
'	If (rowCount MOD 2)<> 0 Then
'		bg = "bg2"
'	Else
'		bg = "bg1"
'	End If
	bg = ""
	If SchedaID=SchedaIDsel OR SchedaID=Request("SchedaID") Then bg = "class=""bg-success"""
	If opzStoreCommenti = True Then TotaleCommenti = ContaCommentixID(SchedaID)
	PageHit = rs("Hit")
	PageHitMobile = rs("HitMobile")
	%>
                <tr <%= bg %>>
                  <td class="td-rosso text-center"><% If Cint(TipoUtente)>=90 OR clng(IDutente) = rs("AnagraficaID") Then %>
                    <input type="checkbox" name="CBCancellaz" value="<%=SchedaID%>" title="Cancella Scheda" />
                    <% Else %>
                    &nbsp;
                    <% End If %></td>
                  <% If icoAdmin =True Then %>
                  <td class="text-center" ><a href="/easyStore/SchedeVedi.asp?VediAdmin=1&amp;SchedaID=<%=SchedaID%>" target="_blank"><img src="<%= SchIco %>" alt="<%= SchNome%>" title="<%= SchNome%>" class="img-responsive" /></a></td>
                  <% End If 'icoAdmin =True%>
                  <td class="text-right hidden-xs" id="scheda<%= SchedaID %>"><%= SchedaID %>&nbsp;</td>
                  <% If SchCodVedi = True Then %>
                  <td class="text-left"><%= rs("SchCod") %></td>
                  <% End If %>
                  <% If opzVarianti=True Then %>
                  <td ><% If rs("VarNome" & LangAreaPred)>"0" Then %>
                    <%= rs("VarNome" & LangAreaPred) %>
                    <% End If %></td>
                  <% End If %>
                  <td class="td-xs-30"><a href="/easyStore/SchedeVedi.asp?VediAdmin=1&amp;SchedaID=<%= SchedaID %>" target="_blank"> <strong><%= SchNome %></strong> </a>
                    <% If CategoriaCOD="" OR CnfStoreCategorieMulti=True Then %>
                    <br />
                    <em><%= NomeCategoriaFull %></em>
                    <% End If %>
                    <% If SchPrezzo>0 Then %>
                    <br />
                    <% If rs("TotRigheProdotti")>1 Then Response.write("a partire da ") %>
                    <% If SchClassSpecial=bolTrue Then %>
                    <div title="Sono presenti prodotti con <%= etiClassSpecial %>" data-toggle="tooltip" class="pull-right"><i class="fa fa-truck fa-lg rosso"></i></div>
                    <% 'Else %>
                    
                    <!--<div title="Spedizione standard" data-toggle="tooltip" class="pull-right"><i class="fa fa-truck fa-lg grigio"></i></div>-->
                    
                    <% End If %>
                    <% If SchSconto>0 Then %>
                    <strong><%= Euro(SchPrezzoScontato) %> &#8364;</strong> (<%= Euro(SchPrezzo) %> &#8364; - sconto <%= SchSconto %>%)
                    <% Else %>
                    <%= Euro(SchPrezzo) %> &#8364;
                    <% End If 'SchSconto>0 %>
                    <% End If 'SchPrezzo%></td>
                  <% If SchDataVedi = True Then %>
                  <td nowrap="nowrap" class="text-left"><% If rs("SchDataInizio")<>"" Then %>
                    <em>dal <%= rs("SchDataInizio") %>&nbsp;al <%= rs("SchDataFine") %></em>
                    <% End If %></td>
                  <% End If 'SchDataVedi %>
                  <% If TipoUtente=999 Then %>
                  <td class="text-center hidden-xs"><%= rs("SchDataMod") %></td>
                  <% End If %>
                  <td nowrap="nowrap" class="text-center hidden-xs"><span title="Desktop: <%= PageHit %>, Mobile: <%=PageHitMobile  %>" data-toggle="tooltip" class="badge"><%= PageHit + PageHitMobile %></span></td>
                  <% If SchMultiProd=True Then %>
                  <td class="text-center hidden-xs"><span title="prezzi inseriti" data-toggle="tooltip" class="label label-info"><%= rs("TotRigheProdotti") %></span></td>
                  <% End If %>
                  <td width="30" class="text-center"><a href="/easyPortal/CatalogoMod.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-toggle="tooltip" title="<%= etiModifica %>"><i class="fa fa-pencil fa-lg grigioscuro"></i></a></td>
                  <% If SchMultiProd=True Then %>
                  <td width="30" class="text-center" ><a href="/easyPortal/CatalogoDettagli.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-toggle="tooltip" title="Dettagli e Prezzi"><i class="fa fa-list fa-lg grigioscuro"></i> </a></td>
                  <% End If %>
                  <td width="30" align="center"><a href="<%= linkFoto %><%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-toggle="tooltip" title="<%= etiGallery %>">
                    <% 'If StoreFotoMax>0 Then %>
                    <i class="fa fa-camera-retro fa-lg grigioscuro"></i>
                    <% 'Else %>
                    <!-- <i class="fa fa-camera-retro fa-lg grigio"></i>-->
                    <% 'End If %>
                    </a></td>
                  <% If opzStoreCommenti = True Then %>
                  <td width="30" align="center"  ><% If TotaleCommenti=-1 Then %>
                    <i class="fa fa-comments-o fa-lg grigio"></i>
                    <% Else %>
                    <a href="/easyUsers/commenti/CommentiElencoRedaz.asp?SchedaID=<%= SchedaID %>&amp;ModuloID=<%= ModuloID %>" data-toggle="tooltip" title="<%= etiCommenti %>"><i class="fa fa-comments-o fa-lg grigio"></i></a>
                    <% End If %></td>
                  <% End If 'opzStoreCommenti %>
                  <td width="30"><% If rs("SchVisibile")=bolTrue Then %>
                    <a href="/easyStore/SchedeVisibilita.asp?campo=visibile&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%=strlink%>" title="<%= etiVisibileON %>" data-toggle="tooltip"><i class="fa fa-eye fa-lg grigioscuro"></i></a>
                    <% Else  %>
                    <a href="/easyStore/SchedeVisibilita.asp?campo=visibile&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%=strlink%>" title="<%= etiVisibileOFF %>" data-toggle="tooltip"><i class="fa fa-eye-slash fa-lg grigio"></i></a>
                    <% End If %></td>
                </tr>
                <% rs.MoveNext
WEND %>
              </table></div>
              <!--//table-responsive-->
            </form>
            <% End If 'conta>0
'rs.Close
Set rs = Nothing

'CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
CreaPaginazione pg, conta, StorePaging, 6, strLink 
%>
          </div>
          <!-- content --> 
          
          <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menudx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" --><!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<% ConnectionChiudi() %>