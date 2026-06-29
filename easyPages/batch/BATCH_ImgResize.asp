<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If
 
Server.ScriptTimeout = 400

Dim NomeDir, NomeDirFull
Dim ElencoFile
Dim objFSO, MyDir
Dim objCSImage
Dim NomeFile, NomeFileFull
Dim file

NomeDir = "/easyUp/image/"
NomeDirFull = server.MapPath(NomeDir)

Set objFSO = Server.CreateObject("Scripting.FileSystemObject") 
Set MyDir = objFSO.GetFolder(NomeDirFull) 
Set ElencoFile = MyDir.Files
Set objCSImage = Server.CreateObject("csImageFile.Manage")

Response.write "<br />La cartella <strong>"& NomeDir &"</strong>  grande " & cdbl(MyDir.Size/1024) & " KB<br /><br />"
For Each file in ElencoFile
	NomeFile = file.name
	NomeFileFull = Server.MapPath(Nomedir & NomeFile)
	response.write "<A HREF='" & NomeDir
	response.write NomeFile
	response.write "'>"
	response.write NomeFile
	response.write "</A>"
	response.write " - " & cdbl(file.size/1024) & " KB"
	If (right(lcase(NomeFile),4) = ".jpg" OR right(lcase(NomeFile),4) = ".gif" OR right(lcase(NomeFile),4) = ".png")  Then
		objCSImage.ReadFile NomeFileFull
		If objCSImage.Width>SliderBoxedW Then 'immagine orizzontale
			objCSImage.DPI = 96
			objCSImage.Resize SliderBoxedW, 0
			objCSImage.JpegQuality = 80 
			objCSImage.WriteFile NomeFileFull
			response.write " --> ridimensionato" 
		End If
		If objCSImage.Height>SliderBoxedH Then 'immagine verticale
			objCSImage.DPI = 96
			objCSImage.Resize 0, SliderBoxedH
			objCSImage.JpegQuality = 80 
			objCSImage.WriteFile NomeFileFull
			response.write " --> ridimensionato" 
		End If
	End If
	response.write "<br />"
	If err Then
		Response.Write("<br />Numero Errore --> " & err.number & "<br />")
		Response.Write("<br />Descrizione Errore --> " & err.description & "<br /><br />")
		err.clear
	End If
Next

Set objCSImage = Nothing
Set ElencoFile = Nothing 
Set MyDir = Nothing 
Set objFSO = Nothing 
%>

</body>
</html>