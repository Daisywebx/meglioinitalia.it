<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If
On Error Resume Next
Dim arrRecord
Dim objFs
Dim NomeFile, NomeIco, CatIco
Dim NomeFileFull, NomeIcoFull
Dim NomeFileOrig, NomeFileDest

Dim SQL, rs
Dim i
Dim TotRecord

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

''**** Svuoto icona categorie per fare pascare il default
'SQL = "UPDATE Categoria set Catico=''"
'Connection.Execute SQL

SQL = "SELECT Categoria.CategoriaID, FotoExtra.Foto, Categoria.CatIco"
SQL = SQL & " FROM ((Categoria LEFT JOIN CatSchede ON Categoria.CategoriaID = CatSchede.CategoriaID)"
SQL = SQL & " LEFT JOIN FotoExtra ON CatSchede.SchedaID = FotoExtra.SchedaID)"
SQL = SQL & " WHERE FotoList=1 AND CatSchede.SchVisibile='1'"
SQL = SQL & " GROUP BY Categoria.CategoriaCOD"
SQL = SQL & " ORDER BY CatList, SchList" 	''CatSchede.SchList
'Response.Write(SQL)
'Response.End
rs.Open SQL,  Connection
If not rs.EOF THEN
	arrRecord = rs.GetRows()
	TotRecord = Ubound(arrRecord,2)
	TotRecord = cint(TotRecord)
Else
	TotRecord = -1
End If
rs.close
Set rs = Nothing
'Response.Write(SQL)
'Response.End
Set objFs = Server.CreateObject("Scripting.FileSystemObject")
If TotRecord> -1 Then
	For i =0 To TotRecord
		If arrRecord(1,i)<>"" Then
			'Verifico se icona categoria è abbastanza grande
			NomeFile = arrRecord(0,i)
			FileParam NomeFile, 0 
			If CatIcoW>FotoW OR CatIcoH>FotoH Then
				'***copio foto dallo store (da fare: pescare lo zoom)
				NomeFile = arrRecord(0,i)
				NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
				NomeFileOrig = Server.MapPath("/easyUp/categorie/"& NomeFile)
				'cancella icona preesistente
				If objFs.FileExists(NomeFileOrig) Then 
					objFs.DeleteFile NomeFileOrig
				End If
				'copio nuova icon
				objFs.CopyFile NomeFileFull, NomeFileOrig
			Else
				NomeFileOrig = Server.MapPath(NomeFile)
			End If
			NomeIco = replace(NomeFile, "_m.", ".")
			NomeIcoFull = Server.MapPath("/easyUp/categorie/min/" & NomeIco)
			'Response.Write(NomeIcoFull& "+++<br /><br />")
'			Response.End
			If objFs.FileExists(NomeFileOrig) Then 
			  '*** cancella icona preesistente
			  If objFs.FileExists(NomeIcoFull) Then 
				  objFs.DeleteFile NomeIcoFull
			  End If
			  objFs.CopyFile NomeFileOrig, NomeIcoFull
				FileRedim NomeIcoFull, CatIcoW, CatIcoH, CropIco, FixedIco
			Else
				Response.Write("<br />Fallito: " & NomeFileFull )
			End If
			SQL = "UPDATE Categoria SET CatIco='" & "/easyUp/categorie/min/" & NomeIco &"' WHERE CategoriaID=" & arrRecord(0,i)
			'Response.Write(SQL)
			'Response.End
			Connection.Execute SQL
		End If
	Next
End If
Set objFs = Nothing

Connection.Close
Set Connection = Nothing

If errore=0 Then
  	Response.Redirect "/easyStore/setup/GestStore.asp"
Else
  response.write " Numero Errore --> " & err.number & "<br />"
  response.write " Descrizione Errore --> " & err.description & "<br />"
End If
%>
