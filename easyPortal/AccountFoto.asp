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
pb_step = 3		'Progress bar
'ImpostaCampiRegistrazione(TipoRegistrazione)

Dim POFoto1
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

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'***Trova PortaleID

SQL = "SELECT PortaleID, PoAzienda, POFoto1 FROM Portale"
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
	POFoto1 = "/easyUp/Portal/orig/" & replace(rs("POFoto1"),"_m.",".")
End If
TitoloPagina = PoAzienda 
rs.close

Set rs = Nothing

'Session("NuovoAccount") = "0"
bolAttivaCaptcha = False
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
          <!--include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
           <div id="store-tab" class="margin-bottom-20">
 <!-- <ul class="nav nav-tabs">
    <% If PortaleID>0 Then %>
    <li <%= FncMenuClassActive(ThisPage(),"/easyportal/accountazienda.asp") %>><a href="/easyPortal/AccountAzienda.asp">Descrizione</a></li>
    <li <%= FncMenuClassActive(ThisPage(),"/easyportal/accountfoto.asp") %>><a href="/easyPortal/AccountFoto.asp?PortaleID=<%= PortaleID %>">Immagine</a></li>
   
    <% End If %>
  </ul>-->
</div>
<script>
  function onSubmit(token) { // invocata da g-recaptcha
    document.getElementById("InviaImmagini").submit();
  	}

  function validate(event) {
    event.preventDefault();
	
	var form = document.InviaImmagini;
	var foto = form.foto1;

    if (!foto.value) {
    	alert("Per proseguire, occorre selezionare un'immagine.");
		foto.focus();
	}

	 else {
      <% If bolAttivaCaptcha = True AND recaptcha_public_key<>"" Then %>
		grecaptcha.execute();
	  <% Else %>
		form.submit();
	  <% End If %>
    }
  }
  function onload() { //non rimuovere: indispensabile per recaptcha??
    var element = document.getElementById('btnsubmit');
    element.onclick = validate;
  }

</script>   
          <form action="/easyAdmin/upload/ImgInvia02.asp" method="post" enctype="multipart/form-data" name="InviaImmagini" id="InviaImmagini">
            <table class="table" cellspacing="1" cellpadding="1" align="center">
              <tr>
                <td width="50%" align="center"><div><img src="<%= EsisteImg(POFoto1) %>" class="img-responsive" style="max-width:150px;" /></div><% If bolEsisteImg(POFoto1)=True Then %><br><br>
                  <a class="btn btn-danger btn-sm" href="/easyAdmin/upload/ImgCanc.asp?ModuloID=3&amp;ID=<%= PortaleID %>"><i class="fa fa-trash fa-lg bianco"></i> &nbsp;&nbsp;<%= etiCancella %></a><% End If %>
</td>
                <td width="50%"><p><br>
                Seleziona un'immagine o il logo per la tua pagina<br /></p>
                  <input name="foto1"  id="foto1" class="form-control" type="file" size="60" /><input type="hidden" name="IDUpload" value="<%= PortaleID %>" />
                  <input type="hidden" name="MaxFoto" value="1" />
                  <input type="hidden" name="ModuloID" value="3" />
                 <div class="text-center"><br><br>
                 
                 <button class="btn btn-primary" id="btnsubmit" type="button" onclick="validate">Salva immagine</button>
                  <script>onload();</script> 
<p class="text-right">&nbsp;&nbsp;&nbsp; <% 'If Request.Cookies("NuovoAccount")="1" Then  %>
		<a href="/easyPortal/AccountAnagrafica.asp">Salta</a>
<%' End If %></p>
</div>
                 </td>
              </tr>
            </table>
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
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>