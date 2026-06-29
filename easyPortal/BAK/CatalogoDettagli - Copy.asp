<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<%
If TipoUtente<30 Then
	Response.Redirect "/entra"
End If 

ModuloID = 2

bcLiv2 = "Elenco Schede"
TitoloPagina = "Righe dettaglio/prezzi"
defaultTitle = CDSN & " "& etiPDC &": " & TitoloPagina
TabSel = 2

Dim SchedaID
Dim ProdottoID, FotoExtraID
Dim SchNome, SchCod, ProdUM
Dim ProdPrezzo, ProdIva, ProdSconto, ProdPrezzoScontato
Dim ProdListino1, ProdListino2, ProdListino3
Dim ProdSconto1, ProdSconto2, ProdSconto3
Dim ProdPrezzoScheda
Dim ProdMinord, ProdMaxOrd, ProdFSped, ProdDisponibilitaSel
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
Dim MisureID, ProdMisure, arrValueMis
Dim arrMisNome, arrMisUnita, MisNPar, MisTipo
Dim strColori, strTaglie
Dim CartellaID, SchedaCartellaID
Dim arrTaglieDisp, TotTaglieDisp, i_taglia
Dim arrTaglie, TotTaglie
Dim ValMagazzinoTaglie
Dim arrColoriDisp, i_colore
Dim ProdTipoTrasporto
Dim ProdTxt(3), ProdNum(3), ProdBool(3)
Dim DataInizio, DataFine
Dim i
Dim newrecord 'serve per sapere se la scheda  ancora vuota o no
Dim bg, rowcount
Dim SQL, rs
Dim arrRecord, TotRecord
Dim arrFoto, TotFoto
Dim ParamBack
Dim NomeFileIco
Dim BtnStile, BtnStileToggle
Dim Tabsel
'***Taglie
Dim arrCirconferenza, arrCoppe
Dim valcampo
Dim x_column, y_row
Dim yConta
Dim n

CartellaID = 0

SchedaID = FixNumInt(Request("SchedaID"),0)
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ProdottoID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")

If SchedaID = 0 Then errore = errore + 1

If errore=0 Then
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  '*** Dati generali scheda
  SQL = "SELECT CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchTaglie, CatSchede.ColoriCartellaID, CatSchede.SchColore"& LangAreaPred 
  SQL = SQL & " FROM CatSchede"
  SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
  'Response.Write SQL
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
  If Not rs.EOF Then
	  SchCod = rs("SchCod")
	  SchNome = rs("SchNome" & LangAreaPred)
	  strColori = rs("SchColore" & LangAreaPred)
	  SchedaCartellaID = FixNumInt(rs("ColoriCartellaID"),0)
	  strTaglie = rs("SchTaglie")
	  TitoloPagina = TitoloPagina & " - " & SchNome
  End If
  rs.close
  
  'ATTENZIONE!!! Devo considerare anche i prodotti non visibili quindi non posso usare TotRigheProdotti
  SQL = "SELECT COUNT(ProdottoID) as conta FROM CatProdotti WHERE SchedaID=" & SchedaID
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
  TotRigheProdotti = cdbl(rs("conta"))
  rs.close
  
  If opzMagazzino=True AND opzTaglieAvanzate = True Then
	  SQL = "SELECT CatProdottixDisp.ProdottoID, CatProdottixDisp.Taglia, CatProdottixDisp.Colore, CatProdottixDisp.DispMagazzino "
	  SQL = SQL & " FROM CatProdottixDisp INNER JOIN CatProdotti ON CatProdottixDisp.ProdottoID = CatProdotti.ProdottoID"
	  SQL = SQL & " WHERE CatProdotti.SchedaID=" & SchedaID
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  If rs.EOF Then
		  TotTaglie = -1
	  Else
		  arrTaglie = rs.GetRows()
		  TotTaglie = UBOUND(arrTaglie,2)
		  
	  End If
	  rs.close
  End If
  
  '*** Parametri di misura
  If opzMisure=True Then
	  SQL = "SELECT CatMisure.MisureID, MisNome_"& l(LangPred)&", MisUnita, MisUnitaAlt, MisTipo, MisNPar, SchDataInizio, SchDataFine  FROM CatSchede LEFT JOIN CatMisure ON CatSchede.MisureID = CatMisure.MisureID WHERE CatSchede.SchedaID="& SchedaID
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
	  If Not rs.EOF Then
		MisureID = rs("MisureID")
		arrMisNome = rs("MisNome_" & l(LangPred))
		arrMisUnita = rs("MisUnita")
		MisNPar = rs("MisNPar")
		MisTipo = rs("MisTipo")
		SchDataInizio = rs("SchDataInizio")
	  	SchDataFine = rs("SchDataFine")
	  End If
	  rs.close
	  If arrMisNome<>"" Then arrMisNome = Split(arrMisNome, "|")
	  If arrMisUnita<>"" Then arrMisUnita = Split(arrMisUnita, "|")
  End If
  
  '***Array Valori impostati da Scheda
  If strTaglie<>"" Then 
	  arrTaglieDisp = split(strTaglie,"|")
	  TotTaglieDisp = Ubound(arrTaglieDisp)
  Else
	  TotTaglieDisp = -1
  End If
  If strColori<>"" Then arrColoriDisp = split(strColori,"|")  
  
  '***Immagini per riga dettaglio/prezzi
  If ProdFototExtra=True Then
	  SQL = "SELECT FotoExtraID, FotoM, FotoT"& LangAreaPred&" FROM FotoExtra WHERE SchedaID="& SchedaID
	  SQL = SQL & " ORDER BY FotoList"
	  rs.Open SQL, connection
	  If not rs.EOF Then
		  arrFoto = rs.GetRows
		  TotFoto = cint(UBOUND(arrFoto, 2))
	  Else
		  TotFoto = -1
	  End If
	  rs.close
  Else
	  TotFoto = -1
  End If
End If		'errore = 0

If SchedaCartellaID=999 Then ElencoCartelleColori()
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
<script language="javascript" type="text/javascript">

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
		// variabile che contiene il testo ritornato dall oscript PHP
  		var response = http.responseText;
    		if(response) { 
 			// UPDATE ajaxTest content
  			//alert(response); // debug
  			document.getElementById("ElencoTaglie").innerHTML = response;
  		    }  	
    }
}

function AggiornaElencoTaglie(strMisureID)
{
	 //settore = settore.substring(0,3);
     http.open("post", "/easyStore/misure/TaglieForm_ajx.asp?MisureID=" + strMisureID); //+ "&t=" +<%'= ProdMisure %>
     http.onreadystatechange = handleResponse;
     http.send(null);     
}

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
          
          <!--#include virtual="/easyUsers/menu/breadcrumbs_inc.asp"--> 
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <div class="tabbox">
            <div class="tab-content clearcont">
              <p>Questa pagina gestisce l'inserimento e la modifica delle diverse righe di dettaglio/prezzi all'interno della scheda: <strong><%= SchNome %></strong></p>
              <ul>
                <li>Per ogni riga è <strong>obbligatorio indicare o il codice o la descrizione</strong>. </li>
                <li>Clicca sulla freccia a sinistra di ciascuna riga<strong> per gestire dettagli aggiuntivi</strong>. </li>
                <li>Prezzo:
                  <% If opzPrezzoImponibile = True Then %>
                  inserire <strong>solo imponibile</strong><br>
                  Verrà calcolato automaticamente il prezzo da mostrare al pubblico aggiungendo l'IVA, quando richiesto.
                  <% Else %>
                  inserire prezzo <strong>comprensivo di IVA</strong>.<br>
                  Imponibile ed IVA verranno mostrati al pubblico scorporati quando richiesto")
                  <% End If %>
                </li>
                <% If opzMagazzino=True AND opzTaglieAvanzate = True Then %>
                <li> <span class="evidword">ATTENZIONE!</span> Taglie e colori sono definiti in <a href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>">Aggiungi/Modifica Scheda</a></li>
                <% End If %>
              </ul>
              <%  If errore>0 Then %>
              <div class="msgwarning">
                <p>Nessuna scheda selezionata</p>
              </div>
              <% Else %>
              
              <!-- INIZIO inserimento nuova riga -->
              <form action="/easyStore/ProdAgg.asp" class="form-horizontal" method="post" name="FrmProdRiga_0" id="FrmProdRiga_0">
                <div class="panel panel-default">
                  <div class="panel-heading bg-arancio">
                    <h4 class="panel-title">Inserisci nuova riga di dettaglio</h4>
                  </div>
                  <table cellpadding="2" cellspacing="1" class="table table-condensed table-striped">
                    <thead>
                      <tr>
                        <th><% If ProdCodVedi=True Then %>
                          <%= lcodice %> <%= FncIconHelp("Occorre inserire per ciascuna riga di dettaglio <strong>o il codice o la descrizione</strong>") %>
                          <% End If %></th>
                        <th><%= ldescr %> <%= FncIconHelp("Breve descrizione della riga prodotto.<br><strong>" &MaxCharMsg &"100</strong>.") %></th>
                        <% If ProdPrezzoVedi=True Then %>
                        <th><div class="row">
                            <div class="col-sm-8"><%= lprezzo %>
                              <% If opzPrezzoImponibile = True Then %>
                              <%= FncIconHelp("Inserire <strong>solo imponibile</strong><br>Verrà calcolato automaticamente il prezzo da mostrare al pubblico aggiungendo l'IVA, quando richiesto.") %>
                              <% Else %>
                              <%= FncIconHelp("Inserire prezzo <strong>comprensivo di IVA</strong>.<br>Imponibile ed IVA verranno mostrati al pubblico scorporati quando richiesto") %>
                              <% End If %>
                            </div>
                            <div class="col-sm-4">
                              <% If ProdScontoVedi=True Then %>
                              <%= lsconto %> <%= FncIconHelp("Inserire lo <strong>sconto in percentuale</strong>") %>
                              <% End If %>
                            </div>
                          </div>
                          
                          <!--row--> </th>
                        <% End If 'ProdPrezzoVedi%>
                        <th class="text-right"><%'= etiAzioni %></th>
                      </tr>
                    </thead>
                    <tbody>
                      <tr>
                        <td><% If ProdCodVedi=True Then %>
                          <input name="ProdCod" type="text" size="14" />
                          <% End If %></td>
                        <td><div class="form-group">
                            <% If ModMultiLingua=True Then %>
                            <div class="col-sm-1"><img src="/easyAdmin/images/flag_<%= l(LangPred) %>.png" width="20" height="20" alt="<%= ltxt(LangPred) %>" /></div>
                            <% End If %>
                            <div class="col-sm-11">
                              <input name="ProdNome<%= LangPred %>" style="float:left;" id="ProdNome<%= LangPred %>" type="text" class="form-control" />
                              <div id="chars"></div>
                              <% CheckLunghezzaTesto "ProdNome"& LangPred, 100 %>
                            </div>
                          </div></td>
                        <% If ProdPrezzoVedi=True Then %>
                        <td><div class="row">
                                                        <div class="col-sm-8">
                              <input name="ProdPrezzo" type="text" class="form-control" id="ProdPrezzo" value="" style="width:calc(100% - 30px);display:inline-block;" />
                              &#8364; </div>
                            <div class="col-sm-4">
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto" class="form-control" type="text" id="ProdSconto" style="width:40px;display:inline-block;" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% If ProdListino1Utente<999 Then %>
                          <div class="row bg-info">
                            <div class="col-sm-3 piccolo"><%= Listino1Eti %></div>
                            <div class="col-sm-5">
                              <input name="ProdListino1" type="text" id="ProdListino1" size="6" />
                              &#8364;</div>
                            <div class="col-sm-4">
                              <% If ListinoOffertaTemp = "ProdListino1" Then %>
                              <a title="Cambia Impostazione" data-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                              <% If SchDataInizio<>"" Then %>
                              &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                              <% Else %>
                              &nbsp; &nbsp;<em>nessuna data impostata</em>
                              <% End If %>
                              </span></a>
                              <% End If %>
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto1" type="text" id="ProdSconto1" style="width:40px;display:inline-block;" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% End If %>
                          <% If ProdListino2Utente<999 Then %>
                          <div class="row bg-msgconfirm">
                            <div class="col-sm-3 piccolo"><%= Listino2Eti %></div>
                            <div class="col-sm-5">
                              <input name="ProdListino2" type="text" id="ProdListino2" size="6" />
                              &#8364;</div>
                            <div class="col-sm-4">
                              <% If ListinoOffertaTemp = "ProdListino2" Then %>
                              <a title="Cambia Impostazione" data-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                              <% If SchDataInizio<>"" Then %>
                              &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                              <% Else %>
                              &nbsp; &nbsp;<em>nessuna data impostata</em>
                              <% End If %>
                              </span></a>
                              <% End If %>
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto2" type="text" id="ProdSconto2" style="width:40px;display:inline-block;" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% End If %>
                          <% If ProdListino3Utente<999 Then %>
                          <div class="row bg-msgwarning">
                            <div class="col-sm-3 piccolo"><%= Listino3Eti %></div>
                            <div class="col-sm-5">
                              <input name="ProdListino3" type="text" id="ProdProdListino3Listino2" size="6" />
                              &#8364;</div>
                            <div class="col-sm-4">
                              <% If ListinoOffertaTemp = "ProdListino3" Then %>
                              <a title="Cambia Impostazione" data-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                              <% If SchDataInizio<>"" Then %>
                              &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                              <% Else %>
                              &nbsp; &nbsp;<em>nessuna data impostata</em>
                              <% End If %>
                              </span></a>
                              <% End If %>
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto3" type="text" id="ProdSconto3" style="width:40px;display:inline-block;" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% End If %></td>
                        <% End If 'ProdPrezzoVedi %>
                        <td class="text-right"><input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                          <input name="SchedaID" type="hidden" id="SchedaID" value="<%= SchedaID %>" />
                          <input type="hidden" name="strTaglie" value="<%= strTaglie %>" />
                          <input type="hidden" name="strColori" value="<%= strColori %>" />
                          <button type="submit" class="btn btn-sm btn-primary"><i class="fa fa-plus"></i> &nbsp;<%= etiInserisci %></button></td>
                      </tr>
                    </tbody>
                  </table>
                </div>
                <!--panel-->
              </form>
              <!-- INIZIO ELENCO RIGHE -->
              <% 
If TotRigheProdotti=0 Then 
	Response.Write("<div class=""msginfp""><p>Nessuna riga di dettaglio/prezzi inserita</p></div>")
Else
%>
              <div class="panel panel-default" id="elencoprodotti">
                <div class="panel-heading bg-azzurro">
                  <h4 class="panel-title">Righe dettaglio/prezzi inserite: <strong><%= TotRigheProdotti %></strong></h4>
                </div>
                <div class="panel-body">
                  <table cellpadding="2" cellspacing="1" class="table table-condensed table-striped">
                    <thead>
                      <tr>
                        <th colspan="2">ProdottoID&nbsp;<a title="Ordina righe per data inserimento" data-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=ID"><i class="fa fa-sort-numeric-asc"></i></a></th>
                        <th>List</th>
                        <th><% If ProdCodVedi=True Then %>
                          <%= lcodice %> &nbsp;<a title="Ordina righe per Codice" data-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=Cod"><i class="fa fa-sort-alpha-asc"></i></a>
                          <% End If %></th>
                        <th><%= ldescr %>&nbsp;<a title="Ordina righe per Descrizione" data-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=Nome<%= LangAreaPred %>"><i class="fa fa-sort-alpha-asc"></i></a> </th>
                        <% If ProdPrezzoVedi=True Then %>
                        <th> <div class="row">
                            <div class="col-sm-8"><%= lprezzo %>&nbsp;<a title="Ordina righe per Prezzo (crescente)" data-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=Prezzo"><i class="fa fa-sort-amount-asc"></i></a></div>
                            <div class="col-sm-4">
                              <% If ProdScontoVedi=True Then %>
                              <%= lsconto %>
                              <% End If %>
                            </div>
                          </div>
                          
                          <!--row--> </th>
                        <% End If 'ProdPrezzoVedi %>
                        <th colspan="3" class="text-center"><%= etiAzioni %></th>
                      </tr>
                    </thead>
                    <tbody>
                      <%
  '***Elenco dettagli
  SQL = "SELECT CatProdotti.* , FotoExtra.FotoM"
  SQL = SQL & " FROM CatProdotti LEFT JOIN FotoExtra ON CatProdotti.FotoExtraID=FotoExtra.FotoExtraID"
  SQL = SQL & " WHERE CatProdotti.SchedaID="& SchedaID
  SQL = SQL & " ORDER BY ProdList"
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If Not rs.EOF Then
  	rowcount = 0
	Do While Not rs.EOF 
		rowcount = rowcount + 1
		ProdottoID = rs("ProdottoID")
		FotoExtraID = rs("FotoExtraID")
		ProdMisure = rs("ProdMisure")
		ProdTipoTrasporto = rs("ProdTipoTrasporto")
		For i=1 to 3
			ProdTxt(i) = rs("ProdTxt"&i)
			ProdNum(i) = rs("ProdNum"&i)
			ProdBool(i) = rs("ProdBool"&i)
		Next
		DataInizio = rs("ProdData1")
		DataFine = rs("ProdData2")
		ProdPrezzo = rs("ProdPrezzo")
		ProdSconto = FixNumInt(rs("ProdSconto"),0)
		ProdListino1 = rs("ProdListino1")
		ProdListino2 = rs("ProdListino2")
		ProdListino3 = rs("ProdListino3")
		ProdSconto1 = FixNumInt(rs("ProdSconto1"),0)
		ProdSconto2 = FixNumInt(rs("ProdSconto2"),0)
		ProdSconto3 = FixNumInt(rs("ProdSconto3"),0)
		ProdPrezzoScheda = rs("ProdPrezzoScheda")
		ProdIva = FixNumInt(rs("ProdIva"),percIva)
		ProdUM = rs("ProdUM")
		ProdMinord = rs("ProdMinOrd")
		ProdMaxOrd = rs("ProdMaxOrd")
		ProdGiacenza = rs("ProdGiacenza")
		ProdGiacenzaVerifica = rs("ProdGiacenzaVerifica")
		ProdFuoriProduzione = rs("ProdFuoriProduzione")
		ProdFSped = rs("ProdFSped")
		ProdDisponibilitaSel = rs("ProdDisponibilita")
		CartellaID = rs("ProdColoriCartellaID")
		'***Eleborazione dati
		If request("ProdottoID")= cstr(ProdottoID) Then 
			bg = " class=""success"""
		Else
			bg = ""
		End If
		If ProdSconto="" OR IsNull(ProdSconto) Then ProdSconto = 0
		If FotoExtraID="" OR IsNull(FotoExtraID) Then FotoExtraID = 0
		If ProdMinord=0 OR IsNull(ProdMinord) Then ProdMinord = 1 
		If ProdPrezzo<>"" AND (ProdSconto)>0 Then ProdPrezzoScontato = formatNumber((((100-ProdSconto)*ProdPrezzo)/100),2,-2,0,-1)
		If ProdPrezzoScheda=bolTrue Then 
			BoxStile = " msgerror"
			BtnStileToggle = "btn-danger"
		Else
			BoxStile = " msgprezzo"
			BtnStileToggle = "btn-info"
		End If
		If FotoExtraID=0 Then 
			BtnStile = "btn-default"
		Else
			BtnStile = "btn-info"
		End If
		If MisureID<>0 Then 
		  If (ProdMisure="" OR IsNull(ProdMisure)) Then 
			  ProdMisure = ""
			  For i=0 to MisNPar
				  ProdMisure = ProdMisure & "|"
			  Next
		  End If 
		  arrValueMis = split(ProdMisure,"|")
		End If
 %>
                    <form action="/easyStore/ProdAgg.asp" class="form-horizontal" method="post" name="FrmProdRiga_<%= ProdottoID %>" id="FrmProdRiga_<%= ProdottoID %>">
                      <tr <%= bg %>>
                        <td><a name="pid<%= ProdottoID %>" id="pid<%= ProdottoID %>">&nbsp;</a><strong><%= ProdottoID %></strong></td>
                        <td nowrap="nowrap"><% If rowcount=1 Then %>
                          <i class="fa fa-lg fa-arrow-circle-up grigio" aria-hidden="true"></i>
                          <% Else %>
                          <a href="/easyStore/ProdList.asp?ProdottoID=<%= ProdottoID %>&amp;ProdList=<%= rowcount-1 %>&amp;SchedaID=<%= SchedaID %>&amp;ParamBack=<%= Server.UrlEncode(ParamBack) %>"><i class="fa fa-lg fa-arrow-circle-up grigioscuro" aria-hidden="true"></i></a>
                          <% End If %>
                          &nbsp;
                          <% If rowcount=cint(TotRigheProdotti) Then %>
                          <i class="fa fa-lg fa-arrow-circle-down grigio" aria-hidden="true"></i>
                          <% Else %>
                          <a href="/easyStore/ProdList.asp?ProdottoID=<%= ProdottoID %>&amp;ProdList=<%= rowcount+1 %>&amp;SchedaID=<%= SchedaID %>&amp;ParamBack=<%= Server.UrlEncode(ParamBack) %>"> <i class="fa fa-lg fa-arrow-circle-down grigioscuro" aria-hidden="true"></i></a>
                          <% End If %></td>
                        <td><input name="ProdList" class="form-control" type="text" id="ProdList<%= ProdottoID %>" value="<%= rs("ProdList") %>" size="6" ></td>
                        <td><% If ProdCodVedi=True Then %>
                          <input name="ProdCod" class="form-control" type="text" size="14" value="<%=rs("ProdCod")%>" />
                          <% End If %></td>
                        <td><div class="form-group">
                            <% If ModMultiLingua=True Then %>
                            <div class="col-sm-1"><img src="/easyAdmin/images/flag_<%= l(LangPred) %>.png" width="20" height="20" alt="<%= ltxt(LangPred) %>" /></div>
                            <% End If %>
                            <div class="col-sm-11">
                              <input name="ProdNome<%= LangPred %>" id="frm<%= ProdottoID %>ProdNome<%= LangPred %>" type="text" class="form-control" style="width:calc(100% - 30px);display:inline-block;" value="<%=rs("ProdNome" & suffix(LangPred))%>" />
                              <% CheckLunghezzaTesto "frm" & ProdottoID&"ProdNome"& LangPred, 100 %>
                            </div>
                          </div></td>
                        <% If ProdPrezzoVedi=True Then %>
                        <td><div class="row">
                            <div class="col-sm-8">
                              <% If ProdSconto>0 AND ProdPrezzo>0 Then %>
                              <span class="pull-right"><i class="fa fa-info-circle" aria-hidden="true" title="Prezzo scontato <%= ListinoBaseEti %>: <strong><%= Euro(ProdPrezzoScontato)%> &#8364; </strong>" data-toggle="tooltip"></i></span>
                              <% End If 'ProdSconto>0 AND ProdPrezzo>0 %>
                       
                              <input name="ProdPrezzo" type="text" id="ProdPrezzo<%= ProdottoID %>" value="<%= ProdPrezzo %>" class="form-control" style="width:80%; float:left" />
                              &#8364; </div>
                            <div class="col-sm-4">
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto" type="text" id="ProdSconto<%= ProdottoID %>" style="width:40px;display:inline-block;" class="form-control" value="<%= ProdSconto %>" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% If ProdListino1Utente<999 Then %>
                          <div class="row bg-info">
                            <div class="col-sm-3 piccolo"><%= Listino1Eti %></div>
                            <div class="col-sm-5">
                              <input name="ProdListino1" type="text" id="ProdListino1_<%= ProdottoID %>" size="6" style="width:80%; float:left" value="<%= ProdListino1 %>" />
                              &#8364;</div>
                            <div class="col-sm-4">
                              <% If ListinoOffertaTemp = "ProdListino1" Then %>
                              <a title="Cambia Impostazione" data-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                              <% If SchDataInizio<>"" Then %>
                              &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                              <% Else %>
                              &nbsp; &nbsp;<em>nessuna data impostata</em>
                              <% End If %>
                              </span></a>
                              <% End If %>
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto1" type="text" id="ProdSconto1_<%= ProdottoID %>" style="width:40px;display:inline-block;" value="<%= ProdSconto1 %>" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% End If %>
                          <% If ProdListino2Utente<999 Then %>
                          <div class="row bg-msgconfirm">
                            <div class="col-sm-3 piccolo"><%= Listino2Eti %></div>
                            <div class="col-sm-5">
                              <input name="ProdListino2" type="text" id="ProdListino2_<%= ProdottoID %>" size="6" style="width:80%; float:left" value="<%= ProdListino2 %>" />
                              &#8364;</div>
                            <div class="col-sm-4">
                              <% If ListinoOffertaTemp = "ProdListino2" Then %>
                              <a title="Cambia Impostazione" data-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                              <% If SchDataInizio<>"" Then %>
                              &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                              <% Else %>
                              &nbsp; &nbsp;<em>nessuna data impostata</em>
                              <% End If %>
                              </span></a>
                              <% End If %>
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto2" type="text" id="ProdSconto2_<%= ProdottoID %>" style="width:40px;display:inline-block;" value="<%= ProdSconto2 %>" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% End If %>
                          <% If ProdListino3Utente<999 Then %>
                          <div class="row bg-msgwarning">
                            <div class="col-sm-3 piccolo"><%= Listino3Eti %></div>
                            <div class="col-sm-5">
                              <input name="ProdListino3" type="text" id="ProdProdListino3_<%= ProdottoID %>" size="6" style="width:80%; float:left" value="<%= ProdListino3 %>" />
                              &#8364;</div>
                            <div class="col-sm-4">
                              <% If ListinoOffertaTemp = "ProdListino3" Then %>
                              <a title="Cambia Impostazione" data-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                              <% If SchDataInizio<>"" Then %>
                              &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                              <% Else %>
                              &nbsp; &nbsp;<em>nessuna data impostata</em>
                              <% End If %>
                              </span></a>
                              <% End If %>
                              <% If ProdScontoVedi=True Then %>
                              <input name="ProdSconto3" type="text" id="ProdSconto3_<%= ProdottoID %>" style="width:40px;display:inline-block;" value="<%= ProdSconto3 %>" />
                              &nbsp;%
                              <% End If 'ProdScontoVedi=True  %>
                            </div>
                          </div>
                          
                          <!--row-->
                          
                          <% End If %></td>
                        <% End If 'ProdPrezzoVedi %>
                        <td width="40" class="text-center"><input type="hidden" name="ProdottoID" value="<%=ProdottoID%>" />
                          <input type="hidden" name="strTaglie" value="<%=strTaglie%>" />
                          <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                          <input type="hidden" name="ProdVisibile" value="<%= rs("ProdVisibile") %>" />
                          <input type="hidden" name="SchedaID" value="<%=SchedaID%>" />
                          <% If opzProdSpecificaPeso=0 Then %>
                          <input name="ProdFSped" type="hidden" value="0" />
                          <% End If %>
                          <button class="btn btn-sm btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-toggle="tooltip"><i class="fa fa-refresh fa-lg"></i></button></td>
                        <td width="40" class="text-center"><% If rs("ProdVisibile")=bolTrue Then %>
                          <a class="btn btn-sm btn-default" href="/easyStore/ProdVisibilita.asp?campo=visibile&amp;valore=<%= bolFalse %>&amp;ProdottoID=<%=ProdottoID%>&amp;SchedaID=<%= SchedaID %>&amp;<%= ParamBack %>" title="La riga è visibile al pubblico" data-toggle="tooltip"><i class="fa fa-eye fa-lg grigioscuro"></i></a>
                          <% Else  %>
                          <a class="btn btn-sm btn-default" href="/easyStore/ProdVisibilita.asp?campo=visibile&amp;valore=<%= bolTrue %>&amp;ProdottoID=<%=ProdottoID%>&amp;SchedaID=<%= SchedaID %>&amp;<%= ParamBack %>" title="La riga NON è visibile al pubblico" data-toggle="tooltip"><i class="fa fa-eye-slash fa-lg grigio"></i></a>
                          <% End If %></td>
                        <td width="40" class="text-center"><a class="btn btn-sm btn-default" title="<%= etiCancella %>&nbsp;riga" data-toggle="tooltip" href="/easyStore/ProdCanc.asp?SchedaID=<%= SchedaID %>&amp;ProdottoID=<%=ProdottoID%>&amp;ParamBack=<%= server.UrlEncode(ParamBack)%>"><i class="fa fa-trash-o fa-lg rosso"></i></a></td>
                      </tr>
                    </form>
                    <% 
		rs.MoveNext
	 Loop 
  %>
                  </table>
                </div>
                <!--panel-body--> 
              </div>
              <!--panel-->
              <%
  End If
  rs.Close
  
 
  

	End If		'TotProdotti>0
	Set rs = Nothing

  
End If		'errore = 0
%>
            </div>
            <!-- content --> 
          </div>
          <!-- tabbox --> 
          <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp; <!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --><script>
  $(document).ready(function() {  
	// ICONA APERTA / CHIUSA PER COLLAPSE RIGA
	$('[data-toggle="collapse"]').on('click',function(){
	  var objectID = $(this).attr("data-target");
	  var rigaID = $(this).attr("data-rigaID");	
	  var btnClassOpen = "#BtnRow_" + rigaID + " .fa.fa-minus";
	  var btnClassClose = "#BtnRow_" + rigaID + " .fa.fa-plus";		//$("#my_id .my_class")
	  
	  $(objectID).on('shown.bs.collapse', function () {
		 $(btnClassClose).removeClass("fa-plus").addClass("fa-minus");
	  });
	  $(objectID).on('hidden.bs.collapse', function () {
		 $(btnClassOpen).removeClass("fa-minus").addClass("fa-plus");
	  });
	
	}); 

	// FINESTRA MODALE FOTO x RIGA
	$('#ModalFoto').on('show.bs.modal', function (event) {
	  var button = $(event.relatedTarget);
	  var recipient  = button.data('recipient') ;
	  var fotosel  = "mdlFotoExtraID_" + button.data('fotosel') ;
	  var element =  document.getElementById(fotosel); 
	  if (typeof(element) !=  "undefined" && element != null) {
	  	element.checked = true;
	  }
	  var modal = $(this);
	  modal.find('.modal-footer #MdlProdottoID').val(recipient);
	})

});
</script> 
  <!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<% 	ConnectionChiudi() %>