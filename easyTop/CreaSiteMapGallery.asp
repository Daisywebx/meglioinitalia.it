<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/FncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<!--#include virtual="/easyGallery/setup/cnfGallery.asp"-->
<% 
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/index.asp"
End If 


ModuloID = 100
bcLiv2 = "Sitemap"
TitoloPagina = "Sitemap "& EtiGallery

Dim GalleryID
Dim arrRecord, TotRecord
Dim selectSQL, joinSQL, strNomeCategoria
Dim SQL, rs
Dim strLink, strLinkFoto
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim TestoUrl
Dim ContaLink
Dim MostraModulo
Dim Foto, TitoloFoto, DidascaliaFoto
Dim conta, pg
Dim i
Dim Paramback

Const SitemapMax = 1000

MostraModulo = 4
TestoUrl = ""
pg = FixNumInt(request("pg"),1)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

SelectSQL = " WHERE Gallery.eGTipo=0 AND Gallery.eGVisibile=" & strTrue
SelectSQL = SelectSQL & " AND Settore.SettoreVisibilita=1" 
SelectSQL = SelectSQL & " AND CatVisibilita=1" 
'	If eSUtenteSchedeRis>=TipoUtente AND bolRiservato=True Then
'		SelectSQL = SelectSQL & " AND Gallery.eGRiservato=" & strTrue
'	End If

'''*** JOIN
If CnfGalleryCategorieMulti = True  Then
	JoinSQL = "Gallery LEFT JOIN GalleryxCategoria ON Gallery.GalleryID = GalleryxCategoria.GalleryID"
  strNomeCategoria = "IF(GalleryxCategoria.SubcatID>0, CONCAT_WS('-', Settore.SettoreNome"& LangArea &", Categoria.CatNome"& LangArea &", SottoCategoria.SubcatNome"& LangArea &"), CONCAT_WS('-', Settore.SettoreNome"& LangArea &", Categoria.CatNome"& LangArea &")) As NomeCategoriaFull"
Else
	JoinSQL = "Gallery"
  strNomeCategoria = "IF(Gallery.SubcatID>0, CONCAT_WS('-', Settore.SettoreNome"& LangArea &", Categoria.CatNome"& LangArea &", SottoCategoria.SubcatNome"& LangArea &"), CONCAT_WS('-', Settore.SettoreNome"& LangArea &", Categoria.CatNome"& LangArea &")) As NomeCategoriaFull"
End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"

'***Conteggio 
SQL = "SELECT COUNT(GalleryID) as conta" 
SQL = SQL & " FROM " & JoinSQL & SelectSQL
rs.Open SQL, Connection
conta  = clng(rs("conta"))
rs.close

'*** Lettura
SQL = "SELECT Gallery.CategoriaID, GalleryID, eGfoto, eGtitolo"& LangAreaPred &", eGDescrizione"& LangAreaPred & ", eGlist, "& strNomeCategoria
SQL = SQL & " FROM " & JoinSQL & SelectSQL
SQL = SQL & " ORDER BY CatList, eGlist"
SQL = SQL & " LIMIT " & (SitemapMax *(pg -1))& ", " & SitemapMax
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
set rs = Nothing
Connection.Close
Set Connection = Nothing 

%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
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
          <ul class="alder-tabs">
            <% If TipoUtente=100 Then %>
            <li ><a href="/easyAdmin/config/cnfSitoMod.asp"><i class="icon-cogs"></i> Configurazione </a></li>
            <% End If %>
            <li><a href="/easyAdmin/config/MetaTagMod.asp"><i class="icon-bullhorn"></i> <%= etiKeywords %></a></li>
            <li <%= FncMenuClassActive(MostraModulo,"1") %>><a href="/easyTop/CreaSiteMap.asp?lang=<%= LangPred %>"><i class="icon-upload-alt"></i> Sitemap</a></li>
            <% If ModGallery = True Then %>
            <li <%= FncMenuClassActive(MostraModulo,"4") %>><a href="/easyTop/CreaSiteMapGallery.asp"><i class="icon-upload-alt"></i> Sitemap <%= EtiGallery %></a></li>
            <% End If %>
          </ul>
          <div class="tab-content">
            <p>La mappa del sito (Sitemap) è un file nel quale <strong>vengono fornite ai motori di ricerca informazioni riguardanti le pagine da indicizzare</strong> del proprio sito. <br />
              I motori di ricerca leggono periodicamente questo file: è importante mantenerlo aggiornato perchè i risultati sui motori di ricerca riflettano tutte le modifiche di contenuto pubblicate. <br />
              <br />
              Questa pagina ricrea l'<strong>indice delle immagini</strong> pubblicate sul sito suddivise in file di <%= SitemapMax %> link (<%= conta %> immagini totali sul sito).</p>
            <%


'*** Visualizza elenco
For i =0 To TotRecord
	CategoriaID = arrRecord(0,i)
	GalleryID = arrRecord(1,i)
	Foto = arrRecord(2,i)
	TitoloFoto = xmlTextEncode(arrRecord(3,i))
	DidascaliaFoto = xmlTextEncode(arrRecord(4,i))
  NomeCategoriaFull = xmlTextEncode(arrRecord(6,i))
	strLinkFoto = eGImgPerc & Foto
	strLink = CreaLinkGallery (NomeCategoriaFull, GalleryID, lang)

	
	TestoUrl = TestoUrl & vbcrlf & "<url>"
	TestoUrl = TestoUrl & vbcrlf & "<loc>" & CreaLinkCompleto(strLink) & "</loc>"
	'FOR i=0 TO TotGallery-1	
		TestoUrl = TestoUrl & vbcrlf & "<image:image>"
		TestoUrl = TestoUrl & vbcrlf & "<image:loc>" & CreaLinkCompleto(strLinkFoto) & "</image:loc>"
		If TitoloFoto <>"" Then 
		TestoUrl = TestoUrl & vbcrlf & "<image:title><![CDATA[" & TitoloFoto & "]]></image:title>"
		End If
		If DidascaliaFoto <>"" Then 
		TestoUrl = TestoUrl & vbcrlf & "<image:caption><![CDATA[" & DidascaliaFoto & "]]></image:caption>"
		End If
		'<image:geo_location>Limerick, Irlanda
	TestoUrl = TestoUrl & vbcrlf & "</image:image>"
	'Next
	TestoUrl = TestoUrl & vbcrlf & "</url>"
	ContaLink = ContaLink + 1
Next

'*** Scrivi il File
FileTxtFolder = "/pagine/"
FileTxtNome = "sitemap_gallery_"& pg &".xml"
strLink = FileTxtFolder & FileTxtNome


FileTxtTesto = "<?xml version=""1.0"" encoding=""UTF-8""?>"
FileTxtTesto = FileTxtTesto & "<urlset"
FileTxtTesto = FileTxtTesto & vbcrlf & "    xmlns=""http://www.sitemaps.org/schemas/sitemap/0.9"""
FileTxtTesto = FileTxtTesto & vbcrlf & "        xmlns:image=""https://www.google.com/schemas/sitemap-image/1.1"">"
FileTxtTesto = FileTxtTesto & vbcrlf & TestoUrl & vbcrlf & "</urlset>"
ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 0

Response.Write ("<div>")
CreaPaginazione pg, conta, SitemapMax, 20, ""
Response.Write ("<div>")

Response.Write ("<div class=""alert alert-success""><p>La mappa  [ " & pg  &" ] delle immagini &egrave; stata aggiornata e contiene <strong>"& ContaLink &" link.</strong><br>" & CreaLinkCompleto(strLink) ) 
Response.Write ("</p></div>")

%>
            <div class="text-center">
              <a href="<%= strLink %>" target="_blank" class="btn btn-primary">Vedi sitemap - <%= pg %></a>
            </div>
          </div>
          <!--content --> 
        </div>
        <!--Tabbbox--> 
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
