<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3

FrmMostraEti = False
If FrmMostraEti = False Then FrmStile = " form-nolabel"
TipoRegistrazione = "portale"
TitoloPagina = "Geolocalizzazione"
TitoloPaginaBreve = "Geolocalizzazione"
pb_step = 2		'Progress bar
'ImpostaCampiRegistrazione(TipoRegistrazione)

Dim ID, giorno, mercatonome, citta, indirizzo, indirizzo2, list
Dim AnagraficaID, PortaleID
Dim PoAzienda
Dim SQL, rs
Dim arrRecord,totRecord
Dim i, conta

If TipoUtente>=50 Then
	AnagraficaID = FixNumInt(request("AnagraficaID"),0)
Else
	AnagraficaID = IDUtente
End If
PortaleID = FixNumInt(request("PortaleID"),0)

ID = FixNumInt(request("ID"), 0)
giorno = Left(Fixtesto(request("giorno")),300)
mercatonome = Left(Fixtesto(request("mercatonome")),300)
citta = Left(Fixtesto(request("citta")),300)
indirizzo = Left(Fixtesto(request("indirizzo")),300)
indirizzo2 = Left(Fixtesto(request("indirizzo2")),300)
azione = request("azione")

If request("err")="1" Then azione = "correggi"
SELECT CASE giorno
	CASE "Lunedì"
	list = 1
	CASE "Martedì"
	list = 2
	CASE "Mercoledì"
	list = 3
	CASE "Giovedì"
	list = 4
	CASE "Venerdì"
	list = 5
	CASE "Sabato"
	list = 6
	CASE "Domenica"
	list = 7
	Case Else
	list = 9
END SELECT

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'***Trova PortaleID
SQL = "SELECT PortaleID, PoAzienda FROM Portale"
If PortaleID = 0 Then
	SQL = SQL &  " WHERE AnagraficaID=" & AnagraficaID 
Else
	SQL = SQL &  " WHERE PortaleID=" & PortaleID 
End If
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	errore = errore + 1
	msgErrore = etiPortaleAzienda & ": " & msgNoRecords
Else
	PortaleID = rs("PortaleID")
	PoAzienda = rs("PoAzienda")
End If
TitoloPagina = PoAzienda 
rs.close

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
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
          <%
'***Verifica dati
If azione="inserisci" or azione="modifica" Then
	backpage = "/easyPortal/AccountDove.asp?err=1&PortaleID=" & PortaleID
	If giorno = "" Then errorform "Per favore inserisci il giorno", backpage
	If mercatonome = "" Then errorform "Per favore inserisci la denominazione del mercato", backpage
	If citta = "" Then errorform "Per favore inserisci la città", backpage
	
	
	If citta<>"" Then 
	  SQL = "SELECT COUNT(ID) as conta FROM listcomuni WHERE comune='"& citta&"'"
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  conta = cint(rs("conta"))
	  rs.close
	  If conta=0 Then errorform "ATTENZIONE! La città indicata non è stata riconosciuta", backpage
	End If
	
	
	
	'If indirizzo = "" Then errorform "Per favore inserisci l'indirizzo", backpage
	'If err=0 Then
	  SQL = "SELECT count(PortaleID) as conta FROM portalexgiorni WHERE PortaleID="& PortaleID & " AND giorno='" & giorno & "'"
	  If azione = "modifica" Then SQL = SQL & " AND ID<>" & ID
	  'Response.Write(SQL)
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  conta = cint(rs("conta"))
	  rs.close
	  If conta>0 AND list<9 Then errorform "ATTENZIONE! Il giorno indicato è già stato usato", backpage
	'End If
End If


If azione = "inserisci" AND errore=0 Then
	SQL = "INSERT INTO portalexgiorni (PortaleID, mercatonome, giorno, citta, indirizzo,indirizzo2,list) VALUES (" & PortaleID &", '"& mercatonome &"','"& giorno&"','"& citta&"','"& indirizzo&"','"& indirizzo2&"',"& list&")"
'	Response.Write(SQL)
'	Response.End
	Connection.Execute SQL
End If
If azione = "modifica" AND errore=0 Then
	SQL = "UPDATE portalexgiorni SET mercatonome='"& mercatonome &"', giorno='"& giorno&"', citta='"& citta&"', indirizzo='"& indirizzo&"', indirizzo2='"& indirizzo2&"' WHERE  PortaleID="& PortaleID & " AND ID=" & ID
	Connection.Execute SQL
End If
If azione = "cancella" Then
  SQL = "DELETE FROM portalexgiorni WHERE PortaleID="& PortaleID & " AND ID=" & ID
  Connection.Execute SQL
End If

	
If errore=0 Then
	SQL = "SELECT ID, PortaleID, mercatonome, giorno, citta, indirizzo, indirizzo2, list FROM portalexgiorni WHERE PortaleID=" & PortaleID & " ORDER BY list"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		arrRecord = rs.GetRows()
		totRecord = ubound(arrRecord, 2)
	Else
		totRecord = -1
	End If	
	rs.close
End If
Set rs = Nothing
 
	If errore>0 Then 
		If MsgErrore<>"" Then 
			RiepilogoErrori()
		Else
			Response.Write(err.description)
		End If
    Else 
		giorno = ""
	%>
          <!--include virtual="/easyUsers/menu/breadcrumbs_inc.asp"--> 
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <p class="nuovi-clienti">I nuovi clienti ti devono trovare con facilità:<br>
            inserisci le postazioni precise per ogni giorno in cui svolgi il mercato</p>
          <div class="no-table-xs">
            <table class="table ">
              <thead>
                <tr>
                  <th>I tuoi giorni di mercato</th>
                  <th>Mercato <%= FncIconHelp("Denominazione del mercato")%></th>
                  <th class="hidden-xs">Città <%= FncIconHelp("Inserisci la città in cui viene svolto il mercato")%></th>
                  <th class="hidden-xs">Indirizzo <%= FncIconHelp("Via, Piazza...")%></th>
                  <th class="hidden-xs">N. civico <%= FncIconHelp("Se hai un numero civico nelle vicinanze inseriscilo, altrimenti non scrivere nulla")%></th>
                  <td class="hidden-xs" nowrap>&nbsp;</td>
                </tr>
              </thead>
              <tbody>
                <script>
  function VerificaForm() {
	
	var form = document.FrmNuovoGiorno;
	var giorno = form.giorno;
	var mercatonome = form.mercatonome;
	var citta = form.citta;
	var indirizzo = form.indirizzo;

	if (!document.getElementById('giorno').value) {
		alert("Per proseguire, indica il giorno.");
		giorno.focus();
	}
	else if ((mercatonome.value == "") || (mercatonome.value == "undefined")) {
	   alert("Per proseguire, indica la denominazione del mercato.");
	   mercatonome.focus();
	}	
	else if ((citta.value == "") || (citta.value == "undefined")) {
	   alert("Il campo Città è obbligatorio.");
	   citta.focus();
	} 
//	else if ((indirizzo.value == "") || (indirizzo.value == "undefined")) {
//	   alert("Il campo indirizzo è obbligatorio.");
//	   indirizzo.focus();
//	} 
	 else {
		form.submit();

	}
  }

</script>
              <form id="FrmNuovoGiorno" name="FrmNuovoGiorno" action="<%= ThisPage() %>" method="post">
                <tr>
                  <td class="td-title" data-title="Giorno"><select class="form-control" id="giorno" name="giorno">
                      <option <%= selected("", giorno) %> value=""><%= lcase(lScegli) %></option>
                      <option <%= selected("Lunedì", giorno) %>>Lunedì</option>
                      <option <%= selected("Martedì", giorno) %>>Martedì</option>
                      <option <%= selected("Mercoledì", giorno) %>>Mercoledì</option>
                      <option <%= selected("Giovedì", giorno) %>>Giovedì</option>
                      <option <%= selected("Venerdì", giorno) %>>Venerdì</option>
                      <option <%= selected("Sabato", giorno) %>>Sabato</option>
                      <option <%= selected("Domenica", giorno) %>>Domenica</option>
                      <option <%= selected("Fiere", giorno) %>>Fiere</option>
                    </select></td>
                  <td class="td-title" data-title="Mercato"><input class="form-control" id="mercatonome" name="mercatonome" placeholder="Nome del mercato..." type="text" <% If azione="correggi" Then %>value="<%= mercatonome %>"<% End If %>
></td>
                  <td class="td-title" data-title="Città"><input class="form-control citta" id="citta" name="citta" placeholder="Genova, Milano, Napoli..." type="text"  <% If azione="correggi" Then %>value="<%= citta %>"<% End If %>
></td>
                  <td class="td-title" data-title="Indirizzo"><input class="form-control" id="indirizzo" name="indirizzo" placeholder="Via Roma, Piazza Leonardo, Corso Como ..." type="text" <% If azione="correggi" Then %>value="<%= indirizzo %>"<% End If %>
></td>
                  <td class="td-title" data-title="n. civico"><input class="form-control" name="indirizzo2" placeholder="n. civico" type="text"  <% If azione="correggi" Then %>value="<%= indirizzo2 %>"<% End If %>
></td>
                  <td data-title="Inserisci" class="text-right" nowrap="nowrap" ><input name="azione" type="hidden" value="inserisci">
                    <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
                    <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>">
                    <button class="btn btn-sm btn-primary" type="button" onclick="VerificaForm()" title="<%= etiInserisci %>&nbsp;mercato" data-toggle="tooltip"><i class="fa fa-plus hidden-xs"></i><span class="visible-xs">&nbsp;Aggiungi</span></button></td>
                  <td>&nbsp;</td>
                </tr>
              </form>
                </tbody>
              
              
              <!--<thead>
                <tr>
                  <th>Giorno</th>
                  <th>Mercato <%= FncIconHelp("Denominazione del mercato")%></th>
                  <th>Città <%= FncIconHelp("Inserisci la città in cui viene svolto il mercato")%></th>
                  <th>Indirizzo <%= FncIconHelp("Via, Piazza...")%></th>
                  <th>N. civico <%= FncIconHelp("Se hai un numero civico nelle vicinanze inseriscilo, altrimenti non scrivere nulla")%></th>
                  <td nowrap>&nbsp;</td>
                  <td>&nbsp;</td>
                </tr>
              </thead>-->
              <tbody>
                <% 
			  For i=0 to TotRecord 
			  	ID = arrRecord(0,i)
				PortaleID = arrRecord(1,i)
				mercatonome = arrRecord(2,i)
				giorno = arrRecord(3,i)
				citta = arrRecord(4,i)
				indirizzo = arrRecord(5,i)
				indirizzo2 = arrRecord(6,i)
				list = arrRecord(7,i)
			  %>
                <% If Request.Cookies("NuovoAccount")<>"1" Then %>
                <tr class="hidden-xs99">
                  <form action="<%= ThisPage() %>" method="post" role="form" id="FrmDati<%= ID %>"  name="FrmDati" accept-charset="UTF-8">
                    <td class="td-title" data-title="Giorno"><select class="form-control" name="Giorno">
                        <option <%= selected("", giorno) %>>-</option>
                        <option <%= selected("Lunedì", giorno) %>>Lunedì</option>
                        <option <%= selected("Martedì", giorno) %>>Martedì</option>
                        <option <%= selected("Mercoledì", giorno) %>>Mercoledì</option>
                        <option <%= selected("Giovedì", giorno) %>>Giovedì</option>
                        <option <%= selected("Venerdì", giorno) %>>Venerdì</option>
                        <option <%= selected("Sabato", giorno) %>>Sabato</option>
                        <option <%= selected("Domenica", giorno) %>>Domenica</option>
                        <option <%= selected("Fiere", giorno) %>>Fiere</option>
                      </select></td>
                    <td class="td-title" data-title="Mercato"><input class="form-control" name="mercatonome" placeholder="Nome del mercato..." type="text" value="<%= mercatonome %>"></td>
                    <td class="td-title" data-title="Città"><input class="form-control citta" name="citta"  type="text" value="<%= citta %>"></td>
                    <td class="td-title" data-title="Indirizzo"><input class="form-control" name="indirizzo" placeholder="indirizzo" type="text" value="<%= indirizzo %>"></td>
                    <td class="td-title" data-title="n. civico"><input class="form-control" name="indirizzo2" placeholder="n. civico" type="text" value="<%= indirizzo2 %>"></td>
                    <td data-title="<%= etiAggiorna %>" class="text-right" nowrap="nowrap" ><input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
                      <input name="ID" type="hidden" value="<%= ID %>">
                      <input name="azione" type="hidden" value="modifica">
                      <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
                      <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>">
                      <button class="btn btn-sm btn-warning" type="submit" title="<%= etiAggiorna %>&nbsp;riga" data-toggle="tooltip"><i class="fa fa-refresh hidden-xs"></i><span class="visible-xs">&nbsp;<%= etiAggiorna %></span></button>&nbsp;&nbsp;<button class="btn btn-sm btn-danger" type="button" title="<%= etiCancella %>&nbsp;riga" onClick="window.location.href='<%= ThisPage %>?azione=cancella&id=<%= ID %>&PortaleID=<%= PortaleID %>'" data-toggle="tooltip"><i class="fa fa-trash hidden-xs"></i><span class="visible-xs">&nbsp;<%= etiCancella %></span></button></td>
                  </form>
                </tr>
                <% Else %>
                <tr >
                  <td class="td-title" data-title="Giorno"><span class="visible-xs99 pull-left"><i class="fa fa-check" aria-hidden="true"></i> &nbsp;</span><%= giorno %></td>
                  <td class="td-title" data-title="Mercato"><span class="visible-xs99 pull-left"><i class="fa fa-check" aria-hidden="true" style="color:#FFF;"></i> &nbsp;</span><%= mercatonome %></td>
                  <td class="td-title hidden-xs" data-title="Città"><%= citta %></td>
                  <td class="td-title hidden-xs" data-title="Indirizzo"><%= indirizzo %></td>
                  <td class="td-title hidden-xs" data-title="n. civico"><%= indirizzo2 %></td>
                  <td data-title="<%= etiAggiorna %>" class="text-center" nowrap="nowrap" >&nbsp;</td>
                  <td nowrap="nowrap" class="text-center" data-title="<%= etiCancella %>">&nbsp;</td>
                </tr>
                <% End If 'TipoUtente=100%>
                <% 
			  Next 
			  
			  %>
              </tbody>
            </table>
          </div>
          <!--//table-responsive-->
          <% If Request.Cookies("NuovoAccount")="1" AND totRecord>=0 Then  %>
          <div class="text-center"><a href="/easyPortal/AccountAzienda.asp" class="btn btn-lg btn-primary">CREA LA TUA VETRINA</a> </div>
          <% End If %>
          <% End If 'errore %>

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
  <div id="page-note"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --> 
  <script>
$(document).ready(function(){
	$(function() {
	  $( ".citta" ).autocomplete({
		  source: "/easyUsers/localita/ComuniSuggest_json.asp",
		  minLength: 1,
		  select: function( event, ui ) {
//			var form = document.FrmNuovoGiorno;	  
//			form.prov.value = ui.item.id;
//			if (form.prov.value != "0"){
//				var nazione = document.getElementById('nazione');
//				nazione.value = "IT";
//			}
		  }
	  });
  
  });
	
	
});   
</script> <!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>