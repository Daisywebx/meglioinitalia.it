<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2

bcLiv2 = "Elenco Schede"
TitoloPagina = etiSchedaRighe
pageMetaTitle = CDSN & " "& etiPDC &": " & TitoloPagina
TabSel = 2
'ZonaVAT = 4    'Modifica IVA Predefinita, quando serve


Dim SchedaID
Dim ProdottoID, FotoExtraID
Dim SchNome, SchCod, ProdUM
Dim ProdPrezzo, ProdIva, ProdSconto, ProdPrezzoScontato
Dim ProdListino1, ProdListino2, ProdListino3
Dim ProdSconto1, ProdSconto2, ProdSconto3
Dim ProdPrezzoScheda
Dim ProdMinord, ProdMaxOrd, ProdFSped, ProdDisponibilitaSel
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
DIm ProdNonScontabile,ProdNonQuotato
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
Dim arrUnita(1,3)

CartellaID = 0
ProdUM = "uni"
arrUnita(0,0) = "uni"
arrUnita(1,0) = "unità"
arrUnita(0,1) = "conf"
arrUnita(1,1) = "conf."
arrUnita(0,2) = "mt."
arrUnita(1,2) = "mt."
arrUnita(0,3) = "kg."
arrUnita(1,3) = "kg."

SchedaID = FixNumInt(Request("SchedaID"),0)
ProdIva = FixNumFloat(Request("ProdIva"),-1, ZonaVAT)
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ProdottoID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")

If SchedaID = 0 Then errore = errore + 1

If errore=0 Then
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  '*** Dati generali scheda
  SQL = "SELECT CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", SchDataInizio, SchDataFine, CatSchede.SchTaglie, CatSchede.ColoriCartellaID, CatSchede.SchColore"& LangAreaPred 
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
	  SchDataInizio = rs("SchDataInizio")
	  SchDataFine = rs("SchDataFine")
	  TitoloPagina = TitoloPagina & " - " & SchNome
  End If
  rs.close
  
  'ATTENZIONE!!! Devo considerare anche i prodotti non visibili quindi non posso usare SchRigheTot 
  SQL = "SELECT COUNT(ProdottoID) as conta FROM CatProdotti WHERE SchedaID=" & SchedaID
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
  SchRigheTot  = cdbl(rs("conta"))
  rs.close
  
  If opzMagazzino=True Then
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
	  SQL = "SELECT CatMisure.MisureID, MisNome_"& l(LangPred)&", MisUnita, MisUnitaAlt, MisTipo, MisNPar  FROM CatSchede LEFT JOIN CatMisure ON CatSchede.MisureID = CatMisure.MisureID WHERE CatSchede.SchedaID="& SchedaID
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
	  If Not rs.EOF Then
		MisureID = rs("MisureID")
		arrMisNome = rs("MisNome_" & l(LangPred))
		arrMisUnita = rs("MisUnita")
		MisNPar = rs("MisNPar")
		MisTipo = rs("MisTipo")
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
function createRequestObject() {
  	var req;
    	if(window.XMLHttpRequest){
  		  req = new XMLHttpRequest();
   	} else if(window.ActiveXObject) {
  		// Internet Explorer 5+  		
         req = new ActiveXObject("Microsoft.XMLHTTP");
    	} else {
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
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content clearfix">
          <div class="float-end">
            <button type="button" class="btn btn-sm btn-secondary" onClick="goToURL('parent','/easyStore/MultiProdRigheMod.asp?SchedaID=<%= SchedaID %><%= Paramback %>');return false"><i class="fas fa-wrench"></i> &nbsp;Modifica multipla righe</button>
          </div>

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
              N.B. Contatta Aldersoft se desideri mostrare al pubblico i valori scorporati di <strong>imponibile</strong> e <strong>IVA</strong>
              <% End If %>
            </li>
            <% If opzMagazzino=True Then %>
            <li> <span class="evidword">ATTENZIONE!</span> Taglie e colori sono definiti in <a href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>">Aggiungi/Modifica Scheda</a></li>
            <% End If %>
          </ul>
          <%  If errore>0 Then %>
          <div class="alert alert-warning">
            <p>Nessuna scheda selezionata</p>
          </div>
          <% Else %>
          <% 
'*** Fotoextra da associare a Riga prodotto - INIZIO **************
If ProdFototExtra=True AND TotFoto>-1 Then
	%>
          <div class="modal fade" role="dialog" id="ModalFoto" aria-labelledby="gridSystemModalLabel">
            <div class="modal-dialog modal-lg" role="document">
              <div class="modal-content">
                <form action="/easyStore/ProdImgUpd.asp" method="post" id="FrmRowImage">
                  <div class="modal-header">
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<%= BtnChiudi %>"><span aria-hidden="true">&times;</span></button>
                    <h4 class="modal-title" id="gridSystemModalLabel">Immagini</h4>
                  </div>
                  <div class="modal-body">
                    <div class="container-fluid">
                      <p>E' possibile associare un'immagine a ciascuna riga di dettaglio/prezzo.<br>
                        <strong>Seleziona l'immagine che desideri appaia sulla riga prodotto.</strong> </p>
                      <div class="row flex-container">
                        <% 
                        For i = 0 to TotFoto
                          NomeFileIco = arrFoto(1,i)'replace(arrFoto(1,i),".","_m.")
                          
                          If IsNull(NomeFileIco)=False AND NomeFileIco<>"" Then
                            NomeFileIco = eSImgPerc & "thumb/" & NomeFileIco
                            RigaEti = replace(arrFoto(1,i),"_m.jpg","")
                            RigaEti = replace(RigaEti,"_m.png","")
                          End If     %>
                        <div class="col-md-2 text-center">
                          <label><img src="<%= NomeFileIco %>" alt="<%= arrFoto(2,i) %>" title="<%= arrFoto(2,i) %>" width="80" class="img-fluid" /><br>
                            <span class="piccolo"><%= RigaEti %></span><br>
                            <input class="form-control" type="radio" name="FotoExtraID" value="<%= arrFoto(0,i) %>" id="mdlFotoExtraID_<%= arrFoto(0,i) %>">
                          </label>
                        </div>
                        <% Next %>
                        <div class="col-md-2 text-center"><!-- ATTENZIONE NON RIMUOVERE FOTO 0!!! -->
                          <label><img src="/easyAdmin/common/images/grey.gif" alt="Nessuna foto" title="Nessuna foto" width="80" height="80" /><br>
                            <span class="piccolo">No foto</span><br>
                            <input class="form-control" type="radio" name="FotoExtraID" value="0" id="mdlFotoExtraID_0">
                          </label>
                        </div>
                      </div>
                    </div>
                  </div>
                  <div class="modal-footer">
                    <input type="hidden" name="ProdottoID" id="MdlProdottoID" value="0">
                    <input type="hidden" name="SchedaID" value="<%= SchedaID %>">
                    <input type="hidden" name="ParamBack" value="<%= ParamBack %>">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal"><%= btnChiudi %></button>
                    <button type="submit" class="btn btn-primary"><%= BtnConferma %></button>
                  </div>
                </form>
              </div>
              <!-- /.modal-content --> 
            </div>
            <!-- /.modal-dialog --> 
          </div>
          <!-- /.modal -->
          <%
End If		
''**** ProdFototExtra=True  - FINE	**************
%>
          
          <!-- INIZIO inserimento nuova riga -->
          <form action="/easyStore/ProdAgg.asp" class="form-inline" method="post" name="FrmProdRiga_0" id="FrmProdRiga_0">
            <div class="panel panel-default">
              <div class="panel-heading bg-arancio">
                <h4 class="panel-title"><%= etiInserisci %> &nbsp;<%= etiSchedaRiga %></h4>
              </div>
              <table cellpadding="2" cellspacing="1" class="table table-sm table-striped">
                <thead>
                  <tr>
                    <th>&nbsp;</th>
                    <th><% If ProdFototExtra=True AND TotFoto>-1 AND TipoUtente=999 Then %>
                      <%= etiFoto %> <%= FncIconHelp("Associa un'immagine alla riga di dettaglio/prezzi") %>
                      <% End If %></th>
                    <th><% If ProdCodVedi=True Then %>
                      SKU <%= FncIconHelp("Codice identificativo univoco di Magazzino. Occorre inserire per ciascuna riga di dettaglio <strong>o lo SKU o la descrizione</strong>") %>
                      <% End If %></th>
                    <th><%= etiCodEAN %></th>
                    <th><%= etiDescr %> <%= FncIconHelp("Breve descrizione della riga prodotto.<br><strong>" &MaxCharMsg &"100</strong>.") %></th>
                    <% If ProdPrezzoVedi=True Then %>
                    <th><div class="row">
                        <div class="col-sm-8"><%= etiPrezzo %>
                          <% If opzPrezzoImponibile = True Then %>
                          <%= FncIconHelp("Inserire <strong>solo imponibile</strong><br>Verrà calcolato automaticamente il prezzo da mostrare al pubblico aggiungendo l'IVA, quando richiesto.") %>
                          <% Else %>
                          <%= FncIconHelp("Inserire prezzo <strong>comprensivo di IVA</strong>.<br>Imponibile ed IVA verranno mostrati al pubblico scorporati quando richiesto") %>
                          <% End If %>
                        </div>
                        <div class="col-sm-4">
                          <% If ProdScontoVedi=True Then %>
                          <%= etiSconto %> <%= FncIconHelp("Inserire lo <strong>sconto in percentuale</strong>") %>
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
                    <td title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button" id="BtnRow_0" class="btn btn-sm btn-info" data-bs-toggle="collapse" data-bs-target="#TblRow_0" data-rigaID="0"><i class="bi bi-caret-down-square"></i></button></td>
                    <td title="Associa un'immagine alla riga" data-bs-toggle="tooltip"><% If ProdFototExtra=True AND TotFoto>-1 AND TipoUtente=999 Then %>
                      <button type="button" data-bs-toggle="modal" data-bs-target="#ModalFoto" data-recipient="0"  data-fotosel="0" class="btn btn-sm btn-secondary"><i class="bi bi-card-image"></i></button>
                      <input class="form-control" name="FotoExtraID" type="hidden" />
                      <% End If %></td>
                    <td><% If ProdCodVedi=True Then %>
                      <input class="form-control" name="ProdCod" type="text" class="form-control" placeholder="SKU"/>
                      <% End If %></td>
                    <td><input class="form-control" name="ProdCodEAN" type="text"  class="form-control" placeholder="EAN" /></td>
                    <td><div class="form-group">
                        <% If ModMultiLingua=True Then %>
                        <img class="float-start mt-1" src="/easyAdmin/common/lang/flag_<%= l(LangPred) %>.png" width="20" height="20" alt="<%= ltxt(LangPred) %>" />
                        <% End If %>
                          <input class="form-control multilang" name="ProdNome<%= LangPred %>" id="ProdNome<%= LangPred %>" type="text" placeholder="Descrizione" />
                          <div id="chars">
                          <% CheckLunghezzaTesto "ProdNome"& LangPred, 100 %>
                        </div>
                      </div></td>
                    <% If ProdPrezzoVedi=True Then %>
                    <td><div class="row">
                        <div class="col-sm-3 piccolo"><%= ListinoBaseEti %></div>
                        <div class="col-sm-5">
                          <input class="form-control-inline" name="ProdPrezzo" type="text" id="ProdPrezzo" value="" style="width:100px;" />
                          &#8364; </div>
                        <div class="col-sm-4">
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control-inline" name="ProdSconto" type="text" id="ProdSconto" style="width:40px;" />
                          &nbsp;%
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% If ProdListino1Utente<999 Then %>
                      <div class="row bg-opacity-25 bg-info">
                        <div class="col-sm-3 piccolo"><%= Listino1Eti %></div>
                        <div class="col-sm-5">
                          <input class="form-control" name="ProdListino1" type="text" id="ProdListino1" size="6" />
                          &#8364;</div>
                        <div class="col-sm-4">
                          <% If ListinoOffertaTemp = "ProdListino1" Then %>
                          <a title="Cambia Impostazione" data-bs-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                          <% If SchDataInizio<>"" Then %>
                          &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                          <% Else %>
                          &nbsp; &nbsp;<em>nessuna data impostata</em>
                          <% End If %>
                          </span></a>
                          <% End If %>
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control" name="ProdSconto1" type="text" id="ProdSconto1" style="width:40px;display:inline-block;" />
                          &nbsp;%
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% End If %>
                      <% If ProdListino2Utente<999 Then %>
                      <div class="row bg-success">
                        <div class="col-sm-3 piccolo"><%= Listino2Eti %></div>
                        <div class="col-sm-5">
                          <input class="form-control" name="ProdListino2" type="text" id="ProdListino2" size="6" />
                          &#8364;</div>
                        <div class="col-sm-4">
                          <% If ListinoOffertaTemp = "ProdListino2" Then %>
                          <a title="Cambia Impostazione" data-bs-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                          <% If SchDataInizio<>"" Then %>
                          &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                          <% Else %>
                          &nbsp; &nbsp;<em>nessuna data impostata</em>
                          <% End If %>
                          </span></a>
                          <% End If %>
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control" name="ProdSconto2" type="text" id="ProdSconto2" style="width:40px;display:inline-block;" />
                          &nbsp;%
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% End If %>
                      <% If ProdListino3Utente<999 Then %>
                      <div class="row bg-warning">
                        <div class="col-sm-3 piccolo"><%= Listino3Eti %></div>
                        <div class="col-sm-5">
                          <input class="form-control" name="ProdListino3" type="text" id="ProdProdListino3Listino2" size="6" />
                          &#8364;</div>
                        <div class="col-sm-4">
                          <% If ListinoOffertaTemp = "ProdListino3" Then %>
                          <a title="Cambia Impostazione" data-bs-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                          <% If SchDataInizio<>"" Then %>
                          &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                          <% Else %>
                          &nbsp; &nbsp;<em>nessuna data impostata</em>
                          <% End If %>
                          </span></a>
                          <% End If %>
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control" name="ProdSconto3" type="text" id="ProdSconto3" style="width:40px;display:inline-block;" />
                          &nbsp;%
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% End If %></td>
                    <% End If 'ProdPrezzoVedi %>
                    <td class="text-right"><input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                      <input class="form-control" name="ProdList" type="hidden" value="<%= SchRigheTot +1 %>" />
                      <input class="form-control" name="SchedaID" type="hidden" id="SchedaID" value="<%= SchedaID %>" />
                      <input type="hidden" name="strTaglie" value="<%= strTaglie %>" />
                      <input type="hidden" name="strColori" value="<%= strColori %>" />
                      <button type="submit" class="btn btn-sm btn-primary"><i class="bi bi-caret-down-square"></i> &nbsp;<%= etiInserisci %></button></td>
                  </tr>
                  <tr class="hiddenRow collapse show" id="TblRow_0">
                    <td>&nbsp;</td>
                    <td colspan="5"><table cellpadding="2" cellspacing="1" class="table table-sm">
                        <% 
		  If ModMultiLingua = True Then 
			Response.Write("<tr><th width=""20%"" class=""text-left"">" & etiDescr & "<br>(lingue aggiuntive)</th>")
			Response.Write("<td><div class=""row"">")
		 		For i = 1 to LangMax
					If eval("lang"& i)= True AND LangPred<>i Then 'LangPred è mostrata nella prima riga %>
                        <div class="col-sm-6">
                          <div class="form-group">
                            <% If ModMultiLingua=True Then %>
                            <img class="float-start mt-1" src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" data-bs-toggle="tooltip" />
                            <% End If %>
                              <input class="form-control multilang" name="ProdNome<%= i %>" id="ProdNome<%= i %>" type="text"  />
                              &nbsp;
                              <% CheckLunghezzaTesto "ProdNome"& i, 100 %>
                          </div>
                          <!--input class="form-control"-group--> 
                        </div>
                        <!--col-sm-6-->
                        <% 
                        End If 
                          Next
                      Response.Write("</div></td></tr>")
                      End If	' ModMultiLingua = True    
                      If SchedaCartellaID=999 Then 
                      %>
                        <tr>
                          <th  ><%= etiCartellaColori %></th>
                          <td><!--#include virtual="/easyStore/colori/CartellaList.asp"--></td>
                        </tr>
                        <%
                        End If
                        If opzMagazzino=True Then 
                        %>
                        <tr>
                          <th  ><%= lTaglie %></th>
                          <td>&nbsp;
                            <% For i=0 to TotTaglieDisp  %>
                            <label><%= arrTaglieDisp(i) %></label>
                            <input class="form-control" name="<%= arrTaglieDisp(i) %>" type="text"  size="2" />
                            <% Next %></td>
                        </tr>
                        <% End If 'opzMagazzino %>
                        <% If MisureID>0 AND opzMisure= True Then 'mostra la riga solo se esistono possibili varianti %>
                        <tr>
                          <th  ><%= etiParametri %></th>
                          <td><% If MisTipo>0 Then 'scelta taglie si/no %>
                            <table cellpadding="4" cellspacing="0" style="width:auto!important;" class="table table-sm table-bordered">
                              <tr>
                                <% For x_column=0 to Ubound(arrMisNome)  %>
                                <th class="text-center"><%= arrMisNome(x_column) %></th>
                                <% Next %>
                              </tr>
                              <tr>
                                <% 
                              For x_column=0 to Ubound(arrMisNome)
                                valcampo = arrMisNome(x_column)
                                If ProdottoID="" Then  ProdMisure = valcampo	'parto con tutti selezionati
                                'If ProdottoID="" Then  ProdMisure = 0	'parto con tutti deselezionati
                                %>
                                <td style="width:50px;text-align:center;" ><input class="form-check-input" type="checkbox" name="ProdMisure" value="<%= valcampo %>" id="ProdMisure<%= n %>" title="<%= valcampo %>" <%= SelCheckboxArrayTxt(ProdMisure,valcampo) %>/></td>
                                <% 
                                n = n + 1
                              Next 'colonne coppe %>
                              </tr>
                            </table>
                            <% Else %>
                            <% For i=0 To MisNPar-1 'ATTENZIONE! Gli array partono da 0 %>
                            <div class="col-sm-4">
                              <div class="form-group">
                                <div class="col-sm-5"><%= arrMisNome(i) %></div>
                                <div class="col-sm-5">
                                  <input class="form-control" name="mis<%=(i) %>" type="text"  size="6" />
                                </div>
                                <div class="col-sm-2"><%= arrMisUnita(i) %></div>
                              </div>
                              <!--input class="form-control"-group--> 
                            </div>
                            <% Next %>
                            <% End If 'MisTipo %></td>
                        </tr>
                        <% End If %>
                        <% If ProdPrezzoVedi=True Then %>
                        <tr>
                          <th ><%= etiPrezzo %><br>
                            (info aggiuntive) </th>
                          <td class="row"><div class="col-auto me-1 bg-opacity-25 bg-warning">
                              <label>IVA</label>
                              <select class="form-select-inline" name="ProdIva">
                                <option <%= selected(AliquotaIVA1,ZonaVat) %> value="<%= AliquotaIVA1 %>"><%= AliquotaIVA1 %>%</option>
                                <option <%= selected(AliquotaIVA2,ZonaVat) %> value="<%= AliquotaIVA2 %>"><%= AliquotaIVA2 %>%</option>
                                <option <%= selected(AliquotaIVA3,ZonaVat) %> value="<%= AliquotaIVA3 %>"><%= AliquotaIVA3 %>%</option>
                                <option <%= selected(AliquotaIVA4,ZonaVat) %> value="<%= AliquotaIVA4 %>"><%= AliquotaIVA4 %>%</option>
                                <option value="0" <%= selected(0,ZonaVat) %>><%= etiIVA_0 %></option>
                              </select>
                            </div>
                            <% If cnfStoreTipo=0 Then %>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Non Scontabile <%= FncIconHelp("Non verranno applicati sconti ulteriori rispetto a quanto specificato in questa riga") %> </label>
                              <input class="form-check-input" name="ProdNonScontabile" type="checkbox" value="1" <%= checked(ProdNonScontabile,1) %>>
                            </div>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Non Quotato <%= FncIconHelp("Prodotto a prezzo = 0 da quotare successivamente") %></label>
                              <input class="form-check-input" name="ProdNonQuotato" type="checkbox" value="1" <%= checked(ProdNonQuotato,1) %>>
                            </div>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Prezzo al </label>
                              <select class="form-select-inline" name="ProdUM" id="ProdUM">
                                <% For i=0 to UBOUND(arrUnita,2) %>
                                <option value="<%= arrUnita(0,i) %>" <%= selected(ProdUM, arrUnita(0,i)) %>><%= arrUnita(1,i) %></option>
                                <% Next %>
                              </select>
                            </div>
                            <% End If %>
                            <% If ProdPrezzoAPartireDa=True Then %>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Prezzo "a partire da" <%= FncIconHelp("E' il prezzo che compare nel box di anteprima come <strong>A partire da</strong>") %></label>
                              <input class="form-check-input" name="ProdPrezzoScheda" type="checkbox" value="1" />
                            </div>
                            <% End If %></td>
                        </tr>
                        <% End If %>
                        <% If LProdTxt(1)<>"" OR LProdNum(1)<>"" OR LProdBool(1)<>"" Then %>
                        <tr>
                          <th  >Dati aggiuntivi</th>
                          <td><% For i=1 to 3 %>
                            <% If LProdTxt(i)<>"" Then %>
                            <div class="col33">
                              <label>&nbsp;<%= LProdTxt(i) %></label>
                              <input class="form-control" class="form-control" name="ProdTxt<%= i %>" type="text" size="16" />
                            </div>
                            <% End If %>
                            <% Next %>
                            <% For i=1 to 3 %>
                            <% If LProdNum(i)<>"" Then %>
                            <div class="col33">
                              <label>&nbsp;<%= LProdNum(i) %></label>
                              <input class="form-control" name="ProdNum<%= i %>" type="text" size="16" />
                            </div>
                            <% End If %>
                            <% Next %>
                            &nbsp;
                            <% For i=1 to 3 %>
                            <% If LProdBool(i)<>"" Then %>
                            <div class="col33">
                              <label>&nbsp;<%= LProdBool(i) %></label>
                              <input class="form-check-input" name="ProdBool<%= i %>" type="checkbox" value="<%= bolTrue %>" />
                            </div>
                            <% End If %>
                            <% Next %></td>
                        </tr>
                        <% End If 'LProdTxt etc.
                        If ProdDataVedi=True Then    %>
                        <tr>
                          <th >Periodo</th>
                          <td width="166" ><div class="col33">
                              <label>Da</label>
                              <input class="form-control" type="text" name="DataInizio" class="datepicker" size="16" />
                            </div>
                            <div class="col33">
                              <label>A</label>
                              <input class="form-control" type="text" name="DataFine" class="datepicker" size="16" />
                            </div></td>
                        </tr>
                        <% End If	''ProdDataVedi %>
                        <% If opzProdGiacenza=True Then %>
                        <tr>
                          <th >Magazzino</th>
                          <td class="row row-cols-lg-auto g-3 align-items-start"><div class="col-auto me-1">
                              <label><%= etiGiacenza %></label>
                              <input class="form-control-inline" name="ProdGiacenza" type="text" id="ProdGiacenza" size="4" />
                            </div>
                            <div class="col-auto me-1">
                              <div class="form-check">
                              <label class="form-check-label"><%= etiGiacenzaVerifica %> <%= FncIconHelp("Quando selezionato, il prodotto risulterà <strong>acquistabile solo se la giacenza è > 0</strong>;<br>Se deselezionato, invece, risulterà disponibile indipendentemente dalla giacenza.") %></label>
                              <input class="form-check-input" name="ProdGiacenzaVerifica" type="checkbox" value="1" checked="CHECKED" />
                              </div>
                            </div>
                            <div class="col-auto me-1">
                              <div class="form-check">
                                <label class="form-check-label"><%= etiFineSerie %> <%= FncIconHelp("Quando selezionato, se la giacenza è 0 mostrerà <strong>ESAURITO</strong> anzichè <strong>IN RIASSORTIMENTO</strong>") %></label>
                                <input class="form-check-input" type="checkbox" name="ProdFuoriProduzione" value="1">
                            </div>
                          </td>
                        </tr>
                        <% End If %>
                        <% If ModCommerce=True Then %>
                        <tr>
                          <th >E-commerce</th>
                          <td><% If opzProdDisponibilita = True Then %>
                            <div class="col66">
                              <label for="ProdDisponibilita"><%= LProdDisp %></label>
                              <select class="form-select-inline" name="ProdDisponibilita">
                                <% For i=0 to UBOUND(arrProDisp,2) %>
                                <option value="<%= arrProDisp(0,i) %>"><%= arrProDisp(1,i) %></option>
                                <% Next %>
                              </select>
                            </div>
                            <% 
                            End If 
				
				                    If opzProdOrdineMin=True Then %>
                            <div class="col33">
                              <label>Min. d'ordine <%= FncIconHelp("Il prodotto sarà ordinabile per il minimo indicato e suoi multipli") %></label>
                              <input class="form-control-inline" name="ProdMinord" type="text" id="ProdMinOrd" size="4" value = 1 />
                            </div>
                            <% 
                            End If 
				                    If opzProdOrdineMax=True Then %>
                            <div class="col33">
                              <label>Max q.tà  ordinabile</label>
                              <input class="form-control-inline" name="ProdMaxOrd" type="text" id="ProdMaxOrd" size="4" />
                            </div>
                            <% End If %>
                            <% If opzProdSpecificaPeso>0 Then %>
                            <div class="col66">
                              <label ><%= EtiPeso %></label>
                              <% If opzProdSpecificaPeso=1 Then %>
                              <input class="form-control-inline" name="ProdFSped" type="text" id="ProdFSped" size="8" />
                              gr.
                              <% ElseIf opzProdSpecificaPeso=2 Then %>
                              <select class="form-select-inline" name="ProdFSped">
                                <%  For i=0 to Ubound(arrPeso,2) %>
                                <option value="<%= arrPeso(0,i) %>"><%= arrPeso(1,i) %></option>
                                <% Next %>
                              </select>
                              <% End If '' opzProdSpecificaPeso tipo %>
                            </div>
                            <% End If '' opzProdSpecificaPeso>0 %>
                            <% If opzProdTipoTrasporto = True Then %>
                            <div class="col66">
                              <label><%= EtiSpeseTrasporto %></label>
                              <select class="form-select" name="ProdTipoTrasporto">
                                <% For i=0 to UBOUND(arrSpeseTrasp,2) %>
                                <option value="<%= arrSpeseTrasp(0,i) %>"><%= arrSpeseTrasp(1,i) %></option>
                                <% Next %>
                              </select>
                            </div>
                            <% End If 'opzProdTipoTrasporto%></td>
                        </tr>
                        <% End If 'ModCommerce %>
                      </table></td>
                  </tr>
                </tbody>
              </table>
            </div>
            <!--panel-->
          </form>
          <!-- INIZIO ELENCO RIGHE -->
          <% 
If SchRigheTot =0 Then 
	Response.Write("<div class=""bg-opacity-25 bg-info""><p>Nessuna riga di dettaglio/prezzi inserita</p></div>")
Else
%>
          <div class="panel panel-default" id="elencoprodotti">
            <div class="panel-heading bg-azzurro">
              <h4 class="panel-title"><%= etiSchedaRighe %>: <strong><%= SchRigheTot  %></strong></h4>
            </div>
            <div class="panel-body">
              <div class="text-right mb-3">
                <button type="button" id="BtnRow_<%= ProdottoID %>" class="btn btn-sm btn-secondary" data-bs-toggle="collapse" data-bs-target="#elencoprodotti .collapse"><i class="bi bi-caret-down-square"></i> &nbsp;Apri/Chiudi tutto</button>
              </div>
              <table cellpadding="2" cellspacing="1" class="table table-sm table-striped">
                <thead>
                  <tr>
                    <th colspan="3">ProdottoID&nbsp;<a class="text-danger" title="Ordina righe per data inserimento" data-bs-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=ID"><i class="bi bi-sort-down"></i></a></th>
                    <th><%= etiOrdinamento %></th>
                    <th> <% If ProdFototExtra=True AND TotFoto>-1 Then %>
                      <%= etiFoto %>
                      <% End If %></th>
                    <th><% If ProdCodVedi=True Then %>
                      SKU &nbsp;<a class="text-danger" title="Codice identificativo univoco di Magazzino. Ordina righe per SKU" data-bs-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=Cod"><i class="bi bi-sort-alpha-up"></i></a>
                      <% End If %></th>
                    <th><%= etiCodEAN %></th>
                    <th><%= etiDescr %>&nbsp;<a class="text-danger" title="Ordina righe per Descrizione" data-bs-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=Nome<%= LangAreaPred %>"><i class="bi bi-sort-alpha-up"></i></a> </th>
                    <% If ProdPrezzoVedi=True Then %>
                    <th> <div class="row">
                        <div class="col-sm-8"><%= etiPrezzo %>&nbsp;<a class="text-danger" title="Ordina righe per Prezzo (crescente)" data-bs-toggle="tooltip" href="/easyStore/ProdListxCampo.asp?SchedaID=<%= SchedaID %>&campo=Prezzo"><i class="bi bi-sort-numeric-up"></i></a></div>
                        <div class="col-sm-4">
                          <% If ProdScontoVedi=True Then %>
                          <%= etiSconto %>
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
		ProdPrezzo = FixDecimal4Calc(rs("ProdPrezzo"),-1)
		ProdSconto = FixDecimal4Calc(rs("ProdSconto"),-1)
		ProdListino1 = FixDecimal4Calc(rs("ProdListino1"),-1)
		ProdListino2 = FixDecimal4Calc(rs("ProdListino2"),-1)
		ProdListino3 = FixDecimal4Calc(rs("ProdListino3"),-1)
		ProdSconto1 = FixDecimal4Calc(rs("ProdSconto1"),-1)
		ProdSconto2 = FixDecimal4Calc(rs("ProdSconto2"),-1)
		ProdSconto3 = FixDecimal4Calc(rs("ProdSconto3"),-1)
		ProdPrezzoScheda = rs("ProdPrezzoScheda")
		ProdIva = FixNumInt(rs("ProdIva"),ZonaVAT)
		ProdUM = rs("ProdUM")
		ProdMinord = rs("ProdMinOrd")
		ProdMaxOrd = rs("ProdMaxOrd")
		ProdGiacenza = rs("ProdGiacenza")
		ProdGiacenzaVerifica = rs("ProdGiacenzaVerifica")
		ProdFuoriProduzione = FixNumInt(rs("ProdFuoriProduzione"),0)
		ProdFSped = rs("ProdFSped")
		ProdNonScontabile = FixNumInt(rs("ProdNonScontabile"),0)
		ProdNonQuotato = rs("ProdNonQuotato")
		ProdDisponibilitaSel = rs("ProdDisponibilita")
		CartellaID = rs("ProdColoriCartellaID")
		If rs("FotoM")<>"" Then
			NomeFileIco = eSImgPerc & "thumb/" & rs("FotoM")
		Else
			NomeFileIco = ""
		End If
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
			BoxStile = " bg-danger"
			BtnStileToggle = "btn-danger"
		Else
			BoxStile = " bg-info"
			BtnStileToggle = "btn-info"
		End If
		If FotoExtraID=0 Then 
			BtnStile = "btn-secondary"
		Else
			BtnStile = "btn-warning"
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
                <form action="/easyStore/ProdAgg.asp" class="form-inline" method="post" name="FrmProdRiga_<%= ProdottoID %>" id="FrmProdRiga_<%= ProdottoID %>">
                  <tr <%= bg %>>
                    <td title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button" id="BtnRow_<%= ProdottoID %>" class="btn btn-sm <%= BtnStileToggle %>" data-bs-toggle="collapse" data-bs-target="#TblRow_<%= ProdottoID %>" data-rigaID="<%= ProdottoID %>"><i class="bi bi-caret-down-square"></i></button></td>
                    <td><a name="pid<%= ProdottoID %>" id="pid<%= ProdottoID %>">&nbsp;</a><strong><%= ProdottoID %></strong></td>
                    <td nowrap="nowrap"><% If rowcount=1 Then %>
                      <i class="fas fa-lg fa-arrow-circle-up grigio" aria-hidden="true"></i>
                      <% Else %>
                      <a href="/easyStore/ProdList.asp?ProdottoID=<%= ProdottoID %>&amp;ProdList=<%= rowcount-1 %>&amp;SchedaID=<%= SchedaID %>&amp;ParamBack=<%= Server.UrlEncode(ParamBack) %>"><i class="fas fa-lg fa-arrow-circle-up link-dark" aria-hidden="true"></i></a>
                      <% End If %>
                      &nbsp;
                      <% If rowcount=cint(SchRigheTot ) Then %>
                      <i class="fas fa-lg fa-arrow-circle-down grigio" aria-hidden="true"></i>
                      <% Else %>
                      <a href="/easyStore/ProdList.asp?ProdottoID=<%= ProdottoID %>&amp;ProdList=<%= rowcount+1 %>&amp;SchedaID=<%= SchedaID %>&amp;ParamBack=<%= Server.UrlEncode(ParamBack) %>"> <i class="fas fa-lg fa-arrow-circle-down link-dark" aria-hidden="true"></i></a>
                      <% End If %></td>
                    <td title="Associa un'immagine alla riga" data-bs-toggle="tooltip"><input class="form-control" name="ProdList" type="text" id="ProdList<%= ProdottoID %>" value="<%= rs("ProdList") %>" size="6" ></td>
                    <td title="Associa un'immagine alla riga: clicca per cambiare" data-bs-toggle="tooltip"><% If ProdFototExtra=True AND TotFoto>-1 Then %>
                      <% If NomeFileIco<>"" Then %>
                      <a data-bs-toggle="modal" data-bs-target="#ModalFoto" data-recipient="<%= ProdottoID %>" data-fotosel="<%= FotoExtraID %>"><img src="<%= NomeFileIco %>" class="img-fluid" style="max-width:50px;"></a>
                      <% Else %>
                      <button type="button" data-bs-toggle="modal" data-bs-target="#ModalFoto" data-recipient="<%= ProdottoID %>" data-fotosel="<%= FotoExtraID %>" class="btn btn-sm <%= BtnStile %>"><i class="bi bi-card-image"></i></button>
                      <% End If %>
                      <input class="form-control" name="FotoExtraID" type="hidden" value="<%= FotoExtraID %>" />
                      <% End If %></td>
                    <td><% If ProdCodVedi=True Then %>
                      <input class="form-control" name="ProdCod" type="text" class="form-control" value="<%=rs("ProdCod")%>" />
                      <% End If %></td>
                    <td><input class="form-control" name="ProdCodEAN" type="text" class="form-control" value="<%=rs("ProdCodEAN")%>" /></td>
                    <td><div class="form-group">
                        <% If ModMultiLingua=True Then %>
                        <img src="/easyAdmin/common/lang/flag_<%= l(LangPred) %>.png" class="float-start mt-1" width="20" height="20" alt="<%= ltxt(LangPred) %>" />
                        <% End If %>
                          <input class="form-control multilang" name="ProdNome<%= LangPred %>" id="frm<%= ProdottoID %>ProdNome<%= LangPred %>" type="text"  value="<%=rs("ProdNome" & suffix(LangPred))%>" />
                          <% CheckLunghezzaTesto "frm" & ProdottoID&"ProdNome"& LangPred, 100 %>

                      </div></td>
                    <% If ProdPrezzoVedi=True Then %>
                    <td><div class="row">
                        <div class="col-sm-3 piccolo">
                          <% If ProdSconto>0 AND ProdPrezzo>0 Then %>
                          <span class="float-end"><i class="fas fa-info-circle" aria-hidden="true" title="Prezzo scontato <%= ListinoBaseEti %>: <strong><%= Euro(ProdPrezzoScontato)%> &#8364; </strong>" data-bs-toggle="tooltip"></i></span>
                          <% End If 'ProdSconto>0 AND ProdPrezzo>0 %>
                          <%= ListinoBaseEti %></div>
                        <div class="col-sm-5">
                          <input class="form-control-inline" name="ProdPrezzo" type="text" id="ProdPrezzo<%= ProdottoID %>" value="<%= ProdPrezzo %>" style="width:100px;" >
                          &#8364; </div>
                        <div class="col-sm-4">
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control-inline" name="ProdSconto" type="text" id="ProdSconto<%= ProdottoID %>" value="<%= ProdSconto %>" style="width:40px" /> %
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% If ProdListino1Utente<999 Then %>
                      <div class="row bg-opacity-25 bg-info">
                        <div class="col-sm-3 piccolo"><%= Listino1Eti %></div>
                        <div class="col-sm-5">
                          <input class="form-control" name="ProdListino1" type="text" id="ProdListino1_<%= ProdottoID %>" size="6" style="width:80%; float:left" value="<%= ProdListino1 %>" />
                          &#8364;</div>
                        <div class="col-sm-4">
                          <% If ListinoOffertaTemp = "ProdListino1" Then %>
                          <a title="Cambia Impostazione" data-bs-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                          <% If SchDataInizio<>"" Then %>
                          &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                          <% Else %>
                          &nbsp; &nbsp;<em>nessuna data impostata</em>
                          <% End If %>
                          </span></a>
                          <% End If %>
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control" name="ProdSconto1" type="text" id="ProdSconto1_<%= ProdottoID %>" style="width:40px;display:inline-block;" value="<%= ProdSconto1 %>" />
                          &nbsp;%
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% End If %>
                      <% If ProdListino2Utente<999 Then %>
                      <div class="row bg-success">
                        <div class="col-sm-3 piccolo"><%= Listino2Eti %></div>
                        <div class="col-sm-5">
                          <input class="form-control" name="ProdListino2" type="text" id="ProdListino2_<%= ProdottoID %>" size="6" style="width:80%; float:left" value="<%= ProdListino2 %>" />
                          &#8364;</div>
                        <div class="col-sm-4">
                          <% If ListinoOffertaTemp = "ProdListino2" Then %>
                          <a title="Cambia Impostazione" data-bs-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                          <% If SchDataInizio<>"" Then %>
                          &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                          <% Else %>
                          &nbsp; &nbsp;<em>nessuna data impostata</em>
                          <% End If %>
                          </span></a>
                          <% End If %>
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control" name="ProdSconto2" type="text" id="ProdSconto2_<%= ProdottoID %>" style="width:40px;display:inline-block;" value="<%= ProdSconto2 %>" />
                          &nbsp;%
                          <% End If 'ProdScontoVedi=True  %>
                        </div>
                      </div>
                      
                      <!--row-->
                      
                      <% End If %>
                      <% If ProdListino3Utente<999 Then %>
                      <div class="row bg-warning">
                        <div class="col-sm-3 piccolo"><%= Listino3Eti %></div>
                        <div class="col-sm-5">
                          <input class="form-control" name="ProdListino3" type="text" id="ProdProdListino3_<%= ProdottoID %>" size="6" style="width:80%; float:left" value="<%= ProdListino3 %>" />
                          &#8364;</div>
                        <div class="col-sm-4">
                          <% If ListinoOffertaTemp = "ProdListino3" Then %>
                          <a title="Cambia Impostazione" data-bs-toggle="tooltip" href="/easyStore/SchedeMod.asp?SchedaID=<%= SchedaID %>#data"><span class="piccolo">
                          <% If SchDataInizio<>"" Then %>
                          &nbsp;<%= SchDataInizio %> - <%= SchDataFine %>
                          <% Else %>
                          &nbsp; &nbsp;<em>nessuna data impostata</em>
                          <% End If %>
                          </span></a>
                          <% End If %>
                          <% If ProdScontoVedi=True Then %>
                          <input class="form-control" name="ProdSconto3" type="text" id="ProdSconto3_<%= ProdottoID %>" style="width:40px;display:inline-block;" value="<%= ProdSconto3 %>" />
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
                      <input class="form-control" name="ProdFSped" type="hidden" value="0" />
                      <% End If %>
                      <button class="btn btn-sm btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                    <td width="40" class="text-center"><% If rs("ProdVisibile")=bolTrue Then %>
                      <a class="btn btn-sm btn-light" href="/easyStore/ProdVisibilita.asp?campo=visibile&amp;valore=<%= bolFalse %>&amp;ProdottoID=<%=ProdottoID%>&amp;SchedaID=<%= SchedaID %>&amp;<%= ParamBack %>" title="La riga è visibile al pubblico" data-bs-toggle="tooltip"><i class="bi bi-eye fa-lg link-dark"></i></a>
                      <% Else  %>
                      <a class="btn btn-sm btn-light" href="/easyStore/ProdVisibilita.asp?campo=visibile&amp;valore=<%= bolTrue %>&amp;ProdottoID=<%=ProdottoID%>&amp;SchedaID=<%= SchedaID %>&amp;<%= ParamBack %>" title="La riga NON è visibile al pubblico" data-bs-toggle="tooltip"><i class="bi bi-eye-slash fa-lg grigio"></i></a>
                      <% End If %></td>
                    <td width="40" class="text-center"><a class="btn btn-sm btn-light" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="/easyStore/ProdCanc.asp?SchedaID=<%= SchedaID %>&amp;ProdottoID=<%=ProdottoID%>&amp;ParamBack=<%= server.UrlEncode(ParamBack)%>"><i class="bi bi-trash3 fa-lg text-danger"></i></a></td>
                  </tr>
                  <tr class="hiddenRow collapse show" id="TblRow_<%= ProdottoID %>">
                    <td colspan="2" class="text-center"><% If FotoExtraID<>0 Then %>
                      <img src="/easyUp/store/min/<%= rs("FotoM") %>" width="60" alt="<%= rs("FotoExtraID") %>" title="<%= rs("FotoExtraID") %>" /><br>
                      <button class="btn btn-sm btn-danger" title="Rimuovi immagine dalla riga" data-bs-toggle="tooltip"onClick="window.location.href='/easyStore/ProdImgUpd.asp?SchedaID=<%= SchedaID %>&amp;ProdottoID=<%= ProdottoID %>&amp;FotoExtraID=0&amp;ParamBack=<%= ParamBack %>';return false;"><i class="fas fa-times"></i></button>
                      <% End If %></td>
                    <td colspan="10"><table cellpadding="2" cellspacing="1" class="table table-sm">
                        <% 
		  If ModMultiLingua = True Then 
			Response.Write("<tr><th width=""20%"" class=""text-left"">" & etiDescr & "<br>(lingue aggiuntive)</th>")
			Response.Write("<td><div class=""row"">")
		 		For i = 1 to LangMax
					If eval("lang"& i)= True AND LangPred<>i Then 'LangPred è mostrata nella prima riga %>
                        <div class="col-sm-6">
                          <div class="form-group">
                            <% If ModMultiLingua=True Then %>
                            <img class="float-start mt-1" src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" data-bs-toggle="tooltip" />
                            <% End If %>
                              <input class="form-control multilang" name="ProdNome<%= i %>" id="frm<%= ProdottoID %>ProdNome<%= i %>" type="text" style="float:left;" size="38" value="<%= rs("ProdNome" & suffix(i))%>" />
                              <% CheckLunghezzaTesto "frm" & ProdottoID&"ProdNome"& i, 100 %>
                          </div>
                        </div>
                        <% 
                        End If 
                          Next
                      Response.Write("</div></td></tr>")
                      End If	' ModMultiLingua = True  
                        If SchedaCartellaID=999 Then 
                      %>
                        <tr>
                          <th  >Cartella Colori</th>
                          <td><!--#include virtual="/easyStore/colori/CartellaList.asp"--></td>
                        </tr>
                        <%
                      End If
                        If opzMagazzino=True Then  %>
                        <tr>
                          <th  >Taglie</th>
                          <td>&nbsp;
                            <% For i=0 to TotTaglieDisp
                  For i_taglia=0 To TotTaglie
                    If arrTaglie(0,i_taglia)=ProdottoID AND arrTaglie(1,i_taglia)=arrTaglieDisp(i) Then
                        ValMagazzinoTaglie = arrTaglie(3,i_taglia)
                        Exit For
                    Else
                        ValMagazzinoTaglie =0
                    End If
                  Next  %>
                            <span><%= arrTaglieDisp(i) %>: </span>
                            <input class="form-control" name="<%= arrTaglieDisp(i) %>" type="text" value="<%= ValMagazzinoTaglie %>" size="2" />
                            &nbsp;&nbsp;
                            <% Next %></td>
                        </tr>
                        <% End If 'opzMagazzino %>
                        <% If opzMisure=True AND MisureID>0 Then 'mostra la riga solo se esistono possibili varianti %>
                        <tr>
                          <th  ><%= etiParametri %></th>
                          <td><% If MisTipo>0 Then 'scelta taglie si/no %>
                            <table cellpadding="4" cellspacing="0" style="width:auto!important;" class="table table-sm table-bordered">
                              <tr>
                                <% For x_column=0 to Ubound(arrMisNome)  %>
                                <th class="text-center"><%= arrMisNome(x_column) %></th>
                                <% Next %>
                              </tr>
                              <tr>
                                <% 
                              For x_column=0 to Ubound(arrMisNome)
                                valcampo = arrMisNome(x_column)
                                If ProdottoID="" Then Prodmisure = valcampo
                                %>
                                <td style="width:50px;text-align:center;" >
                                  <div class="form-check">
                                  <input class="form-check-input" type="checkbox" name="ProdMisure" value="<%= valcampo %>" id="ProdMisure<%= n %>" title="<%= valcampo %>" <%= SelCheckboxArrayTxt(ProdMisure,valcampo) %>/>
                                  </div>
                                </td>
                                <% 
                                n = n + 1
                              Next 'colonne coppe %>
                              </tr>
                            </table>
                            <% Else %>
                            <% For i=0 To MisNPar-1 %>
                            <div class="col-sm-4">
                              <div class="form-group text-left">
                                <div class="col-sm-5"><%= arrMisNome(i) %></div>
                                <div class="col-sm-5">
                                  <input class="form-control" name="mis<%=(i) %>" type="text"  size="6" value="<%= arrValueMis(i) %>" />
                                </div>
                                <div class="col-sm-2"><%= arrMisUnita(i) %></div>
                              </div>
                              <!--input class="form-control"-group--> 
                            </div>
                            <% Next %>
                            <% End If 'MisTipo %>
                            <input class="form-control" name="MisNPar" type="hidden" value="<%= MisNPar %>"></td>
                        </tr>
                        <% End If %>
                        <% If ProdPrezzoVedi=True Then %>
                        <tr >
                          <th  nowrap="nowrap"><%= etiPrezzo %><br>
                            (info aggiuntive) </th>
                          <td class="row"><% If cnfStoreTipo=0 Then %>
                            <div class="col-auto me-1 bg-opacity-25 bg-warning">
                              <label>IVA</label>
                              <select class="form-select-inline" name="ProdIva">
                                <option value="<%= AliquotaIVA1 %>" <%= selected(AliquotaIVA1,ProdIva) %>><%= AliquotaIVA1 %>%</option>
                                <option value="<%= AliquotaIVA2 %>" <%= selected(AliquotaIVA2,ProdIva) %>><%= AliquotaIVA2 %>%</option>
                                <option value="<%= AliquotaIVA3 %>" <%= selected(AliquotaIVA3,ProdIva) %>><%= AliquotaIVA3 %>%</option>
                                <option <%= selected(AliquotaIVA4,ProdIva) %> value="<%= AliquotaIVA4 %>"><%= AliquotaIVA4 %>%</option>
                                <option value="0" <%= selected(0,ProdIva) %>><%= etiIVA_0 %></option>
                              </select>
                            </div>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Non Scontabile <%= FncIconHelp("Non verranno applicati sconti ulteriori rispetto a quanto specificato in questa riga") %></label>
                              <input class="form-check-input" name="ProdNonScontabile" type="checkbox" <%= checked(ProdNonScontabile,1) %> value="1">
                            </div>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Non Quotato <%= FncIconHelp("Prodotto a prezzo = 0 da quotare successivamente") %></label>
                              <input class="form-check-input" name="ProdNonQuotato" <%= checked(ProdNonQuotato,1) %> type="checkbox" value="1">
                            </div>
                            <div class="col-auto me-1 bg-opacity-25 bg-info">
                              <label>Prezzo al </label>
                              <select class="form-select-inline" name="ProdUM" id="ProdUM">
                                <% For i=0 to UBOUND(arrUnita,2) %>
                                <option value="<%= arrUnita(0,i) %>" <%= selected(ProdUM, arrUnita(0,i)) %>><%= arrUnita(1,i) %></option>
                                <% Next %>
                              </select>
                            </div>
                            <% End If %>
                            <% If ProdPrezzoAPartireDa=True Then %>
                            <div class="col-auto me-1 bg-opacity-25 <%= BoxStile %>">
                              <label>Prezzo "a partire da" <%= FncIconHelp("E' il prezzo che compare nel box di anteprima come <strong>A partire da</strong>") %></label>
                              <input class="form-check-input" name="ProdPrezzoScheda" type="checkbox" value="<%= strTrue %>" <%= checked(bolTrue, ProdPrezzoScheda) %>>
                            </div>
                            <% End If %></td>
                        </tr>
                        <% End If %>
                        <% If LProdTxt(1)<>"" OR LProdNum(1)<>"" OR LProdBool(1)<>"" Then %>
                        <tr>
                          <th >Dati aggiuntivi</th>
                          <td ><% For i=1 to 3 %>
                            <% If LProdTxt(i)<>"" Then %>
                            <div class="col33">
                              <label><%= LProdTxt(i) %></label>
                              <input class="form-control" class="form-control" name="ProdTxt<%= i %>" type="text" value="<%=rs("ProdTxt"& i)%>" size="16" />
                            </div>
                            <% End If %>
                            <% Next %>
                            <% For i=1 to 3 %>
                            <% If LProdNum(i)<>"" Then %>
                            <div class="col33">
                              <label><%= LProdNum(i) %></label>
                              <input class="form-control" name="ProdNum<%= i %>" type="text" value="<%=rs("ProdNum"& i)%>" size="16" />
                            </div>
                            <% End If %>
                            <% Next %>
                            <% For i=1 to 3 %>
                            <% If LProdBool(i)<>"" Then %>
                            <div class="col33">
                              <label>&nbsp;<%= LProdBool(i) %></label>
                              <input class="form-check-input" name="ProdBool<%= i %>" type="checkbox" value="<%= bolTrue %>" <%= checked(bolTrue, rs("ProdBool"&i))%>/>
                            </div>
                            <% End If %>
                            <% Next %></td>
                        </tr>
                        <% End If 'LProdTxt etc.
                
                
                If ProdDataVedi=True Then	 %>
                        <tr>
                          <th  >Periodo</th>
                          <td><div class="col33">
                              <label>da</label>
                              <input class="form-control" type="text" class='datepicker' name="DataInizio" value="<%= DataInizio %>" size="16" />
                            </div>
                            <div class="col33">
                              <label>a</label>
                              <input class="form-control" type="text" class='datepicker' name="DataFine" value="<%= DataFine %>" size="16" />
                            </div></td>
                        </tr>
                        <%   End If	''ProdDataVedi %>
                        <% If opzProdGiacenza=True Then %>
                        <tr>
                          <th >Magazzino</th>
                          <td><div class="col33">
                              <label><%= etiGiacenza %> (n. pezzi)</label>
                              <input class="form-control-inline" name="ProdGiacenza" type="text" id="ProdGiacenza" size="4" value="<%= ProdGiacenza %>" />
                            </div>
                            <div class="col33">
                              <label><%= etiGiacenzaVerifica %> <%= FncIconHelp("Quando selezionato, il prodotto risulterà <strong>acquistabile solo se la giacenza è > 0</strong>;<br>Se deselezionato, invece, risulterà disponibile indipendentemente dalla giacenza.") %></label>
                              <input class="form-check-input" name="ProdGiacenzaVerifica" type="checkbox" value="1" <%= checked(ProdGiacenzaVerifica,1) %> />
                              
                            </div>
                            <div class="col33">
                              <label><%= etiFineSerie %> <%= FncIconHelp("Quando selezionato, se la giacenza è 0 mostrerà <strong>ESAURITO</strong> anzichè <strong>IN RIASSORTIMENTO</strong>") %></label>
                              <input class="form-check-input" name="ProdFuoriProduzione" type="checkbox"  value="1" <%= checked(ProdFuoriProduzione,1) %> />
                            </div>
                            <% End If 'opzProdGiacenza %></td>
                        </tr>
                        <% If ModCommerce=True  Then %>
                        <tr>
                          <th  >E-commerce</th>
                          <td><% If opzProdDisponibilita = True Then %>
                            <div class="col66">
                              <label for="ProdDisponibilita"><%= LProdDisp %></label>
                              <select class="form-select-inline" name="ProdDisponibilita">
                                <% For i=0 to UBOUND(arrProDisp,2) %>
                                <option value="<%= arrProDisp(0,i) %>" <%= selected(ProdDisponibilitaSel, arrProDisp(0,i)) %>><%= arrProDisp(1,i) %></option>
                                <% Next %>
                              </select>
                            </div>
                            <% End If 
                            If opzProdOrdineMin=True Then %>
                            <div class="col33">
                              <label>Min. d'ordine <%= FncIconHelp("Il prodotto sarà ordinabile per il minimo indicato e suoi multipli") %></label>
                              <input class="form-control-inline" name="ProdMinord" type="text" id="ProdMinord" value="<%= ProdMinOrd %>" size="4" />
                            </div>
                            <% End If 'opzProdOrdineMin %>
                            <% If opzProdOrdineMax=True Then %>
                            <div class="col33">
                              <label>Max q.tà
                                ordinabile</label>
                              <input class="form-control-inline" name="ProdMaxOrd" type="text" id="ProdMaxOrd" value="<%= ProdMaxOrd %>" size="4" />
                            </div>
                            <% End If 'opzProdOrdineMax%>
                            <% If opzProdSpecificaPeso>0 Then %>
                            <div class="col66">
                              <label><%= EtiPeso %></label>
                              <% If opzProdSpecificaPeso=1 Then %>
                              <input class="form-control-inline" name="ProdFSped" type="text" id="ProdFSped" value="<%= ProdFSped %>" size="8" />
                              gr.
                              <% ElseIf opzProdSpecificaPeso=2 Then %>
                              <select class="form-select-inline" name="ProdFSped">
                                <%  For i=0 to Ubound(arrPeso,2) %>
                                <option value="<%= arrPeso(0,i) %>" <%= selected(ProdFSped, arrPeso(0,i)) %>><%= arrPeso(1,i) %></option>
                                <% Next %>
                              </select>
                              <% End If 'opzProdSpecificaPeso 1/2 %>
                            </div>
                            <% End If 'opzProdSpecificaPeso>0 %>
                            <% If opzProdTipoTrasporto = True Then %>
                            <div class="col66">
                              <label><%= EtiSpeseTrasporto %></label>
                              <select class="form-select-inline" name="ProdTipoTrasporto">
                                <% For i=0 to UBOUND(arrSpeseTrasp,2) %>
                                <option value="<%= arrSpeseTrasp(0,i) %>" <%= selected(ProdTipoTrasporto, arrSpeseTrasp(0,i)) %>><%= arrSpeseTrasp(1,i) %></option>
                                <% Next %>
                              </select>
                            </div>
                            <% End If 'opzProdTipoTrasporto%></td>
                        </tr>
                        <% End If ' ModCommerce=True %>
                      </table>
                      
                      <!--Table collapsed %> --></td>
                  </tr>
                </form>
                <% 
		rs.MoveNext
	 Loop 
  %>
                  </tbody>
                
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
	ConnectionChiudi()
  
End If		'errore = 0
%>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp; <!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --><script>
  $(document).ready(function() {  
	// ICONA APERTA / CHIUSA PER COLLAPSE RIGA
	$('[data-bs-toggle="collapse"]').on('click',function(){
	  var objectID = $(this).attr("data-bs-target");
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
