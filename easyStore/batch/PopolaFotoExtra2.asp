<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If
On error resume next

Dim SchedaID, List
Dim SQL, rs
Dim SQL2
Dim objFs
Dim NomeFile, NomeFileIco, NomeFileOrig, NomeFileFull

Dim NomeFileZoom, FotoZoomW, FotoZoomH
Dim i, ProgressiveJpeg
Dim bolEsisteZoom

errore = 0

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

SQL = "SELECT SchedaID,SchFoto, SchFotoM, `Foto`, `FotoM` FROM CatSchede LEFT JOIN `fotoextra` ON CatSchede.SchedaID=fotoextra.SchedaID WHERE IsNull(fotoextra.SchedaID) AND SchFotoM<>'' AND Not IsnUll(SchFotoM)"
rs.Open SQL, Connection

''*** Popola tabella
'If BaseDatiSito = "MSAccess" Then
'	SQL = "SELECT SchedaID, SchFoto, SchFotom FROM CatSchede WHERE (SchFoto<>'' AND  Not IsNull(SchFoto)) "
'	rs.Open SQL, Connection
'	Do While Not rs.Eof 
'		SQL2 = "INSERT INTO fotoextra (SchedaID, Foto, FotoM) Values (" & rs("SchedaID") &", '" & rs("SchFoto") &"', '"& rs("SchFotoM") & "')"
'		'Response.Write(SQL2 & "-----row: 27-<br />")
'		'Response.End
'		Connection.Execute SQL2
'		rs.MoveNext 
'	Loop
'	rs.Close
'Else
'	SQL = "INSERT INTO `fotoextra`(SchedaID, Foto, FotoM, FotoList) SELECT SchedaID, SchFoto, SchFotom, 0 FROM CatSchede WHERE (SchFotom<>'' AND Not IsNull(SchFotom) " '''Mysql permette la scrittura in questo modo (FotoList: 0) per l'insert; l'access NO!
'	'SQL = SQL &" AND SchedaID=81"
'	SQL = SQL &" )"
'	'Response.Write(SQL & "-------row: 39-<br />")
'	'Response.End
'	rs.Open SQL, Connection	
'End If	''''BaseDatiSito
'
'SQL = "UPDATE fotoextra SET Foto=replace(FotoM,'_m.','.') WHERE (Foto='' OR IsNUll(Foto)) AND Not IsNull(FotoM) AND FotoGruppo<9"
''Response.Write(SQL & "-------row: 39-<br />")
''Response.End
'rs.Open SQL, Connection
'
''*** Dimensioni
'SQL = "SELECT FotoExtraID, Foto, FotoM FROM FotoExtra WHERE FotoM<>''"
'SQL = SQL & " AND (ISNull(FotoW) OR IsNull(FotoH))"
'rs.Open SQL, Connection
bolEsisteZoom = False
Set objFs = Server.CreateObject("Scripting.FileSystemObject")
Do While Not rs.EOF
	NomeFileIco = rs("SchFotoM")
	NomeFile = replace(NomeFileIco,"_m.",".")
	SchedaID = rs("SchedaID")

	'copia file
	NomeFileOrig = Server.MapPath(eSImgPerc & "min/" & NomeFileIco) 
	If objFs.FileExists(NomeFileOrig) Then 
		NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
		objFs.CopyFile NomeFileOrig, NomeFileFull
		FileParam NomeFileFull,0
		SQL2 = "INSERT INTO `fotoextra` (SchedaID, Foto, FotoM, FotoW, FotoH) VALUES("& SchedaID &",'"& NomeFile &"','"& NomeFileIco &"',"& FotoW & "," & FotoH & ")"
		Response.Write(SQL2 & "<br>")
'		Response.End
		Connection.Execute SQL2
		'Response.Write("Aggiornate dimensioni " & NomeFileFull & "---<br />")
	Else
		Response.Write("<br />Non trovato: " & NomeFileFull )
		errore = errore + 1
	End If
'	Response.Write("**")
'	Response.Write(NomeFileFull)
'	Response.Write("<br />")
'	Response.Write(NomeFile)
'	Response.Write("<br />")
'	Response.Write(FotoW & FotoH)
	Response.End
	rs.MoveNext
Loop
Set objFs = Nothing
rs.Close


Set rs = Nothing

ConnectionChiudi()

If errore=0 Then
	'Response.Redirect "/easyStore/setup/GestStore.asp"
Else
  	Response.write " Numero Errore --> " & err.number & "<br />"
  	Response.write " Descrizione Errore --> " & err.description & "<br />"
End If 
%>