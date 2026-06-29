<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<% 
'*** Aggiornato 21/10/2011 - Categorie multiple e terzo livello
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcLiv2 = etiModifica & " " & etiScheda
If SchDataVedi = True Then FrmAttivaLibrerie = True 

Dim SchedaID
Dim AnagraficaID, PortaleID, PoAzienda
Dim SchCod, SchFotoM, SchLayout
Dim SchNome, SchSlug, SchAnteprima, SchDescr, SchNote, SchColore
Dim VarNome
Dim CartellaID, ComposizioneID
Dim SchCorrelate, SchNewsCorr, SchTaglie, SchCollezione, SchStagione
Dim arrCorrelate, totCorrelate, arrNewsCorrelate, totNewsCorrelate
Dim arrAccessori, totAccessori
Dim DataInizio, DataFine
Dim SchTxt(3), SchNum(3), SchBool(3),SchUrl(3)
Dim SchVisibile, SchRiservato, SchEvid(3), SchSlide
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
ReDim SchSlug(LangMax)
ReDim SchAnteprima(LangMax)
ReDim SchDescr(LangMax)
ReDim SchColore(LangMax)
ReDim SchNote(LangMax)
ReDim SchTxtML(3,LangMax)


If request("save")="1" Then MsgCase = "PaginaSalvata"
SchedaID = FixNumInt(Request("SchedaID"),0)
PortaleID = FixNumInt(Request("PortaleID"),0)
PortaleID =  FixNumInt(Request.cookies("store")("PortaleID"),0)
AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)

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


'****Portale
If ModPortale=True AND cnfPortalStoreMax>0 Then
  Dim arrRecord, totRecord
  SQL = "SELECT `PortaleID`, `PoAzienda` FROM `portale` ORDER BY PoAzienda ASC" 
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If not rs.EOF Then
	  arrRecord = rs.GetRows()
	  totRecord = ubound(arrRecord, 2)
  Else
	  totRecord = -1
  End If	
  rs.close
End If

'*** UltimoRif
SQL = "SELECT SchCod FROM CatSchede ORDER BY SchCod DESC LIMIT 1"
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If not rs.EOF Then
	UltimoRif = rs("SchCod")
Else
	UltimoRif = 0
End If
rs.close

If azione="correggi" Then
	SchCod = Request("SchCod")
	'CategoriaID = Request.Form("CategoriaID")	'attenzione: deve essere da form!!
	CategoriaCOD = Request.Form("Categoria" & extDB)'attenzione: deve essere da form!!
	
	VariantiID = Request("VariantiID")
	MisureID = Request("MisureID")
	SchPrezzo = Request("SchPrezzo")
	SchSconto = Request("SchSconto")
	SchLayout = request("SchLayout")
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			SchNome(i) = Request("SchNome" & i)
			SchSlug(i) = Request("SchSlug" & i)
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
	SchNewsCorr = Request("SchNewsCorr")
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
	SchSlide = Request("SchSlide")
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
	SQL = SQL & ", Categoria.CategoriaCOD, SottoCategoria.SubcatCOD" 
	If opzVarianti=True Then
		SQL = SQL & ", VarNome"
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
		SchCod = rs("SchCod")
		SchFotoM = rs("SchFotoM")
		PortaleID = FixNumInt(rs("PortaleID"),0)
		AnagraficaID = FixNumInt(rs("AnagraficaID"),IDUtente)
		CategoriaCOD =  rs("Subcat" & extDB)
		If CategoriaCOD="0" OR CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD=rs("Categoria" & extDB)
		CategoriaID = rs("Categoria"& extDB)
		VariantiID = rs("VariantiID")
		If opzVarianti=True Then VarNome = rs("VarNome")
		MisureID = rs("MisureID")
		SchPrezzo = rs("SchPrezzo")
		SchSconto = rs("SchSconto")
		CartellaID = rs("ColoriCartellaID")
		ComposizioneID = rs("ComposizioneID")
		SchCorrelate = rs("SchCorrelate")
		SchNewsCorr = rs("SchNewsCorr")
		SchTaglie = rs("SchTaglie")
		SchStagione= rs("SchStagione")
		SchCollezione = rs("SchCollezione")
		For i=1 to LangMax
			If eval("lang"& i)= True Then
				SchNome(i) = rs("SchNome" & suffix(i))
				SchSlug(i) = rs("SchSlug" & suffix(i))
				SchAnteprima(i) = rs("SchAnteprima" & suffix(i))
				If SchAnteprima(i)<>"" Then SchAnteprima(i) = replace(SchAnteprima(i),"<br>",vbcrlf, 1, -1, 0)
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
		SchSlide = rs("SchSlide")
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
		SchLayout = rs("SchLayout")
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
If SchAnteprima(i)<>"" Then SchAnteprima(i) = replace(SchAnteprima(i),"<br>",vbcrlf, 1, -1, 0)
If SchCorrelate<>"" Then
	SchCorrelate = replace(SchCorrelate,",","|")
	arrCorrelate = split(SchCorrelate,"|")
	totCorrelate = Ubound(arrCorrelate)
Else
	totCorrelate = -1
End If
If SchNewsCorr<>"" Then
	SchCorrelate = replace(SchNewsCorr,",","|")
	arrNewsCorrelate = split(SchNewsCorr,"|")
	totNewsCorrelate = Ubound(arrNewsCorrelate)
Else
	totNewsCorrelate = -1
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
	TitoloPagina = bcLiv2
Else
	TitoloPagina = SchNome(LangPred)
End If

'*** Messaggi all'utente
SELECT CASE MsgCase
	CASE "PaginaSalvata"	
	MsgTipo = "alert alert-success"
	MsgTesto = "<strong>OK!</strong> La Scheda è stata salvata."
	
	CASE "PaginaNonTrovata"	
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>ATTENZIONE</strong> Scheda non trovata."
	
	CASE "RaggiuntoLimite"	
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>ATTENZIONE</strong> E' stato raggiunto il limite delle schede che è possibile inserire."
	
	CASE Else	'Messaggio generico
	MsgTipo = "alert alert-info"
	MsgTesto = "<strong>Attenzione!</strong> Non abbandonare la scheda prima di aver salvato i dati."
END SELECT

If opzColore>1 Then ElencoCartelleColori()

pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!--include virtual="/easyStore/custom/arrSchTxt_inc.asp" -->
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<script>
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
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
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
        <div class="tab-content">
          <% If errore>1 Then %>
          <div class="alert alert-warning">
            <% If conta >= StoreMaxProd Then %>
            <p>E' stato raggiunto il numero massimo di prodotti che  possibile inserire&quot;</p>
            <% Else %>
            <p>ATTENZIONE!<strong> La scheda richiesta non esiste</strong> !</p>
            <% End If %>
          </div>
          <% Else %>
          <% CreaAvviso MsgTipo, MsgTesto  %>
          <form action="/easyStore/SchedeAgg.asp" method="post" name="ModificaDati" id="ModificaDati"  onClick="javascript:document.getElementById('avviso').className='alert alert-warning';document.getElementById('avvisotxt').innerHTML='<strong>Attenzione!</strong> Non abbandonare la pagina prima di aver salvato i dati.'">
            <div class="h_title1 margin-bottom-20">Classificazione</div>
            <div class="no-table-mobile"><div class="row"><div class="col-lg-10 col-sm-9">
              <table class="table table-bordered">
                <% If ModPortale=True AND cnfPortalStoreMax>0 Then %>
                <tr>
                  <th class="text-right hidden-xs"><%= rowCount %>&nbsp;
                    <% rowCount=rowCount+1 %></th>
                  <th class="th-label">Portale : <%= etiPortaleAzienda %> <%= FncIconRequired%></th>
                  <th class="th-help">&nbsp;</th>
                  <td>
                    <select class="form-select" name="PortaleID">
                      <option value="0" <%= selected(PortaleID,0) %>>-</option>
                      <% For i=0 to totRecord %>
                      <option value="<%= arrRecord(0,i) %>" <%= selected(PortaleID,arrRecord(0,i)) %>><%= arrRecord(1,i) %></option>
                      <% Next %>
                    </select></td>
                  <td class="hidden-xs">&nbsp;</td>
                </tr>
                <% End If 'ModPortale %>
                <tr>
                  <th width="20" class="text-right hidden-xs"><%= rowCount %>&nbsp;
                    <% rowCount=rowCount+1 %></th>
                  <th class="th-label"><%= EtiCategorie %> <%= FncIconRequired%><br class="hidden-xs" />
                    [ <a href="/easyAdmin/categorie/SettoreMod.asp" target="_blank"><%= etiElenco %> <%= etiCategorie %></a> ]</th>
                  <th width="16" class="th-help"><% If CnfCategorieMultiple = True Then 
				  MsgHelpTesto = "E' possibile selezionare una o più categorie di appartenenza. <strong>Per la selezione multipla, tenere premuto il tasto CTRL</strong> durante la selezione."
				  %>
                    <%= FncIconHelp(MsgHelpTesto) %>
                    <% End If %></th>
                  <td ><% 
                  strSelect_onChange = " onchange=""AggiornaElencoMarche(this.value); return false;""" 
                  strSelect_onChange = ""
                  %>
                    <% SelectCategoriaAll "CategoriaCod", ModuloID, True %></td>
                  <td class="hidden-xs" width="300" ><% If azione="modifica" AND CnfStoreCategorieMulti = True Then %>
                    <em>Questa scheda è attualmente presente in:</em>
                    <ol>
                      <% 
                      For i=0 TO TotCategoria 
                        CategoriaCanc = arrCategoria(0,i) 'ID - Attenzione!! Usare ID e non CategoriaID o SubcatID!!
                        Response.Write("<li><a class=""text-danger"" title=""Rimuovi dalla Categoria"" href=""/easyStore/SchedaCatMultiCanc.asp?cid="&CategoriaCanc &"&schedaID="&SchedaID &"&ParamBack="& Server.UrlEncode(ParamBack) &""">")
                        Response.Write("<i class=""bi bi-trash""></i>&nbsp;&nbsp;")
                        Response.Write(UCASE(arrCategoria(3,i))& " -" & arrCategoria(2,i))
                        If arrCategoria(5,i)<>"" Then Response.Write(" - " & arrCategoria(5,i))
                      
                        Response.Write("</a></li>")
                      Next 
                    %>
                    </ol>
                    <% End If 'CnfStoreCategorieMulti %></td>
                </tr>
                <% If opzVarianti=True Then %>
                <tr>
                  <th class="text-right hidden-xs"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= EtiVarianti %>&nbsp;<br class="hidden-xs" />
                    [ <a href="/easyAdmin/varianti/VarMod.asp?ModuloID=2" target="_blank"><%= etiElenco %> <%= EtiVarianti %></a> ]</th>
                  <th class="th-help" width="16"  >&nbsp;</th>
                  <td><div id="ElencoMarche">
                      <% strSelect_onChange = "" %>
                      <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></div></td>
                  <td class="hidden-xs" width="200" >&nbsp;</td>
                </tr>
                <% End If %>
                <% If cnfStoreCollezioni = True Then %>
                <tr>
                  <th class="text-right hidden-xs"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiCollezioni %></th>
                  <th class="th-help" >&nbsp;</th>
                  <td><select class="form-select" name="SchCollezione">
                      <option value="0">-</option>
                      <% For y=0 to ubound(arrCollection,2) %>
                      <option value="<%= arrCollection(0,y) %>" <%= selected(SchCollezione, arrCollection(0,y)) %>><%= arrCollection(1,y) %></option>
                      <% Next %>
                    </select></td>
                  <td class="hidden-xs">&nbsp;</td>
                </tr>
                <% End If 'cnfStoreCollezioni %>
                <% If cnfStoreStagioni = True Then %>
                <tr>
                  <th class="text-right hidden-xs"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiStagioni %></th>
                  <th class="th-help" >&nbsp;</th>
                  <td><select class="form-select" name="SchStagione">
                      <option value="0">-</option>
                      <% For y=0 to ubound(arrStagione,2) %>
                      <option value="<%= arrStagione(0,y) %>" <%= selected(SchStagione, arrStagione(0,y)) %>><%= arrStagione(1,y) %></option>
                      <% Next %>
                    </select></td>
                  <td class="hidden-xs">&nbsp;</td>
                </tr>
                <% End If 'cnfStoreStagioni %>
                <% If SchCodVedi = True Then %>
                <tr>
                  <th class="text-right hidden-xs"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiCodice %> <%= FncIconRequired%></th>
                  <th width="16" class="th-help"><% MsgHelpTesto = "E' obbligatorio indicare o il nome o il SchCod del prodotto"%>
                    <%= FncIconHelp(MsgHelpTesto) %></th>
                  <td>
                    <input name="SchCod" type="text" class="form-control" value="<%= SchCod %>" size="20" /></td>
                  <td width="200" class="hidden-xs" ><% If CnfStoreTipo = 1 Then %>
                    <em>Ultimo Rif. inserito:</em> <strong><%= UltimoRif %></strong>
                    <% End If %></td>
                </tr>
                <% End If 'SchCodVedi = True %>
              </table></div><div class="col-lg-2 col-sm-3 text-center"><% If SchFotoM<>"" Then %><img src="/easyUp/store/square/<%= SchFotoM %>" class="img-fluid" style="max-width:200px;"><% End If %></div></div><!--//row-->
              <div class="h_title1"><%= etiDescrizione %></div>
              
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
                restartRow = rowCount	'prima riga della descrizione
                For i = 1 to LangMax
                  If eval("lang"& i)= True Then 
                    rowCount = restartRow		'riallineo il conteggio di righe in base alla lingua
                  %>
               <div class="tab-content">
                <div id="tabs-<%= i %>" class="tab-pane fade <%= CollapseShow(FixNumInt(LangPred,i), i) %>" role="tabpanel" aria-labelledby="tabs-<%= i %>" tabindex="0">
                  <p><%= etiLinguaAttiva %>: <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>"  /> <strong><%= UCASE(ltxt(i)) %></strong></p>
                  <table class="table striped table-bordered" >
                    <tr>
                      <th width="30" nowrap="nowrap" class="text-right hidden-xs"><%= rowCount %>
                        <% If ModLingue>1 Then %>
                        .<%= i %>
                        <% End If %>
                        <% rowCount=rowCount+1 %>
                      </th>
                      <th class="th-label"><%= EtiScheda %> <%= FncIconRequired%></th>
                      <th class="th-help"><%= FncIconHelp(MsgHelpTesto) %></th>
                      <td><input name="SchNome<%= i %>" type="text" class="form-control multilang" id="SchNome<%= i %>" value="<%= SchNome(i) %>" size="50" />
                        <% CheckLunghezzaTesto "SchNome"& i, 100 %><input type="hidden" value="SchSlug<%= i %>" name="<%= SchSlug(i) %>" /></td>
                    </tr>
                    <% If SchAnteprimaVedi=True Then %>
                    <tr>
                      <th  nowrap="nowrap"  class="text-right hidden-xs"><%=rowCount%>
                        <% rowCount=rowCount+1 %>
                        <% If ModLingue>1 Then %>
                        .<%= i %>
                        <% End If %></th>
                      <th class="th-label" ><%= EtiPreview %></th>
                      <th width="30" class="th-help" ><%= FncIconHelp("Anteprima della scheda- Non sono consentite formattazioni di testo. <br><strong>Max 250 caratteri</strong>.") %></th>
                      <td ><textarea name="SchAnteprima<%= i %>" cols="80" rows="3" class="form-control multilang" id="SchAnteprima<%= i %>"><%= SchAnteprima(i) %></textarea><% CheckLunghezzaTesto "SchAnteprima"& i, 250 %></td>
                    </tr>
                    <% End If 'SchAnteprima %>
                    <% If SchDescrVedi=True Then %>
                    <tr>
                      <th  nowrap="nowrap" class="text-right hidden-xs"><%=rowCount%>
                        <% If ModLingue>1 Then %>
                        .<%= i %>
                        <% End If %></th>
                      <th  class="th-label" ><%= etiDescrizione %></th>
                      <th width="30" class="th-help" >&nbsp;</th>
                      <td><textarea class="form-control multilang" name="SchDescr<%= i %>" cols="90" rows="20" id="SchDescr<%= i %>"><%= SchDescr(i) %></textarea></td>
                    </tr>
                    <% rowCount=rowCount+1%>
                    <% End If 'SchDescrVedi=True %>
                    <%
                    '***Campi opzionali testo multilingua
                    For y=1 to 3 
                      If LSchTxtML(y,i)<>"" Then %>
                    <tr>
                      <th nowrap="nowrap" class="hidden-xs text-right"><%=rowCount%>
                        <% If ModLingue>1 Then %>
                        .<%= i %>
                        <% End If %>
                        <% rowCount=rowCount+1%></th>
                      <th class="th-label" ><%= LSchTxtML(y,i) %></th>
                      <th class="th-help">&nbsp;</th>
                      <td><textarea name="SchTxt<%= y %><%= suffix(i) %>" id="SchTxt<%= y %><%= suffix(i) %>" cols="70" rows="2"><%= SchTxtML(y,i) %></textarea></td>
                      <td></td>
                    </tr>
                    <% End If %>
                    <% Next %>
                  <% If SchNoteVedi=True Then %>
                    <tr>
                      <th width="30" nowrap="nowrap" class="hidden-xs text-right"><%=rowCount%>
                        <% If ModLingue>1 Then %>
                        .<%= i %>
                        <% End If %></th>
                      <th class="th-label" ><%= etiNote %></th>
                      <th width="30" class="th-help" ><% 
                        MsgHelpTesto = "Il testo inserito in questo campo comparirà in evidenza sulla pagina al pubblico."
                        %>
                        <%= FncIconHelp(MsgHelpTesto) %></th>
                      <td>
                        <textarea rows="3" id="SchNote<%= i %>" class="form-control multilang" name="SchNote<%= i %>" cols="50"><%= SchNote(i) %></textarea>
                        <% CheckLunghezzaTesto "SchNote"& i, 250 %></td>
                    </tr>
                    <% rowCount=rowCount+1 %>
                    <% End If  'SchNoteVedi=True %>
                    <% If opzColore>0 Then  %>
                    <tr>
                      <th width="30" nowrap="nowrap" class="text-right"><%=rowCount%>
                        <%rowCount=rowCount+1%></th>
                      <th width="180" class="th-label"><%= etiColori %></th>
                      <th width="30"  class="th-help"><% 
                        MsgHelpTesto = "<strong>ATTENZIONE: Non compilare questo campo se i vari colori non hanno lo stesso prezzo o se desideri gestire le giacenze per colore !</strong><br>Inserire i diversi colori separandoli con con un&quot; pipe&quot;: |."
                        Response.Write(FncIconHelp(MsgHelpTesto))  
                      %></th>
                      <td>
                        <input name="SchColore<%= i%>" id="SchColore<%= i%>" type="text" class="form-control multilang" value="<%= SchColore(i) %>" placeholder="bianco|verde|blu">
                        <% CheckLunghezzaTesto "SchColore"& i, 250 %></td>
                    </tr>
                    <% End If %>

                  </table>
                  
                </div>
                <!-- Tab -->
                <%
					End If		'eval("lang"& i)= True
				  Next
 			   %>
              </div>
              <!--tabs-lingue-->
              
              <div class="h_title3">Informazioni aggiuntive</div>
              <table class="table table-bordered">
                <% If opzColore>=2 Then 'C %>
                <tr>
                  <th width="30" class="hidden-xs text-right"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label"><%= EtiCartellaColori %><br class="hidden-xs" />
                    [ <a href="/easyStore/colori/CartelleColori.asp"><%= EtiCartellaColori %></a> ]</th>
                  <td class="th-help" width="30" >&nbsp;</td>
                  <td><!--#include virtual="/easyStore/colori/CartellaList.asp"--></td>
                </tr>
                <% End If %>
                <% If opzComposizione=True Then %>
                <tr>
                  <th width="30" class="hidden-xs text-right"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th nowrap="nowrap" class="th-label" ><%= EtiComposiz %><br class="hidden-xs" />
                    [ <a href="/easyStore/composiz/ComposizMod.asp" target="_blank"><%= etiElenco %> <%= EtiComposiz %></a> ] </th>
                  <td width="30" class="th-help" ><% 
				  MsgHelpTesto = "<strong>ATTENZIONE: questo campo deve essere utilizzato ESCLUSIVAMENTE in caso di numerose ripetizioni delle composizioni"
					Response.Write(FncIconhelp(MsgHelpTesto))  
				 %></td>
                  <td>
                    <% 
				  '*** creaSelectArr(nomeSelect, nomeArray, stileArray, nValoreSel) 
				  CreaComposizAllArr(0)
				  creaSelectArr "ComposizioneID", arrComposiz, "", ComposizioneID
				  %></td>
                </tr>
                <% End If %>
                <% If opzModelli=True Then %>
                <tr>
                  <th width="30" class="text-right"><%=rowCount%>
                    <% rowCount=rowCount+1%></th>
                  <th width="180" nowrap="nowrap" class="th-label" ><%= EtiModelli %><br />
                    [ <a href="/easyStore/modello/ModelloMod.asp" target="_blank"><%= etiElenco %> <%= EtiModelli %></a> ] </th>
                  <td width="30"  class="th-help">&nbsp;</td>
                  <td ><!--#include virtual="/easyStore/modello/ModelloCheckbox.asp"--></td>
                </tr>
                <% End If %>
                
                <% If opzTaglie=True  Then 'se True le taglie sonso specificate in dettaglio prodotti %>
                <tr>
                  <th width="30" class="hidden-xs text-right"><%=rowCount%></th>
                  <th class="th-label" ><%= LTaglie %>
                    <% rowCount=rowCount+1%></th>
                  <td width="30" class="th-help" ><%' If i=LangPred Then 
                      MsgHelpTesto = "<strong>ATTENZIONE: Non compilare questo campo se le varie taglie non hanno lo stesso prezzo o se desideri gestire le giacenze per taglia !</strong><br>Inserire le diverse taglie separandole con con un&quot; pipe&quot;: | "
                        Response.Write(FncIconHelp(MsgHelpTesto))  
                    ' End If %></td>
                  <td><input name="SchTaglie" type="text" class="form-control" value="<%= SchTaglie %>" placeholder="XS|S|M|L|XL|XXL"></td>
                </tr>
                <% End If 'opzTaglie=True  %>

                <% If opzMisure=True Then%>
                <tr>
                  <th width="30" class="text-right hidden-xs"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiUnitaMisure %> <br class="hidden-xs" />
                    [ <a href="/easyStore/misure/MisureElenco.asp"><%= etiUnitaMisure %></a> ]</th>
                  <td width="30" class="th-help" ><%' If i=LangPred Then 
                      MsgHelpTesto = "<strong>ATTENZIONE: Seleziona questo campo desideri mostrare la disponibilità dei varianti per taglia !</strong>"
                        Response.Write(FncIconHelp(MsgHelpTesto))  
                    ' End If %></td>
                  <td ><!--#include virtual="/easyStore/misure/MisureList_inc.asp"--></td>
                </tr>
                <% End If %>

                <% If CnfStoreCategorieParamOpz = True Then %>
                <tr>
                  <th width="30" class="hidden-xs text-right"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label" ><%= etiFiltri %> &nbsp;<%= etiCategoria %><br class="hidden-xs">
                    [ <a target="_blank" href="/easyAdmin/categorie/CategoriaParametriOpz.asp?ModuloID=2&CategoriaCOD=<%= CategoriaCOD %>"><%= etiElenco %>&nbsp;<%= etifiltri %></a> ]</th>
                  <td class="th-help" ><% 
				  MsgHelpTesto = "Per il pubblico, questi parametri sono usati come filtro di ricerca e compaiono nella scheda descrittiva."
					Response.Write(FncIconHelp(MsgHelpTesto))  
			 %></td>
                  <td><div id="configuratore">
                      <% Server.Execute "/easyStore/SchedeParametriOpz.asp" %>
                    </div></td>
                </tr>
                <% End If 'CnfStoreCategorieParamOpz = True 
		'**** Campi facoltativi
       	For i=1 to 3 
			 If LSchTxt(i)<>"" Then %>
                <tr>
                  <th class="hidden-xs text-right"><span class="text-right"><%=rowCount%>
                    <% rowCount=rowCount+1 %>
                    </span></th>
                  <th class="th-label" ><%= LSchTxt(i) %>
                  <br>
                  [ <a href="/easyAdmin/varianti/VarMod.asp?ModuloID=2&g=<%= i %>" target="_blank"><%= etiModifica %> &nbsp;<%= etiElenco %> </a> ]
                  </th>
                  <td class="th-help" class="text-center">&nbsp;</td>
                  <td><% If SchTxtType(i)="select" Then %>
                    &nbsp;
                    <select class="form-select" name="SchTxt<%= i %>">
                      <option value="0">-</option>
                      <% For i_txt=0 to ubound(eval("arrSchTxt" & i),2) %>
                      <% If eval("arrSchTxt" & i)(1,i_txt)<>"" Then %>
                      <option value="<%= eval("arrSchTxt" & i)(0,i_txt) %>" <%= selected(SchTxt(i), eval("arrSchTxt" & i)(0,i_txt)) %>><%= eval("arrSchTxt" & i)(1,i_txt) %></option>
                      <% End If %>
                      <% Next %>
                    </select>
                    <% 
                    ElseIf SchTxtType(i)="checkbox" Then 
						            If SchTxt(i)<>"" Then 
                          arrValoriTxt = split(SchTxt(i),",")
                        Else
                          arrValoriTxt = ""
                        End If
                        For i_txt=0 to ubound(eval("arrSchTxt" & i),2) %>
                    <div class="col-auto">
                      <input name="SchTxt<%= i %>" type="checkbox" id="SchTxt<%= i %>" value="<%= eval("arrSchTxt" & i)(0,i_txt) %>"  <%= SimpleArrayChecked(eval("arrSchTxt" & i)(0,i_txt), arrValoriTxt) %>/>
                      <%= eval("arrSchTxt" & i)(1,i_txt) %></div>
                    <% Next %>
                    <% Else %>
                    <input name="SchTxt<%= i %>" type="text" class="form-control" id="SchTxt<%= i %>" size="70" value="<%= SchTxt(i) %>" />
                    <% End If %></td>
                </tr>
                <% End If 
		Next
		
        For i=1 to 3 %>
                <% If LSchNum(i)<>"" Then %>
                <tr>
                  <th width="30" class="text-right"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th width="180" class="th-label" ><%= LSchNum(i) %></th>
                  <td width="30"  class="th-help">&nbsp;</td>
                  <td>
                    <% If SchNumType(i)="select" Then %>
                    <select class="form-select" name="SchNum<%= i %>">
                      <option value="0">-</option>
                      <% For y=0 to ubound(eval("arrSchNum" & i),2) %>
                      <% If eval("arrSchNum" & i)(1,y)<>"" Then %>
                      <option value="<%= eval("arrSchNum" & i)(0,y) %>" <%= selected(SchNum(i), eval("arrSchNum" & i)(0,y)) %>><%= eval("arrSchNum" & i)(1,y) %></option>
                      <% End If %>
                      <% Next %>
                    </select>
                    <% Else %>
                    <input name="SchNum<%= i %>" type="text" class="form-control" id="SchNum<%= i %>" size="8" value="<%= SchNum(i) %>" />
                    <% End If %></td>
                </tr>
                <% End If %>
                <% Next %>
                <%  For i=1 to 3 %>
                <% If LSchBool(i)<>"" Then %>
                <tr>
                  <th width="30" class="text-right"><%=rowCount%></th>
                  <th width="180" class="th-label" ><%= LSchBool(i) %>
                    <% rowCount=rowCount+1%></th>
                  <td width="30"  class="th-help">&nbsp;</td>
                  <td>
                    <input name="SchBool<%= i %>" type="Checkbox" value="1" <%= checked(1, SchBool(i)) %> />
                    &nbsp;<%= SchBolCampi(1,i) %></td>
                </tr>
                <% End If %>
                <% Next %>
                <% If SchPrezzoVedi=True AND SchMultiProd = False Then %>
                <tr>
                  <th width="30" class="text-right"><%=rowCount%></th>
                  <th width="180" class="th-label" ><%= etiPrezzo %>
                    <%rowCount=rowCount+1%></th>
                  <td width="30"  class="th-help">&nbsp;</td>
                  <td>
                    <input name="SchPrezzo" type="text" class="form-control" id="SchPrezzo" size="8" value="<%= SchPrezzo %>" style="max-width:200px; display:inline-block;">
                    Euro</td>
                </tr>
                <% Else %>
                <input type="hidden" name="SchPrezzo" id="SchPrezzo" value="<%= SchPrezzo %>" />
                <input name="SchSconto" type="hidden" id="SchSconto" value="<%= SchSconto %>" />
                <% End If %>
                <% If opzSchedeCorrelate=True Then %>
                <tr>
                  <th width="30" class="text-right hidden-xs"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label"><%= EtiSchedeCorr %></th>
                  <td width="30"  class="th-help"><%
				  MsgHelpTesto = "Inserire i diversi ID Scheda (<strong>solo numeri</strong>), uno per casella"
					Response.Write(FncIconHelp(MsgHelpTesto))  
				 %></td>
                  <td ><% For i=0 to 9 
					  If i<=totCorrelate Then
						  val = arrCorrelate(i)
					  Else
						  val = ""
					  End If
				%>
                    &nbsp;
                    <input class="elencomultinum" name="SchCorrelate" type="text" size="4" value="<%= val %>"/>
                    &nbsp;&nbsp;&nbsp;&nbsp;
                    <% If i=4 Then Response.Write("<br />") %>
                    <% Next %></td>
                </tr>
                <% End If %>
                <% If opzPagineCorrelate=True Then %>
                
                <tr>
                  <th width="30" class="text-right hidden-xs"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label">Pagine correlate</th>
                  <td width="30"  class="th-help"><%
				  MsgHelpTesto = "Inserire i diversi ID Pagina (<strong>solo numeri</strong>), uno per casella"
					Response.Write(FncIconHelp(MsgHelpTesto))  
				 %></td>
                  <td ><% For i=0 to 9 
					  If i<=totNewsCorrelate Then
						  val = arrNewsCorrelate(i)
					  Else
						  val = ""
					  End If
				%>
                    &nbsp;
                    <input class="elencomultinum" name="SchNewsCorrelate" type="text" size="4" value="<%= val %>"/>
                    &nbsp;&nbsp;&nbsp;&nbsp;
                    <% If i=4 Then Response.Write("<br />") %>
                    <% Next %></td>
                </tr>
                
                <% End If 'opzPagineCorrelate %>

                
                
                <% If opzSchedeAccessori=True Then %>
                <tr>
                  <th width="30" class="text-right hidden-xs"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th class="th-label"><%= EtiSchedeAccessori %></th>
                  <td class="th-help" width="30" ><%
				  MsgHelpTesto = "Inserire i diversi ID Scheda (<strong>solo numeri</strong>) , uno per casella"
					Response.Write(FncIconHelp(MsgHelpTesto))  
				 %></td>
                  <td ><% For i=0 to 9
					  If i<=totAccessori AND not isArrayEmpty(arrAccessori) Then
						  val = arrAccessori(0,i)
					  Else
						  val = ""
					  End If
				%>
                    &nbsp;
                    <input class="elencomultinum" name="SchAccessori" type="text" size="4" value="<%= val %>"/>
                    &nbsp;&nbsp;&nbsp;&nbsp;
                    <% If i=4 Then Response.Write("<br />") %>
                    <% Next %></td>
                </tr>
                <% End If 'opzSchedeAccessori %>
                <% If SchDataVedi=True Then %>
                <tr id="data" class="bg-warning bg-opacity-25">
                  <th width="30" class="text-right"><%=rowCount%>
                    <% rowCount=rowCount+1 %></th>
                  <th width="180" class="th-label" > <% If ModCommerce = True Then %><%= etiOfferteATempo %><% Else %><%= etiData %><% End If %></th>
                  <td width="30"  class="th-help"><% MsgHelpTesto = "Indicare la data di inizio e di fine" %>
                    <%= FncIconHelp(MsgHelpTesto) %></td>
                  <td><table cellpadding="4">
                      <tr>
                        <td>dal:</td>
                        <td><!-- inizio -->
                          
                          <input type="text" name="DataInizio" class="datepicker" value="<%= DataInizio %>" size="16" /></td>
                        <td>&nbsp;al:</td>
                        <td><!-- fine -->
                          
                          <input type="text" name="DataFine" class="datepicker" value="<%= DataFine %>" size="16" /></td>
                      </tr>
                    </table></td>
                </tr>
                <% End If %>
                <% For i= 1 to 3 %>
                <% If LSchUrl(i)<>"" Then %>
                <tr>
                  <th width="30" class="hidden-xs text-right"><%=rowCount%></th>
                  <th class="th-label"><%= LSchUrl(i) %>
                    <%rowCount=rowCount+1%></th>
                  <td class="th-help" width="30" ><% MsgHelpTesto = "Inserire qui il <strong>codice di condivisione</strong> suggerito dal sito di riferimento (es. YouTube, Vimeo).<br>Per YouTube: <em>Condividi</em>" %>
                    <%= FncIconHelp(MsgHelpTesto) %></td>
                  <td>
                    <textarea name="SchUrl<%= i %>" cols="50" rows="2" class="form-control" id="SchUrl<%= i %>"><%= SchUrl(i) %></textarea>
                    <p class="info float-end">es. https://youtu.be/o1u681dT3pE</p></td>
                </tr>
                <% End If 'LSchUrl(i)<>""%>
                <% Next %>
                <% If SchNewsIDVedi=True Then %>
                <tr>
                  <th width="30" class="text-right"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th width="180" class="th-label" >Crea link a pagina Pages: </th>
                  <td width="30"  class="th-help"><% 
				MsgHelpTesto = "Inserire L&acute;ID della pagina (solo numeri): la pagina deve essere stata già creata"
				 %>
                    <%= FncIconHelp(MsgHelpTesto) %></td>
                  <td>
                    <input name="PageID" type="text" class="form-control" id="PageID" size="8" value="<%= PageID %>" />
                    PageID </td>
                </tr>
                <% End If %>
                <% If SchMultiProd = True Then %>  
                 <tr>
                  <th width="30" class="text-right"><%=rowCount%>
                    <%rowCount=rowCount+1%></th>
                  <th width="180" class="th-label" >Layout Scheda </th>
                  <td width="30"  class="th-help"><% 
				MsgHelpTesto = "Scegli la visualizzazione della scheda " & etiSchedaRighe
				 %>
                    <%= FncIconHelp(MsgHelpTesto) %></td>
                  <td>
                    <select id="SchLayout" name="SchLayout" class="form-control">
                      <option value="0" <%= selected(SchLayout,0) %>>Default</option>
                      <option value="1" <%= selected(SchLayout,1) %>>Tabella</option>
                   </select></td>
                </tr>
               <% End If %>
                <tr>
                  <th class=" hidden-xs text-right"><%=rowCount%>
                    <% rowCount = rowCount+1 %></th>
                  <th class="th-label"><%= etiVisibilita %></th>
                  <td class="th-help" >&nbsp;</td>
                  <td class="row"><div title="<%= etiVisibileON %>/<%= etiVisibileOFF %>"  data-bs-toggle="tooltip" class="col-auto p-3 mb-2"><i class="bi bi-eye fa-lg link-dark"></i>&nbsp;&nbsp;&nbsp;
                      <input name="SchVisibile" type="checkbox" value="1" <%= checked(SchVisibile,1) %>>
                    </div>
                    <% If eSUtenteSchedeRis > 0 Then %>
                    <div title="<%= etiriservato %>" data-bs-toggle="tooltip" class="col-auto p-3 mb-2"><i class="bi bi-lock fa-lg link-dark"></i>&nbsp;&nbsp;&nbsp;
                      <input name="SchRiservato" type="checkbox" value="1" <%= checked(SchRiservato,1) %>>
                    </div>
                    <% End If %>
                    <% If Evid1Max>0 Then %>
                    <div title="<%= etiStoreEvid1 %>" data-bs-toggle="tooltip" class="col-auto p-3 mb-2"><%= etiStoreEvid1 %>&nbsp;&nbsp;&nbsp;
                      <input name="SchEvid1" type="checkbox" value="1" <%= checked(SchEvid(1),1) %>>
                    </div>
                    <% End If 'Evid1Max %>
                    <% If Evid2Max>0 Then %>
                    <div title="<%= etiStoreEvid2 %>" data-bs-toggle="tooltip" class="col-auto p-3 mb-2"><%= etiStoreEvid2 %>&nbsp;&nbsp;&nbsp;
                      <input name="SchEvid2" type="checkbox" value="1" <%= checked(SchEvid(2),1) %>>
                    </div>
                    <% End If 'Evid2Max %>
                    <% If Evid3Max>0 Then %>
                    <div title="<%= etiStoreEvid3 %>" data-bs-toggle="tooltip" class="col-auto p-3 mb-2"><%= etiStoreEvid3 %>&nbsp;&nbsp;&nbsp;
                      <input name="SchEvid3" type="checkbox" value="1" <%= checked(SchEvid(3),1) %>>
                    </div>
                    <% End If 'Evid1Max %>
                    <% If cnfStoreSlideMax>0 Then %>
                    <div title="<%= etiStoreSlide %>" data-bs-toggle="tooltip" class="col-auto p-3 mb-2"><%= etiStoreSlide %>&nbsp;&nbsp;&nbsp;
                      <input name="SchSlide" type="checkbox" value="1" <%= checked(SchSlide,1) %>>
                    </div>
                    <% End If %></td>
                </tr>
              </table>
              <% If StoreOpzMappa = True Then %>
              <!--#include virtual="/easyStore/MappaCoordPerModulo_inc.asp"-->
              <% End If %>
              <% If opzDuplicazioni=True AND SchedaID>0 Then %>
              <div class="h_title3">Duplica Scheda</div>
              <table class="table table-bordered">
                <tr>
                  <th width="30" class="hidden-xs text-right"><%=rowCount%>&nbsp;</th>
                  <th><%= etiDuplicato %></th>
                  <th width="30" class="th-help"><% MsgHelpTesto = "Serve per creare rapidamente schede dal contenuto simile. Modifica la scheda e seleziona la casella prima di salvarla: la scheda originale sarà mantenuta e si creerà una nuova scheda con i nuovi dati." %>
                    <%= FncIconHelp(MsgHelpTesto) %></th>
                  <td>Seleziona le casella dei dati che desideri duplicare:<br>
                    <br>
                    <input name="DuplicaScheda" type="checkbox" id="DuplicaScheda" value="1" />
                    Dati della scheda
                    (i dati di base originali della scheda saranno conservati). <br>
                    <%
				
					  If opzDuplicaProdotti = True Then %>
                    <input name="DuplicaProdotti" type="checkbox" id="DuplicaProdotti" value="1" />
                    <%= etiSchedaRighe %> / Righe dettaglio<br />
                    <% End If
					
					If opzDuplicaImg = True Then %>
                    <input name="DuplicaImg" type="checkbox" id="DuplicaImg" value="1" />
                    <%= etiImmagini %><br />
                    <input type="hidden" value="<%= SchFotoMxDuplica %>" name="SchFotoMxDuplica" />
                    <% End If
					If opzAllegati>0 AND opzDuplicaAllegati = True Then %>
                    <input name="DuplicaAllegati" type="checkbox" id="DuplicaAllegati" value="1" />
                    <%= etiAllegati %><br />
                    <% End If 
					 
					  If opzModelli=True AND opzDuplicaModelli = True Then %>
                    <input name="DuplicaModelli" type="checkbox" id="DuplicaModelli" value="1" />
                    <%= etimodello %><br />
                    <% End If
					 
					  If opzTabCustom=True AND opzDuplicaInfoAggiuntive = True Then %>
                    <input name="DuplicaInfoAggiuntive" type="checkbox" id="DuplicaInfoAggiuntive" value="1" />
                    <%= etiCustom %><br />
                    <% End If 
				 'End If  '''bds MYSQL %></td>
                </tr>
                <% End If ''opzDuplicazioni%>
                <tr>
                  <td colspan="4"><input type="hidden" name="azione" value="<%= azione %>" />
                    <input type="hidden" value="<%= AnagraficaID %>" name="AnagraficaID" />
                    <input type="hidden" value="<%= VarNome %>" name="VarNome" />
                    <input type="hidden" name="back" value="<%= request("back") %>" />
                    <input type="hidden" value="<%= SchedaID %>" name="SchedaID" />
                    <input type="hidden" value="<%= ParamBack %>" name="ParamBack" />
                    <div class="text-center">
                      <button class=" btn btn-lg btn-primary" type="submit" ><%= BtnSalvaDati %></button>
                    </div></td>
                </tr>
              </table>
            </div>
            <!--no-table-mobile-->
          </form>
          <% End If 'errore = 0%>
          <div class="clear"></div>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->
    <div class="card p-2 mb-5 shadow"><h6>Note</h6>
      <p class="help-text"><%= FncIconRequired%></span><%= RequiredMsg %></p>
      <p class="help-text"><strong>PIPE [ | ]</strong> Su una tastiera standard QWERTY , il &quot;pipe&quot; è il primo tasto della seconda fila in alto (a sinistra dell'1. Si ottiene tenendo premuto il tasto MAIUSC.</p></div>
      <!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
<% If opzAdvEditor=True Then %>
<script src="/ckeditor/ckeditor.js"></script> 
<script src="/ckeditor/adapters/jquery.js"></script> 
<script language="JavaScript">
    <!--
    $( document ).ready( function() {
		<% For i = 1 to LangMax %>
         $( 'textarea#SchDescr<%= i %>' ).ckeditor({
		 <% If RilevaMobile = True Then %>
		 customConfig: '/CKEditor/config_basic.js'
		 <% End If %>
		});
		// $( 'textarea#SchTxt1<%= suffix(i) %>' ).ckeditor({
//	 customConfig: '/CKEditor/Basic_config.js'
//	});
		//$( 'textarea#SchNote<%= i %>' ).ckeditor();
		<% Next %>
    } );
    -->
    </script>
<% End If ''' opzAdvEditor %>
<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->