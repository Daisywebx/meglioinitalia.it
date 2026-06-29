<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<% 
'**** https://developers.google.com/search/docs/crawling-indexing/sitemaps/news-sitemap?hl=it

If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If

ModuloID = 1

Dim ArticoloTitolo, ArticoloURL, ArticoloData	
Dim SitemapTesto	
Dim SitemapLang, SitemapLangNum
Dim SQL, rs, joinSQL
Dim arrRecord, TotRecord
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim pg, i

SitemapLang = FixNumInt(Request("lang"),LangPred)
SitemapLangNum = SitemapLang
SitemapLang = "_" & l(SitemapLang)

joinSQL = "Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID" 
joinSQL = "(" & joinSQL & ") LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID"
joinSQL = " FROM Settore RIGHT JOIN ("& joinSQL & ") ON Settore.SettoreID = Categoria.SettoreID"

pageMetaTitle = "SiteMap News" 
%>
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->
<%
'***Pages
SQL = "SELECT Pages.PageID, PageCod, Titolo" & SitemapLang & ", URLRewrite" & SitemapLang & ", DataMod, DataPubblicazione"
If SitemapLang<>LangAreaPred Then
	SQL = SQL & " , Titolo" & LangAreaPred & ", URLRewrite" & LangAreaPred  
End If
SQL = SQL & joinSQL
SQL = SQL & " WHERE Pages.ModuloID=1 AND LinkAlternativo='' AND visibile='1' AND Riservato='0' AND CategoriaCOD<>'" & CategoriaCODNavPred &"' AND SettoreVisibilita='1' AND CatVisibilita='1' AND Lang"& SitemapLang & "='1' AND (DateDiff(Curdate(), Pages.DataMod)<3 OR DateDiff(Curdate(), Pages.DataPubblicazione)<3)"
SQL = SQL & " ORDER BY Pages.PageCod"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	totRecord = ubound(arrRecord, 2)
Else
	totRecord = -1
End If	
rs.close
Set rs = Nothing
ConnectionChiudi()
'on error resume next
SitemapTesto = ""

For i =0 To totRecord
	ArticoloTitolo  = xmlTextEncode(arrRecord(2,i))
	If ArticoloTitolo = "" OR IsNull(ArticoloTitolo) Then ArticoloTitolo = xmlTextEncode(arrRecord(6,i))
	ArticoloData = arrRecord(5,i)
	If IsNull(ArticoloData) Then ArticoloData = arrRecord(4,i)
    ArticoloURL = arrRecord(3,i)
    If ArticoloURL = "" Then ArticoloURL = ArticoloTitolo
	ArticoloURL = CreaLinkCompleto(CreaLinkNews(xmlTextEncode(ArticoloURL), arrRecord(0,i), SitemapLangNum))
    If SitemapLangNum = 1 Then ArticoloURL = replace(ArticoloURL,"turtlesai.com/","turtlesai.it/")         'TURTLES
    If SitemapLangNum = 2 Then ArticoloURL = replace(ArticoloURL,"turtlesai.it/","turtlesai.com/")         'TURTLES
    ' Response.Write( ArticoloURL )
    ' Response.Write  SitemapTesto & "<url><loc>" & ArticoloURL & "</loc>" & vbcrlf
    ' Response.End
	SitemapTesto = SitemapTesto & "<url><loc>" & ArticoloURL & "</loc>" &_
    "<news:news>" & vbcrlf&_
    "<news:publication>" & vbcrlf&_
    "       <news:name>" & xmlTextEncode(st_ragsoc) &"</news:name>" & vbcrlf &_
    "       <news:language>"& l(lang) &"</news:language>" & vbcrlf &_
    "    </news:publication>"& vbcrlf &_
    "    <news:publication_date>"& DataOraxDatiStrutturati(ArticoloData,0) &"</news:publication_date>"& vbcrlf &_
    "    <news:title>" & ArticoloTitolo  &"</news:title>"& vbcrlf &_
    "</news:news>"& vbcrlf &_
    "</url>" & vbcrlf
Next

'*** Scrivi il File
FileTxtFolder = "/pagine/"
If cstr(SitemapLang)=cstr(LangPred) OR cstr(SitemapLang)=("_" & l(LangPred)) Then
	FileTxtNome = "sitemap_news.xml"
Else
	FileTxtNome = "sitemap_news"& SitemapLang &".xml"
End If
FileTxtTesto = "<?xml version=""1.0"" encoding=""UTF-8""?>"
FileTxtTesto = FileTxtTesto & "<urlset"
FileTxtTesto = FileTxtTesto & vbcrlf & "    xmlns=""http://www.sitemaps.org/schemas/sitemap/0.9"""
FileTxtTesto = FileTxtTesto & vbcrlf & "        xmlns:news=""http://www.google.com/schemas/sitemap-news/0.9"">"
FileTxtTesto = FileTxtTesto & vbcrlf & SitemapTesto & vbcrlf & "</urlset>"
ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 1

Response.Write ("<p class=""evidenza mb-5"">La mappa &egrave; stata pubblicata e contiene "& totRecord &" link</p>") 
%>
    <div class="text-center"> 
        <a class="btn btn-primary" href="/pagine/<%= FileTxtNome %>" target="_blank">Vedi Sitemap News</a>
    </div>
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->

