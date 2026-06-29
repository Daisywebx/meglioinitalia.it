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
Dim NomeFile, NomeFileFull

Dim NomeFileZoom, FotoZoomW, FotoZoomH
Dim i, ProgressiveJpeg
Dim bolEsisteZoom
errore = 0


ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'*** Popola tabella
SQL = "INSERT INTO `fotoextra`(SchedaID, Foto, FotoM, FotoList) SELECT SchedaID, SchFoto, SchFotom, 0 FROM CatSchede WHERE (SchFoto<>'' AND Not IsNull(SchFoto))" 
'Response.Write(SQL & "-------row: 39-<br />")
'Response.End
rs.Open SQL, Connection	

'*** Dimensioni
SQL = "SELECT FotoExtraID, Foto, FotoM FROM FotoExtra WHERE FotoW=0 OR ISNull(FotoW) OR IsNull(FotoH)"
rs.Open SQL, Connection

Set objFs = Server.CreateObject("Scripting.FileSystemObject")
Do While Not rs.EOF
	NomeFile = rs("Foto")
'	If bolEsisteImg(eSImgPerc & NomeFile)=False Then
'		NomeFile = replace(rs("FotoM"),"_m.",".")
'	End If
	Response.Write(NomeFile & ": " & bolEsisteImg(eSImgPerc & NomeFile) & "<br>")
	NomeFileZoom = replace(NomeFile,"_z.",".")
	'***Zoom
	If bolEsisteImg(eSImgPerc & "zoom/" & NomeFileZoom)=True Then
		bolEsisteZoom = True
		FileParam Server.MapPath(eSImgPerc & "zoom/" & NomeFileZoom),0
		FotoZoomW = FotoW
		FotoZoomH = FotoH
	Else
		bolEsisteZoom = False
	End If
	NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
	If objFs.FileExists(NomeFileFull) Then 
		FileParam NomeFileFull,0
		SQL2 = "UPDATE FotoExtra SET Fotogruppo=1, FotoW=" & FotoW & ", FotoH=" & FotoH
		
		If bolEsisteZoom = True Then
			SQL2 = SQL2 & " FotoZoom='1', FotoZoomW=" & FotoZoomW & ", FotoZoomH=" & FoFotoZoomHtoH
		End If
		SQL2 = SQL2 & " WHERE FotoExtraID=" & rs("FotoExtraID")
'		Response.Write(SQL2)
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
'	Response.End
	rs.MoveNext
Loop
Set objFs = Nothing
rs.Close

''*** Cancella foto a 0
'SQL = "DELETE FROM `fotoextra` WHERE SchedaID>0 AND FotoGruppo<9 AND `FotoW`=0 OR IsNull(`FotoW`)"
'Connection.Execute SQL

Set rs = Nothing

ConnectionChiudi()

If errore=0 Then
'	Response.Redirect "/easyStore/setup/GestStore.asp"
Else
  	Response.write " Numero Errore --> " & err.number & "<br />"
  	Response.write " Descrizione Errore --> " & err.description & "<br />"
End If 
%>