<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
Dim SchedaID, SchNome, SchZonaNome, SchIndirizzo
Dim MappaCoordID, CoordLat, CoordLng
Dim MappaZoom, MappaStile, marker
Dim SQL, rs
Dim bolTrovato

bolTrovato = False
CoordLat = ""
CoordLng = ""

SchedaID = FixNumInt(Request("SchedaID"),0)
If SchedaID=0 Then SchedaID = FixNumInt(Request("IDCatSchede"),0)
If SchedaID=0 Then SchedaID = FixNumInt(Request("ID"),0)
MappaCoordID = FixNumInt(Request("MappaCoordID"),0)

SQL = "SELECT CatSchede.SchedaID, CatSchede.CategoriaID, CatSchede.SchNome"& LangArea&", MappaCoord.CoordLat, MappaCoord.CoordLng, MappaCoord.CoordTipo,  MappaCoord.indirizzo,  MappaCoord.citta,  MappaCoord.nazione, MappaElenco.MappaNome_it, MappaElenco.StartLat, MappaElenco.StartLng, MappaElenco.StartZoom, MappaElenco.MappaStile, MappaAree.AreaNome_it"
'SQL = SQL & " FROM (MappaCoord RIGHT JOIN (CatSchede LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) ON MappaCoord.MappaCoordID = TblRelazioni.MappaCoordID) LEFT JOIN MappaElenco ON MappaCoord.MappaElencoID = MappaElenco.MappaElencoID"
SQL = SQL & " FROM CatSchede LEFT JOIN (((TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) LEFT JOIN MappaAree ON MappaCoord.MappaAreaID = MappaAree.MappaAreaID) LEFT JOIN MappaElenco ON MappaAree.MappaElencoID = MappaElenco.MappaElencoID) ON CatSchede.SchedaID = TblRelazioni.SchedaID"
SQL = SQL & " WHERE CatSchede.SchedaID="& SchedaID
ConnectionApri()

Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If Not rs.EOF Then
	SchNome = rs("SchNome"&LangArea)
	CoordLat = rs("CoordLat")
	CoordLng = rs("CoordLng")
	SchZonaNome = rs("MappaNome_it")
	SchIndirizzo = rs("indirizzo") & " " & rs("citta") & " " & rs("nazione")
	If rs("AreaNome_it")<>SchZonaNome Then SchZonaNome = SchZonaNome & " " & rs("AreaNome_it")
	marker = "/easyMap/assets/icone/marker"& rs("CoordTipo") &".png"
	MappaZoom = rs("StartZoom")
	MappaStile = rs("MappaStile")
	bolTrovato = True
End If
ConnectionChiudi()

If (CoordLat = "" OR CoordLng = "") AND (SchIndirizzo="" OR IsNull(SchIndirizzo)) Then bolTrovato = False
If MappaStile="" OR IsNull(MappaStile) Then MappaStile = "ROADMAP"
If MappaZoom = "" OR IsNull(MappaZoom) Then MappaZoom = 4
%>
<html>
<head>
<meta http-equiv="content-type" content="text/html; charset=UTF-8"/>
<title><%= CDSN %>-<%= SchNome %></title>
<% If bolTrovato = True Then %>
<script src="https://maps.google.com/maps/api/js?key=<%= cnfGoogleMapKey %>"></script>
<script>
var initialize = function() {
	var latlng = new google.maps.LatLng(<%= CoordLat %>,<%= CoordLng %>);
	var options = {
  		zoom: <%= MappaZoom %>,
  		center: latlng,
		scrollwheel: false,			//disattiva zoom con la rotella del mouse
  		mapTypeId: google.maps.MapTypeId.<%= MappaStile %>
	};
	var map = new google.maps.Map(document.getElementById('map'), options);
	
	var marker = new google.maps.Marker(
		{
  			//icon: '<%= marker %>',
			position: latlng,
  			map: map,
  			title: '<%= SchNome %>'
		}
	);
   <% If TipoUtente=999 Then %>
   var geocoder = new google.maps.Geocoder();
   function codeAddress() {
    //var address = document.getElementById("address").value;
	var address = <%= SchIndirizzo %>
    geocoder.geocode( { 'address': address}, function(results, status) {
      if (status == google.maps.GeocoderStatus.OK) {
        map.setCenter(results[0].geometry.location);
        var marker = new google.maps.Marker({
            map: map,
            position: results[0].geometry.location
        });
      } else {
        alert("Geocode was not successful for the following reason: " + status);
      }
    });
<% End If %>

}
window.onload = initialize;
</script>
<% End If %>
<style>
#map{background-color:#cacacc;}
</style>
</head>
<body style="margin:0; padding:0;">
<div id="map" style="width:100%; height:100%;"><img src="/easyUp/NoFoto.jpg" width="100%"></div>
</body>
</html>
