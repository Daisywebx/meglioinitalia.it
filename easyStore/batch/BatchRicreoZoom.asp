<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim objFs
Dim NomeFile
Dim NomeFileFull, NomeFileZoom

Dim SQL, rs
Dim i, ProgressiveJpeg
Dim Sql2
Dim NomeFileTemp

On error resume next

SQL = "SELECT SchedaID, Foto, FotoZoom, FotoZoomW, FotoZoomH"
SQL = SQL & " FROM FotoExtra"
SQL = SQL & " Where FotoW>" & SliderCst1W & " OR FotoH>" & SliderCst1H
SQL = SQL & " AND SchedaID<>NULL and SchedaID<>0"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
Set objFs = Server.CreateObject("Scripting.FileSystemObject")

Do While Not rs.EOF
	If rs("Foto")<>"" Then
		NomeFile = rs("Foto")
		NomeFileTemp = eSImgPerc & NomeFile
		NomeFileFull = Server.MapPath( eSImgPerc & NomeFile)
		''creo zoom
		NomeFileZoom = Replace(NomeFile,".","_z.")
		NomeFileZoom = Server.MapPath(eSImgPerc & "zoom/" & NomeFileZoom)
		'If objFs.FileExists(NomeFileZoom) Then 
'			'''il file zoom esiste - aggiorno solo db
'			FileParam NomeFileZoom,0
'			Sql2 = "Update FotoExtra SET FotoZoomW=" & FotoW & ", FotoZoomH=" & FotoH & ", FotoZoom='1'"
'			Connection.Execute SQL2
'			Response.Write("<br />Aggiornato Db(esisteva già!): " & NomeFileZoom )
'		Else
			If bolEsisteImg(NomeFile) = True Then 
			  	'' se non esiste lo creo e poi aggiorno db
			 	 objFs.CopyFile NomeFileFull, NomeFileZoom
			 	 FileRedim NomeFileZoom, MaxZoomW, MaxZoomW, 0, 0
			 	 FileParam NomeFileZoom ,0
			 	 Sql2 = "Update FotoExtra SET FotoZoomW="& FotoW & ", FotoZoomH=" & FotoH & ", FotoZoom=" & strTrue & " Where Foto='"& rs("Foto") & "'"
			 	 Connection.Execute SQL2
			 	 Response.Write("<br />Creato nuovo file zoom: " & NomeFileZoom & "<br />")
			Else
			 	 Response.Write("<br />File non esiste: " & NomeFileFull & "<br />")
			End If
		'End If
	End If
	rs.update
	rs.MoveNext
Loop
Set objFs = Nothing
rs.Close
Set rs = Nothing
Connection.Close
Set Connection = Nothing

If Err Then 
	Response.Write(err.description & "-** errore **<br />")
Else
	Response.Redirect "/easyStore/setup/GestStore.asp"
End If

%>