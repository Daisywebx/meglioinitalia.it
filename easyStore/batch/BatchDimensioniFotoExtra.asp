<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If

on error resume Next

Dim objFs
Dim NomeFile
Dim NomeFileFull

Dim SQL, rs
Dim SQL2
Dim i, ProgressiveJpeg
Dim bolZoom
Dim conta

bolZoom = request("zoom")

If bolZoom="" OR IsNull(bolZoom) Then bolZoom = True
If bolZoom="0" OR lcase(bolZoom) = "false" Then bolZoom = False
'bolZoom = False
If bolZoom = False Then	'dimensioni foto standard
	SQL = "SELECT FotoExtraID, Foto, FotoW, FotoH"
	SQL = SQL & " FROM (((FotoExtra LEFT JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " WHERE CatSchede.SchVisibile='1' AND SettoreVisibilita=1 AND CatVisibilita=1 AND (IsNull(FotoW) OR FotoW=0 OR IsNull(FotoH) OR FotoH=0)"
Else		'dimensioni foto zoom
	SQL = "SELECT FotoExtraID, Foto, FotoZoomW, FotoZoomH"
	SQL = SQL & " FROM (((FotoExtra LEFT JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
	SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
	SQL = SQL & " WHERE CatSchede.SchVisibile='1' AND SettoreVisibilita=1 AND CatVisibilita=1  AND FotoZoom='1' AND (IsNull(FotoZoomW) OR FotoZoomW=0 OR IsNull(FotoZoomH) OR FotoZoomH=0)"		
End If
Response.Write(SQL & "<br><br>")

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic

Set objFs = Server.CreateObject("Scripting.FileSystemObject")
conta = 0
Do While Not rs.EOF
	conta = conta + 1
	NomeFile = rs("Foto")
	If bolZoom = False Then	'ridimensiono fotoExtra
		NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
	Else
		NomeFile = replace(NomeFile,".","_z.")
		NomeFileFull = Server.MapPath(eSImgPerc & "Zoom/" & NomeFile)
	End If
	If objFs.FileExists(NomeFileFull) Then 
		FileParam NomeFileFull,0
		If bolZoom = False Then	'ridimensiono fotoExtra
			SQL2 = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID="& rs("FotoExtraID")
		Else
			SQL2 = "UPDATE FotoExtra SET FotoZoom='1', FotoZoomW="& FotoW &", FotoZoomH="& FotoH &" WHERE FotoExtraID="& rs("FotoExtraID")
		End If	
		Connection.Execute SQL2
	Else
		Response.Write("<br />Fallito: " & NomeFileFull  & "<br>")
		If bolZoom = True Then
			SQL2 = "UPDATE FotoExtra SET FotoZoom='0' WHERE FotoExtraID="& rs("FotoExtraID")
			Connection.Execute SQL2
		End If
	End If
	If err Then
		Response.Write(SQL & " - SQL<br>")
		Response.Write(SQL2 & " - SQL2<br>")
		Response.Write(err.description & " ---> " & NomeFileFull & "<br>" )
		err.clear
		errore = errore + 1
		'Response.End
	End If
'	Response.Write(SQL & " - SQL<br>")
'	Response.Write(SQL2 & "<br>")
'	Response.Write(conta & "**<br>")
'	Response.Write(NomeFileFull)
'	Response.Write("<br />")
'	Response.Write(NomeFile)
'	Response.Write("<br />")
'	Response.Write(FotoW & FotoH)
'	Response.End
'	Response.End
	
	rs.MoveNext
Loop
Set objFs = Nothing
rs.Close
Set rs = Nothing
Connection.Close
Set Connection = Nothing

'If errore=0 Then Response.Redirect "/easyStore/setup/GestStore.asp"
%>