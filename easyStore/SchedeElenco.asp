<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcLiv2= etiElenco & " " & etiSchede
TitoloPagina = etiElenco & " " & etiSchede

Const icoAdmin = True 
Const AdminPaging = 50

Dim SchedaID, SchedaIDSel
Dim PortaleID, POAzienda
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
Dim strLinkVisibilita, strLinkVedi
Dim strDisabled
Dim Tabsel
Dim TotaleCommenti
Dim FotoTot, AllegatiTot, MediaTot
Dim PageHit, PageHitMobile
Dim SchedaParent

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

'*** CONTA COLONNE
ColR1 = 2 		'Scheda + foto 
If SchMultiProd=True Then ColR1 = ColR1+1 
If opzTabCustom=True Then ColR1 = ColR1+1 

If opzAllegati>0 Then ColR1 = ColR1+1 
If StoreOpzMappa=True Then ColR1 = ColR1+1 
If opzStoreCommenti=True Then ColR1 = ColR1+1 
If opzElencoSchedeMail=True Then ColR1 = ColR1+1 
ColR2 = 2 'visibile + SEO
If opzElencoSchedeMail=True OR cnfStoreTipo=1 Then ColR2 = ColR2+1 
If eSUtenteSchedeRis > 0 Then ColR2 = ColR2+1 	'Da verificare il funzionamento
If Evid1Max>0 Then ColR2 = ColR2+1 
If Evid2Max>0 Then ColR2 = ColR2+1 
If Evid3Max>0 Then ColR2 = ColR2+1 
If cnfStoreSlideMax>0 Then ColR2 = ColR2+1 
If cnfStoreFeedRss=True Then ColR2 = ColR2+1 

cong = " WHERE " 
SelectSQL = ""
HavingSQL = ""
strLink = "&VediAdmin=1"
linkFoto = "foto/FotoMod.asp?ID="

CategoriaCOD = Trim(Request("CategoriaCOD"))
SchedaIDSel = FixNumInt(Request("SchedaIDsel"),0)
SchCod = Trim(Request("SchCod"))
SchNome = FixTesto(Request("SchNome"))
AnagraficaID = Trim(Request("AnagraficaID"))
AnagraficaTipo = Trim(Request("AnagraficaTipo"))
VariantiID = FixNumInt(Request("VariantiID"),0)
MisureID = FixNumInt(Request("MisureID"),0)
ZonaCodsel = Request("ZonaCod")
visibilita = lcase(Request("visibilita"))
ordina = Request("o")
pg = FixNumInt(Request( "pg" ),1)
bolCerca = Request("bolCerca")
SchedaParent = FixNumInt(Request( "SchedaParent" ),0)

If BolCerca="1" Then
	strLink = strLink & "&bolCerca=1"
	TitoloPagina = lCerca
End If

If SchedaIDSel<>0 AND BolCerca="1" Then strLink = strLink & "&SchedaIDSel="& SchedaIDSel

If request("reset")="1" Then CategoriaCOD = "0"
If (CategoriaCOD = "" OR IsNull(CategoriaCOD)) AND bolCerca<>"1" Then 'il cookie non deve interferire con la ricerca
	CategoriaCOD = Request.Cookies("store")("CategoriaCOD")
End If

If ZonaCodSel<>"" AND len(ZonaCodSel)=8 Then
	MappaElencoID = FixNumInt(Left(ZonaCodSel,4),0)
	MappaAreaID = FixNumInt(right(ZonaCodSel,4),0)
Else
	MappaElencoID = FixNumInt(Request("MappaElencoID"),0)
	MappaAreaID = FixNumInt(Request("MappaAreaID"),0)
End If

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
	'OrdinaSQL = " ORDER BY CatSchede.SchedaID DESC"
	OrdinaSQL = " ORDER BY " & CnfCategorieTbl & ".SchList, CatSchede.SchCod, CatSchede.SchNome" & LangAreaPred
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'''**** CATEGORIA PREDEFINITA - non serve durante la ricerca
'Response.Write("//" & CategoriaCOD & "//" & bolCerca)
If (CategoriaCOD="" OR ISNULL(CategoriaCOD)) AND bolCerca<>"1" Then
	SQL = "SELECT (Categoria.CategoriaCOD) AS CatPredefinita, SottoCategoria.SubcatCOD"
	SQL = SQL & " FROM ((CatSchede LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " GROUP BY (Categoria.CategoriaCOD), SottoCategoria.SubcatCOD, Settore.SettoreList, Categoria.CatList"
	SQL = SQL & " ORDER BY Settore.SettoreList, Categoria.CatList LIMIT 1"
'	Response.Write(SQL)
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If Not rs.EOF Then
		CategoriaCOD = rs("SubcatCOD")
		If CategoriaCOD="0" OR CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD=rs("CatPredefinita")
	End If
	rs.close
End If
If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then Response.Cookies("store")("CategoriaCOD") = CategoriaCOD
 
'*** FILTRO
If SchedaIDSel<>0 AND bolCerca="1" Then	'attivo solo per la ricerca (altrimenti escludo tutti gli altri risultatiI
	SelectSQL = SelectSQL & cong & "CatSchede.SchedaID=" & SchedaIDSel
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
	  SelectSQL = SelectSQL & cong &" (CatSchede.SchCod LIKE '%" & SchCod & "%' OR CatProdotti.ProdCod LIKE '" & SchCod & "%')"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " Cod " & SchCod
	  strLink = strLink & "&SchCod=" & SchCod
  End If
  
  If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then
	  If len(CategoriaCOD)=9 Then 
		  SelectSQL = SelectSQL  & cong & " SottoCategoria.SubCatCOD='"& CategoriaCOD &"'"
	  Else
		  SelectSQL = SelectSQL  & cong & " Categoria.CategoriaCOD='"& CategoriaCOD &"'"
		  SelectSQL = SelectSQL  & " AND (SottoCategoria.SubCatCOD='0' OR SottoCategoria.SubCatCOD='' OR IsNull(SottoCategoria.SubCatCOD)) "
	  End If
	  cong = " AND "
	  If bolCerca = "1" Then TitoloPagina = TitoloPagina & " " & EtiCategorie
	  strLink = strLink & "&CategoriaCOD=" & CategoriaCOD
  End If
  If SchedaParent=1 Then
  	SelectSQL = SelectSQL & cong & " CatSchede.SchedaIDParent=0"
	cong = " AND "
	strLink = strLink & "&SchedaParent=" & SchedaParent
  End If
  If SchedaParent=2 Then
  	SelectSQL = SelectSQL & cong & " CatSchede.SchedaIDParent>0"
	cong = " AND "
	strLink = strLink & "&SchedaParent=" & SchedaParent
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
	  If bolCerca = "1" Then TitoloPagina = TitoloPagina & " " & etiMisure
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
		  Case "giacenza0"
		  	StrVisibilita = "Giacenza = 0"
			SelectSQL = SelectSQL & cong & " ProdGiacenza=0"
		  Case "sottoscorta"
		  	StrVisibilita = "Sottoscorta (<5)"
			SelectSQL = SelectSQL & cong & " ProdGiacenza<5 AND ProdGiacenza>0 "
		  Case "SlideFlash"
			  StrVisibilita = "Slide Flash"
			  SelectSQL = SelectSQL & cong & " SchSlide='1'"
		  Case "feedrss", "FeedRSS"
			  StrVisibilita = "FeedRss"
			  SelectSQL = SelectSQL & cong & " SchFeedRss='1'"
		  Case "attachyes"
			  StrVisibilita = "Con allegati"
			  'HavingSQL = " HAVING Count(TblDocumentiRelaz.DocumentoID)>0"
			  SelectSQL = SelectSQL & cong & " SchAllegatiTot>0" 	
		  Case "attachno"
			  StrVisibilita = "Senza allegati"
			  'HavingSQL = " HAVING Count(TblDocumentiRelaz.DocumentoID)=0"
			  SelectSQL = SelectSQL & cong & " SchAllegatiTot=0" 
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
		  Case "detailsno"
		  	  StrVisibilita = "Senza righe di dettaglio"
			  SelectSQL = SelectSQL & cong & " IsNull(ProdottoID)" 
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
'JoinSQL = "CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID"
JoinSQL = "(CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID LEFT JOIN portale ON CatSchede.PortaleID = portale.PortaleID)"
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
SQL = "SELECT COUNT(DISTINCT(CatSchede.SchedaID)) as conta"
SQL = SQL & JoinSQL
SQL = SQL & SelectSQL 
'Response.Write(SQl)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta  = clng(rs("conta"))
rs.close

If conta>0 Then
	''*** selezione schede
	SQL = "SELECT DISTINCTROW(CatSchede.SchedaID), CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", Categoria.CategoriaCOD, CatSchede.VariantiID, CatSchede.Schvisibile, CatSchede.SchRiservato, CatSchede.AnagraficaID, CatSchede.SchPrezzo, SchSconto, SchRigheTot , SchClassSpecial, SchFotoTot, SchAllegatiTot, SchMediaTot, SchDataMod, SchDataIns, SchDataInizio, SchDataFine, POAzienda, SchKeywords" & LangAreaPred', count(TblDocumentiRelaz.DocumentoID) as TotAllegati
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
	SQL = SQL & ", CatSchede.SchEvid1, CatSchede.SchEvid2, CatSchede.SchEvid3, CatSchede.SchSlide, CatSchede.SchFeedRss, Hit, HitMobile"
	SQL = SQL & JoinSQL
	SQL = SQL & SelectSQL 
	SQL = SQL & " GROUP BY CatSchede.SchedaID"
	SQL = SQL & OrdinaSQL
	SQL = SQL & " LIMIT " & (AdminPaging*(pg -1))& ", " & AdminPaging

	'Response.Write SQL
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then 'attenzione! serve per i back da cancellazione multipla!!!
		CategoriaNome = rs("CatNome" & LangAreaPred)
		SettoreNome = rs("SettoreNome" & LangAreaPred)
	End If
	If LatinAlfa = True Then SettoreNome = UCASE(SettoreNome)
	If bolCerca<>"1" AND CategoriaCOD<>"" AND Not IsNull(CategoriaCOD)Then
		TitoloPagina = SettoreNome & " " & CategoriaNome
	End If
End If


pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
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
<!--
function CambiaCategoria() {
   var form = document.FrmSelezionaSchede;
   var success = true;
   form.action ="/easyStore/MultiSchedeCategoria.asp";
   form.submit();
}
function CancellazMultipla() {
   var form = document.FrmSelezionaSchede;
   form.action ="/easyStore/MultiSchedeCanc.asp";
   form.submit();
}
function AttribuisciModello() {
   var form = document.FrmSelezionaSchede;
   form.action ="/easyStore/modello/ModelloScegli01.asp";
   form.submit();
}

function RaggruppaSchede() {
   var form = document.FrmSelezionaSchede;
   <% If opzUnisciSchede Then %>
   form.action ="/easyStore/MultiSchedeUnisci.asp";
   <% Else %>
   form.action = "/easyStore/MultiSchedeRaggruppa.asp";
   <% End If %>
   form.submit();
}

function AttribuisciVarianti() {
   var form = document.FrmSelezionaSchede;
   form.action ="/easyStore/MultiSchedeVar.asp";
   form.submit();   
}
function SelezionaOfferte() {
   var form = document.FrmSelezionaSchede;
   form.action ="/easyStore/MultiSchedeOffertaTempo.asp";
   form.submit();   
}
//-->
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
      <div class="tab-content"> 
        <!--#include virtual="/easyStore/inc/SchedeCerca_inc.asp"-->
        
        <%
	If conta = 0 Then 
        Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i>&nbsp;&nbsp;" & MsgNoRecords& "</p>")
    Else
      Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i>&nbsp;&nbsp;" & MsgNRecords & conta & "</p>")
		%>
        <div class="row mb-3">
          <div class="col-md-6">
            <% 
            'CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
            CreaPaginazione pg, conta, AdminPaging, 6, strLink 
            %>
          </div>
          <div class="col-md-6 text-right"><span class="hidden-xs">
            <% If ListinoMostra=True Then %>
            <button class="btn btn-secondary" onClick="goToURL('parent','/easyStore/ListinoStampa.asp?pg=<%= pg %><%= strLink %>');return false"><span class="bi bi-printer"></span>&nbsp; <%= EtiStampa %>&nbsp;<%= EtiListino %></button>
            <% If SchMultiProd=True Then %>
            &nbsp; &nbsp;
            <button class="btn btn-secondary" onClick="goToURL('parent','/easyStore/ListinoAggiorna.asp?pg=<%= pg %><%= strLink %>');return false"><span class="bi bi-pen"></span>&nbsp; <%= etiGestione %>&nbsp;<%= EtiListino %></button>
            <% End If ''SchMultiProd%>
            <% End If 'listino %>
            &nbsp; &nbsp;</span>
            <button type="button" class="btn btn-warning" onClick="goToURL('parent','/easyStore/SchedeSorting.asp?CategoriaCOD=<%= CategoriaCOD %>');return false"> <i class="bi bi-sort-down" aria-hidden="true"></i> &nbsp;<%= EtiOrdinamento %>&nbsp;<%= etiSchede %></button>
          </div>
        </div>
        <!--row-->
        <% If RilevaMobile() = True Then %>
        <!--#include virtual="/easyStore/SchedeElenco_Mobile_inc.asp"-->
        <% Else %>
        <form method="post" name="FrmSelezionaSchede" id="FrmSelezionaSchede">
          <input name="Paramback" type="hidden" value="pg=<%= pg %><%= strLink %>" />
          <div class="table-responsive">
            <table width="100%" cellspacing="1" cellpadding="1" class="table table-bordered table-hover">
              <tr>
                <td width="40" class="text-center" ><a class="btn btn-danger text-white" href="#" data-bs-toggle="tooltip" title="<strong>ATTENZIONE !!!</strong><br>Cancellazione multipla" onClick="javascript:CancellazMultipla();"><i class="bi bi-trash"></i></a></td>
                <% If SchMultiProd = True AND (opzRaggruppaSchede = True OR opzUnisciSchede=True) Then %>
                <td width="40" class="text-center" ><a title="<%= etiRaggruppa %>&nbsp;<%= etiSchede %>" data-bs-toggle="tooltip" data-placement="top" onClick="javascript:RaggruppaSchede();"><i class="bi bi-stars"></i></a></td>
                <% End If %>
                <td width="40" class="text-center"><a class="btn btn-warning link-dark" title="<%= etiModifica %>&nbsp;<%= etiCategoria %>" data-bs-toggle="tooltip" data-placement="top" onClick="javascript:CambiaCategoria();"><i class="bi bi-diagram-3"></i> </a></td>
                <% If opzVarianti=True Then %>
                <td width="40" class="text-center" ><a class="btn btn-primary text-white" title="<%= etiModifica %>&nbsp;<%= etiVarianti %>/Filtri" data-bs-toggle="tooltip" data-placement="top" onClick="javascript:AttribuisciVarianti();"><i class="bi bi-tag"></i> </a></td>
                <% End If %>
                <% 
				If opzModelli =True Then 
				 %>
                <td width="40" class="text-center" ><a class="btn btn-primary text-white" title="<%= etiModifica %>&nbsp;<%= etiModelli %>" data-bs-toggle="tooltip" data-placement="top" onClick="javascript:AttribuisciModello();"><i class="bi bi-check-square"></i> </a></td>
                <% End If %>
                <% If SchDataVedi = True Then %>
                <td width="40" class="text-center" ><a title="<%= etiModifica %>&nbsp;<%= etiOfferteATempo %>" data-bs-toggle="tooltip" data-placement="top" onClick="javascript:SelezionaOfferte();"><i class="bi bi-clock"></i> </a></td>
                <% End If %>
                <% If icoAdmin =True Then  %>
                <th width="100" class="text-center"><a class="btn btn-primary text-white" href="/easyStore/batch/CreaIcoSchede.asp?FotoGruppo=1<%=strLink%>" title="<%= etiRicrea %>&nbsp;<%= etiIcone %>" data-bs-toggle="tooltip" data-placement="top"><i class="bi bi-repeat"></i> <%= etiIcone %> </a></th>
                <% End If %>
                <th width="50" nowrap="nowrap"><%= FncIcoOrdina("CatSchede.SchedaID","ID", "n") %></th>
                <% If ModPortale=True AND cnfPortalStoreMax>0 Then %>
                <th><%= etiPortaleAzienda %></th>
                <% End If %>
                <% If SchCodVedi = True Then %>
                <th nowrap="nowrap"><%= FncIcoOrdina("CatSchede.SchCod",etiCodice, "t") %></th>
                <% End If %>
                <% If opzVarianti=True Then %>
                <th width="100" nowrap="nowrap"><%= FncIcoOrdina("VarNome"&LangArea,EtiVarianti, "t") %></th>
                <% End If %>
                <th><%= FncIcoOrdina("SchNome"&LangArea,"Nome scheda",  "t") %></th>
                <th class="text-left"><%= etiSEO1 %></th>
                <% If SchDataVedi = True Then %>
                <th class="text-left"><a href="/easyStore/MultiSchedeOffertaTempo.asp"><%= etiOfferteATempo %></a></th>
                <% End If %>
                <% If StoreOpzMappa=True Then %>
                <th nowrap="nowrap" class="text-left"><%= FncIcoOrdina("MappaNome"&LangArea,"Zona",  "t") %></th>
                <% End If %>
                <th width="60" class="text-center"><%= FncIcoOrdina("SchDataMod",etiUltimoAggiornamento, "t") %></th>
                <th width="60" class="text-center"><%= FncIcoOrdina("hit","Visite", "n") %></th>
                <% If SchMultiProd=True Then %>
                <th width="20" class="text-center"> <a title="<%= etiSchedaRighe %> nella scheda" data-bs-toggle="tooltip" data-placement="top"><i class="bi bi-ui-checks"></i></a> </th>
                <% End If %>
                <th colspan="<%= ColR1+ ABS(ColR2-ColR1) %>" class="text-center"><%= EtiAzioni %></th>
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
WHILE NOT rs.EOF AND rowCount < AdminPaging
	rowCount = rowCount + 1
	SchedaID = rs("SchedaID")
	CategoriaCOD = rs("CategoriaCOD")
	NomeCategoriaFull = rs("SettoreNome" & LangAreaPred ) 
  If rs("CatNome" & LangAreaPred )<>rs("SettoreNome" & LangAreaPred ) Then NomeCategoriaFull = NomeCategoriaFull & " - " & rs("CatNome" & LangAreaPred )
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
  If bolEsisteImg(SchIco)=false Then SchIco = replace(SchIco,"/thumb/","/square/")
	If bolEsisteImg(SchIco)=false Then
		SchIco = "/easyAdmin/common/images/spacer.gif"
	End If
	SchPrezzo = FixDecimal4Calc(rs("SchPrezzo"),2)
	SchSconto = FixDecimal4Calc(rs("SchSconto"),2)
	If SchPrezzo>0 AND SchSconto>0 Then SchPrezzoScontato = CalcolaScontato(SchPrezzo, SchSconto)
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
	If SchedaID=SchedaIDsel OR SchedaID=Request("SchedaID") Then bg = "class=""bg-success text-dark bg-opacity-10"""
	If opzStoreCommenti = True Then TotaleCommenti = cdbl(ContaCommentixID(SchedaID,2))
	PageHit = rs("Hit")
	PageHitMobile = rs("HitMobile")
	
	FotoTot = FixNumInt(rs("SchFotoTot"),0)
	AllegatiTot = FixNumInt(rs("SchAllegatiTot"),0)
	MediaTot = FixNumInt(rs("SchMediaTot"),0)

	%>
              <tr <%= bg %>>
                <td rowspan="2" class="bg-danger text-center"><% If Cint(TipoUtente)>=90 OR clng(IDutente) = rs("AnagraficaID") Then %>
                  <input type="checkbox" name="CBCancellaz" value="<%=SchedaID%>" title="Cancella Scheda" />
                  <% Else %>
                  &nbsp;
                  <% End If %></td>
                <% If SchMultiProd = True AND (opzRaggruppaSchede = True OR opzUnisciSchede=True) Then %>
                <td rowspan="2" class="text-center" ><input type="checkbox" name="CBGroup" value="<%=SchedaID%>" title="Raggruppa Schede" /></td>
                <% End If %>
                <td rowspan="2" class="bg-warning text-dark bg-opacity-25 text-center"><input type="checkbox" name="CBCategoria" value="<%=SchedaID%>" title="<%= etiCategoria %>" /></td>
                <% If opzVarianti=True  Then %>
                <td rowspan="2" class="text-center"><input name="CBVarianti" type="checkbox"  title="Modifica multipla <%= etiVarianti %>" value="<%=SchedaID%>" /></td>
                <% End If %>
                <% If opzmodelli=True  Then %>
                <td rowspan="2" class="text-center"><input name="CBModello" type="checkbox" <%= strDisabled %> title="<%= etiModelli %>" value="<%=SchedaID%>" /></td>
                <% End If %>
                <% If SchDataVedi = True Then %>
                <td rowspan="2" class="text-center"><input name="CBOffer" type="checkbox" <%= strDisabled %> title="<%= etiOfferteATempo %>" value="<%=SchedaID%>" /></td>
                <% End If %>
                <% If icoAdmin =True Then %>
                <td rowspan="2" class="text-center" ><a data-lightbox="gallery" data-title="<%= SchNome%>" href="<%= replace(SchIco,"thumb","min") %>" target="_blank"><img src="<%= SchIco %>" alt="<%= SchNome%>" title="<%= SchNome%>" class="img-fluid" /></a></td>
                <% End If 'icoAdmin =True%>
                <td rowspan="2" class="text-right" id="scheda<%= SchedaID %>"><%= SchedaID %>&nbsp;</td>
                <% If ModPortale=True AND cnfPortalStoreMax>0 Then %>
                <td rowspan="2" class="text-left"><%= rs("POAzienda") %></td>
                <% End If %>
                <% If SchCodVedi = True Then %>
                <td rowspan="2" class="text-left"><%= rs("SchCod") %></td>
                <% End If %>
                <% If opzVarianti=True Then %>
                <td rowspan="2"><% If rs("VarNome" & LangAreaPred)>"0" Then %>
                  <%= rs("VarNome" & LangAreaPred) %>
                  <% End If %></td>
                <% End If %>
                <td rowspan="2"><a href="/easyStore/SchedeVedi.asp?VediAdmin=1&amp;SchedaID=<%= SchedaID %>" target="_blank"> <strong><%= SchNome %></strong> </a>
                  <% If bolCerca="1" OR request("CategoriaCOD")="" OR CnfStoreCategorieMulti=True Then %>
                  <br />
                  <em><%= NomeCategoriaFull %></em>
                  <% End If %>
                  <% If SchPrezzo>0 Then %>
                  <br />
                  <% If rs("SchRigheTot")>1 Then Response.write("a partire da ") %>
                  <% If SchClassSpecial="1"Then %>
                  <div title="Sono presenti prodotti con <%= etiSpedizioneSpeciale %>" data-bs-toggle="tooltip" class="float-end"><i class="bi bi-lg bi-truck  rosso"></i></div>
                  <% 'Else %>
                  
                  <!--<div title="Spedizione standard" data-bs-toggle="tooltip" class="float-end"><i class="bi bi-lg bi-truck  text-light"></i></div>-->
                  
                  <% End If %>
                  <% If SchSconto>0 Then %>
                  <strong><%= Euro(SchPrezzoScontato) %> <%= ZonaCurrSymbol %></strong> (<%= Euro(SchPrezzo) %> &nbsp;<%= ZonaCurrSymbol %> - &nbsp;<%= etiSconto %> &nbsp;<%= SchSconto %>%)
                  <% Else %>
                  <%= Euro(SchPrezzo) %> &nbsp;<%= ZonaCurrSymbol %>
                  <% End If 'SchSconto>0 %>
                  <% End If 'SchPrezzo%></td>
                <td rowspan="2" class="text-left piccolo text-danger" style="word-wrap: break-word;"><%= rs("SchKeywords"&LangAreaPred) %></td>
                <% If SchDataVedi = True Then %>
                <td rowspan="2" nowrap="nowrap" class="text-left"><% If rs("SchDataInizio")<>"" Then %>
                  <em>dal <%= rs("SchDataInizio") %>&nbsp;al <%= rs("SchDataFine") %></em>
                  <% End If %></td>
                <% End If 'SchDataVedi %>
                <% If StoreOpzMappa=True Then %>
                <td rowspan="2" nowrap="nowrap" class="text-left"><strong><%= rs("MappaNome_it") %></strong>
                  <% If rs("AreaNome_it")<>rs("MappaNome_it") Then %>
                  &nbsp;<%= rs("AreaNome_it") %>
                  <% End If %></td>
                <% End If %>
                <td rowspan="2" class="text-center"><%= rs("SchDataMod") %></td>
                <td rowspan="2" nowrap="nowrap" class="text-center"><span title="Desktop" data-bs-toggle="tooltip"  class="badge rounded-pill text-bg-success"><%= PageHit %></span>&nbsp;&nbsp;<span title="Mobile" data-bs-toggle="tooltip"  class="badge rounded-pill text-bg-success"><%= PageHitMobile %></span></td>
                <% If SchMultiProd=True Then %>
                <td rowspan="2" class="text-center"><span title="<%= etiSchedaRighe %>" data-bs-toggle="tooltip" class="label label-info"><%= rs("SchRigheTot") %></span></td>
                <% End If %>
                <td width="50" class="text-center"><a class="badge-cont link-dark" href="/easyStore/SchedeMod.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiModifica %>"><i class="bi bi-lg bi-pen  link-dark"></i></a></td>
                <% If SchMultiProd=True Then %>
                <td width="50" class="text-center" ><a class="badge-cont link-dark" href="/easyStore/ProdMod.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiSchedaRighe %>"><i class="bi bi-lg bi-ui-checks"></i></i> </a></td>
                <% End If %>
                <% If opzTabCustom=True Then %>
                <td width="50" class="text-center"  ><a class="badge-cont link-dark" href="custom/CstMod.asp?SchedaID=<%= SchedaID %>&amp;pg=<%= pg %><%= strLink %>" title="<%= etiCustom %>"><i class="bi bi-lg bi-info-circle  link-dark"></i></a></td>
                <% End If %>
                <% If StoreOpzMappa=True Then %>
                <td width="50" class="text-center"   ><a class="badge-cont" href="/easyStore/MappaCoordVerify.asp?SchedaID=<%=SchedaID%>&amp;CoordID=<%= MappaCoordID %>&amp;ModuloID=<%= ModuloID %>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiCoordinate %>">
                  <% If PuntoCoordinate="" OR IsNull(PuntoCoordinate) Then %>             
                  <i class="bi bi-lg bi-pin-map text-danger"></i>
                  <% Else %>
                  <i class="bi bi-lg bi-pin-map-fill link-dark"></i>
                  <% End If %>
                  </a></td>
                <% End If %>
                <td width="50" class="text-center" ><a class="badge-cont link-dark" href="<%= linkFoto %><%=SchedaID%>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiImmagini %>">
                  <% If FotoTot>0 Then %>
                  <span class="badge position-absolute top-0 start-50 "><%= FotoTot %></span> <i class="bi bi-lg bi-camera"></i>
                  <% Else %>
                  <i class="bi bi-lg bi-camera text-secondary"></i>
                  <% End If %>
                  </a></td>
                <td width="50" class="text-center"><a class="badge-cont link-dark" data-bs-toggle="tooltip" title="<%= etiContiene %><br><strong><%= MediaTot %>&nbsp; media</strong>" href="/easyAdmin/media/VideoMod.asp?SchedaID=<%= SchedaID %><%= strLink %>">
                  <% If MediaTot=0 Then %>
                  <i class="bi bi-lg bi-camera-reels"></i>
                  <% Else %>
                  <i class="bi bi-lg bi-camera-reels link-dark"></i><span class="badge position-absolute top-0 start-50 "><%= MediaTot %></span>
                  <% End If %>
                  </a></td>
                <% If opzAllegati>0 Then %>
                <td width="50" class="text-center"><a class="badge-cont link-dark" href="/easyStore/SchedeAllegati.asp?SchedaID=<%= SchedaID %>&amp;titolo=<%= SchNome %>" data-bs-toggle="tooltip" title="<%= EtiAllegati %> (<%= rs("SchAllegatiTot") %>)">
                  <% If AllegatiTot=0 Then %>
                  <i class="bi bi-lg bi-paperclip"></i>
                  <% Else %>
                  <span class="badge position-absolute top-0 start-50 "><%= AllegatiTot %></span> <i class="bi bi-lg bi-paperclip"></i>
                  <% End If  %>
                  </a></td>
                <% End If 'opzallegati %>
                <% If opzStoreCommenti = True Then %>
                <td width="50" class="text-center"><% If TotaleCommenti=-1 Then %>
                  <i class="bi bi-lg bi-chat-right-quote  text-light"></i>
                  <% Else %>
                  <a class="badge-cont link-dark" href="/easyUsers/commenti/CommentiElencoRedaz.asp?SchedaID=<%= SchedaID %>&amp;ModuloID=<%= ModuloID %>" data-bs-toggle="tooltip" title="<%= etiCommenti %>&nbsp;<%= TotaleCommenti %>"><i class="bi bi-lg bi-chat-right-quote  text-success"></i></a>
                  <% End If %></td>
                <% End If 'opzStoreCommenti %>
                <% If ColR1<ColR2 Then %>
                <td colspan="<%=ColR2-ColR1 %>" >&nbsp;</td>
                <% End If %>
              </tr>
              <tr >
                <td width="50"><a href="/easyStore/SEOMod.asp?SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%=strlink%>" title="<%= etiKeywords %>" data-bs-toggle="tooltip"><img src="/easyAdmin/dashboard/images/icoSEO1.png"  class="bg-danger p-1" style="width:32px;height:32px;"></a></td>
                <td width="50"><% If rs("SchVisibile")="1" Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=visibile&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%=strlink%>" title="<%= etiVisibileON %>" data-bs-toggle="tooltip"><i class="bi bi-lg bi-eye link-dark"></i></a>
                  <% Else %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=visibile&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%=strlink%>" title="<%= etiVisibileOFF %>" data-bs-toggle="tooltip"><i class="bi bi-lg bi-eye-slash text-secondary"></i></a>
                  <% End If %></td>
                <% If eSUtenteSchedeRis > 0 Then %>
                <td width="50"><% If rs("SchRiservato")="1" Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=riservato&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strlink %>" data-bs-toggle="tooltip" title="<%= etiriservato %>"><i class="bi bi-lg bi-lock link-dark"></i></a>
                  <% Else  %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=riservato&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strlink %>" data-bs-toggle="tooltip" title="<%= etiriservato %>"><i class="bi bi-lg bi-unlock link-dark"></i></a>
                  <% End If %></td>
                <% End If %>
                <% If Evid1Max>0 Then %>
                <td width="50"><% If rs("SchEvid1")="1"Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=evid1&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>"><i title="<%= etiStoreEvid1 %>" data-bs-toggle="tooltip" class="bi bi-lg bi-toggle-on text-danger" aria-hidden="true"></i></a>
                  <% Else  %>
                  <a  href="/easyStore/SchedeVisibilita.asp?campo=evid1&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>"><i title="NO <%= etiStoreEvid1 %>" data-bs-toggle="tooltip" class="bi bi-lg bi-toggle-off text-danger" aria-hidden="true"></i></a>
                  <% End If %></td>
                <% End If %>
                <% If Evid2Max>0 Then %>
                <td width="50"><% If rs("SchEvid2")="1"Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=evid2&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>"><i title="<%= etiStoreEvid2 %>" data-bs-toggle="tooltip"class="bi bi-lg bi-toggle-on text-info" aria-hidden="true"></i></a>
                  <% Else %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=evid2&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>"><i title="NO <%= etiStoreEvid2 %>" data-bs-toggle="tooltip" class="bi bi-lg bi-toggle-off text-info" aria-hidden="true"></i></a>
                  <% End If %></td>
                <% End If 'Evid2Max%>
                <% If Evid3Max>0 Then %>
                <td width="50"><% If rs("SchEvid3")="1"Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=evid3&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>"><i title="<%= etiStoreEvid3 %>" data-bs-toggle="tooltip"class="bi bi-lg bi-toggle-on text-success" aria-hidden="true"></i></a>
                  <% Else %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=evid3&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>"><i title="NO <%= etiStoreEvid3 %>" data-bs-toggle="tooltip" class="bi bi-lg bi-toggle-off text-success" aria-hidden="true"></i></a>
                  <% End If %></td>
                <% End If '**Evid3Max%>
                <% If cnfStoreSlideMax>0 Then %>
                <td width="50"><% If rs("SchSlide")="1"Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=SlideFlash&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>" data-bs-toggle="tooltip" title="<%= etiStoreSlide %>"><i class="fas  text-warning fa-toggle-on"></i> </a>
                  <% Else %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=SlideFlash&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>" data-bs-toggle="tooltip" title="NO <%= etiStoreSlide %>"><i class="fas  text-warning fa-toggle-off"></i></a>
                  <% End If %></td>
                <% End If %>
                <% If cnfStoreFeedRss=True Then %>
                <td width="50"   ><% If rs("SchFeedRss")="1"Then %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=FeedRss&amp;valore=False&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>" title="<%= etiRss %>" data-bs-toggle="tooltip"><i class="bi bi-lg bi-rss  link-dark"></i></a>
                  <% Else %>
                  <a href="/easyStore/SchedeVisibilita.asp?campo=FeedRss&amp;valore=True&amp;SchedaID=<%=SchedaID%>&amp;pg=<%= pg %><%= strLinkVisibilita %>" title="<%= etiRss %>" data-bs-toggle="tooltip"><i class="bi bi-lg bi-rss  text-light"></i></a>
                  <% End If %></td>
                <% End If %>
                <% If opzElencoSchedeMail=True OR cnfStoreTipo=1 Then 'immobiliari %>
                <td width="50"><a href="/easyStore/InfoEmailSend.asp?SchedaID=<%= SchedaID %>&amp;pg=<%= pg %><%=strlink%>" title="Invia mail" data-bs-toggle="tooltip"><i class="bi bi-lg bi-send-fill text-success"></i> </a></td>
                <% End If 'opzElencoSchedeMail %>
                <% If ColR1>ColR2 Then %>
                <td colspan="<%= (ColR1-ColR2) %>" >&nbsp;</td>
                <% End If %>
              </tr>
              <% rs.MoveNext
WEND %>
            </table>
          </div>
          <!--//table-responsive-->
        </form>
        <% End If 'mobile %>
        <% End If 'conta>0
'rs.Close
Set rs = Nothing
ConnectionChiudi()
'CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
CreaPaginazione pg, conta, AdminPaging, 6, strLink 
%>
      </div>
      <!-- content --> 
      
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->
      <% If cnfStoreFeedRss = True Then %>
      <div class="alert alert-info">
        <p >L'indirizzo del Feed RSS del Catalogo: <a href="/easyStore/FeedRss.asp" target="_blank"><i class="bi bi-rss"></i> <strong>http://www.<%= CDSN %>/easyStore/FeedRss.asp</strong></a></p>
      </div>
      <% End If %>
      <!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --> 
<script>
    lightbox.option({
      'resizeDuration': 200,
	  'fadeDuration': 600,
      'wrapAround': true
    })
</script> 
<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>