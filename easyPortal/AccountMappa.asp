<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/Contatti/setup/cnfMappe_inc.asp"-->
<!--include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3
TitoloPagina = CDSN & " Dove e Quando" 

Dim PortaleID, POAzienda, AddressID, EsercenteID
DIm AddressMap
Dim bolAcconto, bolAcquisto, bolPagoBancomat
Dim citta, Tel1, Tel2, Tel3, Fax, Email, Email2, Txt1
DIm SQL, rs
Dim arrRecord, totRecord

PortaleID = FixNumInt(request("PortaleID"),0)
AddressID = FixNumInt(request("AddressID"),0)


ConnectionApri()
If PortaleID > 0 Then 
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT Portale.PortaleID, PoAzienda, PoTipo, POPeriodoProva, bolAcconto, bolAcquisto, bolPagoBancomat, Portale.AnagraficaID FROM Portale Left Join Anagrafica on Portale.AnagraficaID=Anagrafica.AnagraficaID"
	SQL = SQL &  " WHERE Portale.PortaleID=" & PortaleID
	'Response.Write(SQL)
	'Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If Not rs.EOF Then
	  POAzienda = rs("POAzienda")
	  bolAcconto = rs("bolAcconto")
	  bolPagoBancomat = rs("bolPagoBancomat")
	  bolAcquisto = rs("bolAcquisto")
	  EsercenteID = rs("AnagraficaID")
	Else
		PortaleID = 0
		errore = errore + 1
	End If
	rs.close
	TitoloPagina = POAzienda

	SQL = "SELECT mercatonome, giorno, indirizzo, indirizzo2, citta FROM portalexgiorni WHERE PortaleID=" & PortaleID & " AND ID=" & AddressID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		arrRecord = rs.GetRows()
		totRecord = ubound(arrRecord, 2)
		citta = arrRecord(4,0)
	  	AddressMap = Trim(arrRecord(2,0)) 
		If arrRecord(3,0)<>"" AND Not IsNull(arrRecord(3,0)) Then AddressMap = AddressMap & " " & arrRecord(3,0)
		AddressMap = AddressMap & ", " & arrRecord(4,0)& " Italia"
		TitoloPagina = TitoloPagina & " - " & arrRecord(0,0) & " (" & arrRecord(1,0) & ")"
	Else
		totRecord = -1
		errore = errore + 1
	End If	
	rs.close
	
	SQL = "SELECT Tel1, Tel2, Tel3, Fax, Email, Email2, Txt1, Txt2, Txt3, SitoWeb FROM anagrafica WHERE AnagraficaID=" & EsercenteID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		Tel1 = rs("Tel1")
		Tel2 = rs("Tel2")
		Tel3 = rs("Tel3")
		Fax = rs("Fax")
		Email = rs("Email")
		Email2 = rs("Email2")
		Txt1 = rs("Txt1")
	End If	
	rs.close
	Set rs = Nothing
End If

MapConfigura 5
AddressDepartureDefault = citta
AddressArrivalDefault = AddressMap
AddressMapZoom = 10
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" type="text/css" href="/js/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/pagine/css/stile.css">
<style>
html, body {
	margin: 0;
	padding: 0;
}
.row {
	margin: 0;
}
#map {
	width: 100%;
	height: 85vh;
	margin-bottom: 10px;
}
#panel {
	width: 100%;
}
#panel table {
	font-size: 12px;
}
</style>
</head>

<body>
<h2><%= TitoloPagina %></h2>
<%
If errore>0 Then 
	Response.Write "<br>Non ci sono dati presenti"
Else
%>
<script src="https://maps.google.com/maps/api/js?key=<%= cnfGoogleMapKey %>&language=<%= l(lang) %>"></script> 
<script>
var directionDisplay;
var directionsService = new google.maps.DirectionsService();
var map;

function initializeMap() {
  
    calcRoute();
	directionsDisplay = new google.maps.DirectionsRenderer();
    var latlng = new google.maps.LatLng(<%= AddressMapCoord %>);
    var myOptions = { 
		zoom:<%= AddressMapZoom %>,
      	mapTypeId: google.maps.MapTypeId.AddressMapType,
		scrollwheel: false,	//disattiva zoom con la rotella del mouse
		center: latlng
    }
    
	map = new google.maps.Map(document.getElementById("map"), myOptions);
    
	directionsDisplay.setMap(map);
	directionsDisplay.setPanel(document.getElementById("panel"));

	
	var selectTags = document.getElementsByTagName("select");	
	for(i=0;i<selectTags.length;i++){
		selectTags[i].onchange=function(){ 
			calcRoute();
		};
	}
}
  
  function calcRoute() {
    var partenza = document.getElementById("partenza").value;
    var arrivo = document.getElementById("arrivo").value;
	var selectedMode = document.getElementById('mode').value;
    var request = {
        origin:partenza, 
        destination:arrivo,
        //travelMode: google.maps.DirectionsTravelMode.DRIVING
		travelMode: google.maps.DirectionsTravelMode[selectedMode]
    };
    directionsService.route(request, function(response, status) {
      if (status == google.maps.DirectionsStatus.OK) {
        directionsDisplay.setDirections(response);
      }
    });
  }
window.onload = initializeMap;
</script>
<div class="row">
  <div class="col-sm-8">
    <div id="map"></div>
  </div>
  <div class="col-sm-4">
    <div id="map_route">
      <form  role="form">
      <div class="form-group">
         <p class="form-control-static"><strong><%= AddressArrivalDefault  %></strong></p>
          <input type="hidden" id="arrivo" value="<%= AddressArrivalDefault %>" />
        </div>
        <div class="form-group">
          <label>Partendo da: </label>
          <input class="form-control" type="text" id="partenza" value="<%= AddressDepartureDefault %>" />
        </div>
        
        <%' If bolMostraMapMode = True Then %>
        <div class="form-group">
          <label><%= LMezzoTrasporto %>: </label>
          <select id="mode" class="form-control" onChange="calcRoute();">
            <option value="DRIVING">Auto</option>
            <option value="WALKING">A piedi</option>
            <option value="BICYCLING">Bicicletta</option>
            <option value="TRANSIT" selected="selected">Trasporti pubblici</option>
          </select>
        </div>
        <% 'End If %>
        <div class="text-center margin-bottom-20" style="padding-top:20px;"><button class="btn btn-sm btn-warning" id="submit" type="button" onClick="calcRoute();">Vedi percorso</button></div>
      </form>
    </div>
    <!-- id="map_route"-->
    <div id="panel"></div>
  </div>
</div>
<% End If 'errore %>
<script src="/js/jquery/jquery.min.js"></script> 
<script src="/js/bootstrap/js/bootstrap.min.js"></script>
</body>
</html>
<% ConnectionChiudi() %>
