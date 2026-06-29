<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
ModuloID = 2
TitoloPagina = CDSN & "- " & EtiStore
 
Dim xml
Dim SQL, rs
Dim SelectSQL, cong
Dim conta
Dim Descrizione
Dim RssLogo, RssLogoW, RssLogoH
Dim ProgressiveJpeg
Dim copyright
Dim SchedaID, LinkScheda, SchNome
Dim LinkCategoria
Dim TestoXml

RssLogo = "/Pagine/sfondi/" & HeaderLogoMail
FileParam Server.MapPath(RssLogo), 0
RssLogoW = FotoW
RssLogoH = FotoH
RssLogo = "https://www."& CDSN & RssLogo
copyright = st_ragsoc
TestoXml = ""

'*** Filtro base
SelectSQL = "  WHERE Schvisibile=" & strTrue
SelectSQL = SelectSQL & " AND SchFeedRSS=" & strTrue
cong = " AND "

'**** Selezione per Check FeedRss
SelectSQL = SelectSQL & cong & " SchFeedRss=" & strTrue

'**** Selezione per Check Home
'SelectSQL = SelectSQL & cong & " home=True" 

'**** Selezione per data
'SelectSQL = SelectSQL  & cong & " (SchDataInizio>='"& FixDateTime(Date())  & "' OR SchDataFine>'" & FixDateTime(Date())  &"')"
'SelectSQL = SelectSQL  & cong & " (SchDataInizio>=Date() OR SchDataFine>Date())"
'cong = " AND "

Set rs = Server.CreateObject("ADODB.RecordSet")
'***Conteggio schede
SQL = "SELECT COUNT(CatSchede.SchedaID) as conta "
SQL = SQL & " FROM (((Varianti RIGHT JOIN CatSchede ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID) LEFT JOIN SottoCategoria ON Categoria.CategoriaID = SottoCategoria.CategoriaID"
SQL = SQL & SelectSQL
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
conta = clng(rs("conta"))
rs.close

If conta>0 Then
	SQL = "SELECT CatSchede.SchedaID, Categoria.Categoria"&ExtDB&", SottoCategoria.Subcat"&ExtDB&", Settore.Settore"&ExtDB&", SchCod, SchFotoM, SchDescr"& LangArea &", SchNome" & LangArea & ", SchDataInizio, SchDataIns, Categoria.CatNome" & LangArea & ", SchKeywords"& LangArea &", CatSchede.VariantiID, Settore.SettoreNome" & LangArea & ", SottoCategoria.SubCatNome"& LangArea
	SQL = SQL & " FROM (((Varianti RIGHT JOIN CatSchede ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID) LEFT JOIN SottoCategoria ON Categoria.CategoriaID = SottoCategoria.CategoriaID"
	SQL = SQL & SelectSQL
	SQL = SQL & " ORDER BY Categoria.Categoria"&ExtDB&", SchDataMod DESC"
	'Response.Write(SQL)
	'Response.End
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	Do while not rs.eof
		SchedaID = rs("SchedaID")
		descrizione = rs("SchDescr"& LangArea)
		SchNome = rs("SchNome"& LangArea)
		descrizione = FncDescrBreve(descrizione, 100)
		FotoURL = rs("SchFotom")
		BoxData = rs("SchDataInizio")
		If BoxData= "" OR IsNull(BoxData) Then BoxData = rs("SchDataIns")
		If BoxData= "" OR IsNull(BoxData) Then BoxData = Now()
		If FotoURL<>"" Then 
			FotoURL = BoxIcoPerc & FotoURL
			FileParam Server.MapPath(FotoUrl), 0
			FotoURL = "https://www."& CDSN & FotoURL
		End If
		
		If rs("Subcat"&ExtDB)<>0 Then CategoriaCOD = rs("Subcat"& ExtDB)
		If rs("Subcat"&ExtDB)=0 Then CategoriaCOD = rs("Categoria"& ExtDB)
		If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = rs("Settore"&ExtDB)
		
		SettoreNome = rs("SettoreNome"&LangArea)
		CategoriaNome = rs("CatNome"&LangArea)
		NomeCategoriaFull = SettoreNome
		If SettoreNome<>CategoriaNome Then NomeCategoriaFull = NomeCategoriaFull & "-" & CategoriaNome
		If rs("SubCatNome"& LangArea)<>"" AND IsNUll("SubCatNome"& LangArea)=False Then NomeCategoriaFull = NomeCategoriaFull & "-" & rs("SubCatNome"& LangArea)
		
		If ModURLRewrite = True Then
			LinkScheda = CreaLinkStore( NomeCategoriaFull, CategoriaCOD, 1, SchNome, SchedaID, lang ) 
			LinkCategoria = "/catalogo/" & CleanString(NomeCategoriaFull) & "/" & CategoriaCOD & "-1/index.html"
		Else
			LinkScheda = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaID 
			LinkCategoria = "/easyStore/index.asp?CategoriaCOD=" & CategoriaCOD
		End If 'ModURLRewrite
		
		TestoXml = TestoXml & "<item>"
		TestoXml = TestoXml & "<title><![CDATA[" & SchNome & "]]></title>"
		If descrizione<>"" AND IsNUll(descrizione)=False Then 
			TestoXml = TestoXml & "<description><![CDATA[" & descrizione & "]]></description>"
		End If
		TestoXml = TestoXml & "<pubDate>" & DataRFC(BoxData) & "</pubDate>"
		TestoXml = TestoXml & "<link><![CDATA[https://www."& CDSN & LinkScheda & "]]></link>"
		TestoXml = TestoXml & "<guid><![CDATA[https://www."& CDSN & LinkScheda & "]]></guid>"
		TestoXml = TestoXml & "<category domain=""https://www."& CDSN & LinkCategoria &"""><![CDATA["& NomeCategoriaFull &"]]></category>"
		If FotoURL<>"" Then
			TestoXml = TestoXml & "<enclosure url=""" & FotoUrl & """ length="""& FileSize &""" type=""image/jpeg"" />"
		End If
		TestoXml = TestoXml & "</item>"
		rs.movenext
	Loop
	rs.close
End If
set rs = nothing
ConnectionChiudi()

'*** generazione output
xml = "<?xml version=""1.0"" encoding=""UTF-8""?>"
xml = xml & "<rss version=""2.0"" xmlns:atom=""http://www.w3.org/2005/Atom"">"
xml = xml & "<channel>"
xml = xml & "<title><![CDATA["& TitoloPagina &"]]></title>   "
xml = xml & "<description><![CDATA[" & defaultDescription &"]]></description>" 
xml = xml & "<link>https://www."& CDSN & "</link>"
xml = xml & "<language>"& l(Lang) &"</language>"
xml = xml & "<image>" & _
	"<url>"& RssLogo &"</url>" & _
	"<width>"& RssLogoW &"</width> "& _
	"<height>"& RssLogoH &"</height> "& _
	"<title><![CDATA["& TitoloPagina &"]]></title> "& _
	"<link>https://www."& CDSN & "</link>" & _
	"</image>"
If copyright<>"" Then
	xml = xml & "<copyright><![CDATA["& copyright &"]]></copyright>"
End If
xml = xml & "<atom:link href=""http://www."&CDSN&"/easyStore/FeedRSS.asp"" rel=""self"" type=""application/rss+xml"" />"
xml = xml & TestoXml
xml = xml & "</channel></rss>"
response.ContentType = "text/xml"
response.write xml
%>
