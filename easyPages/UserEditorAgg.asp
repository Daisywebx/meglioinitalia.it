<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUtf8.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<%
If tipoutente<TipoUtenteNews Then
	Response.Redirect "/easyUsers/UtentePdc.asp"
End If 

ModuloID = 5

TitoloPagina = "Inserisci/Modifica pagina"

'Dim GestoreCanc, GestoreMod
Dim AnagraficaID
Dim Azienda
Dim titolo, menutit, testo, anteprima, URLRewrite
Dim MenuParent
Dim SQL, rs
Dim PercUtente, fs, textfile
Dim newfile, bakfile
Dim newlang
Dim item, form, value
Dim totpag
Dim i
Dim FullPercFile

errore = 0
CategoriaID = 0
backpage = "/easyPages/UserEditor.asp"

CategoriaCOD = FixTesto(Request("CategoriaCOD"))
PageID = FixNumInt(Request("PageID"),0)
testo =  FixTestoEditor(Request("testo"))
titolo = FixTesto(Request("titolo"))
Azienda = request("Azienda")
VariantiID = FixNumInt(request("VariantiID"),0)
MenuParent = FixNumInt(request("MenuParent"),0)
'Response.Write(Testo)
'Response.End
'If TipoUtente>=Redazione Then
'	AnagraficaID = Request("AnagraficaID")
'	PercUtente = "/easyUp/users/" & Request("CodAnagrafica") & "/"
'Else
'	AnagraficaID = IDUtente
'	PercUtente = "/easyUp/users/" & Request.Cookies("user")("cod")  & "/"
'End If
PercUtente = "/easyUp/editor/" 

If PageID = 0 Then
	azione = "inserisci"
Else
	azione = "modifica"
End If
ActiveLang = Request("ActiveLang")
newlang = Request("newlang")
LangArea = suffix(ActiveLang)
'FullPercFile = PercUtente & FixFile(Azienda) & "_" & PageID & ".htm"
'FullPercFile = PercUtente & PageID & suffix(ActiveLang) & ".htm"
ConnectionApri()
If (CategoriaCOD="" OR CategoriaID=0) AND MenuParent>0 Then 
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT Categoria.CategoriaID, Categoria.CategoriaCOD FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID WHERE PageID=" & MenuParent
'	Response.Write(SQL)
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If not rs.EOF Then
		CategoriaID = rs("CategoriaID")
		CategoriaCOD = rs("CategoriaCOD")
	End If
	rs.close
End If

If CategoriaID = 0 AND CategoriaCOD<>"" Then 
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT Categoria.CategoriaID, Categoria.CategoriaCOD FROM Categoria WHERE CategoriaCOD='" & CategoriaCOD & "'"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If not rs.EOF Then
		CategoriaCOD = rs("CategoriaCOD")
	End If
	rs.close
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
Response.Write(Request.form)
If titolo = "" AND testo="" Then		'form vuoto
	backpage = "/easyPages/UserEditor.asp?pageid=" & PageID
	If newlang<>"" Then backpage = backpage & "&ActiveLang=" & newlang 
	Response.Redirect backpage
Else
	If CategoriaCOD = "" OR CategoriaID = 0 Then
		azione = "verifica"
		errorform "Please choose the category", backpage
		'titolo = "senza titolo"
	End If
	If MenuParent = 0 Then
		azione = "verifica"
		errorform "Please choose the section where you choose to publish your page", backpage
		'titolo = "senza titolo"
	End If
	If titolo = "" Then
		azione = "verifica"
		errorform "Please insert a title for your page", backpage
		'titolo = "senza titolo"
	Else
		titolo = FixTesto(Left(titolo,100))
		If len(titolo)>30 Then
			menutit = left(titolo,26) & "..."
		Else
			menutit = titolo
		End If
	End If
	
	anteprima = FncDescrBreve(Testo,25)
	anteprima = Left(Trim(anteprima), 255)
	
	Set rs = Server.CreateObject("ADODB.Recordset")
	If errore=0 Then
		If azione="inserisci" Then 
			SQL = "INSERT INTO Pages (AnagraficaID, CategoriaID, MenuParent, MenuPos, DataIns, VariantiID, Visibile) VALUES ("& IDUtente & ", "& CategoriaID &", "& MenuParent &", 0, Now(), "&VariantiID&", '1') "
'			Response.Write(SQL & "<br />")
'			Response.End
			rs.Open SQL, Connection
			SQL = "SELECT @@identity"
			rs.Open SQL, Connection
			PageID = rs(0)
			rs.Close
		End If
		
		SQL = "INSERT IGNORE INTO PagesLang (PageID) Values("& PageID&")"
		Connection.Execute SQL
		
		SQL = "UPDATE Pages left join PagesLang on Pages.PageID=PagesLang.PageID SET"
		SQL = SQL & " MenuTit"& LangArea &"='" & MenuTit &"'"
		SQL = SQL & ", Titolo"& LangArea &"='" & titolo &"'"
		SQL = SQL & ", Menutit"& LangArea &"='" & titolo &"'"
		SQL = SQL & ", Anteprima"& LangArea &"='" & anteprima &"'"
		SQL = SQL & ", Testo"& LangArea &"='" & testo&"'"
		SQL = SQL & ", DataMod=Now()"
		SQL = SQL & ", CategoriaID='"&CategoriaID&"'"
		SQL = SQL & ", menuLiv=2, MenuParent=" & MenuParent
		SQL = SQL & ", VariantiID=" & VariantiID
		'SQL = SQL & ", Visibile='0'"
		SQL = SQL & " WHERE AnagraficaID="& IDUtente&" AND Pages.PageID=" & PageID
'	Response.Write(SQL & " SQL<br>")
'	Response.Write(lang & " lang<br>")
'	Response.Write(ActiveLang & " ActiveLang<br>")
'	Response.Write(newlang & " newlang<br>")
'	Response.End
		rs.Open SQL, Connection
		
		If LangArea<>LangAreaPred Then
		  SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID  SET "
		  SQL = SQL & " MenuTit"& LangAreaPred &"='" & MenuTit &"'"
		  SQL = SQL & ", Titolo"& LangAreaPred &"='" & titolo &"'"
		  SQL = SQL & ", Menutit"& LangAreaPred &"='" & titolo &"'"
		  SQL = SQL & ", Anteprima"& LangAreaPred &"='" & anteprima &"'"
		  SQL = SQL & ", Testo"& LangAreaPred &"='Page available only in " & l(lang )&" version'"
		  SQL = SQL & " WHERE AnagraficaID="& IDUtente&" AND Pages.PageID=" & PageID & " AND Testo"& LangAreaPred &"='' AND Titolo"& LangAreaPred &"=''"
		  Connection.Execute SQl
		End If
		
		If err then 
			Response.Write(err.description & "<br /><hr />")
			Response.Write(SQL & "<br /><hr />")
			
			Response.Write(testo & "<br /><br />")
			Response.End
		ENd If
	
	'*** SCRITTURA DEL FILE
		If errore=0 Then
			On Error Resume Next
			
			newfile = Server.MapPath("\easyUp\editor\"& PageID &"_" & PagesLang & ".htm")
			bakfile = Server.MapPath("\easyUp\editor\deleted\"& PageID &"_" & PagesLang & ".htm")
			
			'****** elimina script
			Dim oRegex
			Set oRegex = New RegExp
			oRegex.Global = True
			oRegex.Pattern = "<script[^>]*>.*?<\/script>" 'caratteri estesi
			testo = oRegex.Replace( testo, "" )
	
			Set oRegex = Nothing
			'****** elimina script
			
			If testo = "" Then
				If lang=1 Then'errorform "Manca il testo della pagina!!", backpage
					testo = "Pagina in costruzione"
				Else
					testo = "Under Construction"
				End If
			End If
			
			''' crea il file
			Set fs = Server.CreateObject("Scripting.FileSystemObject")
			'*** Crea copia BackUp - INIZIO
			If fs.FileExists(newfile) Then 
				If fs.FileExists(bakfile) Then 'se esiste una copia precedente, la cancello
					fs.DeleteFile bakfile
				End If
				'Response.Write(newfile)
				'Response.Write(bakfile)
				fs.MoveFile newfile, bakfile
			End If
			'''*** Crea copia BackUp - FINE
			
			'''*** Scrivo il nuovo file
			If LatinAlfa = False Then
				Set textfile = fs.CreateTextFile(newfile,true,true)
			Else
				Set textfile = fs.CreateTextFile(newfile)
			End If
			textfile.Writeline(testo)
			If Err Then
				If TipoUtente=100 Then
					Response.Write Err.Number & " " & Err.Description
					Response.Write("<br />" & Testo)
				End If
				testo = FixCharLatin(testo)
				textfile.Writeline(testo)
			End If
			textfile.Close  
			Set textfile = Nothing
			Set fs = Nothing
			cod1 = Left(PageCod,3)
		End If
	
		'*** Reindirizzamento
		If errore = 0 Then
			backpage = "/easyPages/UserEditor.asp?upd=1&PageID=" & PageID
			If newlang<>"" Then 
				backpage = backpage & "&ActiveLang=" & newlang 
			Else
				backpage = backpage & "&ActiveLang=" & ActiveLang 
			End If
			Response.Redirect backpage
		End If  'errore = 0
	Else
	'**** controlla i contenuti di un form
		Response.Write("Si sono verificati alcuni errori: " & errore)
		For each item in Request.form 
			Response.Write(item & " = " & Request.form(item)& "<br />")
		Next	
	End If 'errore = 0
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
    <!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
