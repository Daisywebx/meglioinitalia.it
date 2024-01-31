<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncMappe.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<% 
If TipoUtente=0 Then
	Response.Redirect "/entra"
End If

ModuloID = 3 
FrmAttivaLibrerie = True
bcLiv2 = "Modifica Scheda"
TitoloPagina = "Modifica Scheda"

Dim LinkElenco, arrProv
Dim Tabsel, ParamBack

TabSel = 1
ParamBack = ParamPagina(Request.QueryString, "PortaleID")
ParamBack = ParamPagina(ParamBack, "save")
ParamBack = ParamPagina(ParamBack, "mod")
LinkElenco = "/easyportal/ePElenco.asp?" 'ATTENZIONE!! senza altri parametri (altri filtri disturbano il back)

defaultTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= defaultTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<script type="text/javascript">
function CheckTesto(form) {
var sTesto=form.POdescr.value;
var sNum=form.numdescr;
if (sTesto.length<=250)
	sNum.value='caratteri rimanenti: ' + (250-sTesto.length);
else
	sNum.value='ATTENTO! Hai inserito ' + (sTesto.length-250) + ' caratteri in pi&ugrave;';
}
</script>
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="clear"></div>
      <%  ConnectionApri()		 %>
       <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <!--#include virtual="/easyPortal/ePMod_inc.asp"-->
      <% ConnectionChiudi() %>
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
<script src="/ckeditor/ckeditor.js"></script> 
<script src="/ckeditor/adapters/jquery.js"></script> 
  <script>
    $( document ).ready( function() {
         $( 'textarea#POdescr' ).ckeditor({
		 //customConfig: '/CKEditor/config_basic.js'
		});
    } );
    </script> <!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
