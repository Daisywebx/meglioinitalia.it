<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
UrlTutorial = "https://www.aldersoft.com/it/Pages/seo/04A-1/index.html"
bcLiv2 = EtiKeywords

Dim SchedaID, GalleryID, FotoExtraID, PortaleID
DIm SettoreDescr, SettorePageID, CategoriaDescr, CatPageID, SubcatDescr, SubCatPageID
Dim VarNome, SchCollezione
Dim MostraModulo, MostraModuloEti, ModuloFoto
Dim MostraUrl
DIm EGtipo, statusKeywords
Dim pg, pgTot, pgMaxRighe, paging
Dim conta
Dim SQL, rs, JoinSQL, cong
Dim SelectSQL
Dim bg, row
Dim strLink
Dim TitleRiga
Dim PageSEO, PageMetaDescr
Dim rowCount
Dim CategoriaBmk, CategoriaSEO
Dim SubcatBmk, SettoreBmk
Dim IntestazTbl, IntestazColonna
Dim LinkModifica, LinkVedi
Dim visibilita
Dim concat	
Dim i, y
Dim strTitolo
Dim ordina
Dim paramback

Paging = 150
lScegli = "-"
'on error resume next

CategoriaCOD = request("CategoriaCOD")
SchCollezione = FixNumInt(request("SchCollezione"),0)
strCerca = Trim(Request("strCerca"))
bolCerca = Trim(Request("bolCerca"))
MostraModulo = FixNumInt(Request("mod"),999)
statusKeywords = request("statusKeywords")
ActiveLang = FixNumInt(request.form("ActiveLang"), ActiveLang)	'Attenzione! Qui lo requesta anche da form
pg = FixNumInt(Request( "pg" ),1)
ordina = Trim(Request("o"))
visibilita = FixNumInt(Request("visibilita"),1)
ModuloFoto = FixNumInt(Request("ModuloFoto"),2)
If ModStore=False AND ModuloFoto=2 Then ModuloFoto = 1

If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = "0"

If request("maxPg")="1" Then
	Paging = 500
End If
If ordina<>"" Then bolcerca=1
If bolcerca="" OR IsNull(bolcerca) Then 
	statusKeywords="0"
	CategoriaCOD="0"
End If
If statusKeywords="" OR IsNull(statusKeywords) Then statusKeywords="2"

If MostraModulo=999 Then
  If ModPortale = True Then
	  MostraModulo = 3
  Else
	  MostraModulo = 1
  End If
End If
If MostraModulo = 3 Then  MostraModuloEti ="Portale" 
'**Lingua attiva sulla pagina
If ActiveLang<>"" Then
	LangArea = suffix(ActiveLang)
End If

strLink = "&VediAdmin=1&bolCerca=1"
strLink = strLink & "&ModuloFoto="& ModuloFoto
strLink = strLink & "&visibilita=" & visibilita
strLink = strLink & "&statusKeywords=" & statusKeywords
strLink = strLink & "&mod=" & MostraModulo
strLink = strLink & "&ActiveLang=" & ActiveLang
If CategoriaCOD<>"0" Then strLink = strLink & "&CategoriaCOD=" & CategoriaCOD

'*** preparo stringa di ricerca
If len(strCerca)>1 Then
	tmpArray = split(strCerca," ",-1,1)
	MaxCerca = UBound(tmpArray)
	If MaxCerca>4 Then MaxCerca=4		'cerco un massimo di 4 parole per non appesantire il server
	Redim arrcerca(MaxCerca)
	y = 0
	For i=0 To MaxCerca	'esamino tutte le parole inserite
	    If i>=1 Then	'parole sucessive alla prima
		   If len(tmpArray(i-1))<=2 Then		'articoli, particelle e preposizione li accorpo alla parola successiva
			arrCerca(y) = Trim(arrCerca(y) & " " & tmpArray(i))
			'If tipoutente=100 Then	Response.Write(arrCerca(y)&" 88<br />")
		   Else
		      y = y + 1
			  arrCerca(y) = Trim(tmpArray(i))
  			 ' If tipoutente=100 Then	Response.Write(arrCerca(y)&" 92<br />")
		   End If
	     Else	'prima parola
		 	arrCerca(y) = Trim(tmpArray(i))
		  	'If tipoutente=100 Then	Response.Write(arrCerca(y)&" 96<br />")
	     End If
	Next
	MaxCerca = y
	TitoloPagina = LCerca & ": " & strCerca
End If
'Response.Write MostraModulo 
'*** intestazioni comuni
IntestazTbl = "<table class=""table table-sm"" width=""100%"">"& vbcrlf
IntestazColonna = IntestazColonna & "<tr>"& vbcrlf
IntestazColonna = IntestazColonna & "<th width=""60"" class=""text-right"" nowrap=""nowrap"">"&FncIcoOrdina("ID", "ID",  "n") &"</th>"
IntestazColonna = IntestazColonna & "<th width=""60"" class=""text-center"">&nbsp;</th>"

If MostraModulo=1 OR MostraModulo=3 Then
	If MostraModulo=3 Then
    IntestazColonna = IntestazColonna & "<th width=""8%"">" &FncIcoOrdina("categoria", "Categoria",  "t") & "</th>"
  Else
    IntestazColonna = IntestazColonna & "<th width=""5%"">" &FncIcoOrdina("PageCod", "Menu",  "t") & "</th>"
  ENd If
	IntestazColonna = IntestazColonna & "<th width=""25%"">"&FncIcoOrdina("Titolo","Titolo",  "t") & "</th>"
	IntestazColonna = IntestazColonna & "<th>&nbsp;</th><th width=""20%""><span class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:4px 6px;""><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></span> "& etiSEO1 &"</th>"
	IntestazColonna = IntestazColonna & "<th width=""40%""><span class=""btn btn-warning"" title="""& etiSEO2 &""" style=""padding:4px 6px;""><img src=""/easyAdmin/dashboard/images/icoSEO2.png""></span> "& etiSEO2 &" </th>"
ElseIf MostraModulo=2 Then
	IntestazColonna = IntestazColonna & "<th width=""5%"">" &FncIcoOrdina("SchCod", "Cod",  "t") & "</th>"
	IntestazColonna = IntestazColonna & "<th width=""20%"">"&FncIcoOrdina("SchNome"&LAngArea,"Nome Scheda",  "t") & "</th><th  width=""8%"">"& etiVariante &"</th>"
	IntestazColonna = IntestazColonna & "<th>&nbsp;</th><th><span class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:4px 6px;""><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></span> "& etiSEO1 &"</th>"
	IntestazColonna = IntestazColonna & "<th><span class=""btn btn-warning"" title="""& etiSEO2 &""" style=""padding:4px 6px;""><img src=""/easyAdmin/dashboard/images/icoSEO2.png""></span> "& etiSEO2 &" </th>"
Else
	IntestazColonna = IntestazColonna & "<th>&nbsp;</th><th width=""30%"">"& strTitolo &"</th>"
	IntestazColonna = IntestazColonna & "<th width=""60%"">"& etiSEO1 &" </th>"
End If

IntestazColonna = IntestazColonna & "</tr>" & vbcrlf

TitoloPagina =  EtiKeywords	& " " & MostraModuloEti
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2

%>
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
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" --> 
      <!-- Scelta Lingue -->
      <div class="tabbox"> 
        <!--#include virtual="/easyTop/inc/TabBox_inc.asp"-->
        <div class="tab-content">
          <% 
		  ConnectionApri() 'ATTENZIONE!! serve per ParoleChiaveGen_inc.asp 
		  %>
      <!--#include virtual="/easyTop/inc/ParoleChiaveGen_inc.asp"-->
      <% 
		  If ModuloID<>0 Then
		  	If MostraModulo<>99 Then ModuloID = MostraModulo   
        %>
          <!--#include virtual="/easyTop/inc/CriteriAttiviCerca_inc.asp"-->
          <%
			End If	'ModuloID<>0
Response.Write("<div class=""table-responsive"">")
'*** Pages
'Response.write err & " " & err.description & " - 178"
If err Then response.End

Set rs = Server.CreateObject("ADODB.Recordset")
If MostraModulo=1 Then
%>
<!--#include virtual="/easyTop/inc/SEOPages_inc.asp"-->
<%
End If

'*** Portale
If MostraModulo=3 Then 
%>
<!--#include virtual="/easyTop/inc/SEOPortal_inc.asp"-->
<%
End If


'*** Events
If MostraModulo=6 Then 
%>
<!--#include virtual="/easyTop/inc/SEOEvents_inc.asp"-->
<%
End If

'*** Store
If MostraModulo=2 Then 
%>
<!--#include virtual="/easyTop/inc/SEOStore_inc.asp"-->
<%
End If

'*** Gallery
If MostraModulo=4 Then 
%>
<!--#include virtual="/easyTop/inc/SEOGallery_inc.asp"-->
<%
End If			''** MostraModulo="4"

'*** Immagini
If MostraModulo=99 Then 
%>
<!--#include virtual="/easyTop/inc/SEOImmagini_inc.asp"-->
<%
End If			''** MostraModulo="9"
Set rs = Nothing
Response.Write("</div><!--//table-responsive-->")
CreaPaginazione pg, conta, Paging, 10, strLink 
%>
        </div>
        <!--content --> 
      </div>
      <!-- tabbox --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->
      <div class="modal fade" id="snippet" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" role="document">
          <div class="modal-content">
            <div class="modal-header">
              <h4 class="modal-title" id="exampleModalLabel">Anteprima snippet*</h4>
              <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<%= BtnChiudi %>"></button>
            </div>
            <div class="modal-body">
              <div class="snippet-link"></div>
              <div class="snippet-titolo"></div>
              <div class="snippet-testo"></div>
            </div>
            <div class="modal-footer">
              <p class="info">* Questa è un'ipotesi di come verrà visualizzato su Google il tuo snippet</p>
              <button type="button" class="btn btn-primary" data-bs-dismiss="modal"><%= BtnChiudi %></button
            >
            </div>
          </div>
        </div>
      </div>
      <!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --> 
<script>
$('#snippet').on('show.bs.modal', function (event) {
  var button = $(event.relatedTarget) // Button that triggered the modal
  var titolo = button.data('snptitolo') // Extract info from data-* attributes
  var testo = button.data('snptesto') // Extract info from data-* attributes
  var slink = button.data('snplink') // Extract info from data-* attributes
  slink = slink.replace("https://", "");
  slink = slink.replace("http://", "");

  var modal = $(this)
  modal.find('.modal-title').text('Simulazione Snippet')
  modal.find('.snippet-titolo').text(titolo)
  modal.find('.snippet-testo').text(testo)
  modal.find('.snippet-link').text(slink)
})
</script><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->