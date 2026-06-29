<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncNews.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
ModuloID = 1
TitoloPagina = CDSN & "- Novità e nuovi siti"
 
Dim xml
Dim SQL, rs
Dim SelectSQL, cong
Dim conta
Dim Descrizione, FotoURL
Dim RssLogo, RssLogoW, RssLogoH
Dim FotoW, FotoH, FileSize, ProgressiveJpeg
Dim copyright

RssLogo = "/Pagine/images/easy_ico.gif"
FileParam Server.MapPath(RssLogo), 0
RssLogoW = FotoW
RssLogoH = FotoH
RssLogo = "http://www."& CDSN & RssLogo
copyright = st_ragsoc

'*** Filtro base
SelectSQL = "  WHERE visibile=True"
cong = " AND "

'**** Selezione per Check Home
'SelectSQL = SelectSQL & cong & " home=True" 

'**** Selezione per data
'SelectSQL = SelectSQL  & cong & " (DataInizio>='"& FixDateTime(Date())  & "' OR datafine>'" & FixDateTime(Date())  &"')"
'SelectSQL = SelectSQL  & cong & " (DataInizio>=Date() OR datafine>Date())"
'cong = " AND "

Set rs = Server.CreateObject("ADODB.RecordSet")

'***Conteggio schede
SQL = "SELECT COUNT(PageID) as conta FROM News"
SQL = SQL & SelectSQL
'Response.Write(SQL)
'Response.End

rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
conta = cint(rs("conta"))
rs.close

SQL = "SELECT News.PageID, News.Foto1, News.Anteprima" & Lang & ", News.Titolo" & Lang & ", News.visibile, News.DataInizio, News.CategoriaID, Categoria.CategoriaID, Categoria.CatNome" & Lang
SQL = SQL & " FROM (News LEFT JOIN Categoria ON News.CategoriaID = Categoria.CategoriaID) LEFT JOIN news_lang ON News.PageID = news_lang.PageID"

SQL = SQL & SelectSQL
SQL = SQL & " ORDER BY DataMod DESC"
'SQL = SQL & " LIMIT 15"
'
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 

xml = "<?xml version=""1.0"" encoding=""UTF-8""?>"
xml = xml & "<rss version=""2.0"" xmlns:atom=""http://www.w3.org/2005/Atom"">"
xml = xml & "<channel>"
xml = xml & "<title>"& TitoloPagina &"</title>   "
xml = xml & "<description>" & strDescr &"</description>" 
xml = xml & "<link>http://www."& CDSN & "</link>"
xml = xml & "<language>"& l(lang) &"</language>"
xml = xml & "<image>" & _
	"<url>"& RssLogo &"</url>" & _
	"<width>"& RssLogoW &"</width> "& _
	"<height>"& RssLogoH &"</height> "& _
	"<title>"& TitoloPagina &"</title> "& _
	"<link>http://www."& CDSN & "</link>" & _
	"</image>"
If copyright<>"" Then
	xml = xml & "<copyright>"& copyright &"</copyright>"
End If
'xml = xml & "<atom:link href=""http://"&CDSN&"/FeedRSS.asp"" rel=""self"" type=""application/rss+xml"" />"
'Se il Record Set non è vuoto
if conta >0 then
  Do while not rs.eof
  	PageID = rs("PageID")
  	'descrizione = rs("Anteprima"& Lang)
	'descrizione = FncDescrBreve(descrizione, 50)
	descrizione = LeggiNews(PageID)
	descrizione = FncDescrBreve(descrizione,40)
	descrizione = descrizione & "<br><i>" & rs("DataInizio") & "</i>"
	FotoURL = eNIcoPerc & rs("Foto1")
	If FotoURL<>"" Then 
		If Instr(FotoURL,"_m.")=0 Then FotoURL = replace(FotoURL, ".","_m.")
		FileParam Server.MapPath(FotoUrl), 0
		FotoURL = "http://www."& CDSN & FotoURL
	End If
	FotoUrl = eNIcoPerc & rs("Foto1")
	
    xml = xml & "<item>"
    xml = xml & "<title><![CDATA[" & rs("Titolo"& Lang) & "]]></title>"
    xml = xml & "<description><![CDATA[" & descrizione & "]]></description>"
	xml = xml & "<pubDate>" & DataRFC(rs("DataInizio")) & "</pubDate>"
    xml = xml & "<link><![CDATA[http://www."& CDSN& "/easyPages/Page.asp?pageid=" & rs("PageID") & "]]></link>"
	xml = xml & "<guid><![CDATA[http://www."& CDSN& "/easyPages/Page.asp?pageid=" & rs("PageID") & "]]></guid>"
	xml = xml & "<category domain=""http://www."& CDSN& "/easyPages/Page.asp?pageid="& PageID &""">"& rs("CatNome"& Lang) &"</category>"
	If FotoURL<>"" Then
		xml = xml & "<enclosure url=""" & FotoUrl & """ length="""& FileSize&""" type=""image/jpeg"" />"
	End If
  	xml = xml & "</item>"
    rs.movenext
  Loop
End if

xml = xml & "</channel></rss>"

' Impostazione che setta il tipo di file in output su XML
response.ContentType = "text/xml"
response.write xml

'Libero Risorse
rs.close
set rs = nothing
%>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->