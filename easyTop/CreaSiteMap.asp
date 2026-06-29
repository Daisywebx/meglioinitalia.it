<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->

<% 
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 100
bcLiv2 = "Sitemap"
TitoloPagina = "Aggiorna Sitemap"

Dim SitemapLang, SitemapLangNum
Dim SQL, rs
Dim strLink
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim TestoUrl
Dim ContaLink
Dim pg
Dim bolVisibile
Dim eGTipo
Dim SchedaNome, TitoloNews
Dim MostraModulo
Dim i
Dim paramback

MostraModulo = Trim(Request.QueryString("mod"))
SitemapLang = Request("lang")
ActiveLang = Request("lang")
If MostraModulo="" OR IsNull(MostraModulo) Then MostraModulo=1


'***ATTENZIONE!!
'da implementare
'https://support.google.com/webmasters/answer/2620865?hl=it

ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title>easyAldersoft -<%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox">
 <!--#include virtual="/easyTop/inc/TabBox_inc.asp"-->
        <div class="tab-content">
          <p>La mappa del sito (Sitemap) è un file nel quale <strong>vengono fornite ai motori di ricerca informazioni riguardanti le pagine da indicizzare</strong> del proprio sito. <br>
            I motori di ricerca leggono periodicamente questo file: è importante mantenerlo aggiornato perchè i risultati sui motori di ricerca riflettano tutte le modifiche di contenuto pubblicate. <br />
            <br />
            Questa pagina ricrea l'<strong>indice delle pagine redazionali e del catalogo</strong> nelle diverse lingue attive sul sito.</p>
          <ul>
            <% For i=1 to LangMax
				If Eval("lang"&i)=True Then  %>
            <li><a href="/easyTop/CreaSiteMap.asp?lang=<%= i %>" target="_blank"><%= etiRicrea %>&nbsp;<strong><%= EtiMappaSito %> &nbsp;(<%= ltxt(i) %>)</strong></a></li>
            <% End If
		   Next %>
            <li><a href="/easyTop/CreaSiteMapImage.asp">Ricrea <strong>Mappa immagini</strong></a></li>
            <% If ModGallery = True Then %>
            <li><a href="/easyTop/CreaSiteMapGallery.asp">Ricrea <strong>Mappa Gallery</strong></a></li>
            <% End If %>
          </ul>
          <div class="row">
            <div class="col-sm-6"><!--Sitemap pagine-->
              <% 
              ConnectionApri()
              Set rs = Server.CreateObject("ADODB.Recordset") %>
              <!--#include virtual="/easyTop/CreaSiteMap_inc.asp"-->
                <% 
              Set rs = Nothing
              ConnectionChiudi()
        
              If cstr(SitemapLang)=cstr(suffix(LangPred)) OR ModLingue=1 Then
                  strLink = "/pagine/sitemap.xml"
              Else
                  strLink = "/pagine/sitemap" & SitemapLang & ".xml"
              End If
              
              Response.Write ("<div class=""alert alert-info""><p>La mappa ("& ltxt(lang) &") &egrave; stata aggiornata e contiene <strong>"& ContaLink &" link.</strong>") 
              Response.Write ("</p></div>")  
              %>
              <div class="text-center">
                <button type="button" class="btn btn-primary" onClick="goToURL('parent','<%= strLink %>');return false">Vedi Sitemap generale</button>
              </div>
            </div>
            <div class="col-sm-6"><!--Sitemap immagini-->
            
             <% 
		If Request("siteimg")<>"" Then 
			Response.Write ("<div class=""alert alert-info""><p>La mappa delle immagini &egrave; stata aggiornata e contiene <strong>"& request("siteimg") &" link.</strong>") 
        	Response.Write ("</p></div>") 
		Else
			Response.Write ("<div class=""alert alert-info""><p>Se è molto che non aggiorni la sitemap delle immagini ti consigliamo di rifarlo</strong>") 
        	Response.Write ("</p></div>") 
        End If
        %>  
            
            
            <div class="text-center"> 
    <a class="btn btn-primary" href="/pagine/sitemap_image.xml" target="_blank">Vedi Sitemap Immagini </a></div>
            
            </div>
          </div>
          <!-- //row--> 
          
        </div>
        <!--content --> 
      </div>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
