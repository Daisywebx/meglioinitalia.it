<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
ModuloID = 2

FUNCTION CercaSchedaID(num)
	Dim SQL, rs
	SQL = "SELECT SchedaID FROM CatProdotti WHERE ProdCod='" & num & "'"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection
	If not rs.EOF tHen
		SchedaID = RS("SchedaID")
	Else
		SchedaID = 0
	End If
	rs.close
	Set rs = Nothing
END FUNCTION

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


Dim SchedaID
Dim Codice, List
Dim NomeFile, Didascalia, arrDidascalia
Dim NomeDir, NomeDirFull, Folder
Dim item, file, ElencoFile
Dim arrElencoFile, TotFile

Dim NomeFileIco, NomeFileIcoFull
Dim objCSImage, objCSImageIco
Dim objUpload, objFS
Dim SQL, rs
Dim FileOrig, FileDest
Dim arrTmp
Dim i, y
Dim BGColor
Dim ContaCartelle

BGColor = "#FFFFFF"
errore = 0
TotFile = 0
ContaCartelle = 0
i =0

'*** SELEZIONA CARTELLA E CATEGORIA
NomeDir = "/FTP/images/"
NomeDirFull = server.MapPath(NomeDir)		
'CategoriaID = 27
'000105158_001.jpg

On Error resume Next
%>

<html>
<head>
<title>Elenco File</title>
</head>
<body>
<% 

'*** 1 - Elenco cartelle ---> codici
'ListFolder(NomeDirFull) 'albero delle directory 
Set objFS = Server.CreateObject("Scripting.FileSystemObject")
Set folder = objFS.GetFolder(NomeDirFull) 

'***2 - Creo Array file CSV
Set ElencoFile = folder.Files
TotFile = ElencoFile.Count
Redim arrElencoFile(TotFile)
'Response.Write("ELENCO FILE<br />")

For Each file in ElencoFile
	If right(file.name,4) = ".jpg" Then
		arrElencoFile(i) = file.name
'		If arrElencoFile(i)>NomeLastFile Then
'			NomeLastFile = arrElencoFile(i)
'		End If
		'Response.Write(i & ") " & arrElencoFile(i) &"<br />")
		i = i + 1
	End If 
Next
Set folder = Nothing 
Set ElencoFile = Nothing 


Set rs = Server.CreateObject("ADODB.Recordset")
Set objCSImage = Server.CreateObject("csImageFile.Manage")

ConnectionApri()
'If folder.SubFolders.Count >=0 Then    
	'ContaCartelle = folder.SubFolders.Count     
	'For each item in folder.SubFolders
	For i=0 to TotFile-1
		'Response.Write("89")
		NomeFile = 	arrElencoFile(i)		'item.Name
'		Response.Write(NomeFile)
'		Response.End
		Codice = replace(NomeFile,".jpg","") 
		arrTmp = split(Codice,"_")
		Codice = arrTmp(0)
		List = cint(arrTmp(1))
		'***Trovo SchedaID
		CercaSchedaID(Codice)

		If SchedaID>0 Then
			''*** Copia File 1 - zoom
			FileOrig = NomeDirFull & "\" & NomeFile 
			NomeFile = SchedaID & "_" & NomeFile
			FileDest = server.MapPath("/easyUp/store/zoom/" & replace(NomeFile,".","_z.") )
			If objFS.FileExists(FileOrig) Then 
				If objFS.FileExists(FileDest) Then objFS.Deletefile FileDest
				
				objFS.CopyFile FileOrig, FileDest

				''*** Copia File 2 - Scheda
				FileDest = server.MapPath("/easyUp/store/" & NomeFile)
				If objFs.FileExists(FileDest) Then 
					objFs.DeleteFile FileDest
				End If
				
				
				objFS.MoveFile FileOrig, FileDest    
				objCSImage.ReadFile FileDest
				objCSImage.ResizeFit SliderCst1W, SliderCst1H
				objCSImage.WriteFile FileDest
				FotoW = objCSImage.Width
				FotoH = objCSImage.Height

				'*** Aggiorna DB
				SQL = "INSERT INTO FotoExtra (SchedaID, Foto, FotoM, FotoW, FotoH, FotoList, FotoZoom, FotoDataIns) VALUES "
				SQL = SQL & "("& SchedaID &",'"& NomeFile &"','"& replace(NomeFile,".","_m.") &"',"& FotoW & ","& FotoH & "," & List & ",'1', Now()) ON DUPLICATE KEY UPDATE FotoW="& FotoW & ", FotoH="& FotoH
				'	Response.Write(SQL & "<br>")
				'	Response.End
				rs.Open SQL, Connection
				
				If list=1 Then
				  SQL = "UPDATE CatSchede SET SchFoto='"& NomeFile &"', SchFotoM='"& replace(NomeFile,".","_m.") &"', SchDataMod=Now() WHERE SchedaID=" & SchedaID
				  '	Response.Write(SQL & "<br>")
				  '	Response.End
				  rs.Open SQL, Connection
				End If
				''*** Copia File 3 - genero le miniatura nei vari formati
				MultiIcoCrea NomeFile, CropIco
				
			Else
				errore = errore + 1
				Response.Write(NomeFile & " not found <br>")
			End If	'objFS.FileExists(FileOrig)
		End If		'SchedaID>0
	Next
'End If
Set folder = Nothing 
Set objCSImageIco = Nothing
Set objCSImage = Nothing
Set rs = Nothing
Set objFS = Nothing
ConnectionChiudi()

If TotFile=0 then
	errore = errore + 1
	Response.Write("<p align=""center"">La cartella delle immagini risulta vuota<br>")
End If

If TotFile>0 Then Server.Execute "/easyStore/batch/BatchDimensioniFotoExtra.asp"

'If ContaCartelle = 0 Then 
'	Response.Write "<hr>"
'	Response.Write "<p align=""center"">Non sono state trovate sottocartelle" & NomeDir
'Else
'	Response.write "<p align=""center"">Operazione completata: sono state importate " & ContaCartelle & " cartelle nella CategoriaID " & CategoriaID
'End If
If Err Then
	Response.Write("<p align=""center"">Si sono verificati alcuni errori imprevisti: segnala ad Aldersoft il seguente messaggio<br>")
	Response.Write "<br>Errore n. : "& Err.Number
	Response.Write "<br>Origine: " & Err.Source
	Response.Write "<br>Descrizione: " & Err.Description & "</p>"
End If

'****Creare integrare misure e zoom
Response.Write("<hr /><br />PROCESSO DI LETTURA CARTELLA: CONCLUSO<br />")
Response.Write "<a href=""/easyStore/setup/GestStore.asp"">Torna alla pagina precedente</a>"
%> 
</body>
</html>