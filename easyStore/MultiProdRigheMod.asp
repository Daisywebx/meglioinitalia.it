<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2

bcLiv2 = "Operazioni Batch"
TitoloPagina = "Modifica multipla righe"& " - " & SchNome
pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
TabSel = 2

Dim SchedaID
Dim ProdottoID, FotoExtraID
Dim SchNome, SchCod
Dim ProdPrezzo, ProdIva, ProdSconto, ProdPrezzoScontato
Dim ProdListino1, ProdListino2
Dim ProdPrezzoScheda
Dim ProdMinord, ProdMaxOrd, ProdUM, ProdFSped, ProdDisponibilitaSel
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
Dim MisureID, ProdMisure, arrValueMis
Dim arrMisNome, arrMisUnita, MisNPar, MisTipo
Dim strColori, strTaglie
Dim arrTaglieDisp, TotTaglieDisp, i_taglia
Dim arrTaglie, TotTaglie
Dim ValMagazzinoTaglie
Dim arrColoriDisp, i_colore
Dim ProdTipoTrasporto
Dim ProdTxt(3), ProdNum(3), ProdBool(3)
Dim DataInizio, DataFine
Dim row, i, pg
Dim newrecord 'serve per sapere se la scheda  ancora vuota o no
Dim bg
Dim SQL, rs
Dim arrRecord, TotRecord
Dim arrFoto, TotFoto
Dim ParamBack
Dim NomeFileIco
Dim Tabsel
'***Taglie
Dim arrCirconferenza, arrCoppe
Dim valcampo
Dim x_column, y_row
Dim yConta
Dim n

SchedaID = Request("SchedaID")
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ProdottoID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")

If SchedaID="" OR IsNull(SchedaID) OR IsNumeric(SchedaID)=False Then errore = errore + 1

If errore=0 Then
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  '*** Dati generali scheda
  SQL = "SELECT CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchTaglie, CatSchede.SchColore"& LangAreaPred 
  SQL = SQL & " FROM CatSchede"
  SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
  'Response.Write SQL
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
  If Not rs.EOF Then
	  SchCod = rs("SchCod")
	  SchNome = rs("SchNome" & LangAreaPred)
	  strColori = rs("SchColore" & LangAreaPred)
	  strTaglie = rs("SchTaglie")
  End If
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
	  SQL = "SELECT CatMisure.MisureID, MisNome_"& l(LangPred)&", MisUnita, MisUnitaAlt, MisTipo, MisNPar FROM CatSchede LEFT JOIN CatMisure ON CatSchede.MisureID = CatMisure.MisureID WHERE CatSchede.SchedaID="& SchedaID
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
  bg = "bg1"
  
  ConnectionChiudi()
End If 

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
<script language="javascript">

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
     http.open("post", "/easyStore/misure/TaglieForm_ajx.asp?MisureID=" + strMisureID + "&t=" +<%= ProdMisure %>);
     http.onreadystatechange = handleResponse;
     http.send(null);     
}

var ProdID = 0;
function AssociaFoto(nFotoID){
	var form = eval("document.FrmProdRiga_" + ProdID)
	var FotoExtraID = form.FotoExtraID;
	form.FotoExtraID.value = nFotoID;
	$("#ModalFoto").modal("hide");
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
          <div class="float-end mb-3">
            <button type="button" class="btn btn-sm btn-light" onClick="goToURL('parent','/easyStore/ProdMod.asp?SchedaID=<%= SchedaID %><%= Paramback %>');return false"><i class="fas fa-wrench"></i> &nbsp;Dettagli e Prezzi</button>
          </div>
          <p>Questa pagina gestisce la modifica multipla di TUTTE le righe di dettaglio/prezzi all'interno della scheda: <strong><%= SchNome %></strong><br>
Saranno modificate <strong>SOLO le righe selezionate nella colonna Modifica</strong></p>
          </ul>
          <%  If errore>0 Then %>
          <div class="alert alert-warning">
            <p>Nessuna scheda selezionata</p>
          </div>
          <% Else %>
          <form action="/easyStore/MultiProdRigheAgg.asp" method="post" name="FrmProdMultiBatch" id="FrmProdMultiBatch">
            <table width="100%" cellspacing="1" cellpadding="2" align="center" class="table table-sfondo">
              <% If ProdPrezzoVedi=True Then %>
              <tr>
                <th>Campi</th>
                <th align="center">Modifica</th>
                <th>Valore</th>
              </tr>
              <tr>
                <th><%= etiPrezzo %></th>
                <th align="center"><input name="ModPrezzo" type="checkbox" id="ModPrezzo" value="1"></th>
                <td><input name="PrezzoMulti" type="text" id="PrezzoMulti"  size="16" />
                  &nbsp;&#8364;
                  <% If ProdListino1Utente<>999 and Listino1Eti<>"" Then %>
                  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<%= Listino1Eti %>
                  <input name="ProdListino1Multi" type="text" id="ProdListino1Multi"  size="16" />
                  &nbsp;&#8364;
                  <% End If 	''ProdListino1Utente
	 
	 If ProdListino2Utente<>999 and Listino2Eti<>"" Then %>
                  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<%= Listino2Eti %>
                  <input name="ProdListino2Multi" type="text" id="ProdListino2Multi"  size="16" />
                  &nbsp;&#8364;
                  <% End If	''ProdListino2Utente %></td>
              </tr>
              <% If ProdScontoVedi=True Then %>
              <tr>
                <th><%= etiSconto %>:</th>
                <th align="center"><input name="ModSconto" type="checkbox" id="ModSconto" value="1"></th>
                <td><input name="ProdScontoMulti" type="text" id="ProdScontoMulti" size="10" />
                  % </td>
              </tr>
              <% End If 'ProdPrezzoVediProdPrezzoVedi %>
              <% If TipoUtente=100 Then %>
              <tr>
                <th>Variazione prezzo:</th>
                <th align="center"><input name="ModVariazPrezzo" type="checkbox" id="ModVariazPrezzo" value="1"></th>
                <td><label>
                    <input name="RadioVariazPrezzo" type="radio" id="RadioVariazPrezzo_0" value="aumenta" checked="checked" />
                    Aumenta</label>
                  &nbsp;&nbsp;
                  <label>
                    <input type="radio" name="RadioVariazPrezzo" value="diminuisci" id="RadioVariazPrezzo_1" />
                    Diminuisci</label>
                  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
                  <input name="VariazPrezzo" id="VariazPrezzo" size="20" type="text">
                  % </td>
              </tr>
               <% End If ' tipoutente %>
              <% End If ' ProdPrezzoVedi %>
              
              <% If opzProdGiacenza=True Then %>
              <tr>
                <th>Giacenza (n. pezzi)</th>
                <th align="center"><input name="ModGiacenza" type="checkbox" id="ModGiacenza" value="1"></th>
                <td> <input name="ProdGiacenza" type="text" id="ProdGiacenza" size="4"  /></td>
              </tr>
              
                <tr>
                <th>Considera la giacenza <%= FncIconHelp("Quando selezionato, il prodotto risulterà <strong>acquistabile solo se la giacenza è > 0</strong>;<br>Se deselezionato, invece, risulterà disponibile indipendentemente dalla giacenza.") %></th>
                <th align="center"><input name="ModGiacenzaVerifica" type="checkbox" id="ModGiacenzaVerifica" value="1"></th>
                <td>
                    <label>
                      <input name="ProdGiacenzaVerifica" type="radio" id="ProdGiacenzaVerifica_1" value="1" checked="CHECKED">
                      Sì</label>
                   &nbsp;&nbsp;&nbsp;&nbsp;
                    <label>
                      <input type="radio" name="ProdGiacenzaVerifica" value="0" id="ProdGiacenzaVerifica_0">
                      No</label>
                  </td>
              </tr>
              
                <tr>
                <th>Fine serie</th>
                <th align="center"><input name="ModFuoriProduzione" type="checkbox" id="ModFuoriProduzione" value="1"></th>
                <td><label>
                      <input name="ProdFuoriProduzione" type="radio" id="ProdFuoriProduzione_1" value="1">
                      Sì</label>
                   &nbsp;&nbsp;&nbsp;&nbsp;
                    <label>
                      <input type="radio" name="ProdFuoriProduzione" value="0" id="ProdFuoriProduzione_0" checked="CHECKED">
                      No</label></td>
              </tr>
              <% End If %>

              <% If opzProdDisponibilita=True Then %>
              <tr>
                <th><%= LProdDisp %> </th>
                <th align="center"><input name="ModDisponibilita" type="checkbox" id="ModDisponibilita" value="1"></th>
                <td><select name="ProdDisponibilitaMulti">
                    <option value="">non specificato</option>
                    <% For i=0 to Ubound(arrProDisp,2) %>
                    <option value="<%= arrProDisp(0,i) %>"><%= arrProDisp(1,i) %></option>
                    <% Next %>
                  </select></td>
              </tr>
              <% End If %>
              <% If opzProdSpecificaPeso>0 Then %>
              <tr>
                <th><%= EtiPeso %> </th>
                <th align="center"><input name="ModPeso" type="checkbox" id="ModPeso" value="1"></th>
                <td><%If opzProdSpecificaPeso=1 Then %>
                  <input name="ProdFSpedMulti" type="text" id="ProdFSpedMulti" size="8" />
                  g.
                  <% ElseIf opzProdSpecificaPeso=2 Then %>
                  <select name="ProdFSpedMulti">
                    <% For i=0 to Ubound(arrPeso,2) %>
                    <option value="<%= arrPeso(0,i) %>" ><%= arrPeso(1,i) %></option>
                    <% Next %>
                  </select>
                  <% End If ''opzProdSpecificaPeso%></td>
              </tr>
              <% End If %>
              <% If opzProdTipoTrasporto = True Then %>
              <tr>
                <th><%= EtiSpeseTrasporto %></th>
                <th align="center"><input name="ModTrasporto" type="checkbox" id="ModTrasporto" value="1"></th>
                <td><select name="ProdTipoTrasporto">
                    <option value="0">Standard</option>
                    <option value="1">Gratuito</option>
                    <option value="2">Ingombrante</option>
                  </select></td>
              </tr>
              <% End If 'opzProdTipoTrasporto%>
            </table>
            <div class="text-center">
              <input type="hidden" name="SchedaID" value="<%= SchedaID %>" />
              <input type="hidden" name="Paramback" value="<%= Paramback %>" />
              <button type="submit" class="btn btn-primary"><%= BtnModifica %></button>
            </div>
          </form>
          <% End If 'errore=0 %>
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
<!-- #BeginEditable "scripting" --><!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
