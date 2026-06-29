<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<% 
'**** https://developers.google.com/search/docs/advanced/sitemaps/image-sitemaps

If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If

'*** Mancano banner e eventi
Dim SchedaNome, TitoloNews 				' creaSiteMap
Dim SitemapLang
Dim SQL, rs
Dim strLink
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim TestoUrl
Dim ContaLink
Dim pg, i
Dim SchedaID, EventiID		', SchedaNome
Dim Foto, strLinkFoto, TitoloFoto, DidascaliaFoto
Dim arrRecord, TotRecord
Dim TitoloPaginaLink
Dim objFS
Dim TotImmagini

moduloID = 0
SitemapLang = Request("lang")
If SitemapLang="" Then SitemapLang = LangAreaPred

TestoUrl = ""
ContaLink = 0

ModuloID = 0
TitoloPagina = "SiteMap immagini" 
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
<%
TotImmagini = 0
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
''store
If ModStore = True AND CDSN<>"aldersoft.com" Then
	SQL = "SELECT CatSchede.SchedaID, CatSchede.CategoriaID, Categoria.CatNome" & SitemapLang & ", CatSchede.SchNome" & SitemapLang & ", FotoExtra.Foto, FotoExtra.FotoT" & SitemapLang & ", FotoExtra.FotoD" & SitemapLang & ", Settore.SettoreNome" & SitemapLang
	SQL = SQL & " FROM (CatSchede LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " INNER JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " LEFT JOIN FotoExtra ON CatSchede.SchedaID = FotoExtra.SchedaID"
	SQL = SQL & " WHERE SchVisibile='1' AND SettoreVisibilita=1 AND CatVisibilita=1" 
	SQL = SQL & " GROUP BY CatSchede.SchedaID, CatSchede.CategoriaID, Categoria.CatNome" & SitemapLang & ", CatSchede.SchNome" & SitemapLang & ", FotoExtra.Foto, FotoExtra.FotoT" & SitemapLang & ", FotoExtra.FotoM, FotoExtra.FotoD" & SitemapLang 

	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	If not rs.Eof Then
		arrRecord = rs.GetRows()
		TotRecord = ubound(arrRecord, 2)
		TotImmagini = TotImmagini + TotRecord
	Else
		TotRecord = -1
	End If	
	rs.close
	
	'*** Visualizza elenco
	For i =0 To TotRecord
		SchedaID = arrRecord(0,i)
		CategoriaID = arrRecord(1,i)
		CategoriaNome = arrRecord(2,i)
		SettoreNome = arrRecord(7,i)
		SchedaNome = xmlTextEncode(arrRecord(3,i))
		Foto = arrRecord(4,i)
		TitoloFoto = xmlTextEncode(arrRecord(5,i))
		DidascaliaFoto= xmlTextEncode(arrRecord(6,i))
		strLinkFoto = eSImgPerc & Foto
		NomeCategoriaFull = SettoreNome
		If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "/" & CategoriaNome
		strLink = CreaLinkStore(NomeCategoriaFull, CategoriaID, 1, SchedaNome, SchedaID, lang)
		If Foto <>"" OR IsNull(Foto)=False Then
		TestoUrl = TestoUrl & vbcrlf & "<url>"
		TestoUrl = TestoUrl & vbcrlf & "<loc>" & CreaLinkCompleto(strLink) & "</loc>"
			TestoUrl = TestoUrl & vbcrlf & "<image:image>"
			TestoUrl = TestoUrl & vbcrlf & "<image:loc>" & CreaLinkCompleto(strLinkFoto)  & "</image:loc>"
			If TitoloFoto <>"" Then 
			TestoUrl = TestoUrl & vbcrlf & "<image:title>" & xmlTextEncode(TitoloFoto) & "</image:title>"
			End If
			If DidascaliaFoto <>"" Then 
			TestoUrl = TestoUrl & vbcrlf & "<image:caption>" & xmlTextEncode(DidascaliaFoto) & "</image:caption>"
			End If
		TestoUrl = TestoUrl & vbcrlf & "</image:image>"
		TestoUrl = TestoUrl & vbcrlf & "</url>"
		ContaLink = ContaLink + 1
		End If 'Foto<>"" OR IsNull(Foto)
	Next	
End If

'***Pages
SQL = "SELECT Pages.PageID, PageCod, Titolo" & SitemapLang & ", foto1, Anteprima" & SitemapLang & ", Menutit" & SitemapLang&" , UrlRewrite"& SitemapLang
SQL = SQL & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID"
SQL = SQL & " WHERE visibile='1' AND foto1<>'' AND MenuPos>0"
SQL = SQL & " ORDER BY Pages.PageCod"
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
	TotImmagini = TotImmagini + TotRecord
Else
	TotRecord = -1
End If	
rs.close
'*** Visualizza elenco
For i =0 To TotRecord
	PageID = arrRecord(0,i)
	Foto = arrRecord(3,i)
	TitoloFoto =  xmlTextEncode(FncDescrBreve(arrRecord(5,i),20))
	DidascaliaFoto= xmlTextEncode(FncDescrBreve(arrRecord(4,i),20))
	strLinkFoto = eNImgPerc & Foto
	TitoloPaginaLink =  arrRecord(6,i)
	If TitoloPaginaLink= "" Then TitoloPaginaLink =  arrRecord(2,i)
	strLink = CreaLinkNews(TitoloPaginaLink, PageID,lang)
	If Foto<>"" OR IsNull(Foto)=False Then
		TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(strLink) & "</loc>"
		TestoUrl = TestoUrl & vbcrlf & "<image:image>"
		TestoUrl = TestoUrl & vbcrlf & "<image:loc>" & CreaLinkCompleto(strLinkFoto) & "</image:loc>"
		If TitoloFoto <>"" Then 
			TestoUrl = TestoUrl & vbcrlf & "<image:title>" & xmlTextEncode(TitoloFoto) & "</image:title>"
		End If
		If DidascaliaFoto <>"" Then 
			TestoUrl = TestoUrl & vbcrlf & "<image:caption>" & xmlTextEncode(DidascaliaFoto) & "</image:caption>"
		End If
		TestoUrl = TestoUrl & vbcrlf & "</image:image>"
		TestoUrl = TestoUrl & vbcrlf & "</url>"
		ContaLink = ContaLink + 1
	End If 'Foto<>"" OR IsNull(Foto)
Next

If ModEvents = True Then
	'*** Eventi
	SQL = "SELECT Eventi.EventiID, EventiTitolo" & SitemapLang & ", EventiIco, EventiAnteprima" & SitemapLang & ", EventiUrlRewrite"& SitemapLang
	SQL = SQL & " FROM Eventi"
	SQL = SQL & " WHERE EventiVisibile='1' AND EventiIco<>''"
	SQL = SQL & " ORDER BY EventiID desc"
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	If not rs.Eof Then
		arrRecord = rs.GetRows()
		TotRecord = ubound(arrRecord, 2)
		TotImmagini = TotImmagini + TotRecord
	Else
		TotRecord = -1
	End If	
	rs.close

	'*** Visualizza elenco
	For i =0 To TotRecord
		EventiID = arrRecord(0,i)
		Foto = arrRecord(2,i)
		TitoloFoto =  xmlTextEncode(FncDescrBreve(arrRecord(1,i),20))
		DidascaliaFoto= xmlTextEncode(FncDescrBreve(arrRecord(3,i),20))
		strLinkFoto = eEvImgPerc & Foto
		TitoloPaginaLink =  arrRecord(4,i)
		If TitoloPaginaLink= "" Then TitoloPaginaLink =  arrRecord(1,i)
		strLink = CreaLinkEventi(TitoloPaginaLink, EventiID,lang)
		If Foto<>"" OR IsNull(Foto)=False Then
			TestoUrl = TestoUrl & vbcrlf & "<url><loc>" & CreaLinkCompleto(strLink) & "</loc>"
			TestoUrl = TestoUrl & vbcrlf & "<image:image>"
			TestoUrl = TestoUrl & vbcrlf & "<image:loc>" & CreaLinkCompleto(strLinkFoto) & "</image:loc>"
			If TitoloFoto <>"" Then 
				TestoUrl = TestoUrl & vbcrlf & "<image:title>" & xmlTextEncode(TitoloFoto) & "</image:title>"
			End If
			If DidascaliaFoto <>"" Then 
				TestoUrl = TestoUrl & vbcrlf & "<image:caption>" & xmlTextEncode(DidascaliaFoto) & "</image:caption>"
			End If
			TestoUrl = TestoUrl & vbcrlf & "</image:image>"
			TestoUrl = TestoUrl & vbcrlf & "</url>"
			ContaLink = ContaLink + 1
		End If 'Foto<>"" OR IsNull(Foto)
	Next
End If

set rs = Nothing
Connection.Close
Set Connection = Nothing 
'*** Scrivi il File
FileTxtFolder = "/pagine/"
If cstr(SitemapLang)=cstr(LangPred) OR cstr(SitemapLang)=("_" & l(LangPred)) Then
	FileTxtNome = "sitemap_image.xml"
Else
	FileTxtNome = "sitemap_image"& SitemapLang &".xml"
End If
FileTxtTesto = "<?xml version=""1.0"" encoding=""UTF-8""?>"
FileTxtTesto = FileTxtTesto & "<urlset"
FileTxtTesto = FileTxtTesto & vbcrlf & "    xmlns=""http://www.sitemaps.org/schemas/sitemap/0.9"""
FileTxtTesto = FileTxtTesto & vbcrlf & "        xmlns:image=""https://www.google.com/schemas/sitemap-image/1.1"">"
FileTxtTesto = FileTxtTesto & vbcrlf & TestoUrl & vbcrlf & "</urlset>"
ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 1

Response.Write ("<p class=""evidenza mb-5"">La mappa &egrave; stata pubblicata e contiene "& ContaLink &" link</p>") 
%>
    <div class="text-center"> 
    <a class="btn btn-primary" href="/pagine/sitemap_image.xml" target="_blank">Vedi Sitemap Immagini</a></div>
    <% 'Response.Redirect "/easyTop/CreaSiteMap.asp?lang="& LangPred &"&siteimg="& TotImmagini %>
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
