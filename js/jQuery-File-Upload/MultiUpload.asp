<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyAdmin/class/aspJSON.asp"-->
<%
If TipoUtente<redazione Then
	Response.Redirect "/entra"
End If

TitoloPagina = "Upload " & etiImmagini

Dim UploadID
Dim arrFoto, totFoto
Dim FotoGruppo
Dim NomeFile, NomeFileFull
Dim percImg, PercIco
Dim FotoDBW, FotoDBH
Dim NomeFileOrig, NomeFileZoom, FotoZoom, FotoZoomW,FotoZoomH, FileSizeZoom
Dim SliderSize, SliderW, SliderH
Dim NomeFileIco									'richiamato e aggiornato da function IcoCrea 
Dim ProgressiveJpeg		'richiamato e aggiornato da function Redim
Dim objFS
Dim SQL, rs
Dim SQL2, rs2
Dim i

MultiUpload()
'*** Definisce i percorsi (FncUpload: SelectImgPerc richiamato in class/UploadFile.asp)
CheckImgPerc()
percImg = modPercFile
percIco = modPercFile & "min/"

'***Dimensioni Slider
If ModuloID=2 Then
	SliderSize = eval("opzStoreSliderSize" & FotoGruppo)
ElseIf ModuloID=4 Then
	SliderSize = "Boxed"
Else
	SliderSize = eval("opzNewsSliderSize" & FotoGruppo)
End If
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 

'*** Elaborazione immagine 
If isArrayEmpty(arrFoto)=True Then
	totFoto = -1
Else
	totFoto = UBOUND(arrFoto,2)
End If
'Response.Write(totFoto)
'Response.End
If totFoto>=0 AND errore=0 Then
	ConnectionApri()
	Set objFS = Server.CreateObject("Scripting.FileSystemObject")
	For i = 0 to totFoto
	  NomeFile = arrFoto(0,i)
	  NomeFileOrig = Server.MapPath(modPercFile & "orig/" & NomeFile)
	  NomeFileFull = Server.MapPath(modPercFile & NomeFile)
	  If bolEsisteImg(NomeFileOrig) Then objFs.CopyFile NomeFileOrig, NomeFileFull
'	  Response.Write(NomeFileFull & "<br>")
'	  '*** genero le miniatura nei vari formati
	  MultiIcoCrea NomeFile, CropIco
'	  '*** Creo zoom, se richiesto
	  FileParam NomeFileFull, 0
	  If FotoW>SliderW OR FotoH>SliderH Then 
		  FotoZoom = 1
	  Else
		  FotoZoom = 0
		  FotoZoomW = 0
		  FotoZoomH = 0
		  FileSizeZoom = 0
	  End If	
	  If FotoZoom >0 Then
		  NomeFileZoom = replace(NomeFile,".","_z.")
		  NomeFileZoom = Server.MapPath(modPercFile & "zoom/"& NomeFileZoom)
		  objFs.CopyFile NomeFileFull, NomeFileZoom
		  'Response.Write(MaxZoomW&"///80////"& MaxZoomH & "<br>")
		  
		  FileRedim NomeFileZoom, MaxZoomW, MaxZoomH, 0, 0
		  FileParam NomeFileZoom, 0
		  FotoZoomW = FotoW
		  FotoZoomH = FotoH
		  FileSizeZoom = FileSize
	  End If
	  '*** Ridimensiono, se necessario
	  If cdbl(FotoW)<>cdbl(SliderW) OR cdbl(FotoH)<>cdbl(SliderH) Then
	  	'Response.Write(SliderW&"///80////"& SliderH & "<br>")
		FileRedim NomeFileFull, SliderW, SliderH, CropImmagine, FixedImg
	  End If		'Ritaglia/Adatta
	  FotoDBW = FotoW
	  FotoDBH = FotoH
	  '''***Aggiorno DB
	  If ModuloID=4 Then
	  	LeggiIDCategoria(UploadID)
	  	SQL = "INSERT INTO Gallery(egFoto, eGW, eGH, egZoom, eGZoomW, eGZoomH, eGZoomSize, eGCrop, eGList, CategoriaID, SubCatID) VALUES ('"& NomeFile &"', "& FotoDBW &", "& FotoDBH &",'"& FotoZoom&"', "& FotoZoomW&", "& FotoZoomH &", "& FileSizeZoom &", '"& CropImmagine &"', "& i+1000 & ", "& CategoriaID & ","& SubCatID &")"
	  Else
		SQL = "INSERT INTO FotoExtra(Foto, FotoM, FotoW, FotoH, FotoZoom,FotoZoomW, FotoZoomH,FotoGruppo, FotoCrop, FotoList, "& modCampoID &") VALUES ('"& NomeFile &"', '"& NomeFileIco &"', "& FotoDBW &", "& FotoDBH &",'"& FotoZoom&"', "& FotoZoomW&", "& FotoZoomH &", "& FotoGruppo &", '"& CropImmagine &"', "& i+1000 & ", "& UploadID & ")"
	  End If		' ModuloID=4
'	  Response.Write(SQL)
'	  Response.End
	  Connection.Execute SQL
	  'Icona scheda/Pages
	  If ModuloID=1 Then
	  	SQL = "UPDATE `Pages` SET `Foto1`='"& arrFoto(0,0) &"' WHERE Foto1='' AND PageID="& UploadID
		Connection.Execute SQL
		
		 SQL = "UPDATE Pages set FotoTot=(SELECT COUNT(FotoExtraID) FROM FotoExtra  WHERE Foto<>'' AND PageID="& UploadID & ") WHERE PageID="& UploadID
	  Connection.Execute SQL
	  End If
	  
	  If ModuloID=2 Then
	  	SQL = "UPDATE `catschede` SET `SchFoto`='"& arrFoto(0,0) &"', `SchFotoM`='"& replace(arrFoto(0,0),".","_m.") &"' WHERE SchFotoM='' AND SchedaID="& UploadID
		Connection.Execute SQL
	 
		SQL = "UPDATE CatSchede set SchFotoTot=(SELECT COUNT(FotoExtraID) FROM FotoExtra  WHERE Foto<>'' AND SchedaID="& UploadID & ") WHERE SchedaID="& UploadID
		  Connection.Execute SQL
	  End If
	Next
	Set objFS = Nothing
	
	'***ricrea list
If ModuloID=4 Then
	i = 0
	SQL = "SELECT GalleryID FROM Gallery WHERE CategoriaID=" & CategoriaID & " AND SubcatID=" & SubcatID & " ORDER BY eGList" 
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, connection
	Do While Not rs.EOF
		i = i + 1
		SQL2 = "UPDATE Gallery SET eGList=" &  i
		SQL2 = SQL2 & " WHERE GalleryID=" & rs("GalleryID")
		Connection.Execute SQL2 
		rs.Movenext
	Loop
	rs.close
Else
	i = 0
	SQL = "SELECT FotoExtraID FROM FotoExtra WHERE "& modCampoID & "=" & UploadID
	SQL  = SQL & " AND FotoGruppo=" & FotoGruppo
	SQL  = SQL & " ORDER BY FotoGruppo, FotoList" 
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, connection
	Do While Not rs.EOF
		i = i + 1
		SQL2 = "UPDATE FotoExtra SET FotoList=" &  i
		SQL2 = SQL2 & " WHERE FotoExtraID=" & rs("FotoExtraID")
		Connection.Execute SQL2 
		rs.Movenext
	Loop
	rs.close
End If		'ModuloID
SET rs = Nothing
ConnectionChiudi
End If
'Response.Write("<br>MULTIUPLOAD.ASP linea 160)
'Response.Write("<br>ModuloID " & ModuloID)
'Response.Write("<br>UploadID " & UploadID)
'Response.Write("<br>totFoto " & totFoto)
'Response.Write("<br>NomeFileIco " & NomeFileIco)
'Response.End
	
'***Genero file di risposta
Dim oJSON, newitem

'arrFoto: 0 : nome; 1: dimensione
Set oJSON = New aspJSON
Set oJSON.data("files") = oJSON.Collection()
If TotFoto>=0 Then
  For i=0 to TotFoto
	Set newitem = oJSON.AddToCollection(oJSON.data("files"))
	newitem.add "name", arrFoto(0, i)
	newitem.add "size", arrFoto(1, i)
	newitem.add "url", percImg & arrFoto(0, i)
	newitem.add "thumbnailUrl", percIco & replace(arrFoto(0, i),".","_m.")
	newitem.add "deleteUrl", percImg & arrFoto(0, i)
	newitem.add "deleteType", "DELETE"
  Next
'Else		'cancellazione
'	Set newitem = oJSON.AddToCollection(oJSON.data("files"))
'	'newitem.add "/easyUp/image/_ald1317_zo52h.jpg", true
'	newitem.add data_url, true
'	newitem.add "name", percImg & arrFoto(0, i)
'	newitem.add "error", "File rimosso"
End If
'Return the object
Response.AddHeader "Content-Type", "application/json"
Response.Write oJSON.JSONoutput()
%>
