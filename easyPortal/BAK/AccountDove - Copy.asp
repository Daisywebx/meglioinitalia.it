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
TitoloPagina = "Dove e Quando"
pb_step = 2		'Progress bar
'ImpostaCampiRegistrazione(TipoRegistrazione)

Dim ID, giorno, mercatonome, citta, indirizzo, indirizzo2, list
Dim AnagraficaID, PortaleID
Dim PoAzienda
Dim SQL, rs
Dim arrRecord,totRecord
Dim i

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


If azione = "inserisci" Then
	SQL = "INSERT INTO portalexgiorni (PortaleID, mercatonome, giorno, citta, indirizzo,indirizzo2,list) VALUES (" & PortaleID &", '"& mercatonome &"','"& giorno&"','"& citta&"','"& indirizzo&"','"& indirizzo2&"',"& list&")"
	Connection.Execute SQL
End If
If azione = "modifica" Then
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
          <% 
	If errore>0 Then 
		If MsgErrore<>"" Then 
			RiepilogoErrori()
		Else
			Response.Write(err.description)
		End If
    Else 
		giorno = ""
	%>
          <!--#include virtual="/easyUsers/menu/breadcrumbs_inc.asp"--> 
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <p class="nuovi-clienti">I nuovi clienti ti devono trovare con facilità:<br>
            inserisci le postazioni precise per ogni giorno in cui svolgi il mercato</p>
          <div class="no-table-xs">
            <table class="table ">
              <form action="<%= ThisPage() %>" method="post">
                <thead>
                  <tr>
                    <th>I tuoi giorni di mercato</th>
                    <th>Mercato <%= FncIconHelp("Denominazione del mercato")%></th>
                    <th>Città <%= FncIconHelp("Inserisci la città in cui viene svolto il mercato")%></th>
                    <th>Indirizzo <%= FncIconHelp("Via, Piazza...")%></th>
                    <th>N. civico <%= FncIconHelp("Se hai un numero civico nelle vicinanze inseriscilo, altrimenti non scrivere nulla")%></th>
                    <td nowrap>&nbsp;</td>
                    <td>&nbsp;</td>
                  </tr>
                </thead>
                <tbody>
                  <tr>
                    <td class="td-title" data-title="Giorno">
                      <select class="form-control" name="Giorno">
                        <option <%= selected("", giorno) %>><%= lcase(lScegli) %></option>
                        <option <%= selected("Lunedì", giorno) %>>Lunedì</option>
                        <option <%= selected("Martedì", giorno) %>>Martedì</option>
                        <option <%= selected("Mercoledì", giorno) %>>Mercoledì</option>
                        <option <%= selected("Giovedì", giorno) %>>Giovedì</option>
                        <option <%= selected("Venerdì", giorno) %>>Venerdì</option>
                        <option <%= selected("Sabato", giorno) %>>Sabato</option>
                        <option <%= selected("Domenica", giorno) %>>Domenica</option>
                        <option <%= selected("Fiere", giorno) %>>Fiere</option>
                      </select>
                    </td>
                    <td class="td-title" data-title="Mercato">
                      <input class="form-control" name="mercatonome" placeholder="Mercato" type="text" value="">
                    </td>
                    <td class="td-title" data-title="Città">
                      <input class="form-control" name="citta" placeholder="città" type="text" value="">
                    </td>
                    <td class="td-title" data-title="Indirizzo">
                      <input class="form-control" name="indirizzo" placeholder="indirizzo" type="text" value="">
                    </td>
                    <td class="td-title" data-title="n. civico">
                      <input class="form-control" name="indirizzo2" placeholder="n. civico" type="text" value="">
                    </td>
                    <td data-title="Inserisci" class="text-center" nowrap="nowrap" >
                      <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
                      <input name="azione" type="hidden" value="inserisci">
                      <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
                      <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>"><br>
                      <button class="btn btn-sm btn-primary" type="submit" title="<%= etiInserisci %>&nbsp;mercato" data-toggle="tooltip"><i class="fa fa-plus"></i><span class="visible-xs">&nbsp;Aggiungi</span></button>
                    </td>
                    <td>&nbsp;</td>
                  </tr>
                </tbody>
              </form>
            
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
              
              
              
              
              
              <tr class="hidden-xs">
                <form action="<%= ThisPage() %>" method="post" role="form" id="FrmDati<%= ID %>"  name="FrmDati" accept-charset="UTF-8">
                  
                  <td class="td-title" data-title="Giorno">
                    <select class="form-control" name="Giorno">
                      <option <%= selected("", giorno) %>>-</option>
                      <option <%= selected("Lunedì", giorno) %>>Lunedì</option>
                      <option <%= selected("Martedì", giorno) %>>Martedì</option>
                      <option <%= selected("Mercoledì", giorno) %>>Mercoledì</option>
                      <option <%= selected("Giovedì", giorno) %>>Giovedì</option>
                      <option <%= selected("Venerdì", giorno) %>>Venerdì</option>
                      <option <%= selected("Sabato", giorno) %>>Sabato</option>
                      <option <%= selected("Domenica", giorno) %>>Domenica</option>
                      <option <%= selected("Fiere", giorno) %>>Fiere</option>
                      </select>
                    </td>
                  <td class="td-title" data-title="Mercato">
                    <input class="form-control" name="mercatonome" placeholder="Mercato" type="text" value="<%= mercatonome %>">
                    </td>
                  <td class="td-title" data-title="Città">
                    <input class="form-control" name="citta"  type="text" value="<%= citta %>">
                    </td>
                  <td class="td-title" data-title="Indirizzo">
                    <input class="form-control" name="indirizzo" placeholder="indirizzo" type="text" value="<%= indirizzo %>">
                    </td>
                  <td class="td-title" data-title="n. civico">
                    <input class="form-control" name="indirizzo2" placeholder="n. civico" type="text" value="<%= indirizzo2 %>"></td>
                  <td data-title="<%= etiAggiorna %>" class="text-center" nowrap="nowrap" ><input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
                    <input name="ID" type="hidden" value="<%= ID %>">
                    <input name="azione" type="hidden" value="modifica">
                    <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
                    <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>">
                    <button class="btn btn-sm btn-warning hidden-xs" type="submit" title="<%= etiAggiorna %>&nbsp;riga" data-toggle="tooltip"><i class="fa fa-refresh"></i><span class="visible-xs">&nbsp;<%= etiAggiorna %></span></button></td>
                  <td nowrap="nowrap" class="text-center" data-title="<%= etiCancella %>"><button class="btn btn-sm btn-danger hidden-xs" type="button" title="<%= etiCancella %>&nbsp;riga" onClick="window.location.href='<%= ThisPage %>?azione=cancella&id=<%= ID %>&PortaleID=<%= PortaleID %>'" data-toggle="tooltip"><i class="fa fa-trash"></i><span class="visible-xs">&nbsp;<%= etiCancella %></span></button></td>
                  
                </form> </tr>
                
                
                
                <tr class="visible-xs">
             
                
                  <td class="td-title" data-title="Giorno">
                    <%= giorno %>
                  </td>
                  <td class="td-title" data-title="Mercato">
                   <%= mercatonome %>
                  </td>
                  <td class="td-title" data-title="Città">
                    <%= citta %>
                  </td>
                  <td class="td-title" data-title="Indirizzo">
                    <%= indirizzo %>
                  </td>
                  <td class="td-title" data-title="n. civico">
                   <%= indirizzo2 %>
                   </td>
                  <td data-title="<%= etiAggiorna %>" class="text-center" nowrap="nowrap" >&nbsp;</td>
                  <td nowrap="nowrap" class="text-center" data-title="<%= etiCancella %>">&nbsp;</td>
               
              </tr>
              
              
              
              <% 
			  Next 
			  
			  %>
                </tbody>
              
            </table>
          </div>
          <!--//table-responsive-->
<div class="text-center"><a href="/easyportal/AccountAnagrafica.asp" class="btn btn-lg btn-primary">CREA LA TUA PAGINA</a> </div>
          <% End If 'errore %>
          <!-- InstanceEndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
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
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>