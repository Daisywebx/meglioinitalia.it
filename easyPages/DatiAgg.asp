<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
ModuloID = 1
bcLiv2 = EtiPageDetails

Dim AnagraficaID
Dim PageCodOLD,CategoriaCODold
Dim Anteprima, NewsCorrelate, SchedeCorrelate
Dim StileSub
Dim arrSchCorrelate, arrNewsCorrelate
Dim Titolo
Dim datainizio, datafine, datapub
DIm datapubblicazione
Dim riservato, riservatoTipo
Dim txt(3), num(3), bool(3), Url(3)
Dim GestoreMod, GestoreCanc, PaginaWebmaster
Dim NascondiMenuSx, NascondiMenuDx, NascondiFooter, NascondiHeader, NascondiTitolo, NascondiTopSlider
Dim AnteprimaStile, AnteprimaIco, LinkAlternativo
Dim BarraCondivisione, NascondiCommenti, GalleryPosiz
Dim PageTipo
Dim FileNome, FilePos
Dim MenuPos, MenuLiv, MenuList
Dim ContaSub, MenuParent, MenuParent2
Dim menuParentOrig, menuParent2Orig
Dim AlzaLiv1, CambiaMenuPos
Dim Cod1new, Cod2new
Dim bolAggiornaCod
Dim evid1
Dim list1, list2, list3
Dim SQL, rs
Dim SQLtmp, RStmp
Dim cong
Dim i
Dim test

ReDim NewsCorrelate(LangMax)
Redim Anteprima(LangMax)

test = 0
errore = 0
CambiaMenuPos = False
bolAggiornaCod = False
alzaliv1 = False
backpage = "/easyPages/DatiMod.asp"
azione = "verifica"

PageID = FixNumInt(Request.Form("PageID"),0)
CategoriaID = Request.Form("CategoriaID")
CategoriaCOD = Request.Form("CategoriaCOD")
CategoriaCODold = Request.Form("CategoriaCODold")
MenuPos = FixNumInt(Request("MenuPos"),1)
PageCodOLD = Trim(Request.Form("PageCod"))
Cod1new = Trim(Request.Form("Cod1new"))
Cod2new = Trim(Request.Form("Cod2new"))
MenuParent = FixNumInt(Request.Form("MenuParent"),0)
MenuParent2 = FixNumInt(Request.Form("MenuParent2"),0)
menuParentOrig = MenuParent
menuParent2Orig = MenuParent2
If TipoUtente>=Redazione Then
	AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)
End If
VariantiID = FixNumInt(Request.Form("VariantiID"),0)
Titolo = FixTesto(Request("Titolo"))
For i=1 to LangMax
	If Eval("lang"&i)=True Then
		Anteprima(i) = FixTesto(Request("anteprima"&i))
		NewsCorrelate(i) = replace(FixTesto(Request("NewsCorrelate"& i)),",","|")
		If len(Anteprima(i))>0 Then 
			If Anteprima(i)<>"" Then Anteprima(i) = replace(Anteprima(i),vbcrlf,"§", 1, -1, 0)
			Anteprima(i) = FncDescrBreve(Anteprima(i),50)
			Anteprima(i) = Left(Trim(Anteprima(i)), 500)
		End If
		Anteprima(i) = replace(Anteprima(i),"§","<br>", 1, -1, 0)
		'Anteprima(i) = replace(Anteprima(i),vbcrlf,, 1, -1, 0)
		'Anteprima(i) = replace(Anteprima(i),"<br>","§", 1, -1, 0)
		If len(NewsCorrelate(i))>0 Then 
			NewsCorrelate(i) = left(fixtesto(NewsCorrelate(i)), 150)
		Else
			NewsCorrelate(i) = ""
		End If
	End If
Next

For i = 1 to 3
	txt(i) = FixTestoEditor(Request("txt"&i))
	num(i) = FixNumInt(Request("num"&i),0)
	bool(i) = Request("bool"&i)
	Url(i) = Trim(Request("Url"&i))
Next
AnteprimaIco = Fixtesto(Request("AnteprimaIco"))
StileSub = Fixtesto(Request("StileSub"))
DataInizio = Request("DataInizio")
DataFine = Request("DataFine")
DataPub = Request("DataPub")
AnteprimaStile = Fixtesto(Request("AnteprimaStile"))
LinkAlternativo = Trim(Fixtesto(Request("LinkAlternativo")))
riservato = FixNumInt(Request("riservato"),0)
riservatoTipo = FixNumInt(Request("riservatoTipo"),0)	
'*** inclusioni
SchedeCorrelate = Fixtesto(Request("SchedeCorrelate"))
If IsNull(SchedeCorrelate) OR IsEmpty(SchedeCorrelate) Then SchedeCorrelate = ""
PageBannerID = FixNumInt(Request("PageBannerID"),0)
FileNome = Request("FileNome")
FilePos = Request("FilePos")
'***Layout
PageTipo = FixNumInt(Request("PageTipo"),2)
NascondiMenuSx = FixNumInt(Request("NascondiMenuSx"),0)
NascondiMenuDx = FixNumInt(Request("NascondiMenuDx"),0)
NascondiTopSlider = FixNumInt(Request("NascondiTopSlider"),0)
NascondiHeader = FixNumInt(Request("NascondiHeader"),0)
NascondiTitolo = FixNumInt(Request("NascondiTitolo"),0)
NascondiFooter = FixNumInt(Request("NascondiFooter"),0)
NascondiCommenti = FixNumInt(Request("NascondiCommenti"),0)
GalleryPosiz = FixNumInt(Request("GalleryPosiz"),1)
BarraCondivisione = FixNumInt(Request("BarraCondivisione"),1)
GestoreMod = FixNumInt(Request("GestoreMod"),1)
GestoreCanc = FixNumInt(Request("GestoreCanc"),1)
PaginaWebmaster = FixNumInt(Request("PaginaWebmaster"),0)
If DataInizio="" OR IsNull(DataInizio) Then DataInizio = Date()
If DataFine="" OR IsNull(DataFine) Then DataFine = Null
If DataPub="" OR IsNull(DataPub) Then DataPub = Null

'*** Pulizia/integrazione dati
titolo = FixTesto(Left(titolo,100))
titolo = replace(titolo,"""","&#8221;")	'sostituisci le vigolette
If CategoriaCOD="" OR Isnull(CategoriaCOD) Then CategoriaCOD = CategoriaCODNavPred
If PageCodOLD="" OR Isnull(PageCodOLD) Then PageCodOLD = "000"
If riservato = strTrue Then
	If riservatoTipo=0 OR IsNull(riservatoTipo) OR riservatoTipo="" Then riservatoTipo = eNUtenteRis
Else
	riservato = bolFalse
	riservatoTipo = 0
End If


'*** Pagina Modulare: nascondo i menu laterali
If PageTipo=4 Then
  NascondiMenuSx = 1
  NascondiMenuDx = 1
End If

If PageID = pagNewsHome Then 
	ModuloID = 1
	CategoriaID = CategoriaIDNavPred
	CategoriaCOD = CategoriaCODNavPred
	GestoreCanc = 0
	DataFine = Null
	PaginaWebmaster = 1
	PageCod = MenuPos & "01000000" 
	MenuList = 1
	MenuLiv = 1
	MenuParent = 0
	MenuParent2 = 0
End If

TitoloPagina = "<em>"& EtiEditor &"</em>: " & Titolo
pageMetaTitle = CDSN & " "& etiPDC&": " & Titolo
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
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
'***Verifica dati
If OpzNewsCorrelate=True AND OpzNewsCorrelateKeywords=False Then
	arrNewsCorrelate = split(NewsCorrelate(LangPred),"|",-1,1)
	NewsCorrelate(LangPred) = ""
	For i=0 to UBOUND(arrNewsCorrelate)
		'If i>20 Then Exit For
		If Not IsNull(arrNewsCorrelate(i)) AND arrNewsCorrelate(i)<>"" Then
		  If Not IsNumeric(arrNewsCorrelate(i)) Then
			  errorform "Nelle pagine correlate sono stati inseriti caratteri non idonei.<br />Sono accettati soltanto numeri che indicano PageID e il carattere di separazione indicato.", backpage
			  Exit For
		  Else
			  NewsCorrelate(LangPred) = NewsCorrelate(LangPred) & Trim(arrNewsCorrelate(i))& "|"
		  End If
		End If
	Next
Else
	For i=1 to LangMax
	  If Eval("lang"&i)=True Then
		  NewsCorrelate(i) = Replace(NewsCorrelate(i)," |", "|")
		  NewsCorrelate(i) = Replace(NewsCorrelate(i),"||", "|")
		  If right(NewsCorrelate(i),1)="|" Then NewsCorrelate(i) = Left(NewsCorrelate(i),len(NewsCorrelate(i))-1)
	  End If
	Next
End If

If OpzSchedeCorrelatexNews=True AND SchedeCorrelate<>"" Then 
	SchedeCorrelate = replace(SchedeCorrelate,",","|")
	SchedeCorrelate = replace(SchedeCorrelate,";","|")
	arrSchCorrelate = split(SchedeCorrelate,"|",-1,1)
	SchedeCorrelate = ""
	For i=0 to UBOUND(arrSchCorrelate)
	  If i>10 Then Exit For
	  If IsNumeric(arrSchCorrelate(i)) Then
		  SchedeCorrelate = SchedeCorrelate & Trim(arrSchCorrelate(i))& "|"
	  End If
	Next
End If
If LinkAlternativo = "" OR IsNull(LinkAlternativo) OR IsEmpty(LinkAlternativo) Then 
	LinkAlternativo = ""
Else
	LinkAlternativo = left(LinkAlternativo,200)
	PageTipo = "3"		'pagina non editabile
End If
If BarraCondivisione="" Then BarraCondivisione = "0"
If PaginaWebmaster=strTrue Then	'pagine istituzionali
	AnagraficaID = 1
Else
	If AnagraficaID=1 Then AnagraficaID=2	 'attribuisce di default al gestore
End If
If PageTipo="" OR IsNull(PageTipo) Then PageTipo="2"
'*** Costruzione PageCod della pagina 
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'****TEMP
If Cod2new<>"" Then
	SQL = "SELECT PageID FROM Pages WHERE PageCOD='"& Cod2new &"000'"
	Response.Write(SQL)
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  	If NOT rs.EOF Then
		MenuParent2 = rs("PageID")
	End If
	rs.close
End If
If ModuloID>1 Then		'Pagine di supporto a moduli diversi dalle Pages
	MenuPos = "0"
	PageCod = "000"
	MenuList = 0
	'*** Pagina Liv 1
	If Cod1new="" AND Cod2new="" Then
		MenuLiv = 1
		MenuParent = 0		'annullo precedenti posizioni
		MenuParent2 = 0		'annullo precedenti posizioni
		ContaSub = 0
	End If
'	'**** ATTENZIONE!! Manca tutto il processo di subordinazione !!!!!
'	If MenuParent>0 AND MenuParent2=0 Then MenuLiv = 2
'	If MenuParent2>0 Then MenuLiv = 3
'	ContaSub = FncContaSubID(PageID)
Else			'Pagine Navigazione (CategoriaCODNavPred)
  LeggiCod(PageCodOLD) 				' serve per avere il liv, cod1, cod2, cod3
  If cstr(MenuPos)<>left(PageCodOLD,1) OR CategoriaCODold<>CategoriaCOD Then 
	  CambiaMenuPos = True
  End If
  If liv>1 AND cod1new="" AND cod2new="" Then alzaliv1 = True
  If Cod1new<>"" AND Cod2new<>"" AND left(Cod2new,3)<>Cod1new Then
	  errorform "C'è un errore nella scelta di livello della pagina", backpage
  End If	
  If cod1<>Cod1new OR (cod2<>right(Cod2new,3)) Then bolAggiornaCod = True
  
  If Liv=1 AND Cod1new = "" Then bolAggiornaCod = False
  If cod1=Cod1new AND Liv=2 AND Cod2new = "" Then bolAggiornaCod = False
  If CambiaMenuPos=True OR AlzaLiv1=True Then bolAggiornaCod = True
  If test=1 Then	
	Response.Write("Riepilogo impostazioni attuali-DatiAgg 291")
	Response.Write(CategoriaCOD & " CategoriaCOD <br />")
	Response.Write(MenuPos & " MenuPos destinazione<br />") 
	Response.Write(MenuParent & " MenuParent<br />")
	Response.Write(MenuParent2 & " MenuParent 2<br />") 
	Response.Write(CambiaMenuPos & " CambiaMenuPos<br />")
	Response.Write(Liv & " //liv<br />")
	Response.Write(AlzaLiv1& " AlzaLiv1<br />")
	Response.Write(bolAggiornaCod& " //bolAggiornaCod<br />")
	Response.Write(Cod1 & " ---> " & Cod1new & " - Cod1new<br />")
	Response.Write(Cod2 & " ---> " & Cod2new & " - Cod2new<br />")
	Response.write PageCodOLD & " PageCodOLD*******<br />"
	Response.Write( menuParentOrig & " menuParentOrig<br>" )
	Response.Write( menuParent2Orig & " menuParent2Orig<br>" )
	Response.Write( "***** 291" )
	'Response.End
  End If

  If errore=0 AND PageID<>pagNewsHome Then
	  '*** Modifico PageCod
	  If CategoriaCODold<>CategoriaCOD OR bolAggiornaCod = True Then %>
	  <!--#include virtual="/easyPages/pagecod/PagecodAgg_inc.asp"-->
	  <%
		  LeggiCod(PageCod) 
	  Else 
		  PageCod = PageCodOLD
	  End If
	  '*** Integrazione dati posizionamento etc.
	  ContaSub = FncContaSubID(PageID)
	  MenuLiv = liv	
	  
	  If len(PageCod)=9 Then 
		SELECT CASE MenuLiv
			Case 1
			MenuList = cint(MID(PageCod,2,2))
			MenuParent = 0
			MenuParent2 = 0
			Case 2
			MenuList = cint(MID(PageCod,4,3))
			MenuParent2 = 0
			Case 3
			MenuList = cint(MID(PageCod,7,3))
		END SELECT
	  Else	'len(PageCod)<9
		MenuList = 0
		MenuParent = 0
		MenuParent2 = 0
	  End If	'len(PageCod)
  End If	'errore=0
End If

If test=1 Then 
	Response.Write(MenuList & " MenuList <br />")
	Response.Write(MenuParent & "//" & MenuParent2 &" MenuParent <br />")
	Response.Write(ContaSub & " ContaSub<br />")
	Response.Write("TEST ATTIVO - stop riga 334 DatiAgg.asp")
	Response.End
End If

If errore=0 Then
	SQL = "UPDATE Pages SET DataMod=Now()" &_ 
	", AnagraficaID="& AnagraficaID &_
	", CategoriaID=" & CategoriaID &_
	", PageCod='" & PageCod& "'" &_
	", Menupos='" & MenuPos& "'" &_
	", MenuLiv=" & MenuLiv&_
	", MenuList=" & MenuList&_
	", MenuParent=" & MenuParent&_
	", MenuParent2=" & MenuParent2&_
	", ContaSub=" & FixNumInt(ContaSub,0) &_
	", PageTipo=" & PageTipo&_
	", VariantiID=" & VariantiID&_
	", Anteprima_it='" & Anteprima(1)& "'" &_
	", NewsCorrelate_it='" & NewsCorrelate(1)& "'" &_
	", SchedeCorrelate='" & SchedeCorrelate & "'" &_
	", AnteprimaStile='" &left(AnteprimaStile,50)& "'" &_
	", AnteprimaIco='" &left(AnteprimaIco,100)& "'" &_
	", StileSub='" &left(StileSub,50)& "'" &_
	", LinkAlternativo='" & LinkAlternativo& "'" &_
	", DataInizio='" & FixDateTime(DataInizio) & "'" &_
	", GestoreMod='"& GestoreMod &"'" &_
	", GestoreCanc='"& GestoreCanc &"'" &_
	", PaginaWebmaster='"& PaginaWebmaster &"'" &_
	", NascondiTopSlider='"& NascondiTopSlider &"'" &_
	", NascondiHeader='"& NascondiHeader &"'" &_
	", NascondiTitolo='"& NascondiTitolo &"'" &_	
	", NascondiMenuSx='"& NascondiMenuSx &"'" &_
	", NascondiMenuDx='"& NascondiMenuDx &"'" &_
	", NascondiFooter='"& NascondiFooter &"'" &_
	", NascondiCommenti='"& NascondiCommenti &"'" &_
	", BarraCondivisione='"& BarraCondivisione &"'" &_
	", PageBannerID="& FixNumInt(PageBannerID,0) &_
	", GalleryPosiz="& FixNumInt(GalleryPosiz,0 )
	If IsNull(DataFine) Then 
		SQL = SQL & ", DataFine=Null" 
	Else
		SQL = SQL & ", DataFine='" & FixDateTime(DataFine) & "'" 
	End If
	If IsNull(DataPub) Then 
		SQL = SQL & ", DataPubblicazione=Null" 
	Else
		SQL = SQL & ", DataPubblicazione='" & FixDateTime(DataPub) & "'" 
	End If
	For i=1 to 3
	  SQL = SQL & ", txt"& i &"='"& txt(i) &"'"
	  SQL = SQL & ", Url"& i &"='"& Url(i) &"'"
	  SQL = SQL & ", num"& i &"="& num(i) 
	  SQL = SQL & ", bool"& i &"='"& bool(i) &"'"		
	Next
	If TipoUtente=100 Then 
	  SQL = SQL & ", FileNome='"& FileNome &"'"
	  SQL = SQL & ", FilePos='"& FilePos &"'"
	End If '=100
	
	'*** Pagina Home
	If PageID = pagNewsHome Then SQL = SQL & ", Visibile='1', Riservato='0', RiservatoTipo=0"
	SQL = SQL & " WHERE Pages.PageID="& PageID	
	'*** permessi - da completare
	'", riservatoTipo=" & riservatoTipo&_
	'", riservato='" &riservato"'" &_
	'Response.Write(SQL)
	'Response.End
	Connection.Execute SQL
	
	If ModMultiLingua=True OR LangPred>1 Then
		SQL = "INSERT IGNORE INTO PagesLang (PageID) VALUES (" & PageID & ")"
		Connection.Execute SQL
	End If 
	
	SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID SET "
	cong = ""
	For i=1 to LangMax   
		If Eval("lang"&i) = True Then
			SQL = SQL & cong & " Anteprima"& suffix(i) & "='"& Anteprima(i) & "'"
			SQL = SQL & ", NewsCorrelate"& suffix(i)& "='"& NewsCorrelate(i) & "'"
			cong = ", "
			'If Request("Lang" & i)="False" Then
				'rs("Lang" & i) = False
			'Else
				'rs("Lang" & i) = True
			'End If
		End If
	Next
	SQL = SQL & " WHERE Pages.PageID=" & PageID
'	Response.Write(sql)
'	Response.End
'	Response.End
	Connection.Execute SQL
End If		'errore=0
Set rs = Nothing 

'**** Conteggio subordinate (DEVE SEGUIRE l'aggiornamento di pagina)
'Pagina di origine
If menuParentOrig>0 Then
	SQL = "UPDATE Pages SET ContaSub=" &  FncContaSubID(menuParentOrig) & " WHERE PageID="& menuParentOrig
	If test=0 Then 
		Connection.Execute SQL
	Else
		Response.Write(SQL & " - 251<br /><br />")
	End If
End If
If menuParent2Orig>0 Then
	SQL = "UPDATE Pages SET ContaSub=" &  FncContaSubID(menuParent2Orig) & " WHERE PageID="& menuParent2Orig
	If test=0 Then 
		Connection.Execute SQL
	Else
		Response.Write(SQL & " - 259<br /><br />")
	End If
End If
'Pagina di destinazione
If menuParent>0 AND menuParent<>menuParentOrig Then
	SQL = "UPDATE Pages SET ContaSub=" &  FncContaSubID(menuParent) & " WHERE PageID="& menuParent
	If test=0 Then 
		Connection.Execute SQL
	Else
		Response.Write(SQL & " - 268<br /><br />")
	End If
End If
If menuParent2>0 AND menuParent2<>menuParent2Orig Then
	SQL = "UPDATE Pages SET ContaSub=" &  FncContaSubID(menuParent2) & " WHERE PageID="& menuParent2
	If test=0 Then 
		Connection.Execute SQL
	Else
		Response.Write(SQL & " - 276<br /><br />")
	End If
End If
'*** fine conteggio


ConnectionChiudi()

'*** ATTENZIONE!!CodRicrea.asp in questa posizione  genera errore nelle attribuzioni del conteggio pagina, probabilmente perchè usa un PageCod sbagliato (nello spostamento di pagine)
'*** da provare con i parametri (usare Response.Redirect e non Server.Execute)
'If ModuloID=1 AND errore=0 Then Response.Redirect "/easyPages/pagecod/CodRicrea.asp?CategoriaCOD=" & CategoriaCOD & "&vedicod=" & left(PageCod,3)

If errore = 0 AND test=0 Then
	'Response.Redirect "PagesElenco.asp?"& Request("Paramback")
	Response.Cookies("Pages")("CategoriaCOD") = CategoriaCOD
	Response.Cookies("Pages")("MenuPos") = MenuPos
	Response.Redirect "/easyPages/DatiMod.asp?pageid=" & PageID &"&save=1&"& Request("Paramback")
'	Response.Write"<br />MenuPos: " & MenuPos & "<br />"
'	Response.Write"<br />MenuList: " & MenuList & "<br />"
'	Response.Write"<br />ContaSub: " & ContaSub & "<br />"
'	Response.Write "<br />PageCod: " & PageCod & "<br />"
'	Response.Write "<br />PageCodOLD: " & PageCodOLD
End If
%>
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
