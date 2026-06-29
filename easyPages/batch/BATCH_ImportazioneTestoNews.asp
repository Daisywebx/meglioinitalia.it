<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  
ModuloID = 1

Dim Titolo, MenuTit
Dim SQL, rs
Dim i
Dim fs, nomeperc
Dim nomefile, textfile
DIm SQL2
Dim Testo

'''per testi eng
'SQL = "SELECT PagesLang.PageID FROM PagesLang LEFT Join Pages ON PagesLang.PageID=Pages.PageID" 
SQL = "SELECT Pages.PageID FROM Pages" 
SQL = SQL & " Where ModuloID=1"  		'''Pages
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLocKOptimistic
Do While not rs.EOF
	'''*** verifico esistenza cartelle e leggo file
	Set fs = Server.CreateObject("Scripting.FileSystemObject")
	nomeperc =  Server.MapPath("/easyUp/editor/")
	If fs.FolderExists(nomeperc)=False Then 
		fs.CreateFolder (nomeperc)
	End If
	nomeperc = nomeperc & "/"
	'For i=1 to 2
		'''it
		nomefile = nomeperc & rs("PageID") & "_1.htm"
		'''en
		'nomefile = nomeperc & rs("PageID") & "_2.htm"
	'End If
	'''*** Correzione per Aldersoft e siti precedenti a 04/09/07
	If Not fs.FileExists(nomefile) Then 
	   nomefile = nomeperc & rs("PageID") & ".htm"
	End If
	'''********
	If fs.FileExists(nomefile) Then 
		If LatinAlfa = False Then
			Set textfile = fs.OpenTextFile(nomefile,1,false,-1)
		Else
			Set textfile = fs.OpenTextFile(nomefile)
		End If
		testo = textfile.ReadAll
		textfile.Close  
		Set textfile = Nothing
	End If
	Set fs = Nothing
	testo = FixTestoEditor(testo)
	''it
	SQL2 = "UPDATE Pages SET testo_it='"& testo &"' WHERE PageID="& rs("PageID")
	''en
	'SQL2 = "UPDATE PagesLang SET testo_en='"& testo &"' WHERE PageID="& rs("PageID")
	Connection.Execute SQL2
	'Response.Write("Eseguito script: " & SQL2)
	rs.MoveNext
Loop
%>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->