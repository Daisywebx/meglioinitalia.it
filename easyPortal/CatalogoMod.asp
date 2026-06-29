<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
'*** Aggiornato 21/10/2011 - Categorie multiple e terzo livello
If TipoUtente<30 Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcLiv1 = "Catalogo"
bclink1 = "/easyPortal/AccountCatalogo.asp"

pb_step = 5		'Progress bar

Dim SchedaID
Dim AnagraficaID, PortaleID, PoAzienda
Dim codice, prezzo, sconto
Dim SchNome, SchAnteprima, SchDescr, SchNote, SchColore
Dim CartellaID, ComposizioneID
Dim SchCorrelate, SchTaglie, SchCollezione, SchStagione
Dim arrCorrelate, totCorrelate
Dim arrAccessori, totAccessori
Dim DataInizio, DataFine
Dim SchTxt(3), SchNum(3), SchBool(3),SchUrl(3)
Dim SchVisibile, SchRiservato, SchEvid(3), SchSlideFlash
Dim UltimoRif
Dim SchTxtML, arrValoriTxt
Dim MisureID, nomemis, unita 
Dim EventiID
Dim SQL, rs
Dim conta
Dim rowCount,restartRow
Dim i, y, val
Dim arrCategoria, TotCategoria
Dim CategoriaCanc
Dim MsgCase, MsgTipo, MsgTesto
Dim ParamBack
Dim Tabsel
'*** mappa
Dim indirizzo, Nazione, prov, cap, citta
Dim MostraEtiProv
Dim rsprov, SQLprov, arrProv
Dim JoinSQL
Dim rsNazione, SQLNazione, arrNazioni
Dim Keywords, SchFotoMxDuplica

TabSel = 1

ReDim SchNome(LangMax)
ReDim SchAnteprima(LangMax)
ReDim SchDescr(LangMax)
ReDim SchColore(LangMax)
ReDim SchNote(LangMax)
ReDim SchTxtML(3,LangMax)


If request("save")="1" Then MsgCase = "PaginaSalvata"
SchedaID = FixNumInt(Request("SchedaID"),0)
PortaleID = FixNumInt(Request("PortaleID"), 0)
AnagraficaID = FixNumInt(Request("AnagraficaID"), IDUtente)

ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "save")
ParamBack = ParamPagina(ParamBack, "save")
BackPage = "SchedeElenco.asp?" & ParamBack
rowCount = 1

If Request("error")="1" Then
	azione = "correggi"
	ParamBack = Request("ParamBack")
Else
	If SchedaID=0 Then
		azione = "inserisci"
		SchVisibile = "1"
		MisureID = 0 
		totAccessori = -1
	Else
		azione = "modifica"
	End If
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'*** verifica limite prodotti
If azione="inserisci" AND StoreMaxProd<1000 Then
	SQL = "SELECT count(CatSchede.SchedaID) as conta FROM CatSchede"
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	conta = clng(rs("conta"))
	rs.Close	
	If conta>= StoreMaxProd AND StoreMaxProd<1000 AND TipoUtente<100 Then
		errore = errore+1
		MsgCase = "RaggiuntoLimite"
	End If
End If

If SchedaID=0 Then
	TitoloPagina = "Inserimento nuovo prodotto"
	TitoloPaginaBreve = "Nuovo prodotto"
Else
	TitoloPagina = "Modifica prodotto"
	TitoloPaginaBreve = "Modifica prodotto"
End If

'****Portale 
SQL = "SELECT PortaleID, PoAzienda FROM Portale"
If PortaleID = 0 Then
	SQL = SQL &  " WHERE AnagraficaID=" & AnagraficaID 
Else
	SQL = SQL &  " WHERE PortaleID=" & PortaleID 
End If
'Response.Write(SQL)
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	errore = errore + 1
	msgErrore = etiPortaleAzienda & ": " & msgNoRecords
Else
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
End If
rs.close
TitoloPagina = PoAzienda & " - " & TitoloPagina



If azione="correggi" Then
	codice = Request("SchCod")
	'CategoriaID = Request.Form("CategoriaID")	'attenzione: deve essere da form!!
	CategoriaCOD = Request.Form("Categoria" & extDB)'attenzione: deve essere da form!!
	VariantiID = FixNumInt(Request("VariantiID"),0)
	AnagraficaID = FixNumInt(Request("AnagraficaID"),0)
	PortaleID = FixNumInt(Request("PortaleID"),0)
	MisureID = Request("MisureID")
	prezzo = Request("SchPrezzo")
	sconto = Request("SchSconto")
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			SchNome(i) = Request("SchNome" & i)
			SchAnteprima(i) = Request("SchAnteprima" & i)
			SchDescr(i) = Request("SchDescr" & i)
			SchColore(i) = Request("SchColore" & i)
			SchNote(i) = Request("SchNote"& i)
			For y=1 to 3
				SchTxtML(y,i) = Request("SchTxt"& y &"_"& i)
			Next
		End If
	Next
	CartellaID = Request("ColoriCartellaID")
	ComposizioneID = Request("ComposizioneID")
	SchCorrelate = Request("SchCorrelate")
	SchTaglie = Request("SchTaglie")
	SchStagione= FixNumInt(Request("SchStagione"),0)
	SchCollezione = FixNumInt(Request("SchCollezione"),0)
	For i=1 to 3
		SchTxt(i) = Request("SchTxt"&i)
		SchNum(i) = Request("SchNum"&i)
		SchBool(i) = Request("SchBool"&i)
		SchUrl(i) = Request("SchUrl"&i)
		SchEvid(i) = Request("SchEvid"&i)
	Next
	SchSlideFlash = Request("SchSlideFlash")
	SchVisibile = Request("SchVisibile")
	SchRiservato = Request("SchRiservato") 
	PageID = Request("PageID")
	EventiID = Request("EventiID")
	DataInizio = Request("DataInizio")
	DataFine = Request("DataFine")
	'***Mappa
	nazione = Request("nazione")
	indirizzo = Request("indirizzo")
	cap = Request("cap")
	citta = Request("citta")
	prov = Request("prov")
	If prov="" Then  prov= Request("provincia")
End If 'azione corrreggi

'****Correzione Silvia 19/04/2015 con multicategoria e tblrelazioni svincolato da StoreOpzMappa
If azione="modifica" Then
	JoinSQL = "CatSchede" 
	If opzVarianti=True Then
		JoinSQL = "Varianti RIGHT JOIN " & JoinSQL & " ON Varianti.VariantiID = CatSchede.VariantiID"
	End If
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID"
	If StoreOpzMappa=True Then 
		JoinSQL = "(" & JoinSQL & ") LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID"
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
	JoinSQL = " FROM " & JoinSQL
	SQL = "SELECT CatSchede.*, TblRelazioni.PageID, TblRelazioni.EventiID"	
	If BaseDatiSito = "MySql" Then
		SQL = SQL & ", Categoria.CategoriaCOD, SottoCategoria.SubcatCOD" 
	End If
	If StoreOpzMappa=True Then 
		SQL = SQL & ", MappaCoord.nazione, MappaCoord.indirizzo, MappaCoord.cap, MappaCoord.citta, MappaCoord.provincia, MappaCoord.MappaElencoID, MappaCoord.MappaAreaID"
	End If
	SQL = SQL & JoinSQL
'		SQL = SQL & " FROM (CatSchede LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID"
'	Else
'		SQL = SQL & " FROM CatSchede LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID"	
'	End If
	SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
'	Response.Write(SQL)
'	Response.End
	rs.Open SQL, Connection
	If rs.EOF then
		errore = errore + 1
		MsgCase = "PaginaNonTrovata"
	Else
		AnagraficaID = FixNumInt(rs("AnagraficaID"),0)
		PortaleID = FixNumInt(rs("PortaleID"),0)
		codice = rs("SchCod")
		CategoriaCOD =  rs("Subcat" & extDB)
		If CategoriaCOD="0" OR CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD=rs("Categoria" & extDB)
		CategoriaID = rs("Categoria"& extDB)
		VariantiID = rs("VariantiID")
		MisureID = rs("MisureID")
		prezzo = rs("SchPrezzo")
		sconto = rs("SchSconto")
		CartellaID = rs("ColoriCartellaID")
		ComposizioneID = rs("ComposizioneID")
		SchCorrelate = rs("SchCorrelate")
		SchTaglie = rs("SchTaglie")
		SchStagione= rs("SchStagione")
		SchCollezione = rs("SchCollezione")
		For i=1 to LangMax
			If eval("lang"& i)= True Then
				SchNome(i) = rs("SchNome" & suffix(i))
				SchAnteprima(i) = rs("SchAnteprima" & suffix(i))
				SchDescr(i) = rs("SchDescr" & suffix(i))
				If opzAdvEditor=False AND SchDescr(i)<>"" AND IsNull(SchDescr(i))=False Then 
					SchDescr(i) = Replace(SchDescr(i),"<br>",vbCrLf)
					SchDescr(i) = Replace(SchDescr(i),"<br />",vbCrLf)
					SchDescr(i) = RemoveHtmlTag(SchDescr(i))
				End If
				SchColore(i) = rs("SchColore" & suffix(i))
				SchNote(i) = rs("SchNote" & suffix(i))
				For y=1 to 3
					'Response.Write("SchTxt"& y & "_" & suffix(i) & "<br>")
					If BaseDatiSito = "MSAccess" Then
						SchTxtML(y,i) = rs("SchTxt"& y  & "_" &  suffix(i))
					Else
						SchTxtML(y,i) = rs("SchTxt"& y &  suffix(i))
					End If
				Next
			End If
		Next
		'Response.End
		For i=1 to 3
			SchTxt(i) = rs("SchTxt"&i)
			SchNum(i) = rs("SchNum"&i)
			SchBool(i) = rs("SchBool"&i)
			SchUrl(i) = rs("SchUrl"&i)
		  	SchEvid(i) = rs("SchEvid"&i)
		Next
		SchSlideFlash = rs("SchSlideFlash")
		SchVisibile = rs("SchVisibile")
		SchRiservato = rs("SchRiservato") 
		SchCorrelate = rs("SchCorrelate")
		PageID = rs("PageID")
		EventiID = rs("EventiID")
		DataInizio = rs("SchDataInizio")
		DataFine = rs("SchDataFine")
		If StoreOpzMappa=True Then 
			nazione = rs("nazione")
			indirizzo = rs("indirizzo")
			cap = rs("cap")
			citta = rs("citta")
			prov = rs("provincia")
			MappaElencoID = rs("MappaElencoID")
			MappaAreaID = rs("MappaAreaID")
		End If
		
		Keywords = rs("SchKeywords"&LangArea)
		SchFotoMxDuplica = rs("SchFotoM")
	End If 'rs.EOF
	rs.close

	'*** Categorie multiple e terzo livello
	If CnfStoreCategorieMulti = True Then
		SQL = "SELECT CatSchedexCategoria.ID, Categoria.Categoria"& extDB &", Categoria.CatNome"& LangAreaPred &", Settore.SettoreNome"& LangAreaPred & ", SottoCategoria.Subcat"& extDB &", SottoCategoria.SubcatNome" & LangAreaPred
		SQL = SQL & " FROM ((CatSchedexCategoria LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID)"
		SQL = SQL & " LEFT JOIN SottoCategoria ON CatSchedexCategoria.SubCatID = SottoCategoria.SubcatID"
		SQL = SQL & " WHERE CatSchedexCategoria.SchedaID="& SchedaID 
		SQL = SQL & " ORDER BY CatSchedexCategoria.SchList"
		rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
		If not rs.Eof Then
			arrCategoria = rs.GetRows()
			TotCategoria = UBound(arrCategoria,2)
		Else
			TotCategoria = -1
		End If
		rs.close
	End If
	
	If opzSchedeAccessori=True Then
	  '****Accessori (tipo:1 correlati; 2 accessori; 3 bundle
	  SQL = "SELECT `RelazID` FROM `catschederelaz` WHERE SchedaID="& SchedaID &" AND `Tipo`='2' ORDER BY `List`"
	  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	  If not rs.Eof Then
		  arrAccessori = rs.GetRows()
		  TotAccessori = cint(ubound(arrAccessori, 2))
	  Else
		  TotAccessori = -1
	  End If
	End If
	set rs = Nothing
End If   'azione modifica

'*** verifica/integra dati
If CategoriaCOD="" Then
	CategoriaCOD = Request.Cookies("store")("CategoriaCOD")
End If
If VariantiID=0 Then
	VariantiID = Request.Cookies("store")("VariantiID")
End If
If CartellaID="" OR ISNull(CartellaID) Then
	CartellaID = 0
End If
If SchCorrelate<>"" Then
	arrCorrelate = split(SchCorrelate,"|")
	totCorrelate = Ubound(arrCorrelate)
Else
	totCorrelate = -1
End If
If MisureID="" OR ISNull(MisureID) Then
	MisureID = 0
End If
If VariantiID="" OR ISNull(VariantiID) Then
	VariantiID = 0
End If
For i=1 to 3
	If IsNull(SchBool(i)) OR SchBool(i)="" Then
		SchBool(i) = False
	End If
Next
If azione="inserisci" Then 
	bcLiv2 = "Nuova Scheda"
Else
	TitoloPagina = TitoloPagina & " " & SchNome(LangPred)
End If

'*** Messaggi all'utente
SELECT CASE MsgCase
	CASE "PaginaSalvata"	
	MsgTipo = "msginfo"
	MsgTesto = "<strong>OK!</strong> La Scheda è stata salvata."
	
	CASE "PaginaNonTrovata"	
	MsgTipo = "msgwarning"
	MsgTesto = "<strong>ATTENZIONE</strong> Scheda non trovata."
	
	CASE "RaggiuntoLimite"	
	MsgTipo = "msgwarning"
	MsgTesto = "<strong>ATTENZIONE</strong> E' stato raggiunto il limite delle schede che è possibile inserire."
	
	CASE Else	'Messaggio generico
	MsgTipo = "msgwarning"
	MsgTesto = "<strong>Attenzione!</strong> Non abbandonare la scheda prima di aver salvato i dati."
END SELECT

If opzColore>1 Then ElencoCartelleColori()

defaultTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!--include virtual="/easyStore/custom/arrSchTxt_inc.asp" -->
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= defaultTitle %></title>
<script type="text/javascript">
// RequestObject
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

// Creo l'oggetto XMLHttpRequest   
var http = createRequestObject(); 

function handleResponse() {
  	if(http.readyState == 4 && http.status == 200){
		// variabile che contiene il testo ritornato dallo script
  		var response = http.responseText;
    		if(response) { 
 			// UPDATE ajaxTest content
  			//alert(response); // debug
			document.getElementById("ElencoMarche").innerHTML = response;
  			//document.getElementById("ElencoTaglie").innerHTML = response;
  		    }  	
    }
}

//function AggiornaElencoTaglie(strMisureID)
//{
//	 var strSchTaglie = "<%= SchTaglie %>";
//	 //settore = settore.substring(0,3);
//     http.open("post", "/easyStore/misure/TaglieForm_ajx.asp?MisureID=" + strMisureID + "&t=" +strSchTaglie);
//     http.onreadystatechange = handleResponse;
//     http.send(null);     
//}

function AggiornaElencoMarche(action)
{
	 var settore = action;
	 settore = settore.substring(0,3);
     http.open("post", "/easyAdmin/Varianti/VarList_ajx.asp?VariantiID=<%= VariantiID %>&cod=" + action);
     http.onreadystatechange = handleResponse;
     http.send(null);
	 <% If TipoUtente=999 Then %>
    // if (settore=='102'){
//	  CampiOpzNascondi();
//	  }
//    else{
//	  CampiOpzMostra();
//    }
     
     <% End If %>
}



</script>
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
          <!--include virtual="/easyPortal/menu/TabCatalogo_inc.asp"-->
          <% If errore>1 Then %>
          <div class="msgwarning">
            <% If conta >= StoreMaxProd Then %>
            <p>E' stato raggiunto il numero massimo di prodotti che  possibile inserire&quot;</p>
            <% Else %>
            <p>ATTENZIONE!<strong> La scheda richiesta non esiste</strong> !</p>
            <% End If %>
          </div>
          <% Else %>
          <!--          <div id="avviso" class="<%= MsgTipo %>">
            <p id="avvisotxt"><%= MsgTesto %></p>
          </div>-->
          
		  <% If PortaleID=0 Then %>
		
		<div class="text-center">Attenzione: la tua iscrizione non è ancora completa!<br>
        Prima di inserire prodotti occorre completare i dati della tua pagina<br>
<br>

     
        <button type="button" onClick="goToURL('parent','/easyPortal/AccountAzienda.asp');return false" class="btn btn-lg btn-warning"><%= etiPortaleAzienda %></button></div>
        
        
        <% Else %>

          <form action="/easyStore/SchedeAgg.asp" method="post" name="ModificaDati" id="ModificaDati"  onClick="javascript:document.getElementById('avviso').className='msgwarning';document.getElementById('avvisotxt').innerHTML='<strong>Attenzione!</strong> Non abbandonare la pagina prima di aver salvato i dati.'">
            <div class="no-table-xs">
              <table class="table">
                <tr>
                  <th class="hidden"><%= rowCount %>&nbsp;
                    <% rowCount=rowCount+1 %></th>
                  <th class="th-label"><%= EtiCategorie %></th>
                  <td class="th-help"><%= FncIconRequired%></td>
                  <td ><% strSelect_onChange = " onchange=""AggiornaElencoMarche(this.value); return false;""" %>
                  <% SelectCategoriaAll2 "CategoriaCod", ModuloID, True %>

                  
                  </td>
                </tr>
                <% If opzVarianti=True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= EtiVarianti %></th>
                  <td class="th-help">&nbsp;</td>
                  <td><div id="ElencoMarche"><% strSelect_onChange = "" %>
                  <!--#include virtual="/easyAdmin/varianti/VarList_inc.asp"--></div></td>
                </tr>
                <% End If %>
                <% If opzSchGender = True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiCollezioni %></th>
                  <td class="th-help">&nbsp;</td>
                  <td><select name="SchCollezione" class="form-control">
                      <option value="0">-</option>
                      <% For y=0 to ubound(arrCollection,2) %>
                      <option value="<%= arrCollection(0,y) %>" <%= selected(SchCollezione, arrCollection(0,y)) %>><%= arrCollection(1,y) %></option>
                      <% Next %>
                  </select></td>
                </tr>
                <% End If 'opzSchGender %>
                <% If opzSchStagione = True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiStagioni %></th>
                  <td class="th-help">&nbsp;</td>
                  <td><select name="SchStagione"  class="form-control">
                      <option value="0">-</option>
                      <% For y=0 to ubound(arrStagione,2) %>
                      <option value="<%= arrStagione(0,y) %>" <%= selected(SchStagione, arrStagione(0,y)) %>><%= arrStagione(1,y) %></option>
                      <% Next %>
                  </select></td>
                </tr>
                <% End If 'opzSchStagione %>
                <% If SchCodVedi = True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= lcodice %></th>
                  <td class="th-help"><%= FncIconRequired%></td>
                  <td >&nbsp;
                  <input name="SchCod" type="text" class="form-control" value="<%= codice %>" size="20" /></td>
                </tr>
                <% End If 'SchCodVedi = True %>
                <tr>
                  <th nowrap="nowrap" class="hidden"><%= rowCount %>
                    <% If ModLingue>1 Then %>
                    .<%= i %>
                    <% End If %>
                    <% rowCount=rowCount+1 %>
                  </th>
                  <th class="th-label" >Nome Prodotto</th>
                  <td class="th-help"><%= FncIconRequired%></td>
                  <td><input name="SchNome1" type="text" class="form-control" id="SchNome1" value="<%= SchNome(1) %>" placeholder="Aggiungi un nome al prodotto"></td>
                </tr>
                <% 
				'**** Campi facoltativi
       	For i=1 to 3 
			 If LSchTxt(i)<>"" Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1 %></th>
                  <th class="th-label" ><%= LSchTxt(i) %></th>
                  <td class="th-help">&nbsp;</td>
                  <td><% If SchTxtType(i)="select" Then %>
                    &nbsp;
                    <select name="SchTxt<%= i %>" class="form-control">
                      <option value="0">-</option>
                      <% For i_txt=0 to ubound(eval("arrSchTxt" & i),2) %>
                      <% If eval("arrSchTxt" & i)(1,i_txt)<>"" Then %>
                      <option value="<%= eval("arrSchTxt" & i)(0,i_txt) %>" <%= selected(SchTxt(i), eval("arrSchTxt" & i)(0,i_txt)) %>><%= eval("arrSchTxt" & i)(1,i_txt) %></option>
                      <% End If %>
                      <% Next %>
                    </select>
                    <% ElseIf SchTxtType(i)="checkbox" Then 
						If SchTxt(i)<>"" Then arrValoriTxt = split(SchTxt(i),",") %>
                    <% For i_txt=0 to ubound(eval("arrSchTxt" & i),2) %>
                    <div class="col33">
                      <input name="SchTxt<%= i %>" type="checkbox" id="SchTxt<%= i %>" value="<%= eval("arrSchTxt" & i)(0,i_txt) %>"  <%= SimpleArrayChecked(eval("arrSchTxt" & i)(0,i_txt), arrValoriTxt) %>/>
                      <%= eval("arrSchTxt" & i)(1,i_txt) %></div>
                    <% Next %>
                    <% Else %>
                    <input placeholder="es. Nuovo arrivo" name="SchTxt<%= i %>" type="text" class="form-control" id="SchTxt<%= i %>" value="<%= SchTxt(i) %>" />
                  <% End If %></td>
                </tr>
                <% End If 
		Next
				
				 %>
               
                
                <% If SchAnteprimaVedi=True AND TipoUtente=999 Then %>
                <tr>
                  <th valign="top" nowrap="nowrap"  class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1 %>
                    <% If ModLingue>1 Then %>
                    .<%= i %>
                    <% End If %></th>
                  <th class="th-label" ><%= EtiPreview %></th>
                  <td class="th-help" >&nbsp;</td>
                  <td ><textarea name="SchAnteprima<%= i %>" cols="70" rows="2" class="bordo" id="SchAnteprima<%= i %>"><%= SchAnteprima(i) %></textarea>
                  <% CheckLunghezzaTesto "SchAnteprima"& i, 250 %></td>
                </tr>
                <% End If 'SchAnteprima %>
                <% If SchDescrVedi=True Then %>
                <tr>
                  <th valign="top" nowrap="nowrap"  class="hidden"><%=rowCount%>
                    <% If ModLingue>1 Then %>
                    .<%= i %>
                    <% End If %></th>
                  <th valign="top" class="th-label" ><p><%= etiDescrizione %> </p>
                  </th>
                  <td valign="top" class="th-help">
                  
                  <% MsgHelpTesto = "scrivi in questo campo la descrizione del prodotto" %>
                    <%= FncIconHelp(MsgHelpTesto) %>
                  
                  </td>
                  <td><textarea name="SchDescr1" cols="90" rows="20" id="SchDescr1"><%= SchDescr(1) %></textarea></td>
                </tr>
                <% rowCount=rowCount+1%>
                <% End If 'SchDescrVedi=True %>
                <%
				'***Campi opzionali testo multilingua
				 For y=1 to 3 
			 		If LSchTxtML(y,i)<>"" Then %>
                <tr>
                  <th nowrap="nowrap" class="hidden"><%=rowCount%>
                    <% If ModLingue>1 Then %>
                    .<%= i %>
                    <% End If %>
                    <% rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= LSchTxtML(y,i) %></th>
                  <td class="th-help">&nbsp;</td>
                  <td ><textarea name="SchTxt<%= y %><%= suffix(i) %>" id="SchTxt<%= y %><%= suffix(i) %>" cols="70" rows="2"><%= SchTxtML(y,i) %></textarea></td>
                </tr>
                <% End If %>
                <% Next %>

                <tr>
                  <th nowrap="nowrap" class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th class="th-label"><%= LColore %></th>
                  <td class="th-help"><% MsgHelpTesto = "separa i colori con punto e virgola, esempio:   <strong>bianco;verde;blu</strong>" %>
                    <%= FncIconHelp(MsgHelpTesto) %></td>
                  <td>
                    <input name="SchColore1" id="SchColore1" type="text" class="form-control" value="<%= SchColore(1) %>"></td>
                </tr>

                <% If SchNoteVedi=True Then %>
                <tr>
                  <th nowrap="nowrap" class="hidden"><%=rowCount%>
                    <% If ModLingue>1 Then %>
                    .<%= i %>
                    <% End If %></th>
                  <th class="th-label" ><%= lNote %></th>
                  <td class="th-help">&nbsp;</td>
                  <td >&nbsp;
                    <textarea rows="3" id="SchNote<%= i %>" class="form-control" name="SchNote<%= i %>" cols="50"><%= SchNote(i) %></textarea>
                  <% CheckLunghezzaTesto "SchNote"& i, 250 %></td>
                </tr>
                <% rowCount=rowCount+1 %>
                <% End If  'SchNoteVedi=True %>
                <% If opzComposizione=True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th nowrap="nowrap" class="th-label" ><%= EtiComposiz %><br /></th>
                  <td class="th-help">&nbsp;</td>
                  <td>&nbsp;
                  <% 
				  '*** creaSelectArr(nomeSelect, nomeArray, stileArray, nValoreSel) 
				  CreaComposizAllArr(0)
				  creaSelectArr "ComposizioneID", arrComposiz, "", ComposizioneID
				  %></td>
                </tr>
                <% End If %>
                <% If opzModelli=True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th nowrap="nowrap" class="th-label" ><%= EtiModelli %><br /></th>
                  <td class="th-help">&nbsp;</td>
                  <td ><!--#include virtual="/easyStore/modello/ModelloCheckbox.asp"--></td>
                  
                </tr>
                <% End If %>
                <%  If opzMisure=True Then%>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiUnitaMisure %> <br /></th>
                  <td class="th-help">&nbsp;</td>
                  <td >&nbsp; 
                  <!--#include virtual="/easyStore/misure/MisureList_inc.asp"--></td>
                </tr>
                <% End If %>
                <% If opzTaglie=True AND opzTaglieAvanzate = False Then 'se True le taglie sonso specificate in dettaglio prodotti %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                  <% rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= LTaglie %> </th>
                  
                  
                                    
                  <td class="th-help"><% MsgHelpTesto = "separa le taglie con punto e virgola, esempio:   <strong>S;M;L;XL;XXL</strong>" %>
                    <%= FncIconHelp(MsgHelpTesto) %>	
                  <td><input name="SchTaglie" type="text" class="form-control" value="<%= SchTaglie %>" size="50" /></td>
                </tr>
                <% End If 'opzTaglie=True AND opzTaglieAvanzate = False %>
                <% If CnfStoreCategorieParamOpz = True Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" >Filtri di categoria<br></th>
                  <td class="th-help">&nbsp;</td>
                  <td><div id="configuratore">
                      <% Server.Execute "/easyStore/SchedeParametriOpz.asp" %>
                  </div></td>
                </tr>
                <% End If 'CnfStoreCategorieParamOpz = True 
		
		
        For i=1 to 3 %>
                <% If LSchNum(i)<>"" Then %>
                <tr>
                  <th class="hidden"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= LSchNum(i) %></th>
                  <td class="th-help">&nbsp;</td>
                  <td>&nbsp;
                    <% If SchNumType(i)="select" Then %>
                    <select name="SchNum<%= i %>">
                      <option value="0">-</option>
                      <% For y=0 to ubound(eval("arrSchNum" & i),2) %>
                      <% If eval("arrSchNum" & i)(1,y)<>"" Then %>
                      <option value="<%= eval("arrSchNum" & i)(0,y) %>" <%= selected(SchNum(i), eval("arrSchNum" & i)(0,y)) %>><%= eval("arrSchNum" & i)(1,y) %></option>
                      <% End If %>
                      <% Next %>
                    </select>
                    <% Else %>
                    <input name="SchNum<%= i %>" type="text" class="bordo" id="SchNum<%= i %>" size="8" value="<%= SchNum(i) %>" />
                  <% End If %></td>
                </tr>
                <% End If %>
                <% Next %>
                <%  For i=1 to 3 %>
                <% If LSchBool(i)<>"" Then %>
                <tr>
                  <th class="hidden"><%=rowCount%></th>
                  <th class="th-label" ><%= LSchBool(i) %>
                  <% rowCount=rowCount+1%></th>
                  <td colspan="2">&nbsp;
                    <input name="SchBool<%= i %>" type="Checkbox" value="1" <%= checked(1, SchBool(i)) %> />
                  &nbsp;<%= SchBolCampi(1,i) %></td>
                </tr>
                <% End If %>
                <% Next %>
                <% If SchPrezzoVedi=True AND SchMultiProd = False Then %>
                <tr>
                  <th class="hidden"><%=rowCount%><%rowCount=rowCount+1%></th>
                  <td class="th-label hidden-xs prezzo"><%= LPrezzo %>&nbsp;</td>
                  <th class="hidden-xs">&nbsp;</th>
                  <td><span class="visible-xs pull-left"><strong><%= LPrezzo %></strong>&nbsp;</span>
             <input name="SchPrezzo" type="text" class="form-control" id="SchPrezzo" style="max-width:100px; display:inline-block;" value="<%= Prezzo %>" />&nbsp;
                  Euro</td>
                </tr>
                <tr>
                  <th class="hidden"><%=rowCount%><% rowCount=rowCount+1%></th>
                  <td class="th-label hidden-xs sconto"><%= LSconto %>&nbsp;</td>
                  <th class="hidden-xs">&nbsp;</th>
                  <td><span class="visible-xs pull-left"><strong><%= LSconto %></strong>&nbsp;</span>
                    <input name="SchSconto" type="text" class="form-control" id="SchSconto" style="max-width:100px; display:inline-block;" value="<%= SchSconto %>" />&nbsp;
                  %</td>
                </tr>
                <% Else %>
                <input type="hidden" name="SchPrezzo" id="SchPrezzo" value="<%= Prezzo %>" />
                <input name="SchSconto" type="hidden" id="SchSconto" value="<%= Sconto %>" />
                <% End If %>
                <% If SchDataVedi=True Then %>
                <% End If %>
                <% For i= 1 to 3 %>
                <% If LSchUrl(i)<>"" Then %>
                <tr>
                  <th class="hidden"><%=rowCount%></th>
                  <th class="th-label" ><%= LSchUrl(i) %>
                  <%rowCount=rowCount+1%></th>
                  <td class="text-center"><% MsgHelpTesto = "Inserire qui il <strong>codice di condivisione</strong> suggerito dal sito di riferimento (es. YouTube, Vimeo).<br>Per YouTube: <em>Condividi</em>" %><%= FncIconHelp(MsgHelpTesto) %></td>
                  <td><textarea name="SchUrl<%= i %>" cols="50" rows="2" class="form-control" id="SchUrl<%= i %>"><%= SchUrl(i) %></textarea>
                    <br>
                  <span class="info">es. https://youtu.be/o1u681dT3pE</span></td>
                </tr>
                <% End If 'LSchUrl(i)<>""%>
                <% Next %>
              </table>
            </div>
            <div class="text-center">
              <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
              <input name="SchedaID" type="hidden" value="<%= SchedaID %>">
              <input name="SchVisibile" type="hidden" value="<%= SchVisibile %>">
              <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>"><% If azione="inserisci" Then %> <button class="btn btn-lg btn-primary">+ aggiungi immagini</button><% Else %>

              <button class="btn btn-lg btn-primary"><%= btnsubmit %></button><% End If %>

            </div>
          </form> <% End If 'portaleID = 0%>
          <% End If 'errore = 0%>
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
<!-- #BeginEditable "scripting" -->
  <% If opzAdvEditor=True Then %>
  <script src="/ckeditor/ckeditor.js"></script> 
  <script src="/ckeditor/adapters/jquery.js"></script> 
  <script>
    <!--
    $( document ).ready( function() {
		CKEDITOR.env.isCompatible = true;
		<% For i = 1 to LangMax %>
         $( 'textarea#SchDescr<%= i %>' ).ckeditor({
		 <% If TipoUtente<100 Then %>
		 customConfig: '/CKEditor/config_basic.js'
		 <% End If %>
		});

		<% Next %>
    } );
    -->
    </script>
  <% End If ''' opzAdvEditor %>
  <!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->