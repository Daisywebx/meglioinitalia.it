<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<html>
<head>
<title>Elenco File</title>
</head>
<body>
<% 
'On error resume next

Sub ListFolder(path)
	Dim fs, folder, file, item
     Set fs = CreateObject("Scripting.FileSystemObject")
     Set folder = fs.GetFolder(path)
     'Display the target folder.
     Response.Write("<li>" & folder.Name)
     Response.Write("<ul>" & vbCrLf)
	 
     If (folder.Files.Count > 0) OR (folder.SubFolders.Count >0) Then         
         'Display a list of sub folders.
         for each item in folder.SubFolders
           ListFolder(item.Path)
         next
         
         'Display a list of files.
         For each item in folder.Files
           Response.Write("<li>" & item.Name & "</li>" & vbCrLf)
         Next  
     End If
     Response.Write("</ul>" & vbCrLf)
     Response.Write("</li>" & vbCrLf)
End Sub

FUNCTION LeggiTesto(strNomeFile)
	Dim testo
	Dim fs, textfile
	Dim nomefile, nomefilepres
	
	Set fs = Server.CreateObject("Scripting.FileSystemObject")
	'nomefilepres = Server.MapPath(strNomeFile)
	nomefilepres = strNomeFile
	If fs.FileExists(nomefilepres) Then 
'		If LatinAlfa = False Then
'			Set textfile = fs.OpenTextFile(nomefilepres,1,false,-1)
'		Else
			Set textfile = fs.OpenTextFile(nomefilepres)
'		End If
		testo = textfile.ReadAll
		textfile.Close  
		Set textfile = Nothing
	End If
	Set fs = Nothing
	LeggiTesto = Testo
END FUNCTION

Dim Prefix, Descr
Dim NomeFile, Didascalia, arrDidascalia
Dim NomeFileM, FotoW, FotoH, NomeFileZoom, FotoZoom, FotoZoomW, FotoZoomH
Dim NomeDir, NomeDirFull, MyDir
Dim item, file, ElencoFile
Dim arrElencoFile, TotFile
'Dim imgOld, icoOld
Dim NomeFileIco, NomeFileIcoFull
Dim objCSImage, objCSImageIco
Dim objFSO
Dim SQL, rs
Dim FileOrig, FileDest
Dim i, y
Dim BGColor
Dim ContaCartelle

'On Error resume Next

TotFile = 0
ContaCartelle = 0

NomeDir = "/easyUp/image/"
NomeDirFull = server.MapPath(NomeDir)
Set objFSO = Server.CreateObject("Scripting.FileSystemObject") 
Set MyDir = objFSO.GetFolder(NomeDirFull) 
Set ElencoFile = MyDir.Files

Response.write "<br />La cartella <strong>"& NomeDir &"</strong> è grande " & cdbl(MyDir.Size/1024) & " KB"
For Each file in ElencoFile
	response.write "<A HREF='" & NomeDir
	response.write file.name
	response.write "'>"
	response.write file.name
	response.write "</A>"
	response.write " - " & cint(file.size/1024) & " KB"
	response.write "<br />"
Next
'
ConnectionApri()
For Each file in ElencoFile
	NomeFile = file.name
	Prefix = replace(left(NomeFile,2),"_","")
	If IsNumeric(Prefix) AND prefix<>"0" Then
		PageID = Prefix
		'response.write PageID & " - " & NomeFile &  "<br />"
		NomeFileM = replace(NomeFile,".","_m.")
		FileParam Server.MapPath(NomeDir & NomeFile), 0
		NomeFileZoom = replace( NomeFile,".","_z.")
		If bolEsisteImg(NomeDir & "zoom/" & NomeFileZoom)=True Then
			NomeFileZoom = Server.MapPAth(NomeDir & "zoom/" & NomeFileZoom)
			FotoZoom = 1
			FileParam NomeFileZoom, 0
			FotoZoomW = FotoW
			FotoZoomH = FotoH
		Else
			FotoZoom = 0
			FotoZoomW = 0
			FotoZoomH = 0
		End If
		SQL = "INSERT INTO `fotoextra`(`Foto`, `FotoM`, PageID, `FotoW`, `FotoH`, `FotoZoom`, `FotoZoomW`, `FotoZoomH`, `FotoDataIns`) VALUES ('"& NomeFile &"', '"& NomeFileM &"', "& PageID& ", "&FotoW & ", "& FotoH & ", '"& FotoZoom & "', "&FotoZoomW & ", "&FotoZoomH & ", Curdate())"
		'Response.write SQL & "<br>"
		'Response.write NomeFileZoom& "<br><br>"
		Connection.Execute SQL
		
	End If
Next
ConnectionChiudi()



Set ElencoFile = Nothing 
Set MyDir = Nothing 
Set objFSO = Nothing 


Response.End
%>



















'*** 1 - Elenco cartelle ---> codici
NomeDirFull = server.MapPath(NomeDir)
'ListFolder(NomeDirFull) 'albero delle directory 
Response.Write(NomeDirFull)
Set fs = Server.CreateObject("Scripting.FileSystemObject") 
Set folder = fs.GetFolder(NomeDirFull) 
Set rs = Server.CreateObject("ADODB.Recordset")
Set objCSImage = Server.CreateObject("csImageFile.Manage")
Set objCSImageIco = Server.CreateObject("csImageFile.Manage")

ConnectionApri()
If folder.SubFolders.Count >0 Then    
	ContaCartelle = folder.SubFolders.Count     
	For each item in folder.SubFolders
		Codice = item.Name
		
		Response.Write(codice)
		Response.End
		'NomeFile = item.Path & "\" & codice & ".txt"
		
		
		
		
		
		
		
		
		Descr = LeggiTesto(NomeFile)
		SQL = "INSERT INTO CatSchede (CategoriaID, SchCod,SchDescr_it, SchFoto, SchFotoM) VALUES "
		SQL = SQL & "("& CategoriaID &",'"& Codice &"','"& Fixtesto(Descr) & "','"& Codice &".jpg','"& Codice &"_m.jpg')"
		SQL = SQL & " ON DUPLICATE KEY UPDATE CategoriaID=" & CategoriaID
'		Response.Write(SQL & "<br>")
'		Response.End
		rs.Open SQL, Connection
		''*** Copia File / Crea Ico
		FileOrig = item.Path & "\" & codice & ".jpg"  'server.MapPath(NomeDir & arrElencoFile(i,0) )
		FileDest = server.MapPath("/easyUp/store/" & codice & ".jpg" )
		If fs.FileExists(FileOrig) Then 
			If fs.FileExists(FileDest) Then 
'				fs.Deletefile FileDest
				fs.Deletefile FileOrig
'				FileDest = server.MapPath("/easyUp/HiRes_2010/" & NomeFileDuplicato )
'				arrElencoFile(i,0) = NomeFileDuplicato
			Else
			  'fs.CopyFile FileOrig, FileDest
			  fs.MoveFile FileOrig, FileDest
			  objCSImage.ReadFile FileDest
			  objCSImage.ResizeFit 500, 500
			  objCSImage.WriteFile FileDest
			  '*** crea icona
			  NomeFileIco = replace(lcase(codice & ".jpg"),".jpg", "_m.jpg")
			  NomeFileIcoFull = Server.MapPath("/easyUp/store/min/" & NomeFileIco)
			  objCSImage.ResizeFit 100, 100
			  ' per creare sfondo vuoto - inizio
			  objCSImageIco.NewImage 100, 100, BGColor
			  objCSImageIco.MergeBackHDC objCSImage.BMPHandle, (100 - objCSImage.Width) / 2, (100 - objCSImage.Height) / 2
			  objCSImageIco.WriteFile NomeFileIcoFull
			  'Response.Write(NomeFileIcoFull & "<br>")
			End If
			
		End If
	Next
End If
Set folder = Nothing 
Set objCSImageIco = Nothing
Set objCSImage = Nothing
Set rs = Nothing
Set fs = Nothing
ConnectionChiudi()
Response.Write "<hr>"
If ContaCartelle = 0 Then 
	Response.Write "<p align=""center"">Non sono state trovate sottocartelle" & NomeDir
Else
	Response.write "<p align=""center"">Operazione completata: sono state importate " & ContaCartelle & " cartelle nella CategoriaID " & CategoriaID
End If
If Err Then
	Response.Write("<p align=""center"">Si sono verificati alcuni errori imprevisti: segnala ad Aldersoft il seguente messaggio<br>")
	Response.Write "<br>Errore n. : "& Err.Number
	Response.Write "<br>Origine: " & Err.Source
	Response.Write "<br>Descrizione: " & Err.Description & "</p>"
End If

%> 
</body>
</html>