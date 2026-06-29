<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncSlider.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina
FrmAttivaLibrerie = True

Dim AnagraficaID, TipoAnagrafica
Dim UploadID
Dim NewsIDtrad
Dim titolo
Dim AnteprimaFoto, AnteprimaIco, Foto1Crop
Dim NewsHome, IcoAnteprimaHome
Dim MenuPos, MenuParent, MenuParent2
Dim CategoriaMenuPos, NomeCampoID
Dim evid1, arrNum1
Dim Riservato, RiservatoTipo
Dim GestoreMod, GestoreCanc, PaginaWebmaster
Dim FlashNome, FlashVars, FlashH, FlashW, FlashPos
Dim FileNome, FilePos
Dim datainizio, datafine, dataPub, AnteprimaStile, LinkAlternativo
Dim txt(3), num(3), bool(3), url(3)
Dim PageTipo
Dim NascondiMenuSx, NascondiMenuDx, NascondiFooter, NascondiHeader, NascondiTitolo, NascondiTopSlider
Dim Anteprima, NewsCorrelate, SchedeCorrelate
Dim StileSub
Dim BarraCondivisione, NascondiCommenti, GalleryPosiz
Dim arrCorrelate, totCorrelate, val
Dim SQL, rs
Dim conta, i, y
Dim rowcount, restartRow
Dim ParamBack
Dim TabSel
Dim InputStatus

TabSel = 3

Redim Anteprima(LangMax)
Redim NewsCorrelate(LangMax)

NomeCampoID = "CategoriaID"
	
PageID = FixNumInt(Request("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
UploadID = PageID
If TipoUtente>=Redazione Then
	AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)
End If
ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "save")

If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale
If ParamBack="" Then ParamBack = Request.Form("ParamBack")
BackPage = "/easyPages/PagesElenco.asp?" & ParamBack

ConnectionApri()

'***Portale - Regione
arrNum1 = CreaArrayRegione("")

If Request("error") = 1 Then	'correzione dati sbagliati
	CategoriaCOD = Request("CategoriaCOD")
	PageCod = Request("PageCod")
	MenuPos = FixNumInt(Request("MenuPos"),1)
	MenuParent = FixNumInt(Request("MenuParent"),0)
	MenuParent2 = FixNumInt(Request("MenuParent2"),0)
	DataInizio = Request("DataInizio")
	DataFine = Request("DataFine")
	DataPub = Request("DataPub")
	AnteprimaIco = Request("AnteprimaIco")
	AnteprimaStile = Request("AnteprimaStile")
	LinkAlternativo = Request("LinkAlternativo")
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			Anteprima(i) = Request("Anteprima"& i)
			NewsCorrelate(i) = Request("NewsCorrelate"& i)
		End If
	Next
	SchedeCorrelate = Request("SchedeCorrelate")
	StileSub = Request("StileSub")
	PageTipo = FixNumInt(Request("PageTipo"),2)		'predefinita: pagina + box
	For i = 1 to 3
		txt(i) = Request("txt"&i)
		num(i) = FixNumInt(Request("num"&i),0)
		bool(i)  = Request("bool"&i)
		Url(i)  = Request("Url"&i)
	Next
	VariantiID = FixNumInt(Request("VariantiID"),0)
	AnteprimaFoto = Request("foto1")
	Foto1Crop =  FixNumInt(Request("Foto1Crop"),CropIco)
	NewsHome = Request("evid2")
	evid1 = Request("evid1")
	Riservato = Request("riservato")
	RiservatoTipo = Request("RiservatoTipo")
	GestoreCanc = Request("GestoreCanc")
	GestoreMod = Request("GestoreMod")
	PageBannerID =  Request("PageBannerID")
	FileNome = Request("FileNome")
	FilePos = Request("FilePos")
	NascondiMenuSx = FixNumInt(Request("NascondiMenuSx"),0)
	NascondiMenuDx = FixNumInt(Request("NascondiMenuDx"),0)
	NascondiTitolo = FixNumInt(Request("NascondiTitolo"),0)
	NascondiFooter = FixNumInt(Request("NascondiFooter"),0)
	NascondiHeader = FixNumInt(Request("NascondiHeader"),0)
	NascondiTopSlider = FixNumInt(Request("NascondiTopSlider"),0)
	NascondiCommenti = FixNumInt(Request("NascondiCommenti"),0)
	GalleryPosiz = FixNumInt(Request("GalleryPosiz"),1)
	BarraCondivisione = Request("BarraCondivisione")
	BarraCondivisione = Request("NascondiCommenti")
Else
	Set rs = Server.CreateObject("ADODB.Recordset")
	'*** verifica esistenza PageID 
	SQL = "SELECT Pages.PageID, PagesLang.PageID AS NewsIDtrad FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID WHERE Pages.PageID=" & PageID
	rs.Open SQL, Connection, adOpenStatic, adLockOptimistic
	If rs.EOF Then
		errore = errore + 1
	Else
		NewsIDtrad = rs("NewsIDtrad")	'*** verifica esistenza PageID (in caso di lingua aggiunta successivamente
	End If
	rs.close
	
	If errore=0 Then
	  If (NewsIDtrad="" OR IsNull(NewsIDtrad)) AND (ModLingue>1 OR lang1=False)  Then			'
		  SQL = "INSERT INTO PagesLang (PageID) VALUES (" & PageID & ")"
		  rs.Open SQL, Connection, adOpenStatic, adLockOptimistic
	  End If
		'**** Lettura dei dati
		SQL = "SELECT Pages.PageID, Pages.PageCod, Titolo" & LangAreaPred&", Pages.foto1, Pages.foto1Crop, Pages.Riservato, Pages.RiservatoTipo, Pages.evid1, Pages.evid2, Pages.MenuPos, Pages.MenuLiv, Pages.MenuList, Pages.MenuParent, Pages.MenuParent2, Pages.DataInizio, Pages.datafine, Pages.DataPubblicazione, Pages.AnteprimaStile,Pages.AnteprimaIco, Pages.LinkAlternativo, Pages.StileSub, Pages.AnagraficaID, Pages.GestoreCanc, Pages.GestoreMod, Pages.PaginaWebmaster, Settore.MenuPos as CategoriaMenuPos, Categoria."& NomeCampoID&", Categoria.Categoria"&extdb
		SQL = SQL & ", Pages.PageTipo, Pages.NascondiMenuDx, Pages.NascondiMenuSx, Pages.NascondiFooter, NascondiTitolo, NascondiHeader, NascondiTopSlider, NascondiCommenti, GalleryPosiz, BarraCondivisione, Pages.NascondiCommenti"
		SQL = SQL & ", Pages.PageBannerID, Pages.FileNome, Pages.FilePos"
		SQL = SQL & ", Pages.txt1, Pages.txt2, Pages.txt3, Pages.bool1, Pages.bool2, Pages.bool3, Pages.num1, Pages.num2, Pages.num3, Pages.Url1, Pages.Url2, Pages.Url3, Pages.SchedeCorrelate, Pages.VariantiID"
		For i=1 to Langmax	
			If Eval("lang"&i)=True Then
				SQL = SQL & ", SettoreNome"& suffix(i)&", CatNome"& suffix(i)&", Anteprima"& suffix(i) &", NewsCorrelate"& suffix(i)
			End If
		Next
		SQL = SQL & " FROM Settore RIGHT JOIN ("
		If ModLingue>1 OR lang1 = False Then
			SQL = SQL & " ((Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID)"
		Else
			SQL = SQL & " (Pages"
		End IF
		SQL = SQL & " LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID)"
		SQL = SQL & " ) ON Settore.SettoreID = Categoria.SettoreID"
		SQL = SQL & " WHERE Pages.PageID="& PageID
'		Response.Write(SQL & "<br>")
'		Response.End
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		If rs.EOF Then
			conta = 0
		Else
			conta = 1
			Titolo = rs("Titolo" & LangAreaPred)
			AnagraficaID = FixNumInt(rs("AnagraficaID"),0)
			CategoriaID = rs(NomeCampoID)
			CategoriaCOD = rs("Categoria" & extDB)
			CategoriaMenuPos = rs("CategoriaMenuPos")
			PageCod = rs("PageCod")
			For i=1 to Langmax	
				If Eval("lang"&i)=True Then
					Anteprima(i) = rs("Anteprima"&suffix(i))
					If Anteprima(i)<>"" Then Anteprima(i) = replace(Anteprima(i),"<br>",vbcrlf, 1, -1, 0)
					NewsCorrelate(i) = rs("NewsCorrelate"&suffix(i))
					CategoriaNome = rs("CatNome" & suffix(i))
					SettoreNome = rs("SettoreNome" & suffix(i))
				End If
			Next
			SchedeCorrelate = rs("SchedeCorrelate")
			AnteprimaFoto = rs("foto1")
			Foto1Crop = FixNumInt(rs("Foto1Crop"),CropIco)
			NewsHome = rs("evid2")
			riservato =  rs("riservato")
			RiservatoTipo = FixNumInt(rs("RiservatoTipo"),0)
			datainizio = rs("datainizio")
			datafine = rs("datafine")
			DataPub = rs("DataPubblicazione") 
			AnteprimaIco = rs("AnteprimaIco")
			AnteprimaStile = rs("AnteprimaStile")
			LinkAlternativo = rs("LinkAlternativo")
			StileSub = rs("StileSub")
			evid1 = rs("evid1")
			MenuPos = rs("MenuPos")
			MenuParent = rs("MenuParent")
			MenuParent2 = rs("MenuParent2")
			GestoreCanc = rs("GestoreCanc")
			GestoreMod = rs("GestoreMod")
			PaginaWebmaster = rs("PaginaWebmaster")
			PageBannerID = rs("PageBannerID")
			FileNome = rs("FileNome")
			FilePos = rs("FilePos")
			PageTipo = rs("PageTipo")
			NascondiMenuSx = FixNumInt(rs("NascondiMenuSx"),0)
			NascondiMenuDx = FixNumInt(rs("NascondiMenuDx"),0)
			NascondiFooter = FixNumInt(rs("NascondiFooter"),0)
			NascondiTitolo = FixNumInt(rs("NascondiTitolo"),0)
			NascondiHeader = FixNumInt(rs("NascondiHeader"),0)
			NascondiTopSlider = FixNumInt(rs("NascondiTopSlider"),0)
			NascondiCommenti = FixNumInt(rs("NascondiCommenti"),0)
			GalleryPosiz = FixNumInt(rs("GalleryPosiz"),1)
			BarraCondivisione = FixNumInt(rs("BarraCondivisione"),0)
			NascondiCommenti =FixNumInt(rs("NascondiCommenti"),0)
			NascondiTopSlider = FixNumInt(rs("NascondiTopSlider"),0)
			For i = 1 to 3
				txt(i) = rs("txt"&i)
				num(i) = rs("num"&i)
				bool(i) = rs("bool"&i)
				Url(i) = rs("Url"&i)
			Next
			VariantiID = FixNumInt(rs("VariantiID"),0)
		End If 		' rs.EOF (modifica)
		rs.close
	End If	'errore = 0
	Set rs = Nothing
End If				' Correzione / modifica

'****Integrazione dei dati
If AnagraficaID="" OR IsNull(AnagraficaID) Then
	AnagraficaID = IDutente
End If
If datainizio="" Or IsNull(datainizio) Then
	datainizio=Now()
End If
'*** leggo la gerarchia della pagina 
Leggicod(PageCod)

If CategoriaCOD="" Then CategoriaCOD = CategoriaCODNavPred
'If IsNull(MenuPos) Then MenuPos=1
'If IsNull(FlashPos) Then FlashPos=1
'If IsNull(FilePos) Then FilePos=2
'If IsNull(RiservatoTipo) Then
'	RiservatoTipo = 0
'End If
If AnteprimaFoto<>"" Then AnteprimaFoto= Replace(AnteprimaFoto, ".","_m.")
If AnteprimaFoto="" OR IsNull(AnteprimaFoto) Then Foto1Crop = CropIco

'*** Messaggi all'utente
Dim MsgCase, MsgTipo, MsgTesto

If request("save")="1" Then MsgCase = "PaginaSalvata"
If conta = 0 Then MsgCase = "PaginaNonTrovata"

SELECT CASE MsgCase
	CASE "PaginaSalvata"	
	MsgTipo = "alert alert-info"
	MsgTesto = "<strong>OK!</strong> La pagina è stata salvata."
	
	CASE "PaginaNonTrovata"	
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>ATTENZIONE</strong> Pagina non trovata."
	
	CASE Else	'Messaggio generico
	MsgTipo = "alert alert-warning"
	MsgTesto = MsgSaveNewData
END SELECT

'Inizializza elencoAjax x posizione pagine
'strJavascriptOnInit = "AggiornaElencoLiv1('"& MenuPos &"');"  & vbcrlf
strJavascriptOnInit = "AggiornaElencoMenu('"& CategoriaCOD &"');"  & vbcrlf

TitoloPagina = "<em>"& EtiPageDetails &"</em>: " & Titolo
pageMetaTitle = CDSN & " "& etiPDC&": " & EtiPageDetails
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<script>
var CategoriaCOD = '<%= CategoriaCOD %>';
function createRequestObject() {
  	var req;
    	if(window.XMLHttpRequest){
  		  // Firefox, Safari, Opera...
  		  req = new XMLHttpRequest();
   	} else if(window.ActiveXObject) {
  		// Internet Explorer 5+  		
         req = new ActiveXObject("Microsoft.XMLHTTP");
    	} else {
  		// se arriviamo in questo punto,
  		// probabilmente abbiamo a che fare con un vecchio browser
       // e informiamo l'utente.
  		alert('Errore: non riesco a creare l\'oggetto XMLHttpRequest');
    	}  	
  return req;    
}    

// Creo oggetto XMLHttpRequest   
var http = createRequestObject(); 


//*** MenuPos
function AggiornaElencoMenu(strCategoriaCOD)
{
	CategoriaCOD = strCategoriaCOD
    http.open("GET", "/easyPages/pagecod/MenuList_ajx.asp?CategoriaCOD=" + strCategoriaCOD + "&MenuPos=<%= MenuPos %>" );
    http.onreadystatechange = handleResponseMenu;
    http.send(null);
}

function handleResponseMenu() {
  if(http.readyState == 4 && http.status == 200){
	// variabile che contiene il testo ritornato dallo script ASP
	var response = http.responseText;
	if(response) { 
		// UPDATE ajaxTest content
		//alert(response); // debug
		document.getElementById("ElencoMenu").innerHTML = response;
		//var valMenuPos = document.getElementById("menupos").selectedIndex
		var NomeSelect = document.getElementById("menupos");
		var valMenuPos = NomeSelect.options[NomeSelect.selectedIndex].value
		AggiornaElencoLiv1(valMenuPos);
	}  	
  }
}
//*** Liv1 - mostra pagine presenti nel menu selezionato
function AggiornaElencoLiv1(strMenuPos)
{
     var param = "?CategoriaCOD=" + CategoriaCOD +"&PageID=<%= PageID %>&MenuPos=" + strMenuPos
	 <% If liv>1 Then %>
		 param = param + "&cod1=<%= cod1 %>"
	 <% End If %>
	 http.open("GET", "/easyPages/pagecod/Liv1List_ajx.asp" + param);
     http.onreadystatechange = handleResponseLiv1;
     http.send(null);
}

function handleResponseLiv1() {
  //http.readyState == 4: The request is complete
  //http://www.w3schools.com/tags/ref_httpmessages.asp
  if(http.readyState == 4 && http.status == 200){
	// variabile che contiene il testo ritornato dallo script ASP
	var response = http.responseText;
	if(response) { 
		// UPDATE ajaxTest content
		//alert(response); // debug
		document.getElementById("ElencoLiv1").innerHTML = response;
		var NomeSelect = document.getElementById("cod1new");
		var valLiv1 = NomeSelect.options[NomeSelect.selectedIndex].value
		AggiornaElencoLiv2(valLiv1);
	}  	
  }
}
//*** Liv2 - mostra subordinate della pagina di liv1 selezionata
function AggiornaElencoLiv2(strCod1)
{	
	//var MenuPos = menupos.options[menupos.selectedIndex].value
	var NomeSelect = document.getElementById("menupos");
	var valMenuPos = NomeSelect.options[NomeSelect.selectedIndex].value
	http.open("GET", "/easyPages/pagecod/Liv2List_ajx.asp?CategoriaCOD=" + CategoriaCOD +"&PageID=<%= PageID %>&MenuPos=" + valMenuPos + "&cod1New=" + strCod1 + "&cod2=<%= cod1 %><%= cod2 %>");
	http.onreadystatechange = handleResponseLiv2;
	http.send(null);
}

function handleResponseLiv2() {
  if(http.readyState == 4 && http.status == 200){
	// variabile che contiene il testo ritornato dallo script ASP
	var response = http.responseText;
	if(response) { 
		// UPDATE ajaxTest content
		//alert(response); // debug
		document.getElementById("ElencoLiv2").innerHTML = response;
	}  	
  }
}
</script>
<!-- #EndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" --> 
      <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <% If MsgCase<>"" Then %>
        <div class="<%= MsgTipo %>">
          <p><%= MsgTesto %></p>
        </div>
        <% 
		  End If 
          If errore=0 Then %>
        <!-- ANTEPRIMA--> 
        <!--#include virtual="/easyAdmin/media/FotoAnteprima_inc.asp"-->
        <form action="/easyPages/DatiAgg.asp" method="post" name="ModificaDati" id="ModificaDati">
          <div id="tabs">
          <% If ModMultiLingua=True Then %>
              <ul id="tabs" class="nav nav-tabs mb-3" role="tablist">
                    <%
                  For i = 1 to LangMax
                    If eval("lang"& i)= True Then 
                      %>
                      <li class="nav-item" role="presentation">
                      <a class="nav-link <%= FncItemActive(FixNumInt(LangPred,0), i) %>" data-bs-toggle="tab" data-bs-target="#tabs-<%= i %>" type="button" role="tab" aria-controls="tabs-<%= i %>"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" alt="<%= ltxt(i) %>" width="20" height="20"  title="<%= ltxt(i) %>" />&nbsp;<%= ltxt(i) %></a></li>
                      <% 
                    End If
                  Next 
                    %>
              </ul>
            <% End If 'ModMultiLingua=True %>
            <%  
		 '***Inizio loop lingue
		 restartRow = rowCount	'prima riga della descrizione
		 For i = 1 to LangMax
		  If eval("lang"& i)= True Then   
		  	rowcount = restartRow
			%>
      <div class="tab-content">
        <div id="tabs-<%= i %>" class="tab-pane fade <%= CollapseShow(FixNumInt(LangPred,i), i) %>" role="tabpanel" aria-labelledby="tabs-<%= i %>" tabindex="0">
              <p><%= etiLinguaAttiva %>: <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>"> <strong><%= UCASE(ltxt(i)) %></strong></p>
              <table width="100%" cellpadding="0" cellspacing="0" class="table table-striped">
                <tr>
                  <th class="text-right" width="40"><%rowcount = rowcount+1 %>
                    <%= rowcount %>
                    <% If ModLingue>1 Then Response.Write("." & i) %></th>
                  <th width="180" ><%= EtiAnteprima %></th>
                  <td><textarea class="form-control multilang" name="anteprima<%= i %>" cols="50" rows="3" id="anteprima<%= i %>"><%=Anteprima(i) %></textarea>
                    <% CheckLunghezzaTesto "anteprima"& i, 250 %></td>
                  <td width="30"><% If LangPred=1 Then %>
                    <% If i=LangPred Then
                MsgHelpTesto = "Testo che viene usato nei box di anteprima della pagine.<br />Può comparire nei motori di ricerca come descrizione della pagina. <strong>Il numero di parole mostrato può variare in funzione delle dimensioni del box</strong>."
                Else 
                MsgHelpTesto = "Please write an abstract of the whole content of the page. As this text is used by search engines to rank your website, writing (in this text) words that can be used as &quot;keywords&quot; helps your positioning on search engines (especially on Google)."
                 End If 
				         Response.Write(FncIconHelp(MsgHelpAnteprima & "<br>" & MsgHelpTesto ))
                End If %></td>
                </tr>
                <% If OpzNewsCorrelateKeywords Then %>
                <tr>
                  <th class="text-right"><%rowcount = rowcount+1 %>
                    <%= rowcount %></th>
                  <th class="text-left"><%= EtiNewsCorr %></th>
                  <td><input type="text" id="NewsCorrelate<%= i %>" name="NewsCorrelate<%= i %>" value="<%= NewsCorrelate(i) %>" class="form-control multilang" />
                    <% CheckLunghezzaTesto "NewsCorrelate"& i, 150 %>
                    <p class="help-block"><%= EtiEsempio %>: settimana bianca|meteo|sci </p></td>
                  <td><% MsgHelpTesto = "Separare le parole chiave <strong>usando il carattere &quot;pipe&quot; |</strong> (in alto a sinistra sulla tastiera).<br>" & MaxCharMsg&" 150.<br>Nella pagina al pubblico comparirà un box che raccoglierà le anteprime delle pagine qui selezionate. <br>Per essere selezionate, le pagine dovranno contenere le keyword nel titolo, nel campo Pages correlate  o nei campi SEO" %>
                    <%= FncIconHelp(MsgHelpTesto) %></td>
                </tr>
                <% End If '*** OpzNewsCorrelate=True%>
              </table>
            </div>
            <!-- Tabs -->
            <%
			End If		'eval("lang"& i)= True
		  Next
 			   %>
          </div>
          <!--tabs-lingue-->
          
          <table width="100%" class="table table-striped" cellpadding="0" cellspacing="0">
            <tr>
              <th width="40" align="left" ><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th align="left" width="180"><%= etiURLDiretto %></th>
              <td colspan="2"><input type="text" id="LinkAlternativo" name="LinkAlternativo" value="<%= LinkAlternativo %>"  class="form-control multilang" />
                <% CheckLunghezzaTesto "LinkAlternativo", 150 %></td>
              <td><%= FncIconHelp(msgURLDiretto) %></td>
            </tr>
            <% If Tipoutente=99999 AND request("t")="1" Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th >Dimensione box </th>
              <td colspan="2"><select class="form-select" name="AnteprimaStile">
                  <option <%= selected("",AnteprimaStile) %> value="">Box singolo (default)</option>
                  <option <%= selected("boxdouble-orizz",AnteprimaStile) %> value="boxdouble-orizz">Box doppio orizzontale</option>
                  <option <%= selected("boxdouble-vert",AnteprimaStile) %> value="boxdouble-vert">Box doppio verticale</option>
                  <option <%= selected("boxquadruple",AnteprimaStile) %> value="boxquadruple">Box 2x2</option>
                 
                </select></td>
              <td><%= FncIconHelp(MsgHelpFormatSpeciale )%></td>
            </tr>
             <% End If %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th >Stile Anteprima </th>
              <td colspan="2"><select name="AnteprimaStile" class="form-select">
                 <option <%= selected("", AnteprimaStile) %> value="">Foto  + titolo e testo (default)</option>
                  <option <%= selected("boxicona",AnteprimaStile) %> value="boxicona">Icona/Simbolo + titolo e testo</option>
                  <option <%= selected("boxicona boxnotext",AnteprimaStile) %> value="boxicona boxnotext">Icona/Simbolo + titolo</option>
                  <option <%= selected("boxnoimage",AnteprimaStile) %> value="boxnoimage">Solo testo</option>
                  <option <%= selected("boxhorizontal",AnteprimaStile) %> value="boxhorizontal">Testo affiancato all'immagine</option>
                </select></td>
              <td><%= FncIconHelp(MsgHelpFormatSpeciale )%></td>
            </tr>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th> Icona</th>
              <td><input type="text" id="AnteprimaIco " name="AnteprimaIco" value="<%= AnteprimaIco  %>"  class="form-control" placeholder="esempio: fas fa-bell"/></td>
              <td><p class="help-text"><a href="https://www.w3schools.com/icons/fontawesome5_icons_business.asp" target="_blank"> <i class="fas fa-bell"></i>&nbsp;&nbsp;Elenco Icone (Font Awesome 5)</a></p></td>
              <td><%= FncIconHelp("Mostra un'icona in sostituzione dell'immagine")%></td>
            </tr>
          </table>
          <br>
          <div class="h_title3"><%= EtiPosizPagina %> </div>
          <table width="100%" class="table table-striped" cellpadding="2" cellspacing="1" >
            <% If ModuloID>1 Then 'Pagina Settori/Categorie etc. %>
            <tr>
              <th class="text-left"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left" width="180"><%= etiCategorie %></th>
              <td ><input name="CategoriaCOD" type="hidden" value="<%=CategoriaCOD%>" />
                <strong><%= CategoriaNome %></strong></td>
              <td ><%= FncIconHelp("Questa pagina comparirà come testo del Settore o della Categoria selezionato") %></td>
            </tr>
            <% Else 'ModuloID=1 %>
            <tr>
              <th class="text-left"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= etiCategorie %></th>
              <td><% If cnfNewsCategorieMax>1 Then %>
                <% strSelect_onChange = " onchange=""AggiornaElencoMenu(this.value);return false;"" " %>
                <% SelectCategoriaAll "CategoriaCod", ModuloID, True %>
                <% Else %>
                <input name="CategoriaCOD" type="hidden" value="<%=CategoriaCOD%>" />
                <strong><%= CategoriaNome %></strong>
                <% End If %></td>
              <td><% MsgHelpTesto ="Sezione del sito in cui compare la pagina.<br>Scegli <strong>Pagine Redazionali</strong> se la pagina deve comparire nei menu di navigazione."  %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If 'ModuloID %>
            <% If ModuloID=1 Then %>
            <tr>
              <th class="text-left"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= etiMenuPos %></th>
              <td><div class="col-auto">
                  <div id="ElencoMenu"></div>
                </div>
                <div class="col-auto">
                  <% If PageID=cstr(pagNewsHome) Then %>
                  <strong>HOME PAGE</strong>
                  <% End If 'PageID=cstr(pagNewsHome)%>
                </div></td>
              <td><% If LangPred=1 Then
                    	MsgHelpTesto = "Menu in cui compare la pagina"
                    Else
                   	 MsgHelpTesto = "Choose the group of menus where this page will be shown."
                    End If %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% If PageID<>cstr(pagNewsHome) Then%>
            <tr>
              <th class="text-left"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left" nowrap="nowrap"><%= EtiRendiSubordinata %></th>
              <td><div id="ElencoLiv1">
                  <input name="cod1new" type="hidden" value="<%= cod1 %>" />
                </div>
                <div id="ElencoLiv2">
                  <input name="cod2new" type="hidden" value="<%= cod2 %>" />
                </div></td>
              <td><% If LangPred=1 Then 
                  MsgHelpTesto = "Se la pagina è subordinata (livello 2 o 3) <strong>comparirà nei menu solo quando è selezionata la pagina gerarchicamente superiore</strong>.<br><br>Per portare o mantenere questa pagina al livello più alto (livello 1) <strong>occorre lasciare vuoto </strong>l'elenco di selezione."
                  Else 
                  MsgHelpTesto = "Link to this page will be shown <strong>only when clicked on the overlying (level 1) page</strong> <br><br>To bring / keep this page at the highest level (level 1)<strong> please leave empty</strong> this selection list."
                  End If %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If ' PageID<>cstr(pagNewsHome) %>
            <% End If ' ModuloID=1 
            
            If newsbool(1)<>"" Then %>
            <tr>
              <th class="text-right"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left">Filtri</th>
              <td colspan="2" ><% For i=1 to 3 
			  If newsbool(i)<>"" Then 
			  %>
                <input name="bool<%= i %>" type="checkbox" value="1" <%= checked("1", bool(i)) %>>
                &nbsp;<%= NewsBool(i) %>&nbsp;&nbsp;&nbsp;&nbsp;
                <% 
			  	End If
			  Next %></td>
            </tr>
            <% End If 'newsbool(i)<>"" %>
            <% If riservato="1" AND TipoUtente=999 Then %>
            <tr>
              <th class="text-left"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiVisibilita %> riservata agli utenti</th>
              <td ><% CreaSelectTipoUtente "TipoUtenteSel", TipoUtenteSel  'CnfUsers: Nomecampo, valore selezionato %>
                <input name="Riservato" type="hidden" id="Riservato" value="<%= strTrue %>" /></td>
              <td ><% MsgHelpTesto ="La pagina sarà visibile solo agli utenti del peso assegnato" %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% Else %>
            <input name="Riservato" type="hidden" id="Riservato" value="<%= Riservato %>" />
            <input name="RiservatoTipo" type="hidden" id="RiservatoTipo" value="<%= RiservatoTipo %>" />
            <% End If 'riservato=True%>
            <% If opzNewsCalendario = True Then %>
            <tr>
              <th class="text-left"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiShowOnline %></th>
              <td>
                <div class="row">
                    <label class="col-auto"><%= LInizio %></label>
                    <div class="col-auto">
                    <input type="text" name="DataInizio" class="datepicker form-control" value="<%= DataInizio %>"></div>
                    
                    <label class="col-auto"><%= LFine %></label>
                    <div class="col-auto">
                      <input type="text" name="datafine" class="datepicker form-control" value="<%= datafine %>"></div>
                </div>
              </td>
              <td><% If LangPred=1 Then 
                  	MsgHelpTesto = "Imposta il periodo di visibilità della pagina. Default: la pagina è sempre visibile."
                  Else 
                  	MsgHelpTesto = "The field FROM is automatically generated when the page is created. Leaving blank the field TO means that the page is always visible. Writing a date in the fields FROM and TO will show the page only in such interval of dates."
                  End If %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If 'opzNewsCalendario%>
            <% If CnfMostraDataPub = True Then %>
            <tr>
              <th class="text-left"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiDataPub %></th>
              <td><input type="text" name="DataPub" class="datepicker form-control" value="<%= DataPub %>" size="16" /></td>
              <td><% If LangPred=1 Then 
                  	MsgHelpTesto = "Data di composizione dell'articolo che si desidera mostrare al pubblico"
                  Else 
                  	MsgHelpTesto = "Date of composition of the article you would like to show publicly"
                  End If %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If %>
            <tr>
              <td colspan="4"><div class="h_title3"><%= EtiLayout %></div></td>
            </tr>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th width="180"><%= EtiPageType %></th>
              <td><input type="radio" name="PageTipo" value="1" <%= CHECKED(PageTipo, 1)%> />
                <%= EtiTipoPagina1 %> 
                <!--Pagina standard --> 
                <br>
                <input type="radio" name="PageTipo" value="2" <%= CHECKED(PageTipo, 2)%> />
                <%= EtiTipoPagina2 %> <!--Pagina  + Riepilogo --> 
                <br>
                <input type="radio" name="PageTipo" value="3" <%= CHECKED(PageTipo, 3)%> />
                <%= EtiTipoPagina3 %> <!--Pagina di raccordo -->
                
                <% If MenuParent = 0 Then ' Solo per pagine di primo livello %>
                <br>
                <input type="radio" name="PageTipo" value="4" <%= CHECKED(PageTipo, 4)%> />
                <%= EtiTipoPagina4 %>
                <% End If %>
                
                <!--Pagina modulare --></td>
              <td>&nbsp;</td>
            </tr>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th><strong><%= EtiNascondi %></strong>&nbsp;Elementi</th>
              <td class="row"><div class="col-auto px-3 mb-1">
                  <input name="NascondiTopSlider" type="checkbox" id="NascondiTopSlider" value="1" <%= checked(1, NascondiTopSlider) %> />
                  Immagine testata</div>
                <div class="col-auto px-3 mb-1">
                  <input name="NascondiTitolo" type="checkbox" id="NascondiTitolo" value="1" <%= checked(1, NascondiTitolo) %> />
                  <%= EtiTitolo %></div>
                <% If PageID<>pagNewsHome OR TipoUtente=100 Then %>
                <div class="col-auto px-3 mb-1">
                  <input name="NascondiHeader" type="checkbox" id="NascondiHeader" value="1" <%= checked(NascondiHeader,1) %> />
                  Intestazione / Header
                  <% If PageID=pagNewsHome AND TipoUtente=100 Then %>
                  ( solo ALDER x Home page)
                  <% End If %>
                </div>
                <% End If %>
                <div class="col-auto px-3 mb-1">
                  <input name="NascondiFooter" type="checkbox" id="NascondiFooter" value="1" <%= checked(1, NascondiFooter) %> />
                  Piè di pagina / Footer</div>
                <% If MenuSxSize<>0 Then %>
                <div class="col-auto px-3 mb-1">
                  <input name="NascondiMenuSx" type="checkbox" id="NascondiMenuSx" value="1" <%= checked(1, NascondiMenuSx) %> />
                  <%= EtiMenusx %></div>
                <% End If %>
                <% If MenuDxSize>0 Then %>
                <div class="col-auto px-3 mb-1">
                  <input name="NascondiMenuDx" type="checkbox" id="NascondiMenuDx" value="1" <%= checked(1, NascondiMenuDx) %> />
                  <%= EtiMenuDx %></div>
                <% End If %>
                <% If opzNewsCommenti=True Then %>
                <div class="col-auto px-3 mb-1">
                  <input name="NascondiCommenti" type="checkbox" id="NascondiCommenti" value="1" <%= checked(1, NascondiCommenti) %> />
                  <%= EtiCommenti %></div>
                <% End If %>
                <% If AttivaIconeSocial=True Then %>
                <div class="col-auto px-3 mb-1">
                  <input type="checkbox" name="BarraCondivisione" value="0" id="BarraCondivisione" <%= checked(BarraCondivisione,"0") %> />
                  Bottoni "Condividi" (Facebook, Twitter etc.)</div>
                <% End If %></td>
              <td><% If LangPred=1 Then 
                  MsgHelpTesto = "Per allargare lo spazio disponibile per il contenuto della pagina è possibile nascondere tutti o in parte i componenti del layout"
                  Else 
                  MsgHelpTesto = "To maximize the available space, you can hide some parts of the layout page."
                  End If %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% If NewsSliderGruppiMax>0 Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left">Posizione&nbsp;<%= etiImmagini %></th>
              <td><select class="form-select" name="GalleryPosiz" id="GalleryPosiz">
                  <option value="0" <%= selected(GalleryPosiz,0) %>>Pagina a Parte</option>
                  <option value="1" <%= selected(GalleryPosiz,1) %>>Sopra il testo</option>
                  <option value="2" <%= selected(GalleryPosiz,2) %>>Sotto il testo</option>
                  <option value="3" <%= selected(GalleryPosiz,3) %>>A sinistra del testo</option>
                  <option value="4" <%= selected(GalleryPosiz,4) %>>A destra del testo</option>
                  <option value="99" <%= selected(GalleryPosiz,99) %>>Non mostrare Gallery</option>
                </select></td>
              <td><% If LangPred=1 Then 
                  MsgHelpTesto = "Se si sceglie di posizionare la Gallery lateralmente al testo è consigliabile nascondere i menu laterati quando previsti dal layout del sito."
                  Else 
                  MsgHelpTesto = "If you choose left o right gallery alignment, please consider to hide sidebars"
                  End If %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If %>
            <% If PageLiv<3 Then %>
            <tr>
              <th class="text-right"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th >Stile box subordinate </th>
              <td><select name="StileSub"  class="form-select">
                  <option value="" selected="selected">-</option>
                  <option <%= selected("boxicona",stileSub) %> value="boxicona">Icona/Simbolo + titolo e testo</option>
                  <option <%= selected("boxicona boxnotext",stileSub) %> value="boxicona boxnotext">Icona/Simbolo + titolo</option>
                  <option <%= selected("boxnoimage",stileSub) %> value="boxnoimage">solo testo</option>
                  <option <%= selected("boxhorizontal",stileSub) %> value="boxhorizontal">testo affiancato all'immagine</option>
                </select></td>
              <td><%= FncIconHelp(MsgHelpFormatSpeciale )%></td>
            </tr>
            <% End If %>
            <% If opzNewsVarianti = True Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiVarianti %><br />
                [ <a href="/easyAdmin/varianti/VarMod.asp?ModuloID=1" target="_blank"><%= etiElenco %> <%= EtiVarianti %></a> ]</th>
              <td><% strSelect_onChange="" %>
                
                <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
              <td>&nbsp;</td>
            </tr>
            <% End If %>
            <% If OpzNewsCorrelate=True Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiNewsCorrelate %></th>
              <td><input type="text" id="NewsCorrelate<%= LangPred %>" name="NewsCorrelate<%= LangPred %>" value="<%= NewsCorrelate(LangPred) %>" class="form-control" />
                <p class="help-block"><%= EtiEsempio %>: 1|312|73 </p></td>
              <td><% MsgHelpTesto = "Separare i diversi PageID (solo numeri) <strong>usando il carattere &quot;pipe&quot; |</strong> (in alto a sinistra sulla tastiera).<br>" & MaxCharMsg&" 150<br>Al pubblico comparirà un box che mostrerà un'anteprima delle pagine qui selezionate." %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If '*** OpzNewsCorrelate=True%>
            <% If OpzSchedeCorrelatexNews = True Then 
			
			If SchedeCorrelate<>"" Then
				arrCorrelate = split(SchedeCorrelate,"|")
				totCorrelate = Ubound(arrCorrelate)
			Else
				totCorrelate = -1
			End If
			
			
			%>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiSchedeCorr %></th>
              <td><% For i=0 to 9 
					  If i<=totCorrelate Then
						  val = arrCorrelate(i)
					  Else
						  val = ""
					  End If
				%>
                &nbsp;
                <input class="elencomultinum" name="SchedeCorrelate" type="text" size="4" value="<%= val %>"/>
                &nbsp;&nbsp;&nbsp;&nbsp;
                <% If i=4 Then Response.Write("<br />") %>
                <% Next %></td>
              <td><% MsgHelpTesto="Inserire i diversi  SchedaID dei prodotti che si desidera mostrare in calce alla pagina" %>
                <%= FncIconHelp(MsgHelpTesto) %></td>
            </tr>
            <% End If '*** OpzSchedeCorrelatexNews=True%>
            <% For i=1 to 3 %>
            <% If NewsTxt(i)<>"" Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= NewsTxt(i) %></th>
              <td><textarea class="form-control multilang" name="txt<%= i %>" id="txt<%= i %>" ><%= txt(i) %></textarea>
                <% CheckLunghezzaTesto "txt"& i, 100 %></td>
              <td><%= FncIconHelp(MaxCharMsg & " 100") %></td>
            </tr>
            <% End If 'NewsTxt(i)<>""%>
            <% Next %>
            <% For i=1 to 3 %>
            <% If NewsUrl(i)<>"" Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= NewsUrl(i) %></th>
              <td colspan="2"><textarea name="Url<%= i %>" cols="60" rows="2" class="form-control" id="Url<%= i %>"><%= Url(i) %></textarea></td>
            </tr>
            <% End If 'NewsTxt(i)<>"" %>
            <% Next %>
            <% For i=1 to 3 %>
            <% If NewsNum(i)<>"" Then %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= NewsNum(i) %></th>
              <td colspan="2" ><% If i=1 Then %>
                <select class="form-select" name="num1" aria-label="<%= etiRegione %>">
                  <option <%= selected(0,num(1)) %>>-</option>
                   <% For y = 0 to UBOUND(arrnum1,2) %>
                  <option value="<%= arrnum1(0,y) %>" <%= selected(arrnum1(0,y),num(1)) %>><%= arrnum1(1,y) %></option>
                  <% Next %>
                </select>
                <% Else %>
                <input class="form-control" name="num<%= i %>" type="text" class="form-control" id="num<%= i %>" size="10" value="<%= num(i) %>" /><% End If %></td>
            </tr>
            <% End If ' NewsNum(i)<>""
			
		 Next '**
		%>
            <% If opzSliderPagineAdmin=True Then %>
            <% If opzBanner=True AND PageID<> pagNewsHome Then  %>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left"><%= EtiSlider %> / <%= etiSfondi %> </th>
              <td><% ElencoSliderxPage() %> </td>
              <td>&nbsp;</td>
            </tr>
            <% End If 'opzBanner %>
            <% End If 'opzSliderPagineAdmin%>
            <% '*** ALLEGATI Esterni
			If TipoUtente<100 Then 
				InputStatus =" disabled "  
			End If 'Tipoutente=100 %>
            <tr>
              <th class="text-right"><% rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left">File incluso</th>
              <td colspan="2" ><input <%= InputStatus %> name="FileNome" value="<%= FileNome %>" type="text" id="FileNome" size="70" />
                &nbsp;
                <select class="form-select" <%= InputStatus %> name="FilePos" id="FilePos">
                  <option value="1" <%= selected(1,FilePos) %>>alto</option>
                  <option value="2" <%= selected(2,FilePos) %>>basso</option>
                  <option value="3" <%= selected(3,FilePos) %>>sinistra</option>
                  <option value="4" <%= selected(4,FilePos) %>>destra</option>
                </select></td>
            </tr>
            <% If TipoUtente=100 Then %>
            <tr>
              <td colspan="4"><div class="h_title2">Autorizzazioni (solo per Aldersoft)</div></td>
            </tr>
            <tr>
              <th class="text-right"><%rowcount = rowcount+1 %>
                <%= rowcount %></th>
              <th class="text-left">Permessi</th>
              <td> Autore pagina (AnagraficaID):
                <input name="AnagraficaID" type="text" id="AnagraficaID" value="<%= AnagraficaID %>" size="4" />
                <br class="clear" />
                <input name="PaginaWebmaster" type="checkbox" id="PaginaWebmaster" value="<%= bolTrue %>" <%= checked(PaginaWebmaster,bolTrue) %> />
                &nbsp;pagina Aldersoft da contratto (non conteggiata)<br />
                <input name="GestoreCanc" type="checkbox" id="GestoreCanc" value="<%= bolFalse %>" <%= checked(GestoreCanc,bolFalse) %> />
                &nbsp;pagina non cancellabile <br>
                <input name="GestoreMod" type="checkbox" id="GestoreMod" value="<%= bolFalse %>" <%= checked(GestoreMod,bolFalse) %> />
                &nbsp;pagina non modificabile da gestore</td>
              <td><div class="info">cod. <%= cod1 %>-<%= cod2 %>-<%= cod3 %></div></td>
            </tr>
            <% End If 'TipoUtente %>
            <tr>
              <td colspan="4"><div class="text-center">
                  <% If TipoUtente<100 Then %>
                  <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
                  <% End If %>
                  <input name="CategoriaID" type="hidden" id="CategoriaID" value="<%= CategoriaID %>" />
                  <input type="hidden" name="CategoriaCODold" value="<%= CategoriaCOD %>" >
                  <input name="PageCod" type="hidden" id="PageCod" value="<%= PageCod %>" />
                  <input name="PageID" type="hidden" id="PageID" value="<%= PageID %>" />
                  <input name="MenuParent" type="hidden" id="MenuParent" value="<%= MenuParent %>" />
                  <input name="MenuParent2" type="hidden" id="MenuParent2" value="<%= MenuParent2 %>" />
                  <input name="Titolo" type="hidden" id="Titolo" value="<%= Titolo %>" />
                  <input type="hidden" value="<%= ParamBack %>" name="ParamBack" />
                  <button type="button" class="btn btn-secondary" onClick="window.location.href='<%= BackPage %>'"><%= EtiElenco%> <%= EtiPagine %></button>
                  &nbsp;&nbsp;&nbsp;
                  <button type="submit" class="btn btn-primary"><%= BtnSalvaDati %></button>
                </div></td>
            </tr>
          </table>
        </form>
        <% End If	'errore=0  %>
      </div>
      <!-- content --> 
      <!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"--> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
<!-- #EndEditable -->
</body>
<!-- #EndTemplate -->
</html>
