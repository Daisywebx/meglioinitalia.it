<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%  
TitoloPagina = "Scegli i ricambi per la tua stampante"

Dim MarcaIDsel
Dim ModelloIDsel
Dim strModelloSel
Dim arrRecord, totRecord
Dim SQL, rs
Dim i
Dim ParamBack


MarcaIDsel = request("ModVariantiID")
ModelloIDsel = request("ModelloID") 
ParamBack = Request.ServerVariables("QUERY_STRING")
%>
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title><%= TitoloPagina %></title>
<script>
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

// Creiamo l'oggetto XMLHttpRequest   
var http = createRequestObject(); 

function handleResponseRisultati() {
  	if(http.readyState == 4 && http.status == 200){
		// variabile che contiene il testo ritornato dallo script ASP
  		var response = http.responseText;
    		if(response) { 
 			// UPDATE ajaxTest content
  			//alert(response); // debug
  			document.getElementById("ElencoRisultati").innerHTML = response;
  		    }  	
    }
}

function handleResponseModelli() {
  	if(http.readyState == 4 && http.status == 200){
		// variabile che contiene il testo ritornato dallo script ASP
  		var response = http.responseText;
    		if(response) { 
 			// UPDATE ajaxTest content
  			//alert(response); // debug
  			document.getElementById("ElencoModelli").innerHTML = response;
  		    }  	
    }
}

function AggiornaElencoModelli(nMarcaID)
{
<% 
  strModelloSel = ""
  If ModelloIDsel<>"" Then
	  strModelloSel = "+ ""&ModelloID=" & ModelloIDsel & """"
  End If
 %>
     http.open("post", "/easyStore/modello/ModelliList_ajx.asp?VarID=" + nMarcaID <%= strModelloSel %> );
     http.onreadystatechange = handleResponseModelli;
     http.send(null);
}

function AggiornaElencoRisultati(nModelloID)
{
     http.open("post", "/easyStore/modello/RisultatiList_ajx.asp?ModelloID=" + nModelloID );
     http.onreadystatechange = handleResponseRisultati;
     http.send(null);
}

</script>
</head>
<body>
<div>
  <p>Scegli il prodotto giusto per la tua stampante con le nuove funzioni di ricerca.<br>
    Scegli la marca della stampante:</p>
  <%  

'*** Elenco Marche disponibili
If not IsArrayEmpty(Session("MarcheDisp"))=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT DISTINCT(Varianti.VariantiID), Varianti.VarNome"& LangAreaPred
	SQL = SQL & " FROM Varianti RIGHT JOIN (CatSchedexModelli LEFT JOIN CatModelli ON CatSchedexModelli.ModelloID = CatModelli.ModelloID) ON Varianti.VariantiID = CatModelli.VariantiID"
	SQL = SQL & " GROUP BY Varianti.VariantiID, Varianti.VarNome"& LangAreaPred
	SQL = SQL & " ORDER BY Varianti.VarNome"& LangAreaPred
'	Response.Write(SQL & "<br />")
'	Response.End
	rs.Open SQL, connection
  	If rs.EOF Then
  		totRecord = -1
  	Else
		arrRecord = rs.GetRows()
		totRecord = cint(UBOUND(arrRecord,2))
  	End If
	rs.Close
	SET rs = Nothing
	ConnectionChiudi()
	Session("MarcheDisp")= arrRecord
End If
arrRecord = Session("MarcheDisp")
If Not IsNull(arrRecord) AND arrRecord<>"" Then 
	totRecord = UBOUND(arrRecord,2)
Else
	totRecord = -1
End If
%>
  <select name="ModVariantiID" id="ModVariantiID" onchange="AggiornaElencoModelli(this.value); return false;">
    <option value=""><%= lscegli %></option>
    <% For i=0 to totRecord %>
    <option value="<%= arrRecord(0,i) %>" <%= selected(arrRecord(0,i), MarcaIDsel ) %>><%= arrRecord(1,i) %></option>
    <% Next %>
  </select>
  </form>
  <div id="ElencoModelli"></div>
  <div id="ElencoRisultati"></div>
</div>
</body>
</html>