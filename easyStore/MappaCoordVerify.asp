<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<!--#include virtual="/easyMap/setup/cnfMap.asp"-->
<% 
If TipoUtente<UtenteMinUsers Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2 
bcLiv2 = etiPuntoMappa


Dim MappaCoordID, CoordNome, CoordTipo
Dim email, CoordLink
Dim indirizzo, cap, citta, prov, nazione
Dim tel1, fax
Dim arrEti
Dim CoordImg
Dim CoordLat, CoordLng
Dim CoordX, CoordY
Dim SchedaID
Dim SQL, rs
Dim arrElencoCampi
Dim i, y
Dim pg
Dim conta
'Dim StartLat, StartLng
Dim LocalizzaPunto
Dim PageBack
Dim Paramback
Dim Tabsel

Redim arrEti(4, LangMax)

TabSel = 3
conta = 2
StartLat = StartLat
StartLng = StartLng
LocalizzaPunto = True

MappaCoordID = request("CoordID")
SchedaID = request("ID") 
If SchedaID="" OR IsNull(SchedaID) Then SchedaID = request("SchedaID") 

ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "pa")	'posizionamento automatico
'If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale

'*** Reindirizzamenti
backpage = "SchedeMod.asp?SchedaID=" & SchedaID &  ParamBack 'torna alla scheda per correzione errori
PageBack = "onClick=""goToURL('parent','"& StoreElencoBack & "?SchedaID=" & SchedaID &"');return false"""
PageBack = "onClick=""goToURL('parent','/easyStore/SchedeElenco.asp');return false"""    'TEMP, verificare'



arrElencoCampi = "MappaCoord.MappaElencoID, MappaCoord.MappaAreaID, MappaCoord.MappaCoordID, MappaCoord.CoordTipo, MappaCoord.CoordLat, MappaCoord.CoordLng, Categoria.CategoriaCOD, CatSchede.CategoriaID, CatSchede.SchedaID, CatSchede.SchNome"&LangArea&", MappaCoord.indirizzo, MappaCoord.citta, MappaCoord.cap, MappaCoord.provincia, MappaCoord.nazione, CatSchede.SchCod, CatSchede.SchFotoM, Categoria.CatNome"&LangArea&", CatSchede.CategoriaID, Varianti.VarNome"&LangArea&""
SQL = "SELECT " & arrElencoCampi
SQL = SQL & " FROM (((CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN (TblRelazioni LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID) ON CatSchede.SchedaID = TblRelazioni.SchedaID) LEFT JOIN Varianti ON CatSchede.VariantiID = Varianti.VariantiID) LEFT JOIN Anagrafica ON CatSchede.AnagraficaID = Anagrafica.AnagraficaID"
SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.EOF Then
	MappaCoordID = rs("MappaCoordID")
	CoordTipo = rs("CoordTipo")
	MappaAreaID = rs("MappaAreaID")
	If cnfMapScripting=2 Then	'Flash
	  CoordX = rs("CoordX")
	  CoordY = rs("CoordY")
	Else
	  CoordLat = rs("CoordLat")
	  CoordLng = rs("CoordLng")
	End If
	'***Dati Scheda
	SchedaID = rs("SchedaID")
	CoordImg = rs("SchFotoM")
	CoordLink = "/easyStore/SchedeVedi.asp?id=" & SchedaID
	CategoriaCOD = rs("CategoriaCOD")
	CategoriaID = rs("CategoriaID")
	CoordNome = rs("SchNome" & LangArea)
	'***Dati mappa
	MappaElencoID = rs("MappaElencoID")
	citta =  rs("citta")
	indirizzo = rs("indirizzo")
	cap = rs("cap")
	prov = rs("provincia")
	nazione = rs("nazione")	''"Italia"
	'tel1 = rs("tel")
	'fax = rs("fax")
	'email = rs("email")
End If 
rs.close

CoordTipo = DefinisciCoordTipo 	'''funzione definita in cnfStore 

If IsNull(CoordLat) Then CoordLat=""
If IsNull(CoordLng) Then CoordLng=""
If CoordLat<>"" AND CoordLng<>"" Then
	StartLat = CoordLat
	StartLng = CoordLng
	LocalizzaPunto = False
End If

If request("pa") =1 Then LocalizzaPunto = True

TitoloPagina = CoordNome
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2

strJavascriptOnInit = "showLocation(); return false;"
%>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<script src="https://maps.google.com/maps/api/js?key=<%= cnfGoogleMapKey %>"></script>
<script>
<!--
function refresh()
{
    window.location.reload( false );
}
//-->
</script>
<script>
// URL di partenza
var url = "/easyMap/";
var icone = url + "icone/";
var map;
var marker;
var geocoder = new google.maps.Geocoder();
var lat = "<%= StartLat %>";
var lng = "<%= StartLng %>";

function start()
{  
  initialize();  
}


var initialize = function() {

// Se trovo lat e lng li recupero e vi centro la mappa  
if (document.FrmMapPoint.CoordLat.value!="")
	lat=document.FrmMapPoint.CoordLat.value;
if (document.FrmMapPoint.CoordLng.value!="")
	lng=document.FrmMapPoint.CoordLng.value

var latLng = new google.maps.LatLng(lat, lng);

  map = new google.maps.Map(document.getElementById('map_id'), {
    <% If CnfStoreTipo=1 Then 'immobiliari%>
	zoom: 15,
	<% Else %>
	zoom: 5,
	<% End If %>
    center: latLng,
    mapTypeId: google.maps.MapTypeId.ROADMAP
  });
    
   // Inserisco un marker nella posizione richiesta	
   marker = new google.maps.Marker({
    position: latLng,
    title: '<%= CoordNome %>',
    map: map,
    draggable: true
  });
  
  
  // Update current position info.
  updateMarkerPosition(latLng);
  geocodePosition(latLng);
  
  
	google.maps.event.addListener(marker, 'dragstart', function() {
    updateMarkerAddress('Dragging...');
  });
  
  google.maps.event.addListener(marker, 'drag', function() {
    //updateMarkerStatus('Dragging...');
    updateMarkerPosition(marker.getPosition());
  });
  
  google.maps.event.addListener(marker, 'dragend', function() {
    //updateMarkerStatus('Drag ended');
    geocodePosition(marker.getPosition());
  });
  
}// Fine Inizializzazione
  

function endsWith(str, suffix) {
    return str.indexOf(suffix, str.length - suffix.length) !== -1;
}

// It geocodes the address entered into the form
// and adds a marker to the map at that location.
function showLocation() {
     var set_address = "";
	 <% 
	 '*** per mantenere il punto già inserito
	 If LocalizzaPunto = True Then 
	 %>
     if (document.FrmMapPoint.indirizzo.value!="")
      set_address =set_address + document.FrmMapPoint.indirizzo.value+",";
     //if (document.FrmMapPoint.cap.value!="")
      //set_address =set_address + document.FrmMapPoint.cap.value+",";
     if (document.FrmMapPoint.citta.value!="")
      set_address =set_address + document.FrmMapPoint.citta.value+",";
      if (document.FrmMapPoint.prov.value!="")
      set_address =set_address + document.FrmMapPoint.prov.value+",";	 
	  if (document.FrmMapPoint.nazione.value!="")
      set_address =set_address + document.FrmMapPoint.nazione.value;
    
     
     if (endsWith(set_address,","))// Se finisce con una virgola la tolgo
      set_address=set_address.substring(0,set_address.length-1);
	 <% End If 'LocalizzaPunto %>
   
   // Faccio il geocoder solo se avevo scelto qualcosa nella form
	 if (set_address!="")
   {
   //alert (set_address);
	 geocoder.geocode(
	 	{'address': set_address} , 
			function(responses, status) 
			{
				 if (status == google.maps.GeocoderStatus.OK)
					 {
						if (responses && responses.length > 0) 
						{
							updateMarkerAddress(responses[0].formatted_address);
							var latLng=responses[0].geometry.location;
					//vedi: 
					//http://code.google.com/intl/it-IT/apis/maps/documentation/javascript/services.html
								updateMarkerPosition(latLng);
								geocodePosition(latLng);
								placeMarker(latLng);
						
						}
						else {
							updateMarkerAddress('Cannot determine address at this location.');
							}		
				} 
				 else {
					// Nel caso in cui non si riesca a fare il geocoding non avviso per il momento
					//alert("Geocode was not successful for the following reason: " + status);  
					}
			}
		);
    }
}

	function showLocation2() {
    var address = document.getElementById("indirizzo").value;
    if (geocoder) {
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
    }
  }

// Posiziona un marker sulla mappa (cancellandone eventualmente se già ce ne sono) 
// centra la mappa sul marker e lo rende draggabile
function placeMarker(location) {

marker.setMap(null);

  var clickedLocation = new google.maps.LatLng(location);
  marker = new google.maps.Marker({
      position: location, 
      map: map,
      draggable: true
  });

  map.setCenter(location);
  
  google.maps.event.addListener(marker, 'dragstart', function() {
    updateMarkerAddress('Dragging...');
  });
  
  google.maps.event.addListener(marker, 'drag', function() {
    //updateMarkerStatus('Dragging...');
    updateMarkerPosition(marker.getPosition());
  });
  
  google.maps.event.addListener(marker, 'dragend', function() {
    //updateMarkerStatus('Drag ended');
    geocodePosition(marker.getPosition());
  });
  
}

	
	////////////////// NUOVA VERSIONE /////////////////////
	function geocodePosition(pos) {
  geocoder.geocode({
    latLng: pos
  }, function(responses) {
    if (responses && responses.length > 0) {
      updateMarkerAddress(responses[0].formatted_address);
    } else {
      updateMarkerAddress('Cannot determine address at this location.');
    }
  });
}
 
function updateMarkerStatus(str) {
  document.getElementById('markerStatus').innerHTML = str;
}
 
function updateMarkerPosition(latLng) {
 // /*
 //  Nascondo la visione delle coordinate nel div "Info"
  document.getElementById('info').innerHTML = [
    latLng.lat(),
    latLng.lng()
  ].join(', ');
 // */
  
  // Setto anche i 2 campi nascosti per saEtiVariantie/recuperare Lat e Lng
  document.FrmMapPoint.CoordLat.value=latLng.lat();
  document.FrmMapPoint.CoordLng.value=latLng.lng();
}
 
function updateMarkerAddress(str) {
  document.getElementById('address').innerHTML = str;
}

google.maps.event.addDomListener(window, 'load', initialize);
</script>
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <% 
'*** verifica dati obbligatori
If CoordNome="" Then
	If Lang=1 Then
		errorform "Per favore inserire il <b>Titolo/Nome Punto</b>", backpage
	Else
		errorform "Please write the <b>Point Name</b>", backpage
	End If
End If
If OpzMappaStoreIndirizzo=True AND indirizzo="" AND citta="" Then
	If Lang=1 Then
		errorform "Per favore inserire l'<b>Indirizzo</b>", backpage
	Else
		errorform "Please write the <b>Address</b>", backpage
	End If	
End If
If Citta="" Then
	citta="Genova"
'		If Lang=1 Then
'			errorform "Per favore inserire la <b>Città</b>", backpage
'		Else
'			errorform "Please write the <b>City</b>", backpage
'		End If	
End If
If Nazione="" Then
	Nazione = "Italia"
	'If Lang=1 Then
'			errorform "Per favore inserire la <b>Nazione</b>", backpage
'		Else
'			errorform "Please write the <b>Country</b>", backpage
'		End If	
End If
If errore=0 Then 
%>
          <form id="FrmMapPoint" method="post" action="/easyMap/MappaCoordAgg.asp" name="FrmMapPoint">
            <div class="row">
              <div class="col-sm-6">
                <div id="map_id" style="width:100%; height:600px; margin-right:10px;"></div>
              </div>
              <div class="col-sm-6">
                <div id="infoPanel">
                  <div id="markerStatus">
                    <% If lang=1 Then %>
                    Puoi spostare il punto con il mouse per una migliore localizzazione oppure ripetere il posizionamento automatico.
                    <% Else %>
                    <i>Click and drag the marker.</i>
                    <% End If %>
                  </div>
                  <table class="table">
                    <tr>
                      <td ><div >
                          <% If lang=1 Then %>
                          Attuali coordinate
                          <% Else %>
                          Current position
                          <% End If %>
                        </div></td>
                      <td align="left"><div id="info"></div></td>
                    </tr>
                    <tr>
                      <td ><div >
                          <% If lang=1 Then %>
                          Indirizzo più vicino
                          <% Else %>
                          Closest matching address
                          <% End If %>
                        </div></td>
                      <td align="left"><div id="address"></div></td>
                    </tr>
                    <tr>
                      <td colspan="2" align="center"><% If MappaCoordID<>"" Then %>
                        <button class="btn btn-secondary" type="button" onClick="goToURL('parent','<%= ThisPage() %>?SchedaID=<%= SchedaID %>&pa=1&<%= Paramback %>');return false">Posiz. Automatico</button>
                        <% Else %>
                        <button class="btn btn-secondary" type="button" onClick="refresh()">Posiz. Automatico</button>
                        <% End If %></td>
                    </tr>
                  </table>
                </div>
                <br />
                Controlla i dati inseriti:<br />
                <br />
                <table width="98%" align="center" cellpadding="1" cellspacing="1" class="table table-border table-sm">
                  <tr>
                    <th width="30" ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div >Tipo punto</div></td>
                    <td align="left" ><%= etiArray(arrTipoPunto,CoordTipo) %></td>
                  </tr>
                  <tr>
                    <th width="30" ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div > <%= LNome %></div></td>
                    <td align="left" ><%= CoordNome %></td>
                  </tr>
                  <tr>
                    <th width="30" ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div > <%= etiDescr %></div></td>
                    <td align="left" ><%= arrEti(1, i) %></td>
                  </tr>
                  <%' If indirizzo<>"" Then %>
                  <tr>
                    <th width="30" ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div ><%= Lindirizzo %></div></td>
                    <td align="left" ><%= indirizzo %></td>
                  </tr>
                  <%' End If %>
                  <%' If cap<>"" Then %>
                  <tr>
                    <th width="30" ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div ><%= LCap %></div></td>
                    <td align="left" ><%= cap %></td>
                  </tr>
                  <%' End If %>
                  <%' If citta<>"" Then %>
                  <tr>
                    <th width="30" ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div ><%= LCitta %></div></td>
                    <td align="left" ><%= citta %></td>
                  </tr>
                  <%' End If %>
                  <%' If prov<>"" Then %>
                  <tr>
                    <th width="30"  ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div ><%= LProv %></div></td>
                    <td align="left" ><%= prov %></td>
                  </tr>
                  <%' End If %>
                  <tr>
                    <th width="30"  ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div ><%= LNazione %></div></td>
                    <td align="left" ><%= Nazione %></td>
                  </tr>
                  <%' If CoordLink<>"" Then %>
                  <tr>
                    <th width="30"  ><%= conta %>
                      <%conta = conta+1 %></th>
                    <td width="110" ><div ><%= etiUrl %></div></td>
                    <td align="left" ><%= CoordLink %></td>
                  </tr>
                  <%' End If %>
                </table>
              </div>
              <div class="col-sm-12 text-center">
                <input type="hidden" name="CoordLat" value="<%=CoordLat%>" />
                <input name="CoordLng" type="hidden" value="<%=CoordLng%>" />
                <input name="paramback" type="hidden" value="<%=paramback%>" />
                <input name="CoordTipo" type="hidden" id="CoordTipo" value="<%= CoordTipo %>" />
                <input name="CoordNome" type="hidden" value="<%= CoordNome %>" />
                <input name="indirizzo" type="hidden" id="indirizzo" value="<%= indirizzo %>" />
                <input name="citta" type="hidden" id="citta" value="<%= citta %>" />
                <input name="cap" type="hidden" id="cap" value="<%= cap %>" />
                <input name="prov" type="hidden" id="prov" value="<%= prov %>" />
                <input name="nazione" type="hidden" id="nazione" value="<%= nazione %>" />
                <input name="tel1" type="hidden" id="tel1" value="<%= tel1 %>" />
                <input name="SchedaID" type="hidden" id="SchedaID" value="<%= SchedaID %>" />
                <input name="ModuloID" type="hidden" id="ModuloID" value="<%= ModuloID %>" />
                <input name="CoordLink" type="hidden" id="CoordLink" value="<%= CoordLink %>" />
                <input name="MappaCoordID" type="hidden" id="MappaCoordID" value="<%= MappaCoordID %>" />
                <input name="MappaAreaID" type="hidden" id="MappaAreaID" value="<%= MappaAreaID %>" />
                <input name="MappaElencoID" type="hidden" id="MappaElencoID" value="<%= MappaElencoID %>" />
                <input name="pg" type="hidden" id="pg" value="<%= request("pg") %>" />
                <br />
                <button type="button" class="btn btn-secondary" <%= PageBack %>><%= BtnBack %></button>
                <button type="submit" class="btn btn-primary"><%= BtnSalvaDati %></button>
                </td>
              </div>
            </div>
            <!--row-->
          </form>
          <% End If 'errore=0 %>
          <div class="clear"></div>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
