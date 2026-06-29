<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyCommerce/setup/CnfCommerce.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3
TitoloPagina = "Acquista crediti"
TitoloPaginaBreve = TitoloPagina
defaultTitle = TitoloPagina

Dim AnagraficaID, PortaleID
Dim SchedaID
Dim POAzienda, POdescr, POTipo
Dim arrRecord, totRecord
Dim SQL, rs
Dim conta
Dim i
Dim pb_step

SchedaID = 60
If TipoUtente>=50 Then
	AnagraficaID = FixNumInt(request("AnagraficaID"),0)
Else
	AnagraficaID = IDUtente
End If
PortaleID = FixNumInt(request("PortaleID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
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




SQL = "SELECT `ProdottoID`, `ProdNome_it`, `ProdPrezzo`, SchNome_it, SchDescr_it, Schfoto FROM `catprodotti` LEFT JOIN CatSchede ON catprodotti.SchedaID=CatSchede.SchedaID WHERE catprodotti.SchedaID=" & SchedaID
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	totRecord = ubound(arrRecord, 2)
Else
	totRecord = -1
End If	
rs.close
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
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          <div id="newscont">
          <div class="row"> 
            <!--Colonna IMMAGINI -->
            <section id="schedaimg-cont" class="col-md-3 col-sm-4">
              <div id="store-slidecont" class="clearcont">
                <div id="store-slidecont1" class="slidecont">
                  <div class="slideimg"><img alt="" title="" src="/easyUp/store/<%= arrRecord(5,i) %>" class="img-responsive" style="max-width:200px;margin-top:-20px;"></div>
                  <!-- slideimg--></div>
                <!--slidecont--> 
              </div>
              <!--store-slidecont--> 
              
            </section>
            <!--Colonna DESCRIZIONE -->
            <section id="schedadescr-cont" class="col-md-9 col-sm-8">
              <p><%= arrRecord(4,i) %></p>
              <div id="schedashop-cont">
                <form class="form-horizontal" action="/easyPortal/AccountPayment.asp" method="post" name="AccountCreditiAgg" id="FrmCompra">
                  <div class="text-center margin-bottom-20">
                    <select class="form-control" name="ProdottoID"  onChange="document.FrmCompra.submit()" style="max-width: 200px;margin:30px auto 30px;">
                      <% For i = 0 to TotRecord %>
                      <option value="<%= arrRecord(0,i) %>" ><%= arrRecord(1,i) %> - <%= arrRecord(2,i) %> €</option>
                      <% Next %>
                    </select>
                  </div>
                  <!--//center-->
                  
                  <div class="text-center">
                    <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
                    <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>">
                    <br>
                    <button class="btn btn-lg btn-primary">Conferma e acquista</button>
                  </div>
                </form>
              </div>
              <!--//schedashop-cont--> 
              
              <!--"schedashop-cont--> 
              
            </section>
            <!-- sezione DESCRIZIONE - fine --> 
            
          </div>
          <!--row--> 
          
          <!--scheda-cont--> 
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
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
