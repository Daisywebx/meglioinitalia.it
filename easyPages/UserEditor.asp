<!--#include virtual="/easyAdmin/ASPheader.asp" -->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyUsers/inc/UtentePDCLayout_inc.asp"-->
<%
If tipoutente<TipoUtenteNews Then
	Response.Redirect "/easyUsers/UtentePdc.asp"
End If 

ModuloID = 5

TitoloPagina= "Page Editor"

Dim CodAnagrafica, AnagraficaID
Dim Titolo, Testo
Dim menuParent
Dim Visibile, DataCreazione, DataPubblicazione
Dim LogoAzienda, Azienda
Dim SQL, rs
Dim objFs, textfile
Dim PercFile, NomeFile
Dim i

PageID = FixNumInt(request("PageID"),0)
VariantiID = FixNumInt(request("VariantiID"),0)
MenuParent = FixNumInt(request("MenuParent"),0)
CategoriaCOD = FixTesto( Request("CategoriaCOD") )

If TipoUtente>=Redazione Then
	AnagraficaID = Request("AnagraficaID")
	CodAnagrafica = Request("CodAnagrafica")
Else
	AnagraficaID = IDUtente
	CodAnagrafica = Request.Cookies("user")("cod")
End If

If ActiveLang="" OR IsNull(ActiveLang) Then ActiveLang = LangPred
LangArea = suffix(ActiveLang)
If ActiveLang=6 OR ActiveLang=7 Then
	LatinAlfa = False  		'alfabeto non occidentale
Else
	LatinAlfa = True  		'alfabeto occidentale
End If

'If AnagraficaID=3 Then 
'	CategoriaID = 2	'de angelis - teoretica
'	MenuParent = 4
'End If
'
'If AnagraficaID=4 Then 
'	CategoriaID = 3	'Ada - Etica
'	MenuParent = 64
'End If
'
'If AnagraficaID=12 Then 
'	CategoriaID = 4	'de angelis - sanità
'	MenuParent = 95
'End If
'
'If AnagraficaID=13 Then 
'	CategoriaID = 5	'de angelis - attualità
'	MenuParent = 48
'End If
'
'If AnagraficaID=14 Then 
'	CategoriaID = 2	'wagner (pff14) - da definire
'	MenuParent = 4
'End If
'
'If AnagraficaID=15 Then 
'	CategoriaID = 3	'magra (pff15) - diritto 
'	MenuParent = 47
'End If

'**** Pages utente
ConnectionApri()
If PageID>0 Then
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT Pages.CategoriaID, CategoriaCOD, Pages.PageID, Titolo" & LangArea & ", Testo" & LangArea &", Pages.MenuParent, Pages.Visibile, Pages.DataIns, Pages.DataInizio, Anagrafica.Azienda, Anagrafica.VariantiID"
	SQL = SQL & " FROM ((Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID) RIGHT JOIN Anagrafica ON Pages.AnagraficaID = Anagrafica.AnagraficaID"
	SQL = SQL & " WHERE Anagrafica.AnagraficaID=" & AnagraficaID
	SQL = SQL & " AND Pages.PageID=" & PageID
'	Response.Write(SQL)
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If rs.EOF Then
		azione = "inserisci"
		PageID = 0			'attenzione!! Senza questa riga, se richiamo una pagina x ID compare nell'editor anche se non è dell'utente
	Else
		azione = "modifica"
		PageID = rs("PageID") 
		Azienda = rs("Azienda") 
		Titolo = rs("Titolo" & LangArea) 
		Testo = rs("Testo" & LangArea) 
		VariantiID = rs("VariantiID")
		Visibile = rs("Visibile") 
		DataCreazione = rs("DataIns") 
		DataPubblicazione = rs("DataInizio") 
		MenuParent = rs("MenuParent")
		CategoriaID = rs("CategoriaID")
		CategoriaCOD = rs("CategoriaCOD")
	End If
	rs.Close
	
	If VariantiID>0 Then
		SQL = "SELECT VariantiID"
		SQL = SQL & " FROM Anagrafica"
		SQL = SQL & " WHERE AnagraficaID=" & AnagraficaID
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		VariantiID = rs("VariantiID")
		rs.close
	End If
	
	Set rs = Nothing
End If

If azione = "correggi" Then	'correzione dati sbagliati
	testo = Request("testo")
	titolo = Request("titolo")
End If

'testo = REPLACE(testo, "&vbcrlf;", "<br />") 
'Dim item, form, value
'For each item in Request.form 
'	Response.Write(item & " = " & Request.form(item)& "<br />")
'Next
strJavascriptOnInit = "AggiornaElencoPagine('"& CategoriaCOD &"',"& MenuParent &");return false;"  & vbcrlf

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
<script>
var CategoriaCOD = '<%= CategoriaCOD %>';
function createRequestObject() {
  	var req;
    	if(window.XMLHttpRequest){
  		  // Firefox, Safari, Opera...
  		  req = new XMLHttpRequest();
   	} else if(window.ActiveXObject) {
  		// Internet Explorer 5+  		
         req = new ActiveXObject("Microsoft.XMLHTTP");
    	} else {
  		alert('Errore: non riesco a creare l\'oggetto XMLHttpRequest');
    	}  	
  return req;    
}    
var http = createRequestObject(); 

//*** Liv1 - mostra pagine presenti nel menu selezionato
function AggiornaElencoPagine(strCategoriaCOD, nMenuParent)
{
     var param = "?CategoriaCOD=" + strCategoriaCOD +"&MenuParent=" + nMenuParent
	 http.open("GET", "/easyPages/pagecod/PageList_ajx.asp" + param);
     http.onreadystatechange = handleResponseLiv1;
     http.send(null);
}

function handleResponseLiv1() {
  if(http.readyState == 4 && http.status == 200){
	var response = http.responseText;
	if(response) { 
		document.getElementById("ElencoLiv1").innerHTML = response;
		var NomeSelect = document.getElementById("MenuParent");
		//var valLiv1 = NomeSelect.options[NomeSelect.selectedIndex].value
	}  	
  }
}

function submitform(lingua){
  CKEDITOR.instances.testo.updateElement();
  var form = document.FrmEditor;
  var newlang = form.newlang;
  newlang.value = lingua;
  form.submit();
} 

</script>
<style type="text/css">
#editorcont {
 width: 100%
 margin:0 auto;
}
</style>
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
          <div class="page-cont">
            <% BreadcrumbUsersMostra() %>
            <script type = "text/javascript">
			  function validate() {
				CKEDITOR.instances.testo.updateElement();
				
				var form = document.FrmEditor;
				var categoria = form.CategoriaCOD;
				var sezione = form.MenuParent;
				var titolo = form.titolo;
				var testo = form.testo;
				
			   if( categoria.value == "0" ) {
				  alert( "Please choose the category!" );
				  categoria.focus() ;
				  return false;
			   }
			   else if( sezione.value == "" ) {
				  alert( "Please choose the section where you choose to publish your page!" );
				  sezione.focus() ;
				  return false;
			   }

		   else if( titolo.value == "" ) {
				  
				  alert( "Please insert a titolo for your page" );
				  titolo.focus() ;
				  return false;
			   }				 
			   
		   else if( testo.value == "") {
			  
			  alert( "Please insert a text for your page" );
			  testo.focus() ;
			  return false;
		   }
			 else {
			   form.submit();
			}}
          </script>
            <form action="/easyPages/UserEditorAgg.asp" method="post" name="FrmEditor" id="FrmEditor">
              <div class="no-table-mobile">
                <table class="table table-bordered">
                  <tr>
                    <th><label for="CategoriaCOD"><%= etiCategoria %></label></th>
                    <td><% strSelect_onChange = " onchange=""AggiornaElencoPagine(this.value, "& MenuParent &");return false;"" " %>
                      <% SelectCategoriaAll "CategoriaCOD", 1, True %></td>
                  </tr>
                  <tr>
                    <th><label for="MenuParent">Section</label></th>
                    <td><div id="ElencoLiv1">
                        <input name="MenuParent" id="MenuParent" type="hidden" value="<%= MenuParent %>" />
                      </div></td>
                  </tr>
                  <tr>
                    <th><label for="titolo">Title</label></th>
                    <td><input id="titolo"  name="titolo" type="text" class="form-control" value="<%= titolo %>" size="80">
                      <% If ModLingue>1 Then %>
                      &nbsp;&nbsp;&nbsp;
                      <% For i=1 to Langmax %>
                      <% If eval("lang"&i) Then %>
                      <a href="#" onclick="submitform(<%= i %>);"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif" alt="<%= ltxt(i) %>" align="texttop" width="20" height="20" /></a>&nbsp;&nbsp;
                      <% End If %>
                      <% Next %>
                      &nbsp;&nbsp;&nbsp;<font color="#FF0000" size="6"><%= ucase(l(PagesLang)) %></font>
                      <% End If 'opzlang %>
                      <input type="hidden" name="PageID" value="<%= PageID %>" />
                      <input type="hidden" name="AnagraficaID" value="<%= AnagraficaID %>" />
                      <input type="hidden" name="CodAnagrafica" value="<%= CodAnagrafica %>" />
                      <input type="hidden" name="VariantiID" value="<%= VariantiID %>" />
                      <input type="hidden" name="ActiveLang" value="<%= ActiveLang %>" />
                      <input type="hidden" name="newlang" id="newlang" value="" /></td>
                  </tr>
                  <tr>
                    <td colspan="2" align="center"><div id="editorcont">
                        <textarea id="testo" name="testo"><%= testo %></textarea>
                      </div></td>
                  </tr>
                </table>
              </div>
              <!--//no-table-mobile-->
              <div align="center">
                <button class="btn btn-primary" id="btnsubmit" type="button" onclick="validate();"><%= BtnSubmit %></button>
              </div>
            </form>
          </div>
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
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script src="/ckeditor/ckeditor.js"></script> 
  <script>

	CKEDITOR.replace( 'testo', {
	height: 410,
	<% If TipoUtente=999 Then %>
	customConfig: '/CKEditor/config_admin.js'
	<% End If %>
} );


</script><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->