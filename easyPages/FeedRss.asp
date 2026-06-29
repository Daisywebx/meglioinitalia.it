<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->

<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
ModuloID = 1
TitoloPagina = CDSN & "- Feed RSS Pages"
 
Dim xml
Dim SQL, rs
Dim SelectSQL, cong
Dim conta
Dim Descrizione, FotoURL
Dim RssLogo, RssLogoW, RssLogoH
Dim ProgressiveJpeg
Dim copyright
DIm LinkNews

RssLogo = "/Pagine/sfondi/" & HeaderLogoMail
FileParam Server.MapPath(RssLogo), 0
RssLogoW = FotoW
RssLogoH = FotoH
RssLogo = "http://www."& CDSN & RssLogo
copyright = st_ragsoc

'*** Filtro base
SelectSQL = "  WHERE visibile=" & strTrue
cong = " AND "

'**** Selezione per Check FeedRss
SelectSQL = SelectSQL & cong & " FeedRss=" & strTrue
'**** Selezione per Check Home
'SelectSQL = SelectSQL & cong & " home=True" 

'**** Selezione per data
'SelectSQL = SelectSQL  & cong & " (DataInizio>='"& FixDateTime(Date())  & "' OR datafine>'" & FixDateTime(Date())  &"')"
'SelectSQL = SelectSQL  & cong & " (DataInizio>=Date() OR datafine>Date())"
'cong = " AND "

Set rs = Server.CreateObject("ADODB.RecordSet")
'***Conteggio schede
SQL = "SELECT COUNT(PageID) as conta FROM Pages"
SQL = SQL & SelectSQL
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
conta = cint(rs("conta"))
rs.close

SQL = "SELECT Pages.PageID, Pages.Foto1, Anteprima" & LangArea & ", Titolo" & LangArea & ", Pages.visibile, Pages.DataInizio, Pages.CategoriaID, DataMod, Categoria.CategoriaID, Categoria.CatNome" & LangArea
SQL = SQL & " FROM (Pages LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID"
SQL = SQL & SelectSQL
SQL = SQL & " ORDER BY DataMod DESC"
'SQL = SQL & " LIMIT 15"
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 

xml = "<?xml version=""1.0"" encoding=""UTF-8""?>"
xml = xml & "<rss version=""2.0"" xmlns:atom=""http://www.w3.org/2005/Atom"">"
xml = xml & "<channel>"
xml = xml & "<title><![CDATA["& TitoloPagina &"]]></title>   "
xml = xml & "<description><![CDATA[" & defaultDescription &"]]></description>" 
xml = xml & "<link>http://www."& CDSN & "</link>"
xml = xml & "<language>"& l(lang) &"</language>"
xml = xml & "<image>" & _
	"<url>"& RssLogo &"</url>" & _
	"<width>"& RssLogoW &"</width> "& _
	"<height>"& RssLogoH &"</height> "& _
	"<title><![CDATA["& TitoloPagina &"]]></title> "& _
	"<link>http://www."& CDSN & "</link>" & _
	"</image>"
If copyright<>"" Then
	xml = xml & "<copyright><![CDATA["& copyright &"]]></copyright>"
End If
'xml = xml & "<atom:link href=""http://"&CDSN&"/FeedRSS.asp"" rel=""self"" type=""application/rss+xml"" />"

'Se il Record Set non è vuoto
If conta >0 then
  Do while not rs.eof
  	PageID = rs("PageID")
  	descrizione = rs("Anteprima"& LangArea)
	descrizione = FncDescrBreve(descrizione, 50)
	If descrizione=""  OR IsNUll(descrizione) Then
		descrizione = LeggiNews(PageID)
		descrizione = FncDescrBreve(descrizione,50)
	End If
	BoxData = rs("DataMod")
	If BoxData= "" OR IsNull(BoxData) Then BoxData = Now()
	FotoURL = rs("Foto1")
	If FotoURL<>"" Then 
		FotoURL = eNIcoPerc & rs("Foto1")
		If Instr(FotoURL,"_m.")=0 Then FotoURL = replace(FotoURL, ".","_m.")
		FileParam Server.MapPath(FotoUrl), 0
		FotoURL = "https://www."& CDSN & FotoURL
	End If
	LinkNews = "/easyPages/Page.asp?pageid=" & PageID
    xml = xml & "<item>"
	xml = xml & "<id>tag:"&CDSN&",easyPages/"& PageID &"</id>"
    xml = xml & "<title><![CDATA[" & rs("Titolo"& LangArea) & "]]></title>"
    xml = xml & "<description><![CDATA[" & descrizione & "]]></description>"
	xml = xml & "<pubDate>" & DataRFC(BoxData) & "</pubDate>"
	''***Riga sottostante: ok per marquee (non può coesistere con riga sotto)
    xml = xml & "<url><![CDATA[http://www."& CDSN & LinkNews & "]]></url>"
	''***Riga sottostante: ok per TextScroller (non può coesistere con riga sopra)
	'xml = xml & "<link type=""text/html"" rel=""alternate"" href=""http://www."& CDSN & LinkNews & """/>"
	'xml = xml & "<guid><![CDATA[http://www."& CDSN & LinkNews & "]]></guid>"
	xml = xml & "<category domain=""http://www."& CDSN & LinkNews &"""><![CDATA["& rs("CatNome"& LangArea) &"]]></category>"
	If FotoURL<>"" Then
		xml = xml & "<enclosure url=""" & FotoUrl & """ length="""& FileSize &""" type=""image/jpeg"" />"
	End If
  	xml = xml & "</item>"
    rs.movenext
  Loop
End If

xml = xml & "</channel></rss>"
'*** Impostazione che setta il tipo di file in output su XML
response.ContentType = "text/xml"
response.write xml

rs.close
set rs = nothing
%>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->