<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3
TitoloPagina = CDSN & " Dove e Quando" 

Dim PortaleID, POAzienda, AddressID, EsercenteID
DIm AddressMap
Dim bolAcconto, bolAcquisto, bolPagoBancomat
Dim Tel1, Tel2, Tel3, Fax, Email, Email2, Txt1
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
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
#map {
	width: 100%;
	height: 85vh;
}
</style>
</head>

<body>
<%
If errore>0 Then 
	Response.Write "<br>Non ci sono dati presenti"
Else
%>
<h2><%= TitoloPagina %></h2>
<div id="map"></div>
<% End If 'errore %>

<script>
      function initMap() {
		var mapDiv = document.getElementById('map');
		var address = '<%= AddressMap %>';
		var geocoder = new google.maps.Geocoder();
		geocoder.geocode( {'address': address}, function(results,status) {

		var map = new google.maps.Map(mapDiv, {
		  center: results[0].geometry.location,
		  scrollwheel: false,	//disattiva zoom con la rotella del mouse
		  mapTypeId: google.maps.MapTypeId.SATELLITE,
		  zoom: 16
		});
		
		var marker = new google.maps.Marker({
		  position: results[0].geometry.location,
		  map: map,
		  animation: google.maps.Animation.DROP
		  //icon: image
		});
		marker.addListener('click', toggleBounce);
      });
      function toggleBounce() {
        if (marker.getAnimation() !== null) {
          marker.setAnimation(null);
        } else {
          marker.setAnimation(google.maps.Animation.BOUNCE);
        }
      }
      }
	  
  </script> 
<script src="https://maps.googleapis.com/maps/api/js?callback=initMap&key=<%= cnfGoogleMapKey %>" async defer></script>
</body>
</html>
<% ConnectionChiudi() %>
