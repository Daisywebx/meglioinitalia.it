<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
If TipoUtente<redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = FixNumInt(Request("ModuloID"),1)
TitoloPagina = "Inserisci/Modifica Testo"

Dim AnagraficaID, PortaleID
Dim CategoriaIDold
Dim MenuPos
Dim titolo, menutit, testo, testolat, anteprima
DIm bozza, DataPub
Dim sottotitolo, occhiello
Dim txt(3), Url(3), Num(3)
Dim PageVisibilita, PageVisibilitaLang
Dim SQL, rs, cong
Dim nomeperc, fs, textfile
Dim newfile, bakfile
Dim newlang
Dim item, form, value
Dim totpag
Dim GestoreCanc, GestoreMod
Dim NomeTbl, NomeCampo
Dim list1
Dim conta, ContaSub
Dim i, y
Dim ParamBack
Dim PagXSettoreNewsVedi

Redim PageVisibilitaLang(LangMax)

backpage = "editor.asp"
errore = 0

PageID = FixNumInt(Request("PageID"),1)
AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)
PortaleID = FixNumInt(Request("PortaleID"),0)
CategoriaIDold = FixNumInt(Request("CategoriaID"),0)	'per le modifiche di categoria
CategoriaCOD = Request("CategoriaCOD")
SubcatCOD = Request("SubcatCod")
ActiveLang = Request("ActiveLang")
newlang = FixNumInt(Request("newlang"),0)
testo =  FixTestoEditor(Request("testo"))
testolat =  FixTestoEditor(Request("testolat"))
titolo = Fixtesto(Request("titolo"))
MenuTit = Fixtesto(Request("MenuTit"))
sottotitolo = Fixtesto(Request("sottotitolo"))
occhiello = Fixtesto(Request("occhiello"))
PageLayout = FixNumInt(Request("PageLayout"),0)
ParamBack = Request("ParamBack")
PagXSettoreNewsVedi = Request("PagXSettoreNewsVedi")
DataPub = Request("DataPub")
PageVisibilita = FixNumInt(Request("visibile"),1)
bozza = FixNumInt(Request("bozza"), 0)
For i = 1 to 3
	txt(i) = Fixtesto(Request("txt" & i))
	Url(i) = Fixtesto(Request("Url" & i))
	Num(i) = FixNumInt(Request("Num" & i),0)
Next


' Response.Write( Num(1) ) & "<br>"
' Response.Write( Request("Num1") ) & "<br>"
' Response.Write( FixNumInt(Request("Num1" & i),0) ) & "<br>"

For y = 1 to LangMax
  If eval("lang"& y)= True Then
	  PageVisibilitaLang(y) = FixNumInt(Request("lang" & suffix(y)),0)
  End If
Next
	
If PageID = 0 Then
	azione = "inserisci"
Else
	azione = "modifica"
End If

If ActiveLang="" OR IsNull(ActiveLang) OR (azione="inserisci" AND ActiveLang<>LangPred ) Then
	'*** ATTENZIONE!!! l'azione inserisci DEVE essere fatta nella lingua predefinita del sito
	ActiveLang = LangPred
End If
LangArea = suffix(ActiveLang)

If ActiveLang=6 OR ActiveLang=7 Then
	LatinAlfa = False  		'alfabeto non occidentale
Else
	LatinAlfa = True  		'alfabeto occidentale
End If

If CategoriaCOD="" Or IsNull(CategoriaCOD) OR CategoriaCOD="0" Then CategoriaCOD=CategoriaCODNavPred 'Navigazione sito
Response.Cookies("Pages")("CategoriaCOD") = CategoriaCOD
If SubcatCOD="" OR IsNull(SubcatCOD) Then SubcatCOD = "0"
'*** Aggiorno la Categoria (serve per non causare "conflitti" quando si cambia la categoria)
ParamBack = ParamPagina(ParamBack, "CategoriaCOD")
ParamBack = ParamBack & "&CategoriaCOD=" & CategoriaCOD

If cstr(PageID)=cstr(pagNewsHome) Then
	CategoriaID = CategoriaIDNavPred
	CategoriaCOD = CategoriaCODNavPred
End if

'***Errore testi (da importazione o da Word)
If testo<>"" Then
	testo = replace(testo,"alt=""src=/","src=""/")
	testo = replace(testo,"<i>","")
	testo = replace(testo,"</i>","")
	testo = replace(testo,"<p>&nbsp;</p><p>&nbsp;</p><p>&nbsp;</p>","")
	testo = replace(testo,"<span></span>","")
	testo = replace(testo,"&nbsp;&nbsp;","")
	testo = replace(testo,"<p>&nbsp;</p><p>&nbsp;</p>","")	
End If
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
<%
If titolo = "" Then
	azione = "verifica"
	errorform "Hai dimenticato di inserire il titolo", backpage
	'titolo = "senza titolo"
Else
	titolo = Left(FixTesto(titolo),100)
	If menutit="" Then
	  If len(titolo)>50 Then
		  menutit = left(titolo,47) & "..."
	  Else
		  menutit = titolo
	  End If
	Else
		menutit = left(menutit,50) 
	End If
End If

If len(sottotitolo)>0 Then 
	sottotitolo = replace(sottotitolo,vbcrlf,"§", 1, -1, 0)
	sottotitolo = FncDescrBreve(sottotitolo,50)
	sottotitolo = Left(Trim(sottotitolo), 250)
	sottotitolo = replace(sottotitolo,"§","<br>", 1, -1, 0)
Else
	sottotitolo = ""
End If


If len(occhiello)>0 Then 
	occhiello = replace(occhiello,vbcrlf,"§", 1, -1, 0)
	occhiello = FncDescrBreve(occhiello,50)
	occhiello = Left(Trim(occhiello), 250)
	occhiello = replace(occhiello,"§","<br>", 1, -1, 0)
Else
	occhiello = ""
End If


If (Anteprima="" OR IsNull(Anteprima)) Then
	'anteprima = sottotitolo
	If anteprima="" Then anteprima = FncDescrBreve(Testo,50)
	anteprima = Left(Trim(anteprima), 250)
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'*** Seleziono categoriaID
If SubcatCOD="0" Then
  SQL = "SELECT CategoriaID FROM Categoria WHERE CategoriaCOD='" & CategoriaCOD&"'"
  rs.Open SQL, Connection
  If Not rs.EOF Then
	  CategoriaID = rs("CategoriaID")
	  SubcatID = 0
  End If
  rs.Close
Else
  SQL = "SELECT CategoriaID, SubcatID FROM Sottocategoria WHERE SubcatCod='" & SubcatCOD&"'"
  rs.Open SQL, Connection
  If Not rs.EOF Then
	  CategoriaID = rs("CategoriaID")
	  SubcatID = rs("SubcatID")
  End If
  rs.Close
End If
'*** Definisci PageCod
If CategoriaCOD<>CategoriaCODNavPred Then
  If cstr(PagXSettoreNewsVedi)="1" OR ModuloID>1 Then	
	  MenuPos = "z"	''quando creo una "Pages per settore" nel moduloID=1 (se metto 0 compare nei menu di categoria)
  Else
	  MenuPos = 0
  End if
Else
  If azione = "inserisci" AND (MenuPos="" OR IsNull(MenuPos)) Then 
	MenuPos = Request.Cookies("Pages")("MenuPos")
	If (MenuPos="" OR IsNull(MenuPos)) Then MenuPos = 3
  End If 
End If

'*** Verifica limite Pages
If azione="inserisci" AND TipoUtente<100 AND NewsMaxPage<1000 Then
	SQL = "SELECT COUNT(PageID) AS totale FROM Pages"
	SQL = SQL & " WHERE PageTipo<3 " 'non conto le Pages "contenitore"
	SQL = SQL & " AND PageTipo>0" 'istituzionali
	rs.Open SQL, Connection
	If Not rs.EOF Then
		totpag = cdbl(rs("totale"))
	ENd If
	rs.close
	If totpag > NewsMaxPage Then
		errorform "Hai raggiunto il numero massimo di pagine che puoi creare", backpage
	End If
End If


If ModuloID=1 Then
	If azione="inserisci" Then
		'*** MenuList
		If CategoriaCOD<>CategoriaCODNavPred Then
			SQL = "SELECT COUNT(PageID) AS totale FROM Pages WHERE CategoriaID=" & CategoriaID  & " AND MenuPos='" & MenuPos & "' AND MenuLiv=1"
			rs.Open SQL, Connection
			If Not rs.EOF Then
				list1 = cdbl(rs("totale")) + 1
			End If
			rs.close
		Else
			SQL = "SELECT PageCod FROM Pages" 
			SQL = SQL & " WHERE MenuPos='" & MenuPos & "'"
			'*** Seleziono solo primo livello
			SQL = SQL & " AND Right(PageCod, 6)='000000'"
			SQL = SQL & " ORDER BY PageCod DESC LIMIT 1"
			rs.Open SQL, Connection
			If Not RS.EOF Then 'ci sono gi pagine presenti
				list1 = cint(MID(rs("PageCod"),2,2)) + 1
			Else 		'''prima pagina creata
				list1 = 1
			End If
			rs.close
		End If
		liv = 1
		cod1 = MenuPos & CampiFixed(list1, 2, "C") 
		PageCod = ScriviCod
		
  	Else
	  SQL = "SELECT PageID, AnagraficaID, GestoreMod, PageCod FROM Pages WHERE PageID=" & PageID
	  rs.Open SQL, Connection
	  If Not RS.EOF Then
		  PageCod = rs("PageCod")
		  Leggicod(PageCod)
		  GestoreMod = rs("GestoreMod")
		  rs.close
	  Else
		  errorform "Si è verificato un errore nel modificare la pagina", backpage
	  End If
  End If
Else
	PageCod = 0
End If	'ModuloID

If PageCod = "" Then
	errorform "Si è verificato un errore tecnico, per favore avvisa Aldersoft", backpage
End If

'*** autorizzazione alla modifica
If azione="modifica" AND (TipoUtente<100 AND (FixBoolean(GestoreMod)=False OR GestoreMod="0")) Then 
	If IDutente<>AnagraficaID AND Tipoutente<Redazione Then
		azione = "verifica"
		errorform "Siamo spiacenti, non sei autorizzato a modificare la pagina", backpage
	End If
End If 'autorizzazione alla modifica
'*** Aggiorna Pages
If errore=0 Then
	''''**********   nuovo  **********
	If azione="inserisci" Then 
		If list1="" OR IsNull(list1) Then list1 = 0
		SQL = "INSERT INTO Pages "
		SQL = SQL & " (CategoriaID, SubcatID, PageCod, AnagraficaID, PageTipo, MenuPos, MenuLiv, MenuList, DataInizio, datafine, DataIns, GestoreCanc, GestoreMod, visibile, riservato, Evid1_List, Evid2_List, ContaSub) "
		SQL = SQL & " VALUES ("
		SQL = SQL & CategoriaID & ", " &  SubcatID 
		SQL = SQL & ",'"& PageCod &"', "& AnagraficaID &", 2, '"& MenuPos &"', 1, "& list1 &",  Curdate() , Null,  Curdate() , '1', '1', '1', '0', 9999, 9999, 0) "
		''''PageTipo=2 : standard +  riepilogo
		'Response.Write(sql)
		'Response.End
		rs.Open SQL, connection

		If LangMax>1 OR LangPred<>1 Then
			'*** Definisci PageID
			SQL = "SELECT PageID FROM Pages ORDER BY PageID DESC LIMIT 1"
			rs.Open SQL, connection
			PageID = rs("PageID")
			rs.close	
		End If
	End If   'azione inserisci

	'*** Verifica se esiste Pagina in PagesLang
	If azione = "modifica" Then
	  SQL = "SELECT COUNT(PageID) as conta FROM PagesLang WHERE PageID=" & PageID
	  rs.Open SQL, connection
	  conta = cdbl(rs("conta"))
	  rs.close
	End If
	If (azione = "inserisci" OR conta=0) AND (LangMax>1 OR LangPred<>1) AND ActiveLang>1 Then
		SQL = "INSERT INTO PagesLang (PageID, MenuTit"& LangArea &", Lang"& LangArea &") VALUES (" & PageID & ",'"& MenuTit &"','1')"	
		rs.Open SQL, connection
		'Response.Write(SQL & "<br>")
	End If
	

	SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID SET DataMod=Now(), CategoriaID=" & CategoriaID
	If MenuPos<>"" Then  SQL = SQL & ", MenuPos='" & MenuPos & "'" 		'per cambi categoria
	SQL = SQL & ", titolo"& LangArea & "='" & titolo & "'"
	SQL = SQL & ", menutit"& LangArea & "='" & menutit & "'"
	SQL = SQL & ", testo"& LangArea & "='" & testo & "'"
	SQL = SQL & ", testolat"& LangArea & "='" & testolat & "'"
	SQL = SQL & ", URLRewrite"& LangArea & "='" & CreaSlug(titolo) & "'"
	SQL = SQL & ", SottoTitolo"& LangArea & "='" & SottoTitolo & "'"
	SQL = SQL & ", Occhiello"& LangArea & "='" & Occhiello & "'"
	SQL = SQL & ", PageLayout='" & PageLayout & "'"
	If DataPub<>"" AND Not IsNull(DataPub) Then 
		SQL = SQL & ", DataPubblicazione = '" & FixDateTime(DataPub) & "'"
	Else
		SQL = SQL & ", DataPubblicazione = Null"
	End If
	SQL = SQL & ", AnagraficaID = " & AnagraficaID
	If ModuloID=1 Then SQL = SQL & ", ContaSub=" & FncContaSubID(PageID)
'	SQL = SQL & ", PageGallery='" & PageGallery & "'"
	If cstr(PageID)=cstr(pagNewsHome) Then	'HOME PAGE
		SQL = SQL & ", ModuloID=1"
		SQL = SQL & ", SubcatID='0'"
		SQL = SQL & ", MenuLiv=1"
		SQL = SQL & ", Visibile='1'"
		SQL = SQL & ", Riservato='0'" 
		SQL = SQL & ", Bozza='0'" 
		SQL = SQL & ", GestoreCanc='0'" 
		SQL = SQL & ", GestoreMod='1'"
		SQL = SQL & ", evid2='0'" 
		SQL = SQL & ", MenuParent=0"
		SQL = SQL & ", MenuParent2=0"
'		rs("PageCod") = "100000000"
'		rs("MenuList") = 1
	Else
		SQL = SQL & ", Visibile='"& PageVisibilita &"'"
		SQL = SQL & ", bozza='"& bozza &"'"
		SQL = SQL & ", ModuloID=" & ModuloID
		SQL = SQL & ", SubcatID='" & SubcatID & "'"
		'If TipoUtente<UtenteMinNews Then	'visibilita
'			SQL = SQL & ", Visibile=" & strFalse
'		Else
'			SQL = SQL & ", Visibile=" & strTrue
'		End If
	End If
	For i= 1 to 3
		If Url(i)="" OR IsNUll(Url(i)) Then
			SQL = SQL & ", Url"& i&"=''"
		Else
			SQL = SQL & ", Url"& i&"='" & url(i) & "'"
		End If
		SQL = SQL & ", Num"& i&"=" & num(i) 
		SQL = SQL & ", txt"& i&"='" & txt(i) & "'"
	Next
	If AttivaIconeSocial=True Then  SQL = SQL & ", BarraCondivisione='1'"
	SQL = SQL & ", DataMod=Now()" 
	SQL = SQL & " WHERE Pages.PageID=" & PageID
	''*** autorizzazione alla modifica - Redazione
	If TipoUtente<UtenteMinNews Then
		SQL = SQL & " AND AnagraficaID=" & IDUtente
	End If
	'Response.Write(SQL & "***<br />")
	'Response.End
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	
	Set rs = Nothing
	'**** Attenzione!!! questi aggiornamenti sono separati per non sovrascrivere dati già esistenti
	SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID set MenuTit"& LangArea & "='"& MenuTit&"' WHERE Pages.PageID=" & PageID & " AND (MenuTit"& LangArea & "='' OR IsNull(MenuTit"& LangArea & "))"
	Connection.Execute SQL
	
	'SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID set anteprima"& LangArea & "='"& anteprima&"' WHERE Pages.PageID=" & PageID & " AND (anteprima"& LangArea & "='' OR IsNull(anteprima"& LangArea & "))"
	'Connection.Execute SQL
	
	
	If PageID<>pagNewsHome AND ModMultiLingua = True AND azione = "modifica" Then
	  cong = ""
	  SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID SET "
	  For y = 1 to LangMax
		If eval("lang"& y)= True Then
			SQL = SQL & cong & "Lang"& suffix(y)&"='" & PageVisibilitaLang(y) & "'"
			 cong = ","
		End If
	  Next
	  SQL = SQL & " WHERE Pages.PageID=" & PageID
	  'Response.Write(SQL)
	  Connection.Execute SQL
	End If
	
	'*** Aggiornamento settori/categorie...
	If ModuloID>1 OR (ModuloID=1 AND cstr(PagXSettoreNewsVedi)="1") Then 
		If len(CategoriaCOD)=3 Then
			NomeTbl = "Settore"
			NomeCampo = "Settore"
		Else
			If SubcatCOD<>"0" Then
			  NomeTbl = "SottoCategoria"
			  NomeCampo = "SubCat"
			Else
			  NomeTbl = "Categoria"
			  NomeCampo = "Cat"
			End If
		End If
		
		SQL = "UPDATE "& NomeTbl&" SET "& NomeCampo&"PageID="& PageID
		If Subcatcod<>"0" Then	''questo perchè abbiamo un SubCatID e non SottoCategoriaID
			SQL = SQL &" WHERE "& NomeCampo & "COD='" & SubcatCOD & "'"
		Else
			SQL = SQL &" WHERE "& NomeTbl &"COD='" & CategoriaCOD & "'"
		End If
		'Response.Write(SQL & "***<br />")
		'Response.End
		Connection.Execute SQL
	End If
	
	'*** cambio di categoria
	If CategoriaIDold<>CategoriaID AND CategoriaIDold<>0 AND PageID>0 Then
		SQL = "UPDATE pages SET MenuPos='0', MenuLiv=1, MenuParent=0, MenuParent2=0 WHERE PageID=" & PageID 
	Connection.Execute SQL
	
		SQL = "UPDATE Pages SET CategoriaID="& CategoriaID &", SubcatID="& SubcatID &", MenuPos='" & MenuPos &"' WHERE MenuParent="& PageID&" OR MenuParent2="& PageID 
		Connection.Execute SQL
		'ricrea pageCOD subordinate
	End If
	
	'***Aggiorna Menu (Pages collegate)
	If azione="modifica" Then
	  SQL = "UPDATE Menu SET Menulang"& suffix(ActiveLang) &"='" & MenuTit & "' WHERE MenuPageID="& PageID
	  Connection.Execute SQL
	End If
	
	If ModPortale = True Then 
		SQL = "REPLACE INTO tblrelazioni (TabRelazModuloID, PageID, PortaleID) VALUES ("& ModuloID &", "& PageID & ", " & PortaleID &")"
		Connection.Execute SQL
	End If

	ConnectionChiudi()
	
 '*** SCRITTURA DEL FILE
	If errore=0 Then
		'On Error Resume Next
		testo = FixCharLatin(testo)
		newfile = Server.MapPath("\easyUp\editor\"& PageID & suffix(ActiveLang) & ".htm")
		bakfile = Server.MapPath("\easyUp\editor\deleted\"& PageID &suffix(ActiveLang) & ".htm")
		' crea il file
    	Set fs = Server.CreateObject("Scripting.FileSystemObject")
		'*** Verifica esistenza directory - INIZIO
		nomeperc = Server.MapPath("\easyUp\")
		If fs.FolderExists(nomeperc)=False Then 
			fs.CreateFolder (nomeperc)
		End If
		nomeperc = Server.MapPath("\easyUp\editor\")
		If fs.FolderExists(nomeperc)=False Then 
			fs.CreateFolder (nomeperc)
		End If
		nomeperc = Server.MapPath("\easyUp\editor\deleted\")
		If fs.FolderExists(nomeperc)=False Then 
			fs.CreateFolder (nomeperc)
		End If
		'*** Verifica esistenza directory - FINE
		'If Testo<>"" OR testolat<>"" Then
		  '*** Crea copia BackUp - INIZIO
		  If fs.FileExists(newfile) Then 
			  If fs.FileExists(bakfile) Then 'se esiste una copia precedente, la cancello
				  fs.DeleteFile bakfile
			  End If
			  'Response.Write(newfile)
			  'Response.Write(bakfile)
			  fs.MoveFile newfile, bakfile
		  End If
		  '*** Crea copia BackUp - FINE
		  '*** Scrivo il nuovo file
		  If LatinAlfa = False Then
			  Set textfile = fs.CreateTextFile(newfile,true,true)
		  Else
			  Set textfile = fs.CreateTextFile(newfile)
		  End If
		  If opzPageTestoLat = True AND testolat<>"" Then 
			  textfile.Writeline(testo & "<br><br>" & testolat)
		  Else
			  textfile.Writeline(testo)
		  End If
		  If Err Then
			  If TipoUtente=100 Then
				  Response.Write Err.Number & " " & Err.Description
				  Response.Write("<br />" & Testo)
			  End If
			  '*** pulisce i caratteri spuri
			  testo = FixCharLatin(testo)
			  textfile.Writeline(testo)
		  End If
		  textfile.Close  
		  Set textfile = Nothing
		  Set fs = Nothing
		  cod1 = Left(PageCod,3)
		'End If	'Testo<>""
	End If
	
	
	'*** Reindirizzamento
	SELECT Case ModuloID
		Case 1
		  If newlang>0 Then
			  Backpage = "Editor.asp?pageid=" & PageID & "&ActiveLang=" & newlang &  ParamBack
		  Else
			  If azione="inserisci" Then
				  If cstr(PagXSettoreNewsVedi)="1" Then
					 Backpage = "/easyPages/editor.asp?pageid=" & PageID &  ParamBack & "&PagXSettoreNewsVedi=" & PagXSettoreNewsVedi
				  Else
				     Backpage = "DatiMod.asp?pageid=" & PageID &  ParamBack & "&PagXSettoreNewsVedi=" & PagXSettoreNewsVedi
				  End if
			  Else
				If ParamBack="" OR IsNull(ParamBack) Then 
					ParamBack = "CategoriaCOD="& CategoriaCOD &"&vedicod=" & cod1 & "#" & PageID
				End If
				'Backpage = "PagesElenco.asp?" & ParamBack
				Backpage = "Editor.asp?pageid=" & PageID & "&save=1&" & ParamBack  & "&ActiveLang=" & ActiveLang
			  End If
		  End If
		
		Case Else			''Store, Gallery, Eventi etc.
		If newlang>0 Then 
			Backpage = "Editor.asp?pageid=" & PageID & "&ActiveLang=" & newlang & "&ModuloID=" & ModuloID & "&CategoriaCOD=" & CategoriaCOD
		Else
			If len(CategoriaCOD)=3 Then
				Backpage = "/easyAdmin/categorie/SettoreMod.asp?ModuloID=" & ModuloID
			Else
			  If SubcatCOD<>"0" Then
				  Backpage = "/easyAdmin/categorie/SubcatMod.asp?CategoriaCOD=" & left(CategoriaCOD,6)
			  Else		
				Backpage = "/easyAdmin/categorie/CategoriaMod.asp?SettoreCOD=" & left(CategoriaCOD,3)
			  End If
			End If		'len(CategoriaCOD)
			
		End If		'newlang<>""
		
	End SELECT
	'reindirizzamento alla pagina visibile
	If request("back")="pub" AND newlang="" Then BackPage = "/easyPages/Page.asp?pageid=" & PageID
	If errore = 0 Then
		Response.Redirect Backpage
	End If  'errore = 0
Else
'**** controlla i contenuti di un form
	'Response.Write("Si sono verificati alcuni errori: " & errore)
	'For each item in Request.form 
	'	Response.Write(item & " = " & Request.form(item)& "<br />")
	'Next	
End If 'errore = 0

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
