<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<% 
ModuloID = 1
TitoloPagina = "Consolato" 

Dim consolato, immagine, bandiera
Dim sitoweb, NoteUtente
Dim AddressMap, arrAddress
Dim SQL, rs
Dim AnagraficaID
Dim i
Dim mese,anno
Dim EventiData1, EventiData2, EventiData
Dim strLink
Dim SelectSQL

AddressMap = ""
AnagraficaID = FixNumInt(Request("ID"),0)
If AnagraficaID=0 Then AnagraficaID = FixNumInt(Request("AnagraficaID"),0) 

ConnectionApri()
SQL = "SELECT anagrafica.*, NazSigla FROM Anagrafica LEFT JOIN listnazione ON anagrafica.Azienda=listnazione.Nazione"
SQL = SQL & " WHERE Anagrafica.TipoUtente=30 AND Anagrafica.AnagraficaID="& AnagraficaID 
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then 
	immagine = "/easyAdmin/upload/ViewImage.asp?f=/easyUp/users/" & replace(rs("immagine"), "_m.",".") & "&amp;w=200&amp;h=200"
	bandiera = "/Pagine/WorldFlagIco/" & rs("nazsigla") & ".png"
	consolato = rs("azienda")
	'TitoloPagina = "Consolato " & consolato & " a Genova"
	TitoloPagina = consolato
	If rs("indirizzo")<>"" Then
	  arrAddress = split(rs("indirizzo"),"-")
	  AddressMap = Trim(arrAddress(0)) & ", " & rs("cap")& " " & rs("citta") & " Italia"
	End If
	If rs("sitoweb") <>"" Then
		sitoweb = "http://" & Replace(rs("sitoweb"),"http://","")
	End If
	NoteUtente = rs("note")
End If

If NoteUtente<>"" Then
	NoteUtente = replace(NoteUtente,vbcrlf,"<br>")
End If
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" -->
<style>
      #map {
        width: 100%;
        height: 400px;
      }
    </style>
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
          <div class="newscont">
            <div class="panel panel-default">
              <div class="panel-body">
                <%
' Controllo EOF
If rs.EOF Then 
	Response.Write "<br>Non ci sono dati presenti"
Else
%>
                <div class="row">
                  <div class="col-sm-4 schedafoto"><img src="<%=immagine %>" class="img-thumbnail"></div>
                  <div class="col-sm-8 schedainfo">
                    <div class="row">
                      <div class="col-sm-12 schedabandiera"><img src="<%= bandiera %>" alt="<%= consolato %>"></div>
                      <div class="form-group">
                        <label class="col-sm-4">Paese</label>
                        <div class="col-sm-8"><strong><%= rs("azienda") %></strong></div>
                      </div>
                      <% 'If rs("txt5")<>"" Then %>
                      <div class="form-group">
                        <label class="col-sm-4">
                          <%'= LUsersTxt(5) %>
                        </label>
                        <div class="col-sm-8">
                          <%'= rs("txt5") %>
                        </div>
                      </div>
                      <% 'End If %>
                      <% If IsNull(rs("nome")) = False OR IsNull(rs("cognome")) = False Then %>
                      <div class="form-group">
                        <label class="col-sm-4">Console</label>
                        <div class="col-sm-8">
                          <% If rs("titolo")<>"" Then %>
                          <%= rs("titolo") %>&nbsp;
                          <% End If %>
                          <%= rs("nome") %>&nbsp;<strong><%= rs("cognome") %></strong>&nbsp; </div>
                      </div>
                      <% End If %>
                      <div class="form-group">
                        <label class="col-sm-4"><%= LIndirizzo %></label>
                        <div class="col-sm-8">
                          <% If len(rs("indirizzo"))>1 Then %>
                          <%= rs("indirizzo") %> &nbsp;
                          <% End If %>
                          <%'= rs("provincia") %>
                          &nbsp;<%= rs("cap") %>&nbsp;&nbsp;<%= rs("citta") %> </div>
                      </div>
                      <div class="form-group">
                        <label class="col-sm-4"><%= LTel1 %></label>
                        <div class="col-sm-8"><%= rs("tel1") %> <%= rs("tel2") %> <%= rs("tel3") %></div>
                      </div>
                      <% If rs("fax")<>"" Then %>
                      <div class="form-group">
                        <label class="col-sm-4"><%= LFax %></label>
                        <div class="col-sm-8"><%= rs("fax") %>&nbsp; </div>
                      </div>
                      <% End If %>
                      <% If sitoweb<>"" Then %>
                      <div class="form-group">
                        <label class="col-sm-4">Sito web</label>
                        <div class="col-sm-8"><a href="<%= sitoweb %>" target="_blank"><%= Replace(sitoweb ,"http://","") %></a>&nbsp; </div>
                      </div>
                      <% End If %>
                      <div class="form-group">
                        <label class="col-sm-4">Email</label>
                        <div class="col-sm-8"><a href="mailto:<%= rs("email") %>"><i class="icon-envelope icon-large"></i>&nbsp;<%= rs("email") %></a></div>
                      </div>
                    </div>
                    <!--row--> 
                  </div>
                  <!--col-sm-8--> 
                  
                </div>
                <!--row-->
                <% 
End If
rs.Close
Set rs = Nothing
%>
                <div class="row">
                  <div class="col-sm-6">
                    <div id="map"></div>
                  </div>
                  <div class="col-sm-6">
                    <div class="consolato-note"><%= NoteUtente %></div>
                    <% 
					BoxColStile = "col-sm-12 col-xs-12"
					BoxStile = "boxhorizontal"
					SelectSQL = " AND eventi.AnagraficaID=" & AnagraficaID
					%>
                  </div>
                </div>
              </div>
              <!--panelbody--></div>
            <!--panel--></div>
          <!-- InstanceEndEditable --> </main>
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
  <!-- InstanceBeginEditable name="fullwidth-bottom" -->&nbsp;<!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script>
      function initMap() {
		var mapDiv = document.getElementById('map');
		var address = '<%= AddressMap %>';
		var geocoder = new google.maps.Geocoder();
		geocoder.geocode( {'address': address}, function(results,status) {

		var map = new google.maps.Map(mapDiv, {
		  center: results[0].geometry.location,
		  scrollwheel: false,	//disattiva zoom con la rotella del mouse
		  mapTypeId: google.maps.MapTypeId.ROADMAP,
		  zoom: 16
		});
		
		//var image = 'https://developers.google.com/maps/documentation/javascript/examples/full/images/beachflag.png';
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
  <!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>
