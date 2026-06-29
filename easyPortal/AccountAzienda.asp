<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<% 
ModuloID = 3
TitoloPagina = "La tua vetrina"
TitoloPaginaBreve = "La tua vetrina"
pb_step = 3		'Progress bar

Dim AnagraficaID, PortaleID
Dim POAzienda, POdescr, POTipo
Dim immagine
Dim  bolPagoBancomat 
DIm POemail(5), POurl
Dim PoIndirizzo, POcap, POcitta, Prov
Dim POtel(3), POfax
Dim POvisibile
Dim POdataPub
Dim SQL, rs
Dim conta
Dim i

conta = 1
If TipoUtente>=50 Then
	AnagraficaID = FixNumInt(request("AnagraficaID"),0)
Else
	AnagraficaID = IDUtente
End If
PortaleID = FixNumInt(request("PortaleID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")


	SQL = "SELECT PortaleID, PoAzienda FROM Portale"
	If PortaleID=0 Then 
		SQL = SQL & " WHERE AnagraficaID=" & AnagraficaID 
	Else
		SQL = SQL & " WHERE PortaleID=" & PortaleID 
	End If
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If rs.EOF Then
		'errore = errore + 1
		'msgErrore = etiPortaleAzienda &": " & msgNoRecords
		Response.Cookies("NuovoAccount")="1"
		PortaleID = 0
	Else
		PortaleID = FixNumInt(rs("PortaleID"),0)
		PoAzienda = rs("PoAzienda")
		TitoloPagina = PoAzienda
	End If
	rs.close
	
		SQL = "SELECT Portale.*, Categoria.CategoriaCOD, TblRelazioni.MappaCoordID"
	SQL = SQL & " FROM (((Portale LEFT JOIN portalexcategoria ON Portale.PortaleID = portalexcategoria.PortaleID) LEFT JOIN categoria ON portalexcategoria.CategoriaID = Categoria.CategoriaID) LEFT JOIN Anagrafica ON Portale.AnagraficaID=Anagrafica.AnagraficaID) LEFT JOIN tblrelazioni ON Portale.PortaleID=TblRelazioni.PortaleID"
	SQL = SQL & " WHERE Portale.PortaleID = " & PortaleID & " GROUP BY Portale.PortaleID"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection
	'Response.Write(SQL)
	If not rs.EOF Then
	  POTipo = FixNumInt(rs("POTipo"),1)
	  CategoriaCOD = rs("CategoriaCOD")
	  POazienda = rs("POazienda")
	  POdescr = rs("POdescr")
	  immagine = rs("POFoto1")
	  POurl = rs("POurl")
	  For i = 1 to 5
		  POemail(i) = rs("POemail"&i)
	  Next
	  PoIndirizzo = rs("PoIndirizzo")
	  POcap = rs("POcap")
	  POcitta = rs("POcitta")
	  Prov = rs("POprov")
	  For i = 1 to 3
		  POtel(i) = rs("POtel"&i)
	  Next
	  POfax = rs("POfax")
	  POvisibile = rs("POvisibile")
	  POdataPub = rs("POdataPub")	
	  bolPagoBancomat = rs("bolPagoBancomat")
	End If
	rs.Close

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
	%>
          <!--include virtual="/easyUsers/menu/breadcrumbs_inc.asp"-->
          <!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
          
          <script>
  function VerificaForm() {
	
	var form = document.FrmDati;
	var POazienda = form.POazienda;
	var CategoriaCod = form.CategoriaCod;


	if (!document.getElementById('POazienda').value) {
		alert("Per proseguire, indica il nome della tua vetrina.");
		giorno.focus();
	}
	else if (CategoriaCod.value == "0") {
	   alert("Per proseguire, indica il Settore Merceologico.");
	   mercatonome.focus();
	}	

	 else {
		form.submit();

	}
  }

</script>
          
 <div id="store-tab" class="margin-bottom-20">
<!--  <ul class="nav nav-tabs">
    <% If PortaleID>0 Then %>
    <li <%= FncMenuClassActive(ThisPage(),"/easyportal/accountazienda.asp") %>><a href="/easyPortal/AccountAzienda.asp?PortaleID=<%= PortaleID %>">Descrizione</a></li>
    <li <%= FncMenuClassActive(ThisPage(),"/easyportal/accountfoto.asp") %>><a href="/easyPortal/AccountFoto.asp?PortaleID=<%= PortaleID %>">Immagine</a></li>
   
    <% End If %>
  </ul>-->
</div>         
          <form  method="POST" action="/easyPortal/ePSchedaAgg.asp" id="FrmDati" name="FrmDati">
           <div class="no-table-xs">
              <table class="table">
                <tr>
                  <td width="50" class="hidden"><%= conta%>
                    <% conta=conta+1%></td>
                  <td class="th-label">Nome della vetrina</td>
                  <td width="30" class="th-help"><%= FncIconRequired%></td>
                  <td><input class="form-control" type="text" name="POazienda" id="POazienda" size="50" value="<%= POazienda %>"></td>
                </tr>
                <tr>
                  <td width="50" class="hidden"><%= conta%>
                  <% conta=conta+1%></td>
                  <td class="th-label">Descrizione

               <%  If Request.Cookies("NuovoAccount")<>"1" Then  %>
                <div class="text-center"><br><br>

 <img src="<%= esisteimg("/easyUp/portal/thumb/" & immagine) %>" class="img-responsive" style="max-width:150px;"><br><a class="btn btn-xs btn-default" href="/easyPortal/AccountFoto.asp?PortaleID=<%= PortaleID %>">
Cambia Foto</a></div><% End If %>

                </td>
                  <td width="30" class="th-help"><% MsgHelpTesto = "Metti in evidenza la tua attività descrivendo cosa vendi, i punti di forza, da quanti anni sei nel settore…" %>
                  <%= FncIconHelp(MsgHelpTesto) %></td>
                  <td><textarea class="form-control" name="POdescr" id="POdescr"><%= POdescr %></textarea></td>
                </tr>
                <tr>
                  <td width="50" class="hidden"><%= conta%>
                  <% conta=conta+1%></td>
                  <td class="th-label">Settore merceologico</td>
                  <td width="30" class="th-help"><%= FncIconRequired%></td>
                  <td><% If cnfPortalCategorieMulti=False Then %>
                    <% SelectCategoriaAll "CategoriaCod", ModuloID, True %>
                    <% Else %>
                    <% CheckboxCategoriaAll CategoriaCOD, strCategoriaCOD, ModuloID  %>
                  <% End If %></td>
                </tr>
                
                <% If TipoUtente >=90 Then %>
                <tr>
                  <td class="hidden"><%= conta%>
                  <% conta = conta+1 %></td>
                  <td class="th-label">Piano Abbonamento</td>
                  <td width="30" class="th-help">&nbsp;</td>
                  <td><% 
		  SELECT CASE POTipo 
		  CAse 1
		  	Response.Write("<em>Periodo di prova (gratuito)</em>")
		  CAse 2
		  	Response.Write("<em>"& etiPortaleAzienda&" BASIC</em>")
		  Case 3
		  	Response.Write("<em>"& etiPortaleAzienda&" PLUS</em>")
		  Case 4
		  	Response.Write("<em>E-Commerce</em>")
		  END SELECT
		  %></td>
                </tr>
                <% End If %>
                
                <tr>
                  <td class="hidden"><%= conta%>
                  <% conta=conta+1%></td>
                  <td class="th-label">Accetti Pagobancomat nella tua pagina?</td>
                  <td width="30" class="th-help">&nbsp;</td>
                  <td><p>
                    <label>
                      <input name="bolPagoBancomat" type="radio" id="bolPagoBancomat_0" value="0" <%= checked(bolPagoBancomat,0) %>>
                      No</label>
                    <br>
                    <label>
                      <input type="radio" name="bolPagoBancomat" value="1" <%= checked(bolPagoBancomat,1) %> id="bolPagoBancomat_1">
                      Sì</label>
                    <br>
                  </p></td>
                </tr>
                
                <% If TipoUtente >=90 Then %>
                <tr>
                  <td class="hidden"><%= conta%>
                  <% conta=conta+1%></td>
                  <td class="th-label">Online dal</td>
                  <td width="30" class="th-help">&nbsp;</td>
                  <td><% If POdataPub<>"" AND not IsNull(POdataPub) Then %>
                    <%= POdataPub %>
                    <% Else %>
                    - OFFLINE -
                    <% End If %></td>
                </tr>
                
                <% End If %>
              </table>
            </div>
            <div class="text-center">
              <input name="PortaleID" type="hidden" value="<%= PortaleID %>">
              <input name="AnagraficaID" type="hidden" value="<%= AnagraficaID %>">
              <input name="POvisibile" type="hidden" value="<%= POvisibile %>">
              <input name="POdataPub" type="hidden" value="<%= POdataPub %>">
              <button class="btn btn-lg btn-primary" id="btnsubmit" type="button" onclick="VerificaForm()"  >Salva</button>
            </div>
          </form>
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
  <script src="/ckeditor/ckeditor.js"></script> 
  <script>
//    $( document ).ready( function() {
//         $( 'textarea#POdescr' ).ckeditor({
//		customConfig: '/CKEditor/config_basic.js'
//		});
//    } );
   CKEDITOR.env.isCompatible = true;
   CKEDITOR.replace( 'POdescr', {
	
	customConfig: '/CKEditor/config_basic.js'
	} );
     </script> 
  <!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>